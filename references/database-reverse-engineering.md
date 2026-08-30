# Complete Database Design Reverse Engineering

数据库逆向必须覆盖物理设计和业务使用关系。DDL 缺失只降低置信度，不降低表和字段覆盖要求。

## 1. Discovery Priority

按证据强度扫描：

1. DDL、迁移脚本、数据库文档和 ORM migration。
2. MyBatis Mapper XML、显式 SQL、JPA/ORM 映射。
3. Entity/Model 字段和注解。
4. DAO/Repository 方法及参数。
5. Service 赋值、查询条件、排序、状态判断和导出字段。
6. View Model、报表字段、存储过程调用和常量。

## 2. Physical Object Inventory

`database-inventory.md` 必须逐项登记：

- 表、关联表、历史表、日志表、临时表、分区表。
- 视图、物化视图。
- 序列、索引、约束。
- 存储过程、函数、触发器。
- 缓存 Key、搜索索引、Topic、对象存储路径和文件存储。

不得把多张表合并成一个 `TBL-*`。逻辑聚合可以另建关系说明，但每个物理对象都有自己的稳定 ID。

## 3. Per-Table Schema

`database-schema.md` 对每张表使用：

```markdown
## TBL-xxx - PHYSICAL_TABLE_NAME
- 对象类型: table / view / materialized-view / temp / partition
- 所有者:
- 业务用途:
- 数据生命周期:
- 数据量/增长线索:
- 分区线索:
- 主写功能:
- 读取功能:
- DAO/Mapper/Entity:
- 结论级别:

| 物理字段 | Java/代码字段 | 推断数据库类型 | 长度/精度 | 可空 | 默认值 | PK/UK/FK/索引 | 业务含义 | 字典/枚举 | 敏感级别 | 写入来源 | 读取用途 | 证据 | 置信度 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
```

字段规则：

- DDL 存在时记录真实类型、长度、约束和默认值。
- 只有 Java 类型时可以推断类型族，但长度、可空、默认值和索引写 `unknown`。
- 驼峰转下划线只能标为推断。
- 字段没有业务含义证据时根据命名给出假设，并记录检索动作。
- 密码、Token、密钥、手机号、邮箱、证件、文件路径等标记敏感级别。
- 状态字段必须列出已发现枚举值、转换路径和使用功能。

## 4. Views And Procedures

视图必须记录：

- 字段清单。
- 候选来源表和关联条件。
- 消费功能。
- 视图定义缺失时的推断边界。

存储过程/函数必须记录：

- 名称、参数和返回值。
- 调用入口和调用功能。
- 推断读写表。
- 事务、提交和异常语义是否可见。

## 5. Relations

`database-relations.md` 分开记录：

- 真实 FK。
- 无约束的逻辑 FK。
- 主从、聚合、关联、多对多、历史和审计关系。
- 跨模块共享表。
- 视图来源和报表血缘。

关系必须附字段级证据，不能只靠表名猜测。

## 6. Access Matrix

`database-access-matrix.md` 至少提供：

1. 功能 -> 物理表 R/C/U/D。
2. API/JOB/EVENT -> 物理表 R/C/U/D。
3. Service -> DAO/Mapper -> 物理表。
4. 物理表 -> 主写功能/读取功能反向矩阵。
5. 字段级写入来源和关键查询字段矩阵。

核心 CUD 必须定位到具体物理表，不能只写逻辑数据集。

## 7. Missing DDL Policy

缺少 DDL/Mapper 时仍然必须：

- 枚举所有 DAO、Entity/Model 和可见字段。
- 建立候选物理表和字段映射。
- 将不可确认的类型、长度、约束、索引、默认值标为 `unknown`。
- 把表名与字段名标为事实、推断或假设。
- 在 `PROGRESS.md` 给出获取 DDL/Mapper 的具体动作。

禁止因证据不足只输出十几张“代表表”。

## 8. Database Completion Gate

- 所有 DAO/Repository 已映射到物理对象或进入未归属错误清单。
- 所有持久化 Entity/Model 已映射到表/视图。
- 每个表/视图有字段表，字段数可以为 0 仅当源码完全不可见并明确说明。
- 每个功能的 CUD/READ 或 no-persistence 结论已落到具体物理对象。
- 表反查得到的功能与功能链一致。
- 合并逻辑数据集没有替代物理表节点。
