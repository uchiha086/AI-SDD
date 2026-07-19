# 调用链分析:REQ-<年>-<编号>

> 产出 skill:`skills/05-call-chain.md` · 来源:service-graph + trace + architecture-patterns

## 1. 涉及服务与改动点
| 服务 | 改动点 | 引用 |
|---|---|---|
| order-service | 新增批量取消编排逻辑 | `service-graph.md` |
| inventory-service | 新增批量回滚接口 | 同上 |
| notify-service | 消费 order-cancelled 发通知 | `architecture-patterns.md#模式1` |

## 2. 端到端调用时序
```
BFF
 └─▶ order.batchCancel()                        [同步, 事务边界①]
      ├─ 逐笔校验状态(可取消?)
      ├─ 本地更新订单状态为已取消              [事务①内]
      ├─▶ inventory.batchRollback()             [同步 Feign]
      └─ 发 MQ: order-cancelled                 [异步, 事务提交后发]
                └─▶ notify-service 消费 → 发通知  [最终一致]
                └─▶ points-service 消费 → 扣积分  [最终一致]
```

## 3. 事务与一致性边界
- 事务①:订单状态更新(本地事务)
- 跨服务:库存回滚走同步 Feign(需失败补偿);通知/积分走 MQ 最终一致
- 遵循 `architecture-patterns.md#模式1`(跨服务写走 MQ)✅

## 4. 分布式一致性风险清单
| 风险点 | 缓解手段 |
|---|---|
| 订单已取消但库存回滚失败 | <补偿:重试 + 失败告警 + 对账> |
| MQ 消息丢失 | 本地消息表 + 幂等消费 |
| 重复提交 | 幂等键 |

## 5. 反模式检查
- [ ] 无 N+1 跨服务调用(批量回滚是单次批接口 ✅)
- [ ] 无循环依赖
- [ ] 链路深度 <5 跳

## 6. 待确认(进 confidence.md)
- 🚫 库存回滚失败的补偿策略是否有既定规范 → 找架构组
