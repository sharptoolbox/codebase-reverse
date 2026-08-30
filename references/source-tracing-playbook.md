# Source Tracing Playbook

本文件提供跨技术栈的源码检索顺序。先生成全量文件和符号台账，再分批读取实现；代表性文件只能用于理解模式，不能代替完整资产登记。

## 1. Repository Scan

优先查看：

- 根目录、构建文件、workspace 和模块声明。
- 启动入口、部署文件和环境配置。
- 前端路由、菜单、请求封装。
- Controller/RPC/Event/Job/CLI 入口。
- Webhook、文件监听、启动 Hook、轮询、CDC、重试和死信入口。
- Entity/Model/Mapper/Repository/DDL。
- 公共 Client、SDK、Starter、组件配置。
- 测试目录和契约文件。

跳过生成代码、vendor、build、dist、node_modules 和无关二进制，但把排除目录和理由写入 `source-asset-inventory.md`。

## 2. Frontend Tracing

```text
route/menu
-> page/component
-> button/form/table action
-> handler/hook/store action
-> request wrapper
-> URL/RPC/event
```

重点检索：`routes`、`menu`、`permission`、`onClick`、`handle*`、`useMutation`、`axios`、`fetch`、`api`、`services`。

后端下发菜单时，先找到菜单接口和权限码，再反查路由组件。

## 3. Java/Spring Tracing

入口：`@RestController`、`@RequestMapping`、`@KafkaListener`、`@RabbitListener`、`@Scheduled`、Job Handler。

调用：Feign、Dubbo、gRPC、RestTemplate、WebClient、Template/Client、事件 Publisher。

数据：JPA Entity/Repository、MyBatis Mapper/XML、JdbcTemplate、SQL、Flyway/Liquibase。

横切：Filter、Interceptor、AOP、Security、事务、数据权限插件、租户插件。

## 4. Other Backend Stacks

- .NET：Controller/Minimal API、MediatR、DbContext、Repository、HostedService。
- Node/Nest：Controller、Provider、Guard、Interceptor、Prisma/TypeORM、Queue Consumer。
- Python：Django/Flask/FastAPI Route、Service、ORM Model、Celery Task。
- Go：Router/Handler、Service、Repository、gRPC、SQL builder。

遵循同一语义链，不因技术栈改变产物结构。

## 5. Database Tracing

推荐顺序：

1. DDL 和迁移脚本。
2. Entity/Model。
3. Mapper/Repository 和显式 SQL。
4. Service 写路径。
5. 查询用途和字段语义。

表操作优先依据实际 SQL、ORM 调用或可靠映射。只有方法名或模型时仍登记候选表、字段和访问方向，但标为推断/假设并列出补证动作；不能因证据不足省略 DAO、表或字段。

数据库扫描还必须提取 Entity/Model 全部字段、ORM 注解、Mapper resultMap、查询条件、排序字段、状态常量、导入导出列、视图模型和存储过程参数。

## 6. Trigger-Driven Discovery

必须脱离菜单清单独立检索：

- 调度：`@Scheduled`、Cron、Quartz、XXL-Job、ElasticJob、JobHandler。
- 消息：Listener、Consumer、Handler、Topic、Queue、ConsumerGroup、DLQ。
- 回调：callback、notify、webhook、payment result、signature verify。
- 批处理：batch、import、ETL、file watcher、SFTP、object-created event。
- 生命周期：ApplicationReady、startup、bootstrap、init runner。
- 轮询/CDC：poll、scan pending、cursor、watermark、binlog、CDC、Debezium。
- 补偿：retry、compensate、reconcile、repair、dead-letter、redrive。

对每个入口反查业务结果，不能只记录技术 Handler。

## 7. Component And Common Capability Tracing

先找提供者：Client、Service、SDK、Starter、Template、Annotation、Topic、Gateway Route。

再找消费者：引用、注入、注解使用、配置绑定、消息生产消费。

最后映射到功能，不能停留在模块级依赖。

## 8. Efficient Search

优先使用 `rg --files` 和 `rg -n` 批量收敛：

- 路由/URL/Topic/表名。
- 类名、方法名、注解。
- 配置键和权限码。
- SQL 操作关键词。

每次扩展阅读前说明要补哪一个断点。单个功能主链闭环后可停止下钻，但继续完成其他资产的登记与归属；不得因前几个功能闭环而停止全局扫描。
