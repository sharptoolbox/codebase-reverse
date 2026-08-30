---
name: reverse-new
description: "Reverse-engineer an existing source project into a complete, function-centered requirements, implementation, architecture, interface, object, component, configuration, and physical database meta-model. Use when the user asks for 源码逆向、项目逆向、功能架构、业务功能清单、需求面板、菜单到数据库穿透、完整功能调用链、无菜单功能、定时任务或事件功能、技术架构、组件能力、逐接口逆向、逐对象逆向、逐表逐字段数据库设计、ASCII页面原型、技术实现全集单功能深挖、技术实现无关需求规格 or consistency validation. The global baseline must exhaustively inventory all in-scope source assets; single-function mode supports either full business-and-technical vertical penetration or an implementation-independent requirements specification with prototype and database traceability."
---

# Complete Source Reverse Engineering

把存量源码逆向成完整、可追溯、可继续钻取并能从源码反查遗漏项的项目元模型。

## Read First

执行任何任务前完整读取：

1. `references/output-language.md`：中文/英文输出选择和语言一致性规则。
2. `references/workflow.md`：模式、阶段、全量覆盖和停止规则。
3. `references/output-contract.md`：产物目录、稳定 ID 和节点模板。
4. `references/evidence-protocol.md`：事实、推断、假设及缺失源码处理。
5. `references/exhaustive-discovery.md`：源码资产全量发现、登记和归属规则。

按任务继续读取：

- 业务需求功能：`references/business-function-requirements.md`。
- 功能实现穿透：`references/function-penetration.md`。
- 数据库设计：`references/database-reverse-engineering.md`。
- 技术架构与组件：`references/technical-architecture.md`。
- 公共能力：`references/common-capabilities.md`。
- 无菜单功能：`references/non-menu-functions.md`。
- 单功能深挖：`references/single-function-drilldown.md`。
- 技术实现无关需求规格：`references/single-function-requirements-spec.md`。
- 全集细粒度提示词：`references/prompt-full-detail-drilldown.md`。
- 需求规格提示词：`references/prompt-requirements-drilldown.md`。
- 追踪线索：`references/source-tracing-playbook.md`。
- 最终检查：`references/validation-and-consistency.md`。
- 可执行提示词：`references/prompt-pack.md`。

## Default Behavior

先执行语言门禁：用户已指定中文或英文时直接采用；用户未指定时，在生成最终 Markdown 前让用户选择中文文档或英文文档。一次任务的整套输出必须使用同一种文档语言，代码标识和稳定 ID 保持源码原文。

默认执行“全量架构与功能基线模式”，而不是代表性抽样：

1. 枚举范围内全部入口、业务功能、对象、接口、任务、事件、DAO/Repository、物理表/视图/字段、配置和组件能力。
2. 为每个业务功能建立一份需求功能面板。
3. 使用同一 `FUNC-*` 为每个业务功能建立完整主实现穿透链。
4. 单独发现没有菜单入口的定时、事件、回调、API-only、批处理、启动、轮询、CDC、补偿和 CLI 功能。
5. 逐物理表输出字段级数据库逆向；DDL 缺失时仍输出由实体、SQL、DAO 和赋值路径推断的字段模型，并逐项标记未知。
6. 单独输出技术架构、开发框架、全部技术组件及能力接口。
7. 单独输出认证、权限、流程、通知、消息、文件、字典、审计、调度等公共能力及消费者。
8. 从源码资产清单反查文档覆盖，存在未归属入口、接口、任务、DAO、模型或表时不得完成。

用户指定功能时，在完整基线或必要局部基线之上选择两种细粒度模式：`F-FULL` 输出业务与技术实现全集；`F-REQ` 输出技术实现无关的需求规格、ASCII Demo 和数据库对象模型。用户未明确模式时，在生成最终文档前让用户选择。

## Non-Negotiable Rules

