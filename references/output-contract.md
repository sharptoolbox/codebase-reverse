# Output Contract

本文件是产物布局、稳定 ID、主定义、节点模板和覆盖统计的唯一事实源。

## 0. Output Language

执行 `output-language.md` 后再生成文档。`zh-CN` 模式下所有标题、正文、表头和报告使用中文；`en-US` 模式下使用英文。稳定 ID、源码符号、路径、URL、配置键和物理数据库标识保持原文。`meta-index.md` 与 `PROGRESS.md` 必须记录语言。

## 1. Required Directory Layout

```text
docs/meta-model/
|-- meta-index.md
|-- PROGRESS.md
|-- source-asset-inventory.md
|-- source-coverage-report.md
|-- technical-architecture.md
|-- technical-component-index.md
|-- business-architecture.md
|-- module-index.md
|-- functional-inventory.md
|-- business-function-requirements.md
|-- non-menu-function-index.md
|-- function-chain-index.md
|-- domain-model.md
|-- interface-index.md
|-- database-inventory.md
|-- database-model.md
|-- database-schema.md
|-- database-relations.md
|-- database-access-matrix.md
|-- data-ownership.md
|-- common-capability-index.md
|-- flow-index.md
|-- config-index.md
|-- change-hotspots.md
|-- consistency-report.md
|-- function-requirements/
|   `-- FUNC-<name>.md
`-- function-drilldowns/
    `-- FUNC-<name>.md
```

仓库已有等价目录时增量更新，不创建第二套模型。用户明确要求单数 `doc/` 时遵循用户路径。

## 2. Stable IDs

| 类型 | 前缀 | 主定义文件 |
|---|---|---|
| 系统 | `SYS-*` | `technical-architecture.md` |
| 模块/服务 | `MOD-*` / `SVC-*` | `module-index.md` |
| 业务域/能力/场景 | `DOM-*` / `CAP-*` / `SCN-*` | `business-architecture.md` |
| 菜单/入口 | `MENU-*` / `ENTRY-*` | `business-architecture.md` |
| 功能 | `FUNC-*` | `functional-inventory.md` |
| 对象/规则 | `OBJ-*` / `RULE-*` | `domain-model.md` |
| 接口/事件/任务 | `API-*` / `EVENT-*` / `JOB-*` | `interface-index.md` |
| 组件/组件能力 | `COMP-*` / `TCAP-*` | `technical-component-index.md` |
| 公共能力/接口 | `COMMON-*` / `CAPI-*` | `common-capability-index.md` |
| 表/存储/Topic | `TBL-*` / `STORE-*` / `TOPIC-*` | `database-model.md` |
| 配置/问题 | `CFG-*` / `Q-*` | `config-index.md` / `PROGRESS.md` |

主定义使用 `- ID: ...`，其他文件只引用。物理表一表一 ID，视图也使用独立 `TBL-*`；禁止一个 ID 合并多张物理表。

## 3. Common Definition Fields

```markdown
## FUNC-xxx - 名称
- ID: FUNC-xxx
- 状态: active / deprecated / unknown
- 结论级别: 事实 / 推断 / 假设
- 最后核验: YYYY-MM-DD，依据
- 业务说明:
- 源码索引:
  - path:
  - symbol:
  - route/topic/job/config/table:
  - grep keywords:
```

## 4. Source Asset Inventory

`source-asset-inventory.md` 是源码覆盖分母。按类型提供明细表：

| Asset Type | Source Path | Symbol/Route/Handler | Stable ID | Function ID | Status | Exclusion Reason | Evidence Level |
|---|---|---|---|---|---|---|---|

至少覆盖 module、menu/route/page/action、API、JOB、EVENT、callback、client、object、DAO/repository、table/view/procedure、component、config、permission。

## 5. Functional Inventory

```markdown
## FUNC-xxx - 功能名
- 类型: business / platform / operations / common-entry
- 交互方式: interactive / non-interactive / hybrid
- 触发类型: menu / scheduled / event-consumer / webhook-callback / api-only / batch-file / startup-lifecycle / polling / cdc-data-change / retry-compensation / cli-ops
- 优先级: core / important / supporting / edge
- 所属业务域/场景/能力:
- 所属模块/服务:
- 菜单入口: MENU-xxx / none
- 其他入口: ENTRY/API/JOB/EVENT
- 独立业务结果:
- 功能边界: 开始 / 结束 / 不包含
- 需求面板: ./business-function-requirements.md#func-xxx
- 实现链: ./function-chain-index.md#func-xxx
- 主链状态: closed / partial / broken / no-persistence
- 详细逆向: not-started / partial / completed
```

功能清单必须包含所有业务功能点，不使用一个 `FUNC-*` 代表整组具有不同业务结果的功能。

## 6. Requirement Panel

`business-function-requirements.md` 每个 `FUNC-*` 使用 `business-function-requirements.md` 规定的完整面板。标题必须为：

```markdown
## FUNC-xxx - 功能名
```

不得在该文件重复 `- ID:` 主定义。

## 7. Function Implementation Chain

`function-chain-index.md` 每个 `FUNC-*` 使用 `function-penetration.md` 的完整模板，所有功能保留相同章节。简单功能可短写内容，但不能缩成单行链路。

必须明确到具体物理表和接口，不能写“接口组”“逻辑数据集”“若干表”。

## 8. Interface Node

每个 endpoint、event、job、callback 或重要 client 方法单独定义：

```markdown
## API-xxx - 接口名
- 类型: REST / RPC / SOAP / GraphQL / EVENT / WEBHOOK / BATCH / INTERNAL
- 方向: inbound / outbound / internal
- 协议标识: method + path / topic / handler / operation
- 提供者:
- 消费者功能:
- Controller/Provider/Consumer/Client:
- 请求对象:
- 响应对象:
- 认证与权限:
- 幂等与重放:
- 调用下游:
- 物理表操作:
- 兼容性风险:
- 证据:
```

导航分组不取代具体接口节点。

## 9. Object Node

每个范围内模型类必须建模或排除：

```markdown
## OBJ-xxx - 对象名
- 类别: entity / aggregate / value-object / DTO / VO / command / query / event / enum / config
- 所有者:
- 业务或契约含义:
- 字段摘要或字段表:
- 生命周期/状态:
- 映射物理表/接口:
- 核心功能:
- 外部消费者:
- 代码落点:
```

## 10. Database Deliverables

### Database Inventory

`database-inventory.md` 逐物理对象记录名称、类型、所有者、证据、字段覆盖状态和稳定 ID。

### Database Model

`database-model.md` 为每张物理表/视图建立 `TBL-*` 主定义：

```markdown
## TBL-xxx - PHYSICAL_NAME
- ID: TBL-xxx
- 对象类型: table / view / materialized-view / temp / partition
- 所有者:
- 业务含义:
- 映射对象:
- 主写功能:
- 读取功能:
- DAO/Mapper/Entity:
- DDL/SQL证据:
- 结论级别:
```

### Database Schema

`database-schema.md` 为每个 `TBL-*` 提供字段表：

| Physical Column | Code Field | DB Type | Length/Precision | Nullable | Default | Key/Index | Meaning | Enum/Dictionary | Sensitivity | Writers | Readers | Evidence | Confidence |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

不知道的属性写 `unknown`；不得删除列。

### Relations And Access

- `database-relations.md`：字段级 FK/逻辑 FK、关联、历史、视图和报表血缘。
- `database-access-matrix.md`：功能/API/JOB/Service/DAO 到物理表 R/C/U/D。
- `data-ownership.md`：物理表主写所有者、共享访问和冲突。

## 11. Component And Common Capability

每个实际组件定义至少一个 `TCAP-*` 或明确“仅连接资源”；每个公共能力定义至少一个 `CAPI-*`。组件和公共能力必须列出所有消费者功能及具体调用点。

## 12. Configuration

`config-index.md` 必须逐配置键登记：配置名、来源、默认值、环境差异、消费者、控制行为、敏感性和证据。配置组可导航，但不能代替键级清单。

## 13. Source Coverage Report

至少输出：

| Asset Type | Discovered | Modeled | Excluded | Unassigned | Coverage |
|---|---:|---:|---:|---:|---:|

并列出每个未归属资产。覆盖分母来自 `source-asset-inventory.md` 和源码扫描，不得只统计已写入文档的节点。

## 14. Progress

`PROGRESS.md` 至少记录：范围和排除、资产覆盖统计、功能/需求/实现链对应率、无菜单类型统计、接口/DAO/Model/表字段覆盖率、断链和下一步动作、自动与人工验证状态。

## 15. Consistency Report

`consistency-report.md` 必须包含文件链接、ID、源码覆盖、需求实现对应、入口功能覆盖、无菜单覆盖、接口、对象、数据库字段、组件、公共能力、配置、反向引用、孤立重复、证据置信度和修复记录。

只有自动和人工检查均 `PASS` 且 `ERROR = 0` 才允许完成。

## 16. Drilldown ASCII Page Layouts

每个交互式单功能深挖文档必须包含 ASCII 页面布局：

- 主页面及主要状态。
- 每个子页面和业务区域。
- 每个 Tab 的独立布局。
- 每个向导步骤及上一步/下一步/提交关系。
- 重要弹窗、抽屉、确认框和错误态。

使用 fenced `text` 代码块和可移植字符 `+ - | / \\ > [ ] ( )`。布局必须标注字段、按钮、表格、过滤器、状态和功能点；`F-FULL` 继续标注对应 API，`F-REQ` 只标注业务功能点，不暴露技术接口。没有前端源码时仍输出推断布局，并在图前注明证据级别与推断依据；不得以“前端缺失”为理由省略。

## 17. Single Function Output Variants

### Full Business And Technical Drilldown

输出 `function-drilldowns/FUNC-xxx.md`。每个 ASCII 控件或页面事件对应一个独立纵向穿透章节，并在同一章节中说明前端文件、接口、入口类、Service、DAO/Client、业务规则、对象、物理表 R/C/U/D、状态和最终结果。

### Implementation-Independent Requirements Specification

输出 `function-requirements/FUNC-xxx.md`。包含 ASCII Demo、功能需求卡片、业务规则、权限、状态、异常反馈、验收场景、业务对象和数据库对象模型。不得包含实现类/方法、技术接口、技术架构、框架、分层、组件或代码调用链。

两种产物可针对同一 `FUNC-*` 同时存在，并复用同一功能点语义和数据库对象 ID；不得相互覆盖。
