# 服务依赖图谱(service-graph.md)

> 来源:静态扫 `@FeignClient`/`@DubboReference`/MQ + SkyWalking trace 补充 · 维护:增量更新
> 用途:`/call-chain` 分析需求涉及哪些服务、调用顺序、一致性边界。

## 依赖关系(有向图)

```
order-service ──扣库存(Feign,同步)──▶ inventory-service
      │
      ├──发起退款(Feign,同步)──▶ pay-service
      └──发消息(MQ:order-cancelled,异步)──▶ notify-service
                                          └──▶ points-service
```

## 边清单(可查询)

| 上游 | 下游 | 方式 | 同步/异步 | 业务含义 | 引用 |
|---|---|---|---|---|---|
| order-service | inventory-service | Feign | 同步 | 扣减/回滚库存 | `InventoryClient.java:12` |
| order-service | pay-service | Feign | 同步 | 发起退款 | `PayClient.java:20` |
| order-service | (MQ) order-cancelled | RocketMQ | 异步 | 订单取消广播 | `OrderCancelProducer.java:15` |

## 反模式告警(定期扫描,来自 trace)
- ⚠️ <如:某链路存在 N+1 跨服务调用 / 循环依赖 / 超长链路(>5 跳)>

## 已知的一致性约定(与 architecture-patterns.md 联动)
- 跨服务写:<如「一律走 MQ 最终一致 + 本地消息表」>
