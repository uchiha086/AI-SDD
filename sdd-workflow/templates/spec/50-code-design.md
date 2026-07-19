# 代码修改清单:REQ-<年>-<编号>

> 产出 skill:`skills/06-code-design.md` · **红蓝对抗收敛后**才产出 · 遵循各服务 `constitution.md`
> 每处改动必须:① 回链设计条款 ② 附现有代码引用(若改现存代码)

## order-service
- [新增] `OrderBatchController.batchCancel()` ← 30-api-design §3
- [修改] `OrderServiceImpl.cancel()` 抽出 `doCancel(orderId)` 供批量复用 ← 现有 `OrderServiceImpl.java:88`
- [新增] `BatchCancelReq` / `BatchCancelResult` DTO ← 30-api-design §3
- [新增] `OrderMapper.batchUpdateStatus()` + XML ← 现有 `OrderMapper.java:40`
- [新增] 调 `InventoryClient.batchRollback()` ← 40-call-chain §2
- [新增] 发 `order-cancelled` MQ 事件 ← architecture-patterns#模式1

## inventory-service
- [新增] `POST /inventory/batch-rollback` + `InventoryBatchController` ← 30-api-design §1
- [新增] `InventoryServiceImpl.batchRollback()` ← 40-call-chain

## notify-service
- [修改] `OrderCancelledConsumer` 支持批量事件 ← 现有 `OrderCancelledConsumer.java:22`

## 风险与注意(供 /gen-tests 设计用例)
- 批量分片:每批 ≤200,避免长事务(constitution#7 事务在 Service 层)
- 部分失败:返回明细,不整体回滚已成功项
- 幂等:重复 batchId 返回首次结果

## 受影响但本需求不改(需回归测试)
- 单笔 `cancel()` 行为不得改变 ← 复用 doCancel 后要保证等价
