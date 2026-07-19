# 开发任务拆解:REQ-<年>-<编号>

> 产出 skill:承接 `50-code-design.md`,拆成可分配、可并行的开发任务。

## 任务清单
| # | 任务 | 服务 | 依赖 | 预估 | 负责人 | 状态 |
|---|---|---|---|---|---|---|
| T1 | 🔴 编写批量取消验收/单元测试 | order | 50-code-design | 0.5d | test-author | ☐ |
| T2 | 🟢 实现批量取消 + 让测试变绿 | order | T1 | 1d | code-author | ☐ |
| T3 | 库存批量回滚接口 + 契约测试 | inventory | 30-api-design | 1d | | ☐ |
| T4 | notify 消费批量事件 | notify | T2 | 0.5d | | ☐ |
| T5 | 门禁 + 联调 | - | T2,T3,T4 | 0.5d | | ☐ |

## 并行/串行说明
- T1 必须先于 T2(测试先行)
- T3 可与 T1/T2 并行(不同服务)
- T4 依赖 T2 的 MQ 事件定型

## 完成定义(DoD)
见 `GUIDE.md` 末尾的 Definition of Done。
