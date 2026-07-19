# 接口设计:REQ-<年>-<编号>

> 产出 skill:`skills/04-api-design.md` · 决策树见 `checklists/api-decision-tree.md`

## 1. 接口决策汇总
| 接口 | 决策 | 依据 | 兼容性影响 |
|---|---|---|---|
| 批量取消 | 新增 POST /orders/batch-cancel | 全新领域动作,单一职责 | 无 |
| 库存批量回滚 | 新增 POST /inventory/batch-rollback | 现有仅单个回滚 | 无 |

## 2. 新增 vs 扩展 —— 多方案决策(硬约束)
### 决策:批量取消接口形态
| 方案 | 开发成本 | 兼容性风险 | 技术债 | 性能影响 | 可演进性 | 结论 |
|---|---|---|---|---|---|---|
| A:扩展 /orders/{id}/cancel 加批量可选参 | 低 | 低 | 中(语义变胖,违反单一职责) | 无 | 低 | 备选 |
| B:新增 POST /orders/batch-cancel | 中 | 无 | 低 | 无 | 中 | ★推荐 |
| C:异步任务 + 回调 | 高 | 无 | 低 | 优(削峰) | 高 | 量大时演进 |

**推荐 B**;若量级 >5000 直接上 C。**待人工拍板。**
> 现有接口与消费方核对:`api-inventory.md`(/orders/{id}/cancel 消费方=app-bff)

## 3. 接口定义
### POST /orders/batch-cancel
- 入参 `BatchCancelReq`:`{ orderIds: [], reason }`
- 出参 `Result<BatchCancelResult>`:`{ successCount, failItems:[{orderId, reason}] }`
- 幂等:是(幂等键=<...>)
- 错误码:<...>

## 4. 调用时序(概要,详见 40-call-chain)
```
BFF → order.batchCancel → (逐笔校验状态) → inventory.batchRollback → 发 MQ order-cancelled
```

## 5. 待确认(进 confidence.md)
- ⚠️ /orders/{id}/cancel 是否还有未登记的消费方 → 查网关日志
