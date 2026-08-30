# Prompt Pack

这些提示词是执行入口；完整规则以其他 reference 文件为准。

## 0. Mandatory Language Gate For Every Prompt

以下语言门禁适用于本文件所有提示词：用户已明确指定中文或英文时直接使用对应语言；未指定时，在生成最终 Markdown 前先让用户选择“中文文档（zh-CN）”或“英文文档（en-US）”。将选择写入 `PROGRESS.md` 和 `meta-index.md`，并让本次新增或更新的标题、正文、表头、ASCII 页面标签和验证报告保持一致。稳定 ID、代码符号、路径、URL、配置键、Topic、物理表和字段名保持源码原文，不翻译。

## 1. Complete Global Baseline

```text
请对目标源码执行“全量架构与功能基线逆向”。覆盖完整度与实现细节深度必须分开：本轮不要求逐方法展开所有分支，但必须完整枚举范围内所有业务功能、入口、接口、任务、事件、对象、DAO/Repository、物理表/视图/字段、组件能力、公共能力和配置。

执行前应用语言门禁：已有语言参数时直接使用；否则先询问用户选择中文或英文。选定语言适用于整套输出并记录到 PROGRESS.md 和 meta-index.md，代码标识保持原文。

必须按顺序执行：
1. 建立仓库范围、模块、排除目录和缺失源码清单。
2. 生成 source-asset-inventory.md，登记全部源码入口和技术/数据资产。
3. 完整逆向技术架构、开发框架、扩展点、全部实际组件及 TCAP 能力。
4. 分别从 UI、服务接口、自动触发和数据写入四条路径发现功能。
5. 按独立业务结果、状态、权限、事务、外部协同和可测试边界拆分 FUNC；CAP 或菜单不能代替具体功能。
6. 为每个 FUNC 输出 business-function-requirements.md 需求面板。
7. 逐 endpoint/event/job/callback/client 建立 interface-index.md，禁止只建接口组。
8. 分类全部 Entity/Model/DTO/VO/Command/Query/Event/Enum/Config。
9. 完整逆向数据库：逐物理表、视图、过程和字段输出 inventory/schema/relations/access matrix。DDL 缺失时 unknown 属性保留，不能省略表和字段。
10. 为每个 FUNC 使用同一模板建立完整主实现链：入口 -> 页面/触发 -> API/JOB/EVENT -> Controller/Listener -> Service -> DAO/Client -> 对象 -> TCAP/CAPI -> 物理表 R/C/U/D -> 业务结果/状态。
11. 单独逆向所有无菜单功能及触发、幂等、并发、重试、Misfire、失败发现和人工干预。
12. 单独逆向认证、权限、组织、流程、通知、消息、文件、字典、审计、调度、幂等和导入导出公共能力。
13. 生成 source-coverage-report.md，从源码反查所有入口、API、Job、DAO、Model、表和配置是否归属。
14. 使用 -SourcePath 运行自动验证，再执行独立 Pass A-O；只有 PASS 且 ERROR=0 才完成。

禁止：
- 用“核心功能”“主要接口”“代表表”缩小覆盖范围。
- 用一个大 FUNC 合并多个不同业务结果。
- 只给前两个功能完整链，其余写一句话。
- 把多张物理表合并成一个 TBL。
- 因缺少 DDL 或 Mapper 而省略字段。
- 只检查文档内部 ID 和链接后宣告完整。
```

## 2. Business Requirement Panels

```text
请从源码完整识别业务功能点，并生成 business-function-requirements.md。

从菜单/页面动作、API、Job/Event/Callback、Service 写路径和状态变化独立发现功能。一个动作只要产生独立业务结果、改变状态、具有独立权限/事务/外部协同、可独立启停/补跑/测试，即建立独立 FUNC。

每个功能输出：业务域、能力、场景、业务目标、角色、触发入口、是否有菜单及原因、前置条件、输入、主业务步骤、业务规则、核心对象、外部对象、输出结果、状态变化、异常结果、人工干预、上下游功能、权限数据范围、非功能要求线索、需求证据和实现链链接。

功能 ID 必须与 functional-inventory.md 和 function-chain-index.md 一一对应。未知内容写 unknown 和补证动作，不删除字段。
```

## 3. Complete Function Implementation Chains

