# Independent Cross Validation And Completeness Check

检查阶段必须同时验证“文档内部一致”和“源码资产覆盖”。只检查链接、ID 和已建节点不能证明逆向完整。

## 1. Independence Principle

从以下反向视角重建关系，再与功能需求和实现链比较：

- 从源码入口反查 API/JOB/EVENT 和功能。
- 从接口反查调用方、对象、Service 和物理表。
- 从 DAO/Repository 反查物理表、Service 和功能。
- 从模型类反查对象分类、表和接口。
- 从物理表和字段反查主写功能和读取功能。
- 从组件能力、公共能力和配置反查消费者。
- 从需求面板反查实现链和业务副作用。

## 2. Mandatory Passes

### Pass A Files And Links

- 全部必需文件存在。
- 所有相对链接和锚点有效。
- 深挖、需求面板和实现链导航有效。

死链为 `ERROR`。

### Pass B Stable IDs

- 每个 ID 有且只有一个主定义。
- 主定义文件和前缀正确。
- 引用均有定义。
- 不存在聚合物理表导致的一 ID 多表。

### Pass C Source Asset Completeness

将 `source-asset-inventory.md` 与源码重新扫描结果对账：

- Controller/RPC endpoint、前端路由和业务动作。
- Job、Event、Listener、Callback、Batch、Startup、Polling、CDC、Compensation、CLI。
- Client/Provider 接口。
- DAO/Mapper/Repository、Entity/Model、DDL/SQL。
- 技术组件、配置键、权限码。

未登记或未归属的核心资产为 `ERROR`。排除项必须有理由。

### Pass D Function Discovery And Granularity

- 四条功能发现路径均执行。
- 每个独立业务结果有独立 `FUNC-*`。
- CAP、菜单、页面或模块没有代替功能。
- 查询、状态操作、导入导出、同步、检测、告警和通知等独立语义没有被错误合并。
- 多入口同语义已归并，但所有入口仍登记。

### Pass E Requirement And Implementation Pairing

- `functional-inventory.md`、`business-function-requirements.md`、`function-chain-index.md` 的功能 ID 集合完全相同。
- 每个需求面板字段完整。
- 每条实现链章节完整。
- 业务目标、对象、结果、状态和副作用一致。

缺任一侧或语义冲突为 `ERROR`。

### Pass F Non-Menu Coverage

- 所有 non-interactive/hybrid 功能进入独立索引。
- Trigger、Producer/Scheduler、Cron/Topic/Route、规则、结果、幂等、并发、重试、Misfire、可观测性和干预结论齐全。
- 自动功能说明无菜单原因、失败发现者和干预者。

### Pass G Function Chain Closure

逐功能检查：

1. 需求面板和入口。
2. 页面操作或自动触发条件。
3. Controller/Job/Listener/API Provider。
4. Service/编排。
5. DAO/Mapper/Repository 或外部调用。
6. 核心、支撑、外部和传输对象。
7. TCAP/CAPI。
8. 具体物理表/视图 R/C/U/D。
9. 业务结果、状态和断链。

只写一行箭头链或“若干表”视为不合格。

### Pass H Interface Completeness

- 每个源码 endpoint/event/job/callback/client 有独立节点。
- 路径/方法/Topic/Handler、提供者、消费者、对象、权限、下游和表操作完整。
- 接口组不替代具体接口。
- 无调用方内部接口标为孤立或有合理公共契约说明。

### Pass I Object Completeness

- 全部 Model/Entity/DTO/VO/Command/Query/Event/Enum/Config 已分类或排除。
- 核心对象所有者明确。
- DTO 未误作实体。
- 映射表/接口及生产消费者双向一致。

### Pass J Database Design Completeness

- 全部物理表、视图、过程、函数和重要存储已登记。
- 一张物理表一个 `TBL-*`。
- 每张表/视图都有字段表。
- 每个可见代码字段均在字段表中或有排除理由。
- DDL 缺失时 unknown 属性保留，未把推断写成事实。
- 主键、外键、索引、默认值和字段类型的证据级别正确。
- 功能/API/DAO 到物理表的 R/C/U/D 双向一致。
- 公共能力表未归到业务核心 CUD。

缺表或缺可见字段为 `ERROR`；未知属性本身为 `WARNING`。

### Pass K Technical Components And Config

- 全部实际使用组件有 `COMP-*`、`TCAP-*` 和消费者。
- 仅构建依赖未使用的组件未标事实。
- 全部可见配置键登记了来源、消费者和影响。
- 组件名称没有代替能力接口。

### Pass L Common Capabilities

- 认证、权限、组织、流程、通知、消息、文件、字典、审计、调度、幂等、导入导出逐项判断。
- 每个存在的公共能力有提供者、CAPI、自有对象/表和消费者。
- 功能依赖类型和失败影响明确。

### Pass M Drilldown Backfill

