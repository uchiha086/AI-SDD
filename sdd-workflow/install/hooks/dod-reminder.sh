#!/usr/bin/env bash
# ============================================================================
# dod-reminder.sh —— DoD 提醒(Stop 钩子)
# 会话结束时,若某个 spec 的 confidence.md 仍有未闭环的 🚫 待确认项,
# 提醒不要带着未确认假设进入代码生成。非阻断。
# ============================================================================
set -uo pipefail
cat >/dev/null 2>&1 || true

ROOT="$(pwd)"
[ -d "$ROOT/specs" ] || exit 0

pending=0
while IFS= read -r f; do
  # 统计该文件里带 🚫 且含「待确认」的行
  n="$(grep -cE '🚫.*待确认' "$f" 2>/dev/null || echo 0)"
  if [ "$n" -gt 0 ] 2>/dev/null; then
    rel="${f#$ROOT/}"
    echo "🚫 提醒: $rel 仍有 $n 项「待人工确认」未闭环。"
    pending=$((pending+1))
  fi
done < <(find "$ROOT/specs" -name "confidence.md" -type f 2>/dev/null)

if [ "$pending" -gt 0 ]; then
  echo "→ DoD 要求:进入 /gen-code 前清空 🚫 区(确认或经同意挂起)。"
fi
exit 0
