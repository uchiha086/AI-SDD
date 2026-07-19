# 服务画像:<service-name>

> 产出 skill:`skills/00-explore-service.md` · 维护:代码合并后增量更新
> 最后验证:<YYYY-MM-DD> · 置信度:<高/中/低>

## 一句话职责
<这个服务在业务中扮演什么角色>

## 职责边界
### 负责
- <职责 1> ← `文件:行号`
- <职责 2> ← `文件:行号`
### 不负责(边界,重要)
- <不做的事 1,由哪个服务负责> ← 依据
- <不做的事 2>

## 对外接口(摘要,详见 api-inventory.md)
| 方法 | 路径 | 用途 | 引用 |
|---|---|---|---|
| POST | /orders | 创建订单 | `OrderController.java:34` |

## 上下游依赖
### 依赖的下游(我调谁)
| 下游服务 | 方式 | 用途 | 引用 |
|---|---|---|---|
| inventory-service | Feign | 扣减/回滚库存 | `InventoryClient.java:12` |
### 被谁依赖(谁调我)
- <上游服务>(来源:service-graph.md / 网关日志)

## 核心领域模型
- `Order` / `OrderItem` ← `domain/Order.java`
- 状态枚举 `OrderStatus`:<列出值> ← `OrderStatus.java`

## 数据库
- 库:`order_db` 主表:`t_order`, `t_order_item` ← `application.yml` / `OrderMapper.xml`

## ⚠️ 待人工确认(隐性规则,代码无据)
- <如:状态流转约束、超时策略> → 找 <服务负责人>

## 变更历史
- <YYYY-MM-DD> 初次生成 / 某次需求引起的更新
