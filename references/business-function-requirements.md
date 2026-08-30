# Business Function Requirement Panels

`business-function-requirements.md` 回答“系统提供哪些可理解、可验收的业务功能”，不描述实现代码细节。

## 1. One Function, One Requirement Panel

每个 `FUNC-*` 必须有且只有一个需求面板，并与 `functional-inventory.md`、`function-chain-index.md` 使用同一 ID。

能力、菜单和页面不能替代功能：

```text
DOM-transfer-monitoring
  -> CAP-task-monitoring
      -> FUNC-running-task-query
      -> FUNC-task-suspend
      -> FUNC-task-resume
      -> FUNC-task-terminate
```

## 2. Function Boundary

满足任一条件时拆分为独立功能：

- 产生独立业务结果或输出。
- 创建、修改、删除对象或改变状态。
- 有独立权限、事务、审批或外部协同。
- 可被独立启停、配置、审计、补跑、测试或变更。
- 用户可把它作为单独需求或验收项描述。

纯页面导航、Tab 切换、格式化、通用字典加载和无业务结果的 UI 动作不拆分。

## 3. Required Panel

```markdown
## FUNC-xxx - 功能名称
- Domain: DOM-xxx
- Capability: CAP-xxx
- Scenario: SCN-xxx
- Function Type: business / platform / operations / common-entry
- Interaction: interactive / non-interactive / hybrid
- Business Goal:
- Actors:
- Trigger Entries: MENU/JOB/EVENT/API/ENTRY
- Menu Rationale:
- Preconditions:
- Inputs:
- Main Steps:
- Business Rules:
- Core Objects:
- External Objects:
- Outputs And Results:
- State Changes:
- Failure Outcomes:
- Manual Intervention:
- Upstream Functions:
- Downstream Functions:
- Permission And Data Scope:
- Non-Functional Clues: performance/timeliness/consistency/security/availability
- Requirement Evidence:
- Implementation Chain: ./function-chain-index.md#func-xxx
```

没有信息的字段写 `unknown` 并给出取证动作，不能删除字段。

## 4. Menu-Less Panels

无菜单功能额外说明：

- 为什么不由人工菜单触发。
- 真实上游触发者。
- 时间、事件、文件或数据条件。
- 业务结果由谁使用。
- 失败由谁发现。
- 谁能通过控制台、API、脚本或补跑机制干预。
- 完全无人工干预时明确写 `none`。

## 5. Requirement-To-Implementation Contract

一致性检查必须验证：

- 每个需求面板有实现链。
- 每条实现链有需求面板。
- 入口、对象、业务结果和状态变化语义一致。
- 需求面板不引用不存在的实现资产。
- 实现链不得产生需求面板未说明的核心业务副作用；发现时先补需求面板。

## 6. Baseline Versus Drilldown

全局基线必须完整输出每个功能的需求面板。单功能深挖再补充：

- 页面字段、按钮可见条件和交互文案。
- 详细规则表和验收场景。
- 所有异常分支、边界值和角色差异。
- 字段级输入输出映射。

不得以“未深挖”为理由缺失某个功能的需求面板。