```text
请为 functional-inventory.md 中每个 FUNC 建立完整主实现穿透链，所有功能使用同一模板和章节，不允许用单行箭头替代。

逐功能追踪：需求面板 -> MENU/JOB/EVENT/API -> 页面业务动作或自动触发条件 -> 前端请求 -> Controller/Job/Listener/Provider -> Service/规则编排 -> DAO/Mapper/Repository/Client/子接口 -> 核心/支撑/外部/传输对象 -> TCAP/CAPI -> 具体物理表/视图 R/C/U/D -> 业务结果和状态。

明确核心 CUD、依赖查询、间接影响和审计日志表。每个表必须是独立物理表 ID。记录权限、规则、状态、断链、缺失源码、证据和下一步检索。

最后输出需求-实现、入口、对象、接口、组件、公共能力、物理 CUD、依赖查询和状态矩阵。
```

## 4. Complete Database Design

```text
请执行完整数据库设计逆向，不要只输出逻辑数据集或代表表。

按 DDL/迁移 -> Mapper/SQL -> ORM/Entity -> DAO -> Service赋值和查询 -> View/报表/过程 的顺序扫描。

输出：
1. database-inventory.md：全部物理表、关联表、历史/日志/临时/分区表、视图、过程、函数、触发器、序列和其他存储。
2. database-model.md：每个物理对象一个稳定 ID、所有者、用途、对象映射、主写和读取功能。
3. database-schema.md：每张表逐字段列出物理名、代码字段、DB类型、长度、可空、默认值、键/索引、业务含义、枚举、敏感性、写入者、读取者、证据和置信度。
4. database-relations.md：真实/逻辑FK、聚合、多对多、历史、视图和报表血缘。
5. database-access-matrix.md：功能/API/JOB/Service/DAO 到表 R/C/U/D。
6. data-ownership.md：主写归属、共享读写和冲突。

DDL 缺失时仍枚举所有 DAO、Model 和字段；类型长度约束未知写 unknown。不得合并多张物理表或省略可见字段。
```

## 5. Technical Architecture And Components

```text
请完整逆向技术架构、开发框架和全部实际使用组件。

输出架构类型、分层、部署单元、运行拓扑、同步异步边界、事务数据安全边界；逐项登记 Filter/Interceptor/AOP/Plugin/Listener/Runner/Factory/SPI；为每个组件建立 COMP 和一个或多个 TCAP，记录接口形态、代码符号、配置键、消费者功能、可靠性和失败影响。

从调用点反查所有消费者，输出组件能力覆盖矩阵和未归属调用点。仅依赖声明无调用证据时不得标为事实。
```

## 6. Common Capabilities

```text
请完整逆向公共能力，并区分底层组件、组件能力、业务公共能力和公共接口。

检查认证、接口/菜单/按钮/数据权限、组织租户、流程、通知、消息、文件、字典配置、审计、调度、幂等锁、导入导出，以及源码中其他跨模块能力。

每个公共能力输出提供者、CAPI、输入输出、副作用、自有对象/表/Topic、全部消费者、依赖类型、失败影响、重试补偿和降级。对每个 FUNC 明确使用/不使用/未知。
```

## 7. Non-Menu Functions

```text
请脱离菜单清单独立扫描所有 Job、Listener、Consumer、Webhook、API-only、Batch、Startup、Polling、CDC、Compensation、DLQ 和 CLI。

每个独立业务结果建立 FUNC。高层监控能力不得吞并积压检测、挂起检测、端点检测、告警生成、通知投递和报表聚合等不同功能。

逐功能输出触发者、Cron/Topic/Route/文件条件、规则、结果、对象、接口、组件、公共能力、物理表R/C/U/D、幂等、并发、分片、重试、死信、Misfire、可观测性、失败发现和人工干预，并与源码 Handler 数量对账。
```

## 8. Full Business And Technical Function Drilldown

