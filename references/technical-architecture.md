# Technical Architecture And Component Capabilities

技术架构必须独立于业务架构输出。目标是完整登记实际使用的框架、组件、扩展点和配置，并解释系统如何运行以及底层组件向业务提供什么能力。

## 1. Technical Architecture View

至少识别：

- 客户端与接入层：Web、App、小程序、OpenAPI、Gateway、BFF。
- 应用与业务层：应用服务、领域服务、流程编排、批处理。
- 集成层：HTTP/RPC Client、事件总线、第三方适配器。
- 数据层：关系库、NoSQL、缓存、搜索、对象存储。
- 平台层：注册、配置、调度、监控、日志、链路追踪、部署。
- 安全与治理：认证、授权、限流、熔断、灰度、租户隔离。

输出同步/异步方向、信任边界、事务边界和数据边界。

## 2. Framework Reverse Engineering

单独记录开发框架：

- 框架和版本。
- 使用范围。
- 项目自定义扩展点。
- 请求、事务、异常、序列化、鉴权和数据访问如何被框架接管。
- 会改写运行时行为的注解、拦截器、过滤器、AOP、插件和配置。

不要把 Maven/Gradle 中出现但未被使用的依赖标为事实。

## 3. Component Capability Model

每个 `COMP-*` 下定义一个或多个 `TCAP-*`：

```text
COMP-redis
|-- TCAP-cache-read-write
|-- TCAP-distributed-lock
`-- TCAP-session-storage
```

每个能力记录：

- 能力业务含义。
- 接口形态：API、SPI、SDK、Client、Template、Annotation、Protocol、Topic。
- 代码接口或配置入口。
- 消费模块和 `FUNC-*`。
- 输入输出或关键键。
- 可靠性、一致性和失败影响。

## 4. Component Categories

优先覆盖：

- Framework：Spring Boot/Cloud、.NET、Django、Node/Nest、前端框架。
- Database：MySQL、PostgreSQL、Oracle、SQL Server、MongoDB。
- Cache：Redis、本地缓存、多级缓存。
- Messaging：Kafka、RocketMQ、RabbitMQ、Pulsar。
- Search：Elasticsearch、Solr、向量库。
- Storage：S3/OSS/MinIO、文件系统。
- Scheduling：Quartz、XXL-Job、ElasticJob、系统定时器。
- Gateway/RPC：Gateway、Feign、Dubbo、gRPC、Service Mesh。
- Config/Registry：Nacos、Apollo、Consul、Eureka。
- Observability：日志、指标、Trace、告警。
- Delivery：Docker、Kubernetes、Helm、CI/CD。

上述分类是扫描清单，不是抽样建议。范围内出现实际调用、配置或部署证据的组件必须全部登记；仅在构建依赖中出现的组件也进入源码资产台账，并标记 used / unused / unknown。

## 5. Evidence Sources

使用至少两类证据确认关键组件：

- 构建依赖或 lockfile。
- 配置文件。
- 代码调用点。
- 部署清单。
- 启动日志或运行验证。

只存在依赖声明时标为 `推断`，存在调用点和配置时可升级为 `事实`。

## 6. Function Backfill

组件索引完成后，反向搜索每个 `TCAP-*` 的消费者并回填到功能链。必须检查：

- 有调用点但没有功能归属的组件能力。
- 功能写了组件名但没有能力接口。
- 组件能力引用的类、配置、Topic 是否真实存在。

必须对全部功能执行回填，不只检查“核心功能”。组件索引末尾输出：组件 -> TCAP -> 调用符号 -> FUNC 的全量矩阵，以及未归属调用点。

## 7. Framework Extension Inventory

逐项登记会改变运行行为的 Filter、Interceptor、Guard、Middleware、AOP、事务拦截、异常处理、序列化模块、ORM/MyBatis 插件、Listener、Initializer、Runner、Factory、SPI、自定义 Starter、SDK、Client 和协议适配器。

每个扩展点记录顺序、匹配范围、消费者功能和失败影响。

## 8. Configuration Backfill

组件配置必须回填 `config-index.md` 的具体配置键。不得只写“配置见 application.yml”。记录默认值、环境差异、敏感性、运行行为和所有消费者。

## 9. Distinguish Infrastructure From Common Capability

示例：

- `COMP-rocketmq`：技术消息中间件。
- `TCAP-event-publish`：中间件提供的事件发布能力。
- `COMMON-notification`：业务通知公共能力。
- `CAPI-send-notification`：通知中心对业务提供的接口。

四者不得合并为一个“消息组件”。
