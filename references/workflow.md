# Workflow

本文件是逆向模式、阶段顺序、覆盖口径和完成标准的唯一事实源。

## 1. Coverage And Detail Are Independent

全局覆盖必须完整，分析细节可以分层：

| 维度 | 基线要求 | 深挖增加内容 |
|---|---|---|
| 功能 | 全部业务功能点 | 页面字段、按钮、分支、验收场景 |
| 实现链 | 每功能完整主链 | 子调用、字段转换、事务、异常、重试 |
| 接口 | 全部 endpoint/event/job | 参数字段、版本兼容和完整调用树 |
| 对象 | 全部模型分类和归属 | 字段规则、生命周期细节 |
| 数据库 | 全部物理对象和字段 | SQL、索引、执行计划、容量和迁移风险 |
| 组件/配置 | 全部实际使用项 | 内部实现和运行调优 |

不得以“标准深度”或“未指定深挖”为理由只列代表性资产。

## 2. Output Language Gate

所有模式开始前执行 `output-language.md`：

1. 用户已明确要求中文或英文时直接锁定 `zh-CN` 或 `en-US`。
2. 用户未指定时，先让用户选择“中文文档”或“英文文档”。
3. 语言未锁定前不得批量生成最终 Markdown。
4. 将选择写入 `PROGRESS.md` 和 `meta-index.md`，后续全部文档、ASCII 页面标签和验证报告遵循该语言。
5. 稳定 ID、类/方法、路径、URL、表字段和配置键保持源码原文。

## 3. Task Modes

| 模式 | 触发条件 | 默认行为 |
|---|---|---|
| 全量基线 B | 默认；理解整个系统 | 全量资产、需求面板、每功能完整主链、完整数据库设计 |
| 单功能全集深挖 F-FULL | 指定功能且需要业务与技术实现全集 | 每个页面动作纵向贯穿前端、接口、类方法、规则、对象和数据库 |
| 单功能需求规格 F-REQ | 指定功能且需要技术实现无关需求文档 | 输出 ASCII Demo、功能需求、规则、状态、验收和数据库对象模型 |
| 增量更新 I | 已有模型且代码变化 | 重扫变更资产并重算受影响覆盖 |
| 需求/Bug 接入 T | 具体需求或缺陷 | 命中需求面板和实现链，展开最小上下文 |

如果项目太大无法一轮完成，按模块分批执行，但全局状态保持 `in-progress`；不得把抽样结果标为完成。

## 4. Mode B Phases

### B0 Scope And Exclusions

- 记录输出语言 `zh-CN/en-US` 和用户选择依据。
- 确定仓库、模块、部署单元和架构类型。
- 列出所有顶层目录及归属。
- 明确排除目录、生成代码、第三方代码和理由。
- 记录源码缺失项，如 DDL、Mapper、前端、配置或引擎实现。

### B1 Source Asset Ledger

按 `exhaustive-discovery.md` 生成 `source-asset-inventory.md`：

- 枚举全部交互入口和自动入口。
- 枚举全部接口、Job、Event、Callback、Client。
- 枚举全部对象、DAO/Repository、SQL 和数据对象。
- 枚举全部组件、配置、权限码和扩展点。

先登记后建模，防止只读取代表性文件后过早总结。

### B2 Technical Architecture And Components

输出完整技术架构、框架和组件能力：

- `technical-architecture.md`
- `technical-component-index.md`
- `config-index.md`

每个实际使用组件定义 `COMP-*` 和能力级 `TCAP-*`；每个配置键逐项定义 `CFG-*` 或在配置明细表中登记。

### B3 Business Architecture And Requirement Panels

执行四条独立发现路径：UI、服务接口、自动触发、数据写入反查。

输出：

- `business-architecture.md`
- `functional-inventory.md`
- `business-function-requirements.md`
- `non-menu-function-index.md`

完成标准：

- 全部入口有功能归属或排除理由。
- 能力没有代替具体功能。
- 每个独立业务结果都有 `FUNC-*`。
- 每个功能都有完整需求面板。
- 自动功能说明触发、失败发现和人工干预。

### B4 Full Interface And Object Foundations

输出完整索引：

- `interface-index.md`：逐 endpoint/event/job/callback/client。
- `domain-model.md`：全部模型分类、所有权和消费者。
- `module-index.md`：模块/服务完整归属。

接口组和对象组可以作为导航，但不能代替具体节点。

### B5 Complete Database Design

按 `database-reverse-engineering.md` 输出：

- `database-inventory.md`
- `database-model.md`
- `database-schema.md`
- `database-relations.md`
- `database-access-matrix.md`
- `data-ownership.md`

DDL 缺失时仍逐表逐字段输出推断模型，未知属性写 `unknown`。

### B6 Complete Function Penetration

为 `functional-inventory.md` 中每个功能建立完整主链：

```text
需求面板
-> MENU/ENTRY/JOB/EVENT/API
-> page/action or trigger rule
-> controller/job/listener/provider
-> service/orchestration
-> repository/mapper/client/child API/event
-> core/supporting/external objects
-> TCAP/CAPI
-> physical TBL/VIEW/STORE R/C/U/D
-> business result/state
```