```text
请按 `prompt-full-detail-drilldown.md` 基于目标 FUNC 的需求面板和完整主链执行“业务 + 技术实现全集细粒度逆向”。展开所有页面/子页/按钮、前端字段和方法、API参数、Controller/Service/DAO分支、子调用、字段转换、物理列R/C/U/D、权限、状态、事务、幂等、异常、重试、补偿、配置、日志和测试。

执行前应用语言门禁；用户已指定语言则沿用，未指定则先选择中文或英文。文档正文、表头、ASCII 页面标签和结论必须使用选定语言，稳定 ID 与源码标识保持原文。

在“页面层次与功能点”章节先输出页面层次树和 ASCII 布局清单，然后使用独立 fenced text 图逐项重建：
1. 主页面及相关新增、编辑、只读、加载、空数据、无权限和错误状态。
2. 每个子页面和具有独立业务语义的页面区域。
3. 每个 Tab 的独立布局，禁止只画一个包含 Tab 标题的总图。
4. 每个向导步骤的独立布局，显示步骤、上一步、下一步、取消和最终提交关系。
5. 重要弹窗、抽屉、选择器、确认框、成功/失败结果和错误恢复状态。

每个 ASCII 图必须标注字段、按钮、表格、筛选器、状态、功能动作和对应 API/Job/Event；图后输出控件 -> FUNC/动作 -> API -> 后端处理的映射。页面层次、布局清单、ASCII 图和动作清单必须一一对应。

ASCII 图中的页面初始化、查询、保存、删除、状态操作、Tab 加载、向导导航和弹窗确认等每个控件或事件都建立独立功能点章节。在同一章节内纵向输出：页面位置 -> 前端文件/方法 -> 接口 -> 入口类 -> Service -> DAO/Client -> 关键规则及执行位置 -> 对象 -> 物理表 R/C/U/D -> 状态和业务结果。禁止把同一功能点拆散到多个技术分层章节。

页面阅读编号 Fxx 必须映射到稳定 FUNC-*；每个独立业务结果都必须有 FUNC-*，不能只保留临时按钮编号。

缺少 JSP/HTML/JS 时也不能省略布局。应依据视图名、请求 DTO、Controller 接口、字段校验、Service 分支和响应对象输出“推断布局”，列明证据、未知项和补证路径。没有 Tab、向导或弹窗证据时明确写未发现证据/不适用，不得虚构。

同时补充需求规则与验收场景。发现全局漏功能、漏接口、漏对象或漏表字段时，先回填 source-asset-inventory、需求面板、主链和数据库设计，再重新计算覆盖率。
```

## 9. Implementation-Independent Requirements Specification

```text
请按 `prompt-requirements-drilldown.md` 对目标菜单或功能生成技术实现无关的完整需求规格。

输出完整 ASCII Demo 原型，并为页面初始化、查询、保存、删除、状态操作、Tab、向导、弹窗和自动行为建立独立功能点。每个功能点说明业务目标、角色、输入、主/备选流程、业务规则、权限、状态、数据库对象 R/C/U/D、页面反馈和验收场景。

输出业务对象、物理表/视图、字段业务含义、关系、状态和功能到数据库对象矩阵，以及控件 -> 功能 -> 规则 -> 数据对象 -> 验收场景追踪矩阵。

页面阅读编号 Fxx 必须映射到稳定 FUNC-*；需求文档按功能点逐章输出，不能按页面、规则和数据库分散后让读者自行拼接。

不得输出 Controller/Service/DAO 等类和方法、HTTP/RPC 接口、技术架构、框架、分层、组件、SQL/ORM 实现和代码调用链。源码实现仅用于反向提炼需求；发现实现缺陷时区分现状行为、目标需求和待确认项。
```

## 10. Independent Completeness Validation

```text
你是独立逆向校验器。不要只检查文档已有节点。

先核验输出语言：PROGRESS.md 与 meta-index.md 必须记录同一 zh-CN/en-US 选择；新增或更新文档的标题、正文、表头、ASCII 标签和报告必须一致，代码标识保持原文。语言未确定或模板语言混用为 ERROR。

重新扫描源码入口、API、Job/Event、Client、DAO/Repository、Model/Entity、DDL/SQL、配置和组件调用点，与 source-asset-inventory.md 对账。再从需求、接口、对象、物理表、组件、公共能力和配置反向重建功能关系。

检查：必需文件和链接；ID；源码资产完整性；功能粒度；需求面板与实现链一一对应；无菜单功能；每功能完整主链；逐接口契约；全部对象分类；逐物理表逐字段数据库设计；R/C/U/D；组件能力；公共能力；配置；深挖回填；孤立、重复和证据等级。对 `F-FULL` 还要检查每个 ASCII 控件/事件是否具有集中式纵向穿透卡片，且类文件、接口、规则和数据库链闭环。对 `F-REQ` 检查每个控件/事件是否具有需求卡片、规则、数据落点和验收场景，并确认没有技术实现内容泄漏。

未登记源码入口、功能缺一侧、缺物理表或可见字段、缺必需 ASCII 布局、布局到功能/API 断链或语言不一致均为 ERROR。只有源码覆盖和文档一致性同时 PASS 且 ERROR=0 才结束。
```

## 11. Requirement Or Bug

```text
先在 business-function-requirements.md 命中 FUNC，再读取同 ID 的 function-chain-index.md。沿入口、对象、接口、组件、公共能力、配置、具体物理表和字段分析影响。

如果发现基线遗漏资产，补回全局台账并降低完成状态；不得只在本次分析中临时说明。
```
