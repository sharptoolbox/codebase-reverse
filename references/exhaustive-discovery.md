# Exhaustive Source Asset Discovery

本文件定义全局基线的“完整”含义。基线必须覆盖所有范围内资产；单功能深挖只增加实现细节。

## 1. Build A Source Ledger First

在业务建模前生成 `source-asset-inventory.md`，逐项登记：

| 资产类型 | 必须枚举的内容 |
|---|---|
| 模块/服务 | 构建模块、部署单元、启动入口、顶层源码包 |
| 交互入口 | 菜单、路由、页面、按钮级业务动作、Controller/RPC endpoint |
| 自动入口 | Job、Listener、Consumer、Callback、Batch、Startup、Polling、CDC、Compensation、CLI |
| 接口 | 每个 REST/RPC/GraphQL/SOAP endpoint、事件、Topic、任务 handler、第三方 Client 方法 |
| 对象 | Entity、Aggregate、Value Object、DTO、VO、Command、Query、Event、Enum、配置对象 |
| 数据访问 | DAO、Mapper、Repository、ORM Entity、SQL 文件、存储过程调用 |
| 数据对象 | 物理表、视图、物化视图、索引、序列、过程、函数、触发器、缓存、Topic、文件存储 |
| 技术资产 | 框架、组件、SDK、Starter、Client、Interceptor、Filter、AOP、Plugin |
| 配置 | 每个业务/技术配置键、环境变量、Feature Flag、Cron、Topic、路由和权限码 |

每项记录源码路径、符号、资产类型、业务归属、稳定 ID、状态和排除理由。

## 2. Inventory Completeness Rules

- 不允许使用“主要”“核心若干”“接口组”“逻辑数据集”代替全量登记。
- 可以在导航文档中聚合展示，但主索引必须保留每个独立资产节点。
- 生成代码、第三方依赖和构建产物可以排除，但必须记录目录和理由。
- 一个源码入口产生多个独立业务结果时映射到多个功能。
- 多个入口产生同一业务结果时可以归并到同一功能，但每个入口仍单独登记。
- 无法判断归属的资产进入 `unassigned` 清单并阻止完成，不得静默忽略。

## 3. Function Discovery Ledger

从四条路径独立发现功能，再合并语义：

1. 用户界面：菜单、页面、按钮、表单、导入导出、详情操作。
2. 服务接口：OpenAPI、内部 API、RPC、SOAP、GraphQL。
3. 自动触发：Job、事件、回调、批次、启动、轮询、CDC、补偿。
4. 数据反查：写表 Service、状态迁移、存储过程和事件副作用。

每个候选动作判断是否具有独立业务结果、状态、权限、事务、外部协同、启停、审计或测试边界。符合任一项即建立独立 `FUNC-*`。

CRUD 不能机械合并：查询、创建、审批、发布、启停、导入、导出、同步、重试和归档若具有独立语义，分别建功能。

## 4. Full Interface Inventory

每个接口单独定义，不得仅建立“监控接口组”等聚合节点。至少登记：

- 路径/协议/方法或 Topic/Handler。
- 提供者和调用者。
- 对应功能。
- 请求、响应、事件体。
- 认证、权限和幂等。
- Service/Client 落点。
- 子调用和表 R/C/U/D。
- 兼容性与版本风险。

接口组只能作为导航标签，不能替代具体 `API-*`、`EVENT-*` 或 `JOB-*`。

## 5. Full Object Inventory

扫描全部模型类并分类。每个对象至少记录：

- 类型和所有者。
- 业务含义或传输契约用途。
- 字段来源。
- 映射表或接口。
- 核心功能、外部消费者和生产者。
- 若排除为纯框架对象，记录理由。

模型类数量、已建模数量、排除数量和未归属数量必须在覆盖报告中对账。

## 6. Full Data Access Inventory

每个 DAO/Mapper/Repository 必须映射到：

- 物理表/视图或未知数据对象。
- 具体读写方法。
- 消费 Service 和功能。
- SQL/ORM/存储过程证据。

DAO 名称不足以证明物理表名，但仍必须登记为待确认映射，不能省略。

## 7. Coverage Report

`source-coverage-report.md` 至少包含：

- 按类型的源码发现数、已建模数、排除数、未归属数和覆盖率。
- 每个未归属入口、接口、任务、DAO、模型、表和配置。
- 聚合节点展开检查。
- 源码资产到稳定 ID 的对账表。

任何核心类型的未归属数大于 0 均为 `ERROR`。
