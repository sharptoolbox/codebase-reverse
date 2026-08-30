[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string]$MetaModelPath = "docs/meta-model",

    [string]$ReportPath,

    [string]$SourcePath,

    [switch]$AllowMissingOptional
)

$ErrorActionPreference = "Stop"

$requiredFiles = @(
    "meta-index.md",
    "PROGRESS.md",
    "source-asset-inventory.md",
    "source-coverage-report.md",
    "technical-architecture.md",
    "technical-component-index.md",
    "business-architecture.md",
    "module-index.md",
    "functional-inventory.md",
    "business-function-requirements.md",
    "non-menu-function-index.md",
    "function-chain-index.md",
    "domain-model.md",
    "interface-index.md",
    "database-inventory.md",
    "database-model.md",
    "database-schema.md",
    "database-relations.md",
    "database-access-matrix.md",
    "data-ownership.md",
    "common-capability-index.md",
    "flow-index.md",
    "config-index.md",
    "change-hotspots.md",
    "consistency-report.md"
)

$idPattern = '(?:SYS|MOD|SVC|DOM|CAP|SCN|MENU|ENTRY|FUNC|OBJ|API|EVENT|JOB|COMP|TCAP|COMMON|CAPI|TBL|STORE|TOPIC|CFG|RULE|Q)-[A-Za-z0-9](?:[A-Za-z0-9._-]*[A-Za-z0-9])?'
$primaryFilesByPrefix = @{
    SYS = @("technical-architecture.md")
    MOD = @("module-index.md")
    SVC = @("module-index.md")
    DOM = @("business-architecture.md")
    CAP = @("business-architecture.md")
    SCN = @("business-architecture.md")
    MENU = @("business-architecture.md")
    ENTRY = @("business-architecture.md")
    FUNC = @("functional-inventory.md")
    OBJ = @("domain-model.md")
    RULE = @("domain-model.md")
    API = @("interface-index.md")
    EVENT = @("interface-index.md")
    JOB = @("interface-index.md")
    COMP = @("technical-component-index.md")
    TCAP = @("technical-component-index.md")
    COMMON = @("common-capability-index.md")
    CAPI = @("common-capability-index.md")
    TBL = @("database-model.md")
    STORE = @("database-model.md")
    TOPIC = @("database-model.md")
    CFG = @("config-index.md")
    Q = @("PROGRESS.md")
}

$issues = [System.Collections.Generic.List[object]]::new()

function Add-Issue {
    param(
        [ValidateSet("ERROR", "WARNING", "INFO")]
        [string]$Severity,
        [string]$Type,
        [string]$Target,
        [string]$Message
    )

    $issues.Add([pscustomobject]@{
        Severity = $Severity
        Type = $Type
        Target = $Target
        Message = $Message
    })
}

