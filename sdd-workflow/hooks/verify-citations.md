# Hook: verify-citations —— 引用真实性校验(防幻觉)

> 目的:防止 AI「带引用地编造」——引用了一个**看起来像、实际不存在**的文件/行号/字段。
> 这是防幻觉的最后一道自动关口。可作为设计产出后、代码生成前的校验步骤。

## 校验什么

扫描 spec 产出文档(`20/30/40/50` + `confidence.md`)里所有形如 `文件:行号`、`表名.字段`、`db-schema/xxx.sql:N` 的引用,逐条核对:

1. **文件引用** `Foo.java:88`:文件存在吗?行号在范围内吗?(可选)该行内容与断言是否相关?
2. **DDL 引用** `order_db.sql:18`:该 DDL 文件存在吗?该行/该字段真的存在吗?
3. **接口引用**:`api-inventory.md` 里真有这条接口吗?
4. **交叉引用** `← 30-api-design §3`:被引用的章节存在吗?

## 触发时机(接入 Claude Code 时)

- 作为 `PostToolUse`(Write/Edit 产出 spec 文档后)或独立校验命令。
- 建议在进入 `/gen-code` 前强制跑一次。

## 参考实现(伪代码 / bash 思路)

```bash
# 提取形如 path.ext:NNN 的引用并逐一核对
grep -oE '[A-Za-z0-9_/.-]+\.(java|xml|sql|yml):[0-9]+' specs/<需求>/*.md \
  | while IFS=: read -r file line; do
      # 定位真实文件(可能需在各 repo 根下搜索)
      real=$(find <repos-root> -path "*/$file" | head -1)
      if [ -z "$real" ]; then echo "❌ 引用文件不存在: $file:$line"; continue; fi
      total=$(wc -l < "$real")
      if [ "$line" -gt "$total" ]; then echo "❌ 行号越界: $file:$line (共 $total 行)"; fi
    done
```

## 处置

- 任一引用核对失败 → **该结论从 ✅ 打回 ⚠️「引用无效,待核实」**,写入 `confidence.md`。
- 失败率过高 → 该份设计文档退回重做,不得进入代码生成。

> 注:精确的「行内容是否支持该断言」需语义判断,可交一个只读校验 agent 做二次抽查。本 hook 先卡住「文件/行/字段是否真实存在」这一最硬、最省力的一关。
