# 数据字典(data-dictionary.md)

> 比 DDL 高一层的**业务语义**。DDL 告诉 AI「有个 status int 字段」,数据字典告诉 AI「status 怎么流转、每个值什么意思」。
> 来源:人工维护 + AI 辅助生成 · schema 快照另存 `docs/db-schema/*.sql`
> **AI 只读 DDL 快照 / 本字典,绝不直连生产库。**

## 库:order_db

### 表:t_order(订单主表)
| 字段 | 类型 | 业务含义 | 枚举/约束 | 引用 |
|---|---|---|---|---|
| id | bigint | 主键 | 雪花ID | `order_db.sql:12` |
| status | tinyint | 订单状态 | 0待付款/1已付款/2已取消/3已完成 | `order_db.sql:18` |
| ... | | | | |

**隐性规则(重要,代码/DDL 看不出):**
- `status` 流转:0→1→3,取消(→2)只能从 0 或 1 发起 ← ⚠️ 需 order 负责人确认
- 软删除:`is_deleted=1`,所有查询默认带此过滤

### 表:t_order_item(订单明细)
| 字段 | 类型 | 业务含义 | 约束 | 引用 |
|---|---|---|---|---|

## 分库分表规则
- <如:t_order 按 user_id hash 分 16 库 64 表> ← 来源

## ⚠️ 待确认口径
- <字段口径歧义、历史脏数据情况> → 找 DBA