- 深挖文件使用基线 ID。
- 深挖明确标记 `F-FULL` 或 `F-REQ`，并使用对应输出目录和模板。
- 交互式深挖具有页面层次树、ASCII 布局清单、独立布局图和控件到功能点映射；`F-FULL` 继续映射到技术 API。
- 页面/子页/业务区域与布局图一一对应；每个 Tab、向导步骤、重要弹窗、抽屉和相关错误态都有独立图，或有“不适用/未发现源码证据”的明确结论。
- 缺前端源码时仍输出推断布局，并标注推断依据、未知项和补证动作。
- ASCII 图中的动作都能追踪到功能点，动作清单中的交互动作也能反查到具体布局控件；`F-FULL` 继续追踪到技术 API。
- `F-FULL` 中每个控件/页面事件都有独立纵向穿透卡片，并在同一章节闭环前端文件、技术接口、入口类、Service、DAO/Client、规则执行位置、对象、数据库和结果。
- `F-FULL` 中每条规则能反查执行类/方法，每条数据库操作能反查业务步骤和 DAO/SQL 证据。
- `F-REQ` 中每个控件/页面事件都有独立需求卡片，并闭环业务目标、流程、规则、权限、状态、数据库对象和验收场景。
- `F-REQ` 具有完整数据库对象模型和控件 -> 功能 -> 规则 -> 数据对象 -> 验收追踪矩阵。
- `F-REQ` 不包含 Controller/Service/DAO 等实现类、HTTP/RPC 技术接口、架构、框架、分层、组件和代码调用链。
- 新发现功能、接口、对象、表字段和配置已回填全局索引。
- 深挖没有与需求面板或主链冲突。
- 校验通过后才标 completed。

缺少必需布局、用页面层次树代替布局、多个 Tab/向导步骤只画一个总图、布局与功能点断链，均为 `ERROR`。`F-FULL` 缺类/接口/规则/数据库任一层，或把同一功能点拆散到多个分层章节，为 `ERROR`。`F-REQ` 缺规则/数据落点/验收任一项，或混入技术实现内容，为 `ERROR`。

### Pass N Orphans, Duplicates, Evidence And Coverage

- 无功能入口、无调用方接口、无归属模型、无映射 DAO、无字段表物理表、无消费者能力或配置均已处理。
- 名称不同但业务结果相同的重复功能已归并。
- 所有事实满足证据升级规则。
- 覆盖率分母来自源码资产，不来自已建文档。
- `source-coverage-report.md` 数量与重新扫描一致。

### Pass O Output Language Consistency

- `PROGRESS.md` 和 `meta-index.md` 记录同一 `zh-CN` 或 `en-US`。
- 本次新增或更新文档的标题、正文、表头、ASCII 页面标签和验证报告遵循所选语言。
- 稳定 ID、代码符号、路径、URL、配置键、Topic、物理表和字段名保持源码原文。
- 既有异种语言文档未被要求改写时，已记录存量边界，且本次更新部分仍遵循用户选择。

语言未选择、元数据冲突或出现大段模板语言泄漏为 `ERROR`；必要双语术语和源码原文不算混用。

## 3. Severity

| 级别 | 示例 |
|---|---|
| ERROR | 未登记源码入口、功能缺需求/实现一侧、缺物理表/可见字段、死链、重复定义、核心链中断、缺必需 ASCII 布局、语言不一致 |
| WARNING | DDL 缺失导致类型/约束 unknown、外部配置不可见、低置信度边缘关系 |
| INFO | 可优化导航、已合理排除的技术资产 |

## 4. Required Metrics

- 源码入口登记率和功能归属率。
- 交互、无菜单、混合功能数量及各触发类型数量。
- 功能需求面板覆盖率。
- 功能完整主链覆盖率。
- 需求与实现一一对应率。
- Endpoint/Event/Job/Client 建模率。
- Model/Object 分类率。
- DAO/Repository 到物理表映射率。
- 物理表/视图登记率。
- 表字段设计覆盖率和 unknown 属性数。
- 功能到物理表 R/C/U/D 覆盖率。
- 组件能力、公共能力、配置消费者识别率。
- 深挖回填通过率。
- 深挖页面/状态/Tab/向导/弹窗 ASCII 布局覆盖率和控件到稳定 `FUNC-*` 映射率；`F-FULL` 另统计技术 API 映射率。
- `F-FULL` 控件到纵向穿透卡片覆盖率、规则执行位置覆盖率和数据库操作证据覆盖率。
- `F-REQ` 控件到需求卡片覆盖率、规则/数据/验收闭环率和技术实现泄漏数。
- 输出语言一致性检查结果。
- 事实/推断/假设数量。

## 5. Repair Loop

1. 使用 `-SourcePath` 运行自动脚本。
2. 执行 Pass A-O 人工交叉验证。
3. 修复主索引、需求面板、实现链或数据库设计。
4. 更新源码资产和覆盖报告。
5. 重跑检查直到 `ERROR = 0`。

## 6. Completion Rule

以下任一成立时不得完成：

- 缺少任一必需文件。
- 自动或人工结果不是 PASS。
- 存在 ERROR。
- 未使用源码覆盖模式运行自动脚本。
- 任何入口、接口、任务、DAO、Model 或物理表未归属。
- 功能需求面板与实现链集合不一致。
- 可见数据库字段被省略。
- 交互式深挖缺少必需 ASCII 布局，或页面/Tab/向导/弹窗与稳定功能点存在断链。
- `F-FULL` 任一功能点没有集中闭环到类文件、接口、规则和数据库。
- `F-REQ` 任一功能点没有规则、数据库对象或验收场景，或文档包含被禁止的技术实现内容。
- 输出语言未确定，或本次新增/更新文档不符合所选语言。
- 为了达到 100% 而缩小覆盖分母或把多个物理资产合并。
