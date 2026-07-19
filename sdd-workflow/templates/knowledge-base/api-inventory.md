# 接口清单(api-inventory.md)

> 来源:扫 `@RequestMapping` / Swagger + **网关访问日志补全消费方** · 维护:接口合并后增量更新
> 用途:`/api-design` 判断「新增 vs 扩展」的依据。**消费方字段是判定命门。**

## <service-name>

| 方法 | 路径 | 用途 | 入参 | 出参 | 幂等 | 消费方 | 引用 |
|---|---|---|---|---|---|---|---|
| POST | /orders | 创建订单 | CreateOrderReq | Result\<OrderVO> | 否 | app-bff, admin-web | `OrderController.java:34` |
| PUT | /orders/{id}/cancel | 取消订单 | - | Result\<Void> | 是 | app-bff | `OrderController.java:58` |

> **消费方来源标注**:
> - `静态`:代码里扫到的 `@FeignClient` 调用方
> - `日志`:网关访问日志反推的真实调用方(含跨团队/动态调用)
> - `⚠️未知`:两者都没查到 → 改这个接口有风险,需先查清

## 变更规则(向后兼容基线)
- 新增可选入参 / 新增出参字段 → 兼容,可扩展
- 改必填参 / 改出参字段含义 / 删字段 / 改错误码语义 → 破坏兼容,须新增或升 v2
- 详见 `checklists/api-decision-tree.md`