输出 `function-chain-index.md`。所有功能都使用同一模板，不允许前两个详细、其余只有一句话。

### B7 Common Capabilities

输出 `common-capability-index.md`，逐功能判断认证、权限、组织、流程、通知、消息、文件、字典、审计、调度、幂等和导入导出依赖。

### B8 Coverage Reconciliation

生成 `source-coverage-report.md`，从源码资产反查：

- Controller/API 路由是否全部归属功能和 API 节点。
- Job/Event/Callback 是否全部归属功能。
- DAO/Repository 是否全部映射数据对象。
- Model 是否全部分类。
- 表/视图是否都有字段设计。
- 组件能力和配置是否都有消费者。
- 需求面板和实现链是否一一对应。

### B9 Independent Validation

1. 运行 `scripts/validate_meta_model.ps1 -MetaModelPath ... -SourcePath ...`。
2. 按 `validation-and-consistency.md` 执行独立 Pass A-O。
3. 修复源索引，不在报告中掩盖问题。
4. 自动与人工检查均 `PASS`、`ERROR = 0` 才完成。

## 5. Mode F Single Function Drilldown

用户指定单功能深挖时先确定子模式：明确要求源码类、接口或实现链时使用 `F-FULL`；明确要求需求文档、原型或技术无关说明时使用 `F-REQ`；未说明时在生成最终文档前让用户选择。

### F-FULL Business And Technical Complete Drilldown

读取 `single-function-drilldown.md` 和 `prompt-full-detail-drilldown.md`。先读取目标需求面板和完整主链，再展开：

1. 页面、子页、Tab、弹窗、抽屉、向导步骤和按钮业务动作。
2. 为每个页面状态、每个 Tab、每个向导步骤和重要弹窗输出独立 ASCII 页面布局，并把控件标注到功能/API；缺页面源码时输出推断布局和证据边界。
3. 前端方法、请求参数和字段校验。
4. Controller、Service、DAO 的所有相关分支。
5. 子 API、RPC、事件、第三方和公共能力。
6. 字段级输入输出与数据库列映射。
7. 规则、状态、权限、事务、幂等、异常、重试和补偿。
8. 测试、日志、配置和运行风险。
9. 以每个控件/页面事件为独立章节，集中输出前端、接口、类方法、规则、对象、数据库和结果，禁止按技术层拆散。
10. 回填需求面板、主链和全局索引。

### F-REQ Implementation-Independent Requirements Specification

读取 `single-function-requirements-spec.md` 和 `prompt-requirements-drilldown.md`，输出 `function-requirements/FUNC-xxx.md`：

1. 页面层次和完整 ASCII Demo 原型。
2. 页面初始化、查询、保存、状态操作等全部功能点。
3. 每个功能点的目标、角色、输入、主/备选流程、规则、权限、状态、反馈和验收场景。
4. 业务对象、物理数据库对象、字段、关系和功能点 R/C/U/D。
5. 控件 -> 功能 -> 规则 -> 数据对象 -> 验收场景追踪矩阵。
6. 不输出类/方法、HTTP/RPC 接口、技术架构、框架、分层、组件和代码调用链。
7. 源码实现只作为逆向证据；发现缺陷时区分现状行为、目标需求和待确认项。

## 6. Mode I Incremental Update

- 从代码差异生成变更资产清单。
- 重扫受影响入口、功能、接口、对象、表字段和配置。
- 更新需求面板与实现链两侧。
- 对受影响类型重新计算源码覆盖率。
- 重跑自动和人工验证。

## 7. Mode T Requirement Or Bug

- 先命中 `business-function-requirements.md` 的功能。
- 再读取同 ID 的 `function-chain-index.md`。
- 沿对象、接口、组件、公共能力、物理表和字段展开影响。
- 基线缺失资产时补回全局清单并降低完成状态。

## 8. Progress Protocol

`PROGRESS.md` 必须记录：

- 输出语言和选择依据。
- 模式、模块批次和排除范围。
- 各源码资产发现/建模/排除/未归属数量。
- 功能总数、需求面板数、实现链数及一一对应率。
- 物理表数、已完成字段设计表数、未知字段属性统计。
- 菜单、API、Job、Event、DAO、Model 覆盖率。
- partial/broken 项和具体补证动作。
- 最近自动与人工检查结果。

## 9. Stop Rule

只有“范围内资产全部归属 + 每功能双文档对应 + 物理数据库字段覆盖 + 0 ERROR”才能停止。

单功能深挖还必须满足“页面结构清单与 ASCII 布局一一对应；Tab/向导/弹窗没有缺图”。`F-FULL` 必须逐功能点闭环类、接口、规则和数据库；`F-REQ` 必须逐功能点闭环需求、规则、数据和验收且无技术实现泄漏。语言不一致或缺少必需布局时同样不得停止。

如果受上下文或时间限制，输出阶段性结果并保持 `in-progress`，列出剩余资产；不得缩小分母后宣告完成。