1. 覆盖完整度和实现细节深度是两个维度。基线必须全量，只有细节可以分层。
2. `CAP-*` 是能力分组，不能代替具体 `FUNC-*`。一个能力下可以包含多个功能。
3. 满足独立业务结果、状态变化、权限、事务、外部协同或可独立测试任一条件的动作，建立独立 `FUNC-*`。
4. 每个 `FUNC-*` 必须同时存在于需求功能面板和实现穿透链，二者一一对应。
5. 每个功能主链至少贯穿：入口、需求语义、对象、Controller/Job/Listener、Service、DAO/Repository、子调用、组件/公共能力和物理表 R/C/U/D。
6. 菜单只是入口。没有菜单的自动功能使用 JOB/EVENT/API/ENTRY 作为链路起点，并说明为什么无需人工触发、谁发现失败、谁能干预。
7. 接口必须逐端点/逐事件/逐任务登记，不得只用“接口组”代替具体契约。
8. 对象必须全量分类为实体、聚合、值对象、DTO、VO、Command、Query、Event、配置或枚举，不得只列少数核心类。
9. 技术组件必须列出实际能力接口、调用位置和全部消费者，不得只列产品名称。
10. 数据库必须逐物理表、视图、字段和存储过程逆向。不得把多张物理表合并成一个逻辑 `TBL-*` 节点。
11. 字段缺少 DDL 时写 `unknown` 或推断值，不得省略字段，也不得伪造长度、约束和索引。
12. 区分核心 CUD、依赖读取、间接影响、审计/日志和公共能力自有表。
13. 每条关键关系记录源码路径、符号和证据等级。
14. `PASS` 必须同时满足文档结构一致和源码资产覆盖完整；仅链接与 ID 正确不构成完成。
15. 用户明确排除的目录或功能必须记录范围排除理由，不能静默跳过。
16. 单功能深挖必须为每个页面、子页、Tab、向导步骤、弹窗和抽屉输出 ASCII 页面布局；缺前端源码时仍需按字段和接口重建并标记推断。
17. 输出语言未确定或整套文档语言不一致时不得完成。
18. `F-FULL` 中每个页面控件或事件都必须有独立纵向穿透卡片，集中说明类文件、接口、规则、对象、数据库和结果，不得按技术层拆散后让读者自行拼接。
19. `F-REQ` 只输出业务界面、功能、规则、状态、验收和数据库对象模型；不得混入类/方法、技术接口、架构、框架、分层和组件内容。

## Required Deliverables

完整清单以 `references/output-contract.md` 为准。核心新增产物包括：

- `source-asset-inventory.md`：源码资产基线和归属。
- `business-function-requirements.md`：每个功能的需求面板。
- `function-chain-index.md`：每个功能的完整主实现穿透链。
- `database-inventory.md`：全部物理表、视图、过程和存储。
- `database-schema.md`：逐表逐字段设计。
- `database-relations.md`：数据关系。
- `database-access-matrix.md`：功能/API/DAO 到表的 R/C/U/D。
- `source-coverage-report.md`：源码入口、接口、任务、DAO、模型、表的覆盖对账。
- `consistency-report.md`：独立语义和关系检查。
- `function-drilldowns/FUNC-xxx.md`：`F-FULL` 业务与技术实现全集细粒度逆向。
- `function-requirements/FUNC-xxx.md`：`F-REQ` 技术实现无关需求规格和 ASCII Demo。

## Completion Gate

只有以下条件全部满足才能标记完成：

- 全部范围内源码资产已登记、归属或明确排除。
- 每个业务功能同时具有需求面板和完整主实现链。
- 菜单和无菜单两条发现路径均完成。
- 每个接口、任务、事件、对象、组件能力、公共能力、配置和物理数据对象均有主定义和消费者/所有者。
- 每张物理表有字段表；未知字段属性被显式标记而非省略。
- 所有功能的核心 CUD 与依赖查询表已逐物理表识别。
- 自动验证脚本使用 `-SourcePath` 执行并达到 `PASS`、`ERROR = 0`。
- 独立 `consistency-report.md` 为 `PASS`、`ERROR = 0`。
- 任何 partial/broken 项都有明确源码缺口、影响和可执行补证动作，并未被错误计为完整闭环。
- `PROGRESS.md` 和 `meta-index.md` 已记录输出语言，新增文档通过语言一致性检查。
