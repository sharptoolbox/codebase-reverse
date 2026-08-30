# Complete Function Implementation Penetration

`function-chain-index.md` 回答每个需求功能如何从入口贯穿到物理数据结果。它必须覆盖全部 `FUNC-*`，模板和深度一致。

## 1. Requirement And Implementation Pair

每个功能有两侧：

```text
business-function-requirements.md: 业务目标、规则、结果
function-chain-index.md:          入口、代码、依赖、物理数据
```

二者使用同一 `FUNC-*`，不得出现只有需求没有实现或只有实现没有需求。

## 2. Complete Baseline Chain

每个功能至少贯穿：

```text
DOM -> CAP -> SCN -> FUNC requirement
-> MENU/ENTRY/JOB/EVENT/API
-> page/business action or automatic trigger rule
-> frontend handler/request when present
-> backend API/controller/job/listener/provider
-> application/domain service
-> repository/mapper/client/child API/event
-> core/supporting/external/transport objects
-> technical component capabilities
-> common capability interfaces
-> physical table/view/store/topic R/C/U/D
-> business result and state transition
```

“Controller/Service -> 若干表”不是完整链。

## 3. Function Granularity

拆分独立功能的条件：独立业务结果、状态变化、权限、事务、审批、外部协同、启停、审计、补跑、测试或需求变更边界。

常见需要拆分的动作：

- 查询、详情、创建、修改、删除。
- 提交、审批、驳回、撤回、发布、启停。
- 导入、导出、同步、校验、部署。
- 暂停、恢复、终止、重试、补偿。
- 检测、告警生成、通知投递、报表聚合。

只有业务语义完全相同且共享结果/权限/事务时才合并。

## 4. Required Chain Node

```markdown
## FUNC-xxx - 功能名

### Requirement Link
- 需求面板: ./business-function-requirements.md#func-xxx
- 业务目标:
- 业务结果:

### Identity And Entry
- 业务域/场景/能力:
- 交互方式和触发类型:
- 菜单/任务/事件/API入口:
- 页面/子页/业务操作或自动触发条件:

### Implementation Chain
1. entry -> page/action/trigger
2. frontend handler -> request wrapper（无前端时写 none）
3. API/JOB/EVENT -> controller/job/listener/provider
4. service -> domain rule/orchestration
5. service -> DAO/Mapper/Repository
6. service -> child API/RPC/event/client/common capability
7. persistence/event -> business result/state

### Object Roles
- 核心对象:
- 模块内支撑对象:
- 外部依赖对象及所有者/访问方式:
- DTO/VO/Command/Query/Event:

### Technical And Common Dependencies
- TCAP: 能力接口、调用点、必需性、失败影响
- CAPI: 依赖类型、调用点、副作用、失败影响

### Physical Data Operations
- 核心 CUD 表: 逐物理表列 C/U/D、DAO方法、事务角色和字段
- 依赖查询表: 逐物理表列 R、读取目的、条件和字段
- 间接影响表: 实际写入方与触发接口
- 审计/日志表: 公共能力和写入点
- 无持久化时: 明确 `no-persistence` 并给证据

### Rules And State
- 前置条件:
- 业务规则:
- 状态迁移:
- 权限与数据范围:

### Closure
- 状态: closed / partial / broken / no-persistence
- 断链位置和影响:
- 缺失源码/配置:
- 下一步可执行检索:
- 证据摘要:
```

所有功能都使用该结构。简单功能可以内容较短，但不能删除章节。

## 5. Object Roles

- 核心对象：功能创建、改变状态或以其为主要业务结果。
- 支撑对象：同模块内用于校验、计算或组装。
- 外部对象：由其他模块、公共能力或第三方所有，本功能读取或调用。
- 传输对象：DTO、VO、Command、Query、Event Body。

外部对象必须记录所有者、目的、访问方式和是否允许修改。

## 6. Physical Data Roles

- 核心 CUD：承载功能主要结果的具体物理表。
- 依赖查询：校验、权限、展示、补全、规则计算使用的具体表/视图。
- 间接影响：经 API/Event/CAPI 由其他所有者写入的表。
- 审计日志：归公共能力或运行日志所有者。

不得使用合并逻辑数据集代替物理表，不得写“涉及若干表”。

## 7. Menu-Less Chains

无页面时链路从 JOB/EVENT/API/ENTRY 开始，并补充：

- 为什么没有菜单。
- Producer/调度者/调用方。
- Cron/Topic/Route/文件模式/过滤条件。
- 幂等、并发、分片、重试、死信、Misfire、补跑。
- 失败发现、告警和人工干预。

## 8. Closure Rules

| 状态 | 含义 |
|---|---|
| closed | 需求、入口、实现、对象、依赖和物理数据闭环 |
| partial | 非核心证据缺失，不影响主结果解释 |
| broken | 主入口、关键实现或核心数据结果中断 |
| no-persistence | 已证明无直接和间接持久化 |

缺少引擎实现、Mapper 或 DDL 导致核心写路径无法证明时通常是 `broken` 或 `partial`，不能仅凭模型类标为 closed。

## 9. Required Matrices

输出：

1. 需求功能 -> 实现链对应矩阵。
2. 功能 -> 入口矩阵。
3. 功能 -> 核心/外部对象矩阵。
4. 功能 -> API/JOB/EVENT 矩阵。
5. 功能 -> TCAP/CAPI 矩阵。
6. 功能 -> 物理核心 CUD 表矩阵。
7. 功能 -> 物理依赖查询表矩阵。
8. 功能 -> 状态迁移矩阵。

## 10. Baseline Stop Rule

全局基线只有在每个功能完整主链存在后才能停止。留给深挖的是字段转换、全部分支、全部异常、逐 SQL 和页面控件细节，不是省略功能或缩短为一句话。
