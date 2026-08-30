# Non-Menu And Triggered Functions

无菜单功能不是菜单功能的附属项，而是一类独立业务功能。它们由时间、事件、外部回调、批次、系统生命周期或数据变化触发，不需要用户通过页面主动发起。

## 1. Independent Discovery Pass

全局基线必须执行两条独立扫描路径：

1. 菜单驱动：菜单、路由、页面、按钮、前端 API。
2. 触发驱动：事件消费者、定时任务、异步任务、回调、批处理、启动任务、轮询和数据变化。

不能先得到菜单功能清单，再只检查这些功能是否用了消息或定时任务。触发驱动扫描必须能够发现完全没有菜单关联的新 `FUNC-*`。

## 2. Trigger Types

| 触发类型 | 典型入口 | 说明 |
|---|---|---|
| `scheduled` | Cron、`@Scheduled`、Quartz、XXL-Job | 按时间或调度平台触发 |
| `event-consumer` | MQ Listener、Domain Event Handler | 消费业务或领域事件触发 |
| `webhook-callback` | 支付回调、第三方通知、Webhook | 外部系统反向调用 |
| `api-only` | OpenAPI、内部 API、RPC Provider | 有接口但没有菜单页面 |
| `batch-file` | 文件到达、批次导入、ETL | 由批次、文件或数据集触发 |
| `startup-lifecycle` | ApplicationReady、启动 Hook | 系统启动或生命周期触发 |
| `polling` | 轮询外部状态、扫描待处理记录 | 周期性主动发现工作项 |
| `cdc-data-change` | CDC、数据库事件、Binlog | 数据变化触发 |
| `retry-compensation` | 重试队列、补偿任务、死信处理 | 主流程失败后的恢复功能 |
| `cli-ops` | CLI、运维脚本、人工 Job 控制台 | 无业务菜单，但可由运维人员触发 |

一个功能可以是 `hybrid`：既有菜单人工触发，也可被定时或事件自动触发。必须分别记录每个入口，但归并到同一业务功能，除非两种触发产生不同业务结果。

## 3. Function Qualification

触发器应建成独立 `FUNC-*`，当它：

- 产生可识别的业务结果。
- 修改核心业务对象或状态。
- 执行跨服务协同、通知、结算、同步、对账、归档或补偿。
- 有独立幂等、并发、重试、补偿或审计边界。

纯框架心跳、缓存清理、指标采集等技术维护任务可标为运维/技术功能，但不要误作核心业务功能。

## 4. Required Node Fields

在 `non-menu-function-index.md` 中每个功能记录：

```markdown
## FUNC-xxx - 功能名
- 交互方式: non-interactive / hybrid
- 功能类型: business / platform / operations
- 触发类型: scheduled / event-consumer / webhook-callback / api-only / batch-file / startup-lifecycle / polling / cdc-data-change / retry-compensation / cli-ops
- 触发入口: JOB-xxx / EVENT-xxx / API-xxx / ENTRY-xxx
- 菜单入口: none / MENU-xxx
- 上游触发者: SVC/MOD/外部平台/调度平台
- 触发配置: CFG-xxx / cron / topic / tag / route / file pattern
- 触发条件与过滤规则:
- 执行模块/服务:
- 核心业务结果:
- 核心对象:
- 外部依赖对象:
- 技术组件能力:
- 公共能力:
- 核心 CUD 表:
- 依赖查询表:
- 幂等键与去重:
- 并发与分片:
- 超时、重试与退避:
- 失败补偿与死信:
- Misfire/漏执行处理:
- 可观测性: 日志/指标/告警/执行记录
- 人工干预入口: 控制台/API/脚本/无
- 功能链: ./function-chain-index.md#...
- 结论级别与证据:
```

## 5. Scheduled Function Rules

定时功能至少确认：

- 调度定义来自代码、配置还是调度平台。
- Cron、时区、启停开关和环境差异。
- 单机执行、集群锁、分片还是广播。
- 重复执行和漏执行如何处理。
- 扫描范围、游标、水位或批次大小。
- 执行记录、告警和人工补跑入口。

## 6. Event Function Rules

事件功能至少确认：

- Topic/Queue、Tag/Event Name。
- Producer 和业务触发条件。
- Consumer Group 和消费模式。
- 事件体、版本和兼容性。
- 幂等键、顺序性、重试、死信和重复消费。
- 消费成功后的对象和表状态变化。

## 7. Callback And API-Only Rules

至少确认：

- 调用方身份、认证、签名和来源校验。
- 幂等和重放保护。
- 回调响应语义和重试约定。
- 无菜单是否意味着只能外部触发，还是存在运维补偿入口。

## 8. Batch, Polling And Compensation Rules

至少确认：

- 工作项如何被选中。
- 批次、游标、水位、状态字段和锁。
- 单条失败是否影响整批。
- 重跑是否安全。
- 补偿功能与原业务功能的关联。

## 9. Closure And Backfill

每个无菜单功能仍必须形成完整功能穿透链。闭环入口由 `JOB/EVENT/API/ENTRY` 代替 `MENU`。

完成后回填：

- `functional-inventory.md`：标记 `non-interactive` 或 `hybrid`。
- `interface-index.md`：定义触发入口。
- `function-chain-index.md`：形成触发到数据库的主链。
- `flow-index.md`：记录异步、调度、批处理或补偿流程。
- `technical-component-index.md`：记录调度/MQ/CDC 等能力。
- `common-capability-index.md`：记录审计、通知、调度等公共能力。

## 10. Coverage Requirement

最终报告必须分别给出：

- 菜单交互功能数量。
- 无菜单自动触发功能数量。
- 混合触发功能数量。
- 各触发类型数量。
- 未找到触发源、未找到消费者或未找到数据落点的功能数量。

还必须把源码扫描得到的每个 Job、Listener、Callback、Runner、Consumer 与 `interface-index.md` 和 `source-asset-inventory.md` 对账。一个 Handler 内产生多个独立业务结果时拆成多个 `FUNC-*`；一个高层监控能力不能吞并积压检测、挂起检测、端点检测、告警生成、通知投递和报表聚合等不同功能。