function Get-PortableRelativePath {
    param([string]$BasePath, [string]$TargetPath)

    $baseFull = [System.IO.Path]::GetFullPath($BasePath).TrimEnd([char[]]@('\', '/')) + [System.IO.Path]::DirectorySeparatorChar
    $targetFull = [System.IO.Path]::GetFullPath($TargetPath)
    $baseUri = New-Object System.Uri($baseFull)
    $targetUri = New-Object System.Uri($targetFull)
    return [System.Uri]::UnescapeDataString($baseUri.MakeRelativeUri($targetUri).ToString()).Replace('/', [System.IO.Path]::DirectorySeparatorChar)
}

function Get-MarkdownAnchors {
    param([string]$Content)

    $anchors = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($match in [regex]::Matches($Content, '(?i)<a\s+(?:name|id)=["'']([^"'']+)["'']')) {
        [void]$anchors.Add($match.Groups[1].Value)
    }

    foreach ($match in [regex]::Matches($Content, '(?m)^#{1,6}\s+(.+?)\s*#*\s*$')) {
        $heading = $match.Groups[1].Value.ToLowerInvariant()
        $heading = [regex]::Replace($heading, '`([^`]*)`', '$1')
        $heading = [regex]::Replace($heading, '\[([^\]]+)\]\([^)]+\)', '$1')
        $heading = [regex]::Replace($heading, '[^\p{L}\p{Nd}\s_-]', '')
        $heading = [regex]::Replace($heading.Trim(), '\s+', '-')
        if ($heading) { [void]$anchors.Add($heading) }
    }
    return $anchors
}

$root = if ([System.IO.Path]::IsPathRooted($MetaModelPath)) {
    [System.IO.Path]::GetFullPath($MetaModelPath)
} else {
    [System.IO.Path]::GetFullPath((Join-Path (Get-Location) $MetaModelPath))
}
if (-not (Test-Path -LiteralPath $root -PathType Container)) {
    Write-Error "Meta-model directory not found: $root"
}

$sourceRoot = $null
if ([string]::IsNullOrWhiteSpace($SourcePath)) {
    $severity = if ($AllowMissingOptional) { "WARNING" } else { "ERROR" }
    Add-Issue $severity "missing-source-path" "-SourcePath" "Source completeness cannot be validated without the source project path."
} else {
    $sourceRoot = if ([System.IO.Path]::IsPathRooted($SourcePath)) {
        [System.IO.Path]::GetFullPath($SourcePath)
    } else {
        [System.IO.Path]::GetFullPath((Join-Path (Get-Location) $SourcePath))
    }
    if (-not (Test-Path -LiteralPath $sourceRoot -PathType Container)) {
        Add-Issue "ERROR" "invalid-source-path" $SourcePath "Source project directory does not exist."
        $sourceRoot = $null
    }
}

foreach ($file in $requiredFiles) {
    $path = Join-Path $root $file
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        $severity = if ($AllowMissingOptional -and $file -in @("consistency-report.md")) { "WARNING" } else { "ERROR" }
        Add-Issue $severity "missing-file" $file "Required meta-model file does not exist."
    }
}

$markdownFiles = @(Get-ChildItem -LiteralPath $root -Recurse -File -Filter "*.md")
$definitions = @{}
$allReferences = [System.Collections.Generic.List[object]]::new()

foreach ($file in $markdownFiles) {
    $content = Get-Content -Raw -LiteralPath $file.FullName
    $relativeFile = Get-PortableRelativePath $root $file.FullName

    foreach ($match in [regex]::Matches($content, "(?m)^\s*-\s*ID:\s*($idPattern)(?:\s|$)")) {
        $id = $match.Groups[1].Value
        $prefix = $id.Split('-', 2)[0]
        $allowedFiles = $primaryFilesByPrefix[$prefix]
        if ($allowedFiles -notcontains $relativeFile.Replace('\', '/').Split('/')[-1]) {
            Add-Issue "ERROR" "definition-in-wrong-file" $id "Primary definition is in $relativeFile; expected one of: $($allowedFiles -join ', ')."
            continue
        }
        if (-not $definitions.ContainsKey($id)) {
            $definitions[$id] = [System.Collections.Generic.List[string]]::new()
        }
        $definitions[$id].Add($relativeFile)
    }

    foreach ($match in [regex]::Matches($content, $idPattern)) {
        $referenceId = $match.Value
        if ($referenceId.EndsWith('.md', [System.StringComparison]::OrdinalIgnoreCase)) {
            $referenceId = $referenceId.Substring(0, $referenceId.Length - 3)
        }
        $allReferences.Add([pscustomobject]@{ Id = $referenceId; File = $relativeFile })
    }

    $linkPattern = '(?m)\[[^\]]+\]\(([^)]+)\)'
    foreach ($match in [regex]::Matches($content, $linkPattern)) {
        $rawTarget = $match.Groups[1].Value.Trim()
        if ($rawTarget -match '^(?:https?://|mailto:|#)') { continue }

        $targetWithoutTitle = ($rawTarget -split '\s+"', 2)[0].Trim('<', '>')
        $targetParts = $targetWithoutTitle -split '#', 2
        $targetFile = $targetParts[0]
        $targetAnchor = if ($targetParts.Count -gt 1) { [System.Uri]::UnescapeDataString($targetParts[1]) } else { $null }
        if ([string]::IsNullOrWhiteSpace($targetFile)) { continue }

        $decodedTarget = [System.Uri]::UnescapeDataString($targetFile)
        $resolvedTarget = [System.IO.Path]::GetFullPath((Join-Path $file.DirectoryName $decodedTarget))
        if (-not (Test-Path -LiteralPath $resolvedTarget)) {
            Add-Issue "ERROR" "dead-link" "$relativeFile -> $rawTarget" "Markdown link target does not exist."
        } elseif ($targetAnchor -and [System.IO.Path]::GetExtension($resolvedTarget) -eq ".md") {
            $targetContent = Get-Content -Raw -LiteralPath $resolvedTarget
            $anchors = Get-MarkdownAnchors $targetContent
            if (-not $anchors.Contains($targetAnchor)) {
                Add-Issue "ERROR" "dead-anchor" "$relativeFile -> $rawTarget" "Markdown anchor does not exist in the target file."
            }
        }
    }
}

foreach ($entry in $definitions.GetEnumerator()) {
    $uniqueFiles = @($entry.Value | Sort-Object -Unique)
    if ($entry.Value.Count -gt 1) {
        Add-Issue "ERROR" "duplicate-definition" $entry.Key ("ID has multiple primary definitions: " + ($uniqueFiles -join ", "))
    }
}

$referenceGroups = $allReferences | Group-Object Id
foreach ($group in $referenceGroups) {
    if (-not $definitions.ContainsKey($group.Name)) {
        $files = @($group.Group.File | Sort-Object -Unique)
        Add-Issue "ERROR" "undefined-id" $group.Name ("Referenced without a primary definition in: " + ($files -join ", "))
    }
}

$functionalPath = Join-Path $root "functional-inventory.md"
$requirementsPath = Join-Path $root "business-function-requirements.md"
$nonMenuPath = Join-Path $root "non-menu-function-index.md"
$chainPath = Join-Path $root "function-chain-index.md"
$functionalIds = @()

if ((Test-Path -LiteralPath $functionalPath) -and (Test-Path -LiteralPath $requirementsPath) -and (Test-Path -LiteralPath $chainPath)) {
    $functionalContent = Get-Content -Raw -LiteralPath $functionalPath
    $requirementsContent = Get-Content -Raw -LiteralPath $requirementsPath
    $chainContent = Get-Content -Raw -LiteralPath $chainPath

    $functionalIds = @([regex]::Matches($functionalContent, "(?m)^#{2,6}\s+(FUNC-[A-Za-z0-9][A-Za-z0-9._-]*)") | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
    $requirementIds = @([regex]::Matches($requirementsContent, "(?m)^#{2,6}\s+(FUNC-[A-Za-z0-9][A-Za-z0-9._-]*)") | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
    $chainIds = @([regex]::Matches($chainContent, "(?m)^#{2,6}\s+(FUNC-[A-Za-z0-9][A-Za-z0-9._-]*)") | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)

    foreach ($id in $functionalIds) {
        if ($id -notin $requirementIds) { Add-Issue "ERROR" "missing-requirement-panel" $id "Function has no requirement panel." }
        if ($id -notin $chainIds) { Add-Issue "ERROR" "missing-function-chain" $id "Function has no implementation chain." }
    }
    foreach ($id in $requirementIds) {
        if ($id -notin $functionalIds) { Add-Issue "ERROR" "orphan-requirement-panel" $id "Requirement panel has no functional inventory definition." }
    }
    foreach ($id in $chainIds) {
        if ($id -notin $functionalIds) { Add-Issue "ERROR" "orphan-function-chain" $id "Function chain has no functional inventory definition." }
    }

    $requiredRequirementFields = @("Business Goal", "Actors", "Trigger Entries", "Preconditions", "Main Steps", "Business Rules", "Outputs And Results", "State Changes", "Failure Outcomes", "Manual Intervention", "Permission And Data Scope", "Implementation Chain")
    $requirementSections = [regex]::Matches($requirementsContent, "(?ms)^#{2,6}\s+(FUNC-[A-Za-z0-9][A-Za-z0-9._-]*)[^\r\n]*\r?\n(.*?)(?=^#{2,6}\s+FUNC-|\z)")
    foreach ($section in $requirementSections) {
        $id = $section.Groups[1].Value
        $body = $section.Groups[2].Value
        foreach ($field in $requiredRequirementFields) {
            if ($body -notmatch "(?im)^\s*-\s*$([regex]::Escape($field)):\s*\S*") {
                Add-Issue "ERROR" "incomplete-requirement-panel" $id "Missing required requirement field: $field."
            }
        }
    }

    $requiredChainSections = @("Requirement Link", "Identity And Entry", "Implementation Chain", "Object Roles", "Technical And Common Dependencies", "Physical Data Operations", "Rules And State", "Closure")
    $chainSections = [regex]::Matches($chainContent, "(?ms)^#{2,6}\s+(FUNC-[A-Za-z0-9][A-Za-z0-9._-]*)[^\r\n]*\r?\n(.*?)(?=^#{2,6}\s+FUNC-|\z)")
    foreach ($section in $chainSections) {
        $id = $section.Groups[1].Value
        $body = $section.Groups[2].Value
        foreach ($heading in $requiredChainSections) {
            if ($body -notmatch "(?im)^###\s+$([regex]::Escape($heading))\s*$") {
                Add-Issue "ERROR" "incomplete-function-chain" $id "Missing required chain section: $heading."
            }
        }
    }

    if (Test-Path -LiteralPath $nonMenuPath) {
        $nonMenuContent = Get-Content -Raw -LiteralPath $nonMenuPath
        $nonMenuIds = @([regex]::Matches($nonMenuContent, "(?m)^#{2,6}\s+(FUNC-[A-Za-z0-9][A-Za-z0-9._-]*)") | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
        $functionSections = [regex]::Matches($functionalContent, "(?ms)^#{2,6}\s+(FUNC-[A-Za-z0-9][A-Za-z0-9._-]*)[^\r\n]*\r?\n(.*?)(?=^#{2,6}\s+FUNC-|\z)")
        foreach ($section in $functionSections) {
            $id = $section.Groups[1].Value
            $body = $section.Groups[2].Value
            if (($body -match "(?im)^\s*-\s*[^:\r\n]+:\s*(?:non-interactive|hybrid)\s*$") -and ($id -notin $nonMenuIds)) {
                Add-Issue "ERROR" "missing-non-menu-index" $id "Non-interactive or hybrid function is not present in non-menu-function-index.md."
            }
        }
        $nonMenuSections = [regex]::Matches($nonMenuContent, "(?ms)^#{2,6}\s+(FUNC-[A-Za-z0-9][A-Za-z0-9._-]*)[^\r\n]*\r?\n(.*?)(?=^#{2,6}\s+FUNC-|\z)")
        foreach ($section in $nonMenuSections) {
            $id = $section.Groups[1].Value
            $body = $section.Groups[2].Value
            if ($id -notin $functionalIds) { Add-Issue "ERROR" "orphan-non-menu-function" $id "Non-menu function is not defined in functional-inventory.md." }
            if ($body -notmatch "(?i)\b(?:scheduled|event-consumer|webhook-callback|api-only|batch-file|startup-lifecycle|polling|cdc-data-change|retry-compensation|cli-ops)\b") { Add-Issue "ERROR" "missing-trigger-type" $id "Non-menu function does not declare a recognized trigger type." }
            if ($body -notmatch "(?i)\b(?:JOB|EVENT|API|ENTRY)-[A-Za-z0-9][A-Za-z0-9._-]*") { Add-Issue "ERROR" "missing-trigger-entry" $id "Non-menu function does not reference a JOB/EVENT/API/ENTRY trigger." }
        }
    }
}

$databaseModelPath = Join-Path $root "database-model.md"
$databaseSchemaPath = Join-Path $root "database-schema.md"
if ((Test-Path -LiteralPath $databaseModelPath) -and (Test-Path -LiteralPath $databaseSchemaPath)) {
    $databaseModelContent = Get-Content -Raw -LiteralPath $databaseModelPath
    $databaseSchemaContent = Get-Content -Raw -LiteralPath $databaseSchemaPath
    $tableIds = @([regex]::Matches($databaseModelContent, "(?m)^#{2,6}\s+(TBL-[A-Za-z0-9][A-Za-z0-9._-]*)") | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
    $schemaIds = @([regex]::Matches($databaseSchemaContent, "(?m)^#{2,6}\s+(TBL-[A-Za-z0-9][A-Za-z0-9._-]*)") | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
    foreach ($id in $tableIds) {
        if ($id -notin $schemaIds) { Add-Issue "ERROR" "missing-table-schema" $id "Physical table/view has no schema section." }
    }
    foreach ($id in $schemaIds) {
        if ($id -notin $tableIds) { Add-Issue "ERROR" "orphan-table-schema" $id "Schema section has no database-model definition." }
    }
    $schemaSections = [regex]::Matches($databaseSchemaContent, "(?ms)^#{2,6}\s+(TBL-[A-Za-z0-9][A-Za-z0-9._-]*)[^\r\n]*\r?\n(.*?)(?=^#{2,6}\s+TBL-|\z)")
    foreach ($section in $schemaSections) {
        $id = $section.Groups[1].Value
        $body = $section.Groups[2].Value
        if ($body -notmatch "(?im)^\|\s*(?:Physical Column|物理字段)\s*\|") {
            Add-Issue "ERROR" "missing-field-table" $id "Schema section does not contain the required field table."
        }
    }
}

$sourceDiscovered = 0
$sourceInventoryPath = Join-Path $root "source-asset-inventory.md"
if ($sourceRoot -and (Test-Path -LiteralPath $sourceInventoryPath)) {
    $inventoryContent = (Get-Content -Raw -LiteralPath $sourceInventoryPath).Replace('\', '/')
    $allowedExtensions = @('.java', '.kt', '.cs', '.js', '.jsx', '.ts', '.tsx', '.py', '.go', '.php', '.rb', '.xml', '.sql', '.yml', '.yaml', '.properties', '.gradle')
    $excludedPathPattern = '(?i)(^|/)(node_modules|vendor|build|dist|target|bin|obj|\.git|coverage)(/|$)'
    $sourceFiles = @(Get-ChildItem -LiteralPath $sourceRoot -Recurse -File | Where-Object {
        $relative = (Get-PortableRelativePath $sourceRoot $_.FullName).Replace('\', '/')
        ($allowedExtensions -contains $_.Extension.ToLowerInvariant()) -and ($relative -notmatch $excludedPathPattern)
    })
    foreach ($file in $sourceFiles) {
        $relative = (Get-PortableRelativePath $sourceRoot $file.FullName).Replace('\', '/')
        $content = Get-Content -Raw -LiteralPath $file.FullName -ErrorAction SilentlyContinue
        if ($null -eq $content) { continue }
        $isDao = $file.Name -match '(?i)(Dao|Mapper|Repository)\.(java|kt|cs|ts)$'
        $isModel = $file.Name -match '(?i)(Entity|Model|DTO|VO|Command|Query|Event|Enum|Config)\.(java|kt|cs|ts)$'
        $isEntryFile = $content -match '@(?:RequestMapping|GetMapping|PostMapping|PutMapping|DeleteMapping|PatchMapping|XxlJob|Scheduled|KafkaListener|RabbitListener|JmsListener|RestController|Controller)|\b(?:app|router)\.(?:get|post|put|delete|patch)\s*\('
        if ($isDao -or $isModel -or $isEntryFile) {
            $sourceDiscovered++
            if ($inventoryContent -notmatch [regex]::Escape($relative)) {
                Add-Issue "ERROR" "unregistered-source-asset" $relative "Entry/DAO/model source file is absent from source-asset-inventory.md."
            }
        }

        foreach ($match in [regex]::Matches($content, '(?s)@(?:RequestMapping|GetMapping|PostMapping|PutMapping|DeleteMapping|PatchMapping)\s*\((.*?)\)')) {
            foreach ($literal in [regex]::Matches($match.Groups[1].Value, '["'']([^"'']+)["'']')) {
                $token = $literal.Groups[1].Value
                if ($token -match '^(?:/|[A-Za-z0-9_.-]+/)') {
                    $sourceDiscovered++
                    $cellPattern = "(?im)\|\s*$([regex]::Escape($token))\s*\|"
                    if ($inventoryContent -notmatch $cellPattern) { Add-Issue "ERROR" "unregistered-source-entry" "$relative::$token" "Request route is absent from source-asset-inventory.md." }
                }
            }
        }
        foreach ($match in [regex]::Matches($content, '@(?:XxlJob|KafkaListener|RabbitListener|JmsListener)\s*\(\s*["'']([^"'']+)["'']')) {
            $token = $match.Groups[1].Value
            $sourceDiscovered++
            $cellPattern = "(?im)\|\s*$([regex]::Escape($token))\s*\|"
            if ($inventoryContent -notmatch $cellPattern) { Add-Issue "ERROR" "unregistered-source-trigger" "$relative::$token" "Job/event trigger is absent from source-asset-inventory.md." }
        }
        foreach ($match in [regex]::Matches($content, '(?im)\bCREATE\s+(?:OR\s+REPLACE\s+)?(?:TABLE|VIEW|MATERIALIZED\s+VIEW)\s+([A-Za-z0-9_."`\[\]]+)')) {
            $token = $match.Groups[1].Value.Trim('"', '`', '[', ']')
            $sourceDiscovered++
            $cellPattern = "(?im)\|\s*$([regex]::Escape($token))\s*\|"
            if ($inventoryContent -notmatch $cellPattern) { Add-Issue "ERROR" "unregistered-database-object" "$relative::$token" "DDL object is absent from source-asset-inventory.md." }
        }
    }
}

$errorCount = @($issues | Where-Object Severity -eq "ERROR").Count
$warningCount = @($issues | Where-Object Severity -eq "WARNING").Count
$infoCount = @($issues | Where-Object Severity -eq "INFO").Count
$result = if ($errorCount -eq 0) { "PASS" } else { "FAIL" }

$lines = [System.Collections.Generic.List[string]]::new()
$lines.Add("# Automated Meta-Model Validation")
$lines.Add("")
$lines.Add("- Root: ``$root``")
if ($sourceRoot) { $lines.Add("- Source Root: ``$sourceRoot``") }
$lines.Add("- Result: **$result**")
$lines.Add("- ERROR: $errorCount")
$lines.Add("- WARNING: $warningCount")
$lines.Add("- INFO: $infoCount")
$lines.Add("- Markdown files: $($markdownFiles.Count)")
$lines.Add("- Defined IDs: $($definitions.Count)")
$lines.Add("- Function definitions: $($functionalIds.Count)")
$lines.Add("- Source assets/tokens checked: $sourceDiscovered")
$lines.Add("")
$lines.Add("## Issues")
$lines.Add("")

if ($issues.Count -eq 0) {
    $lines.Add("No automated structural issues found.")
} else {
    $lines.Add("| Severity | Type | Target | Message |")
    $lines.Add("|---|---|---|---|")
    foreach ($issue in $issues | Sort-Object @{Expression = { switch ($_.Severity) { "ERROR" { 0 } "WARNING" { 1 } default { 2 } } }}, Type, Target) {
        $target = $issue.Target -replace '\|', '\|'
        $message = $issue.Message -replace '\|', '\|'
        $lines.Add("| $($issue.Severity) | $($issue.Type) | $target | $message |")
    }
}

$output = $lines -join [Environment]::NewLine
Write-Output $output

if ($ReportPath) {
    $resolvedReport = if ([System.IO.Path]::IsPathRooted($ReportPath)) {
        $ReportPath
    } else {
        Join-Path (Get-Location) $ReportPath
    }
    $reportDirectory = Split-Path -Parent $resolvedReport
    if ($reportDirectory -and -not (Test-Path -LiteralPath $reportDirectory)) {
        New-Item -ItemType Directory -Path $reportDirectory | Out-Null
    }
    Set-Content -LiteralPath $resolvedReport -Value $output -Encoding utf8
}

if ($errorCount -gt 0) { exit 1 }
exit 0
