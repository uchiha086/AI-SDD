# 数据库设计:REQ-<年>-<编号>

> 产出 skill:`skills/03-db-design.md` · **只读 DDL 快照/数据字典/测试库,绝不连生产**

## 1. 改库结论
> **本需求 需要 / 不需要 改库。** 理由:<...>

## 2. 变更明细(若需改库)
### 变更 1:t_order 新增 cancel_batch_id 字段
- 目的:<...> ← 关联 `50-code-design §x`
- 现状核对:t_order 现有字段见 `docs/db-schema/order_db.sql:12`

## 3. 多方案决策(硬约束:有取舍必给 ≥2 方案)
### 决策:如何记录批量取消的关联关系?
| 方案 | 开发成本 | 兼容性风险 | 技术债 | 性能影响 | 可演进性 | 结论 |
|---|---|---|---|---|---|---|
| A:t_order 加 batch_id 字段 | 低 | 低 | 中 | 无 | 中 | 备选 |
| B:新建 t_cancel_batch 关联表 | 中 | 无 | 低 | 无 | 高 | ★推荐 |

**推荐 B**,理由:<...>。**待人工拍板。**

## 4. 变更脚本三件套(每个变更都要)
```sql
-- ① 变更脚本
ALTER TABLE t_order ADD COLUMN ...;
-- ② 回滚脚本
ALTER TABLE t_order DROP COLUMN ...;
-- ③ 数据校验 SQL(改完怎么验证数据对)
SELECT COUNT(*) FROM t_order WHERE ... ;
```

## 5. 数据影响评估
- 存量数据是否需迁移:<是/否,方案>
- 索引/分表影响:<...>

## 6. 待确认(进 confidence.md)
- 🚫 status 流转约束 → 找 DBA
