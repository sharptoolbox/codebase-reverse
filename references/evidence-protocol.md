# Evidence Protocol

## 1. Evidence Levels

| 级别 | 定义 |
|---|---|
| `事实` | 可由代码、配置、DDL、测试、运行结果或正式文档直接确认 |
| `推断` | 多个迹象一致，但调用、运行或数据链未完全闭环 |
| `假设` | 仅有命名、目录或单点迹象，需要继续验证 |

禁止把模型常识、框架默认行为或相似项目经验直接写成事实。

证据不足影响结论级别，不影响资产登记责任。已经在源码中发现的入口、接口、DAO、模型、表候选或字段必须进入台账；无法确认的属性写 `unknown`、`推断` 或 `假设`，不能直接省略。

## 2. Evidence Record

每条关键关系至少保留：

- 证据类型：source/config/ddl/test/runtime/document/git。
- 文件路径。
- 类、方法、配置键、SQL、表、Topic 或路由。
- 该证据能证明什么，不能证明什么。
- 最后核验日期。

## 3. Upgrade Rules

`假设 -> 推断`：找到实现、调用方或消费点之一，并与命名证据一致。

`推断 -> 事实`：满足任一条件：

- 入口、实现、数据三层闭环。
- 两条独立实现路径交叉一致。
- 代码与测试断言一致。
- 代码与配置/DDL/正式契约一致。
- 运行验证成功。

## 4. High-Value Cross Evidence

- 菜单/路由 + 前端 API + Controller。
- Controller + Service + Repository/Mapper。
- Entity + SQL/Mapper + DDL。
- Client/Producer + Provider/Consumer。
- 权限码 + 前端控制 + 后端拦截 + SQL 数据范围。
- 业务状态 + 流程回调 + 数据库状态字段。

## 5. Conflict Handling

证据冲突时：

1. 不覆盖旧结论。
2. 在节点记录冲突双方和影响。
3. 以当前可执行代码优先于过期文档和测试。
4. 无法裁决时降级为 `推断` 或 `假设`。
5. 写入 `PROGRESS.md` 和 `consistency-report.md`。

## 6. Staleness And Revalidation

元模型中的路径、符号、接口、配置和表都可能失效。用于需求、Bug 或修改建议前必须回源验证。

失效节点标记：

`deprecated/invalid since YYYY-MM-DD: reason`

并更新所有反向引用，不允许只改一个文档。

## 7. Tests And Git

测试用于确认行为、边界、错误和契约；与代码冲突时记录差异。

Git 历史用于识别热区、耦合和演进，不单独证明当前业务语义。

## 8. Completeness Evidence

“完整覆盖”本身也需要证据：

- 源码文件和符号扫描命令及排除目录。
- Controller/API/JOB/Event/DAO/Model/DDL 的发现数量。
- `source-asset-inventory.md` 的建模、排除和未归属数量。
- 需求面板、实现链、接口、对象、表字段的集合对账。
- 自动验证脚本的 `-SourcePath` 结果。

只统计文档中已有节点不能证明完整覆盖。
