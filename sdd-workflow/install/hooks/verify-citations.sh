#!/usr/bin/env bash
# ============================================================================
# verify-citations.sh —— 引用真实性校验(防幻觉),PostToolUse 建议钩子
# 扫描 specs/ 下所有 md 里形如 File.ext:NNN 的代码引用,核对文件是否真实存在、
# 行号是否越界。仅在发现问题时输出警告;非阻断(始终 exit 0)。
# ============================================================================
set -uo pipefail
# 忽略 stdin(hook 传入的 JSON),本脚本按目录扫描
cat >/dev/null 2>&1 || true

ROOT="$(pwd)"
SPECS="$ROOT/specs"
[ -d "$SPECS" ] || exit 0

# 搜索根:微服务代码 + DDL 快照
SEARCH_DIRS=("$ROOT/services" "$ROOT/docs")

problems=0
# 匹配 xxx.(java|xml|sql|yml|yaml|kt):行号
refs=$(grep -rhoE '[A-Za-z0-9_./-]+\.(java|xml|sql|yml|yaml|kt):[0-9]+' "$SPECS" 2>/dev/null | sort -u || true)

[ -z "$refs" ] && exit 0

while IFS= read -r ref; do
  file="${ref%:*}"
  line="${ref##*:}"
  base="$(basename "$file")"

  # 在搜索根下按文件名定位(多仓场景路径可能不完全匹配,先用 basename)
  found=""
  for d in "${SEARCH_DIRS[@]}"; do
    [ -d "$d" ] || continue
    found="$(find "$d" -name "$base" -type f 2>/dev/null | head -1)"
    [ -n "$found" ] && break
  done

  if [ -z "$found" ]; then
    echo "⚠ 引用校验: 找不到文件 [$ref] —— 该结论应标记为「⚠ AI 假设,待核实」"
    problems=$((problems+1))
    continue
  fi

  total="$(wc -l < "$found" | tr -d ' ')"
  if [ "$line" -gt "$total" ] 2>/dev/null; then
    echo "⚠ 引用校验: 行号越界 [$ref] —— $base 共 $total 行"
    problems=$((problems+1))
  fi
done <<< "$refs"

if [ "$problems" -gt 0 ]; then
  echo "→ 共 $problems 处可疑引用。进入 /gen-code 前请核实,或在 confidence.md 中降级为 ⚠/🚫。"
fi
exit 0
