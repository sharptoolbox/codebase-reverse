# Common Capability Dependency Model

公共能力是多个业务功能重复依赖、由平台模块或独立服务统一提供的逻辑能力。它不同于底层技术组件，也不同于某个业务域自己的核心能力。

## 1. Default Capability Families

按项目实际情况识别：

- `COMMON-authentication`：身份认证、Token、Session、单点登录。
- `COMMON-permission`：菜单权限、操作权限、数据权限、角色授权。
- `COMMON-tenant-organization`：租户、组织、部门、用户上下文。
- `COMMON-workflow`：流程定义、发起、审批、退回、撤回、任务查询。
- `COMMON-notification`：站内信、短信、邮件、推送和模板。
- `COMMON-message-center`：业务消息记录、已读未读、消息路由。
- `COMMON-file`：上传、下载、预览、附件关联、对象存储。
- `COMMON-dictionary-config`：字典、参数、编码、规则配置。
- `COMMON-audit`：操作日志、审计轨迹、合规记录。
- `COMMON-scheduling`：统一任务调度和执行记录。
- `COMMON-idempotency-lock`：幂等、防重、分布式锁。
- `COMMON-import-export`：批量导入、校验、导出任务。

不要为了凑齐清单创建项目中不存在的能力。

## 2. Identification Rules

满足以下特征之一可作为公共能力候选：

- 被三个或以上业务模块调用。
- 有独立接口、SDK、Starter、Client 或服务。
- 有自己的配置、对象、表、Topic 或运维责任。
- 业务功能把它当作横切前置、后置或编排能力。

通用工具类不自动等于公共能力。所有候选都必须在源码资产台账中登记并作“公共能力 / 技术组件能力 / 普通工具 / 业务模块能力”分类，不得只列常见五项。

## 3. Capability Contract

每个 `COMMON-*` 必须定义其对业务提供的 `CAPI-*`：

- 能力名和业务目的。
- 提供者及所有者。
- REST/RPC/SDK/Event/Annotation 等接口形态。
- 输入输出核心语义。
- 调用前置条件。
- 数据、状态或事件副作用。
- 失败、重试、补偿和降级语义。
- 消费功能列表。

## 4. Function Dependency Classification

功能对公共能力的依赖分为：

- `guard`：进入功能前必须通过，如认证、权限、租户上下文。
- `orchestration`：参与主流程，如审批流程。
- `side-effect`：主结果后触发，如通知、审计。
- `support`：提供附件、字典、导入导出等支撑。
- `optional`：失败不阻断主业务。

功能链必须记录依赖类型和失败影响。

## 5. Public Capability Data

公共能力自己的表和对象归公共能力所有。业务功能通过公共接口触发写入时：

- 在功能链中列为“间接影响表”或“审计/日志表”。
- 不列入该业务功能的核心 CUD 表。
- `data-ownership.md` 中写入方仍是公共能力提供者。

## 6. Workflow Special Rules

流程引擎至少追踪：

- 业务单据与流程实例如何关联。
- 发起、审批、退回、撤回和结束接口。
- 流程状态与业务状态谁驱动谁。
- 回调、事件或轮询的同步方式。
- 流程定义、实例、任务、历史表的归属。

## 7. Security And Permission Special Rules

至少区分：

- 身份认证。
- 接口权限。
- 菜单/按钮权限。
- 数据权限。
- 租户/组织隔离。

检查前端隐藏、网关过滤、后端注解/AOP、SQL 数据范围是否形成一致链路。

## 8. Notification And Messaging Special Rules

区分：

- 技术事件传输。
- 领域事件。
- 面向用户的业务通知。
- 站内业务消息。

记录模板、渠道、收件人解析、发送记录、重试和失败处理。

## 9. Backfill And Coverage

完成公共能力索引后，对每个功能逐项判断：使用、明确不使用、未知。禁止只检查核心功能或留空。

输出功能-公共能力矩阵，并检查公共能力列出的消费者与功能链引用是否双向一致。

同时从公共 Service、Client、DAO、自有表和 Topic 反查消费者；发现有调用点但没有 `COMMON-*`/`CAPI-*` 归属时进入覆盖错误清单。
