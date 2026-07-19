#!/usr/bin/env bash
# ============================================================================
# uninstall.sh —— 一键卸载 SDD 工具包(与 bootstrap.sh 对应)
#
# 用法:
#   bash .claude/hooks/../../sdd-workflow/install/uninstall.sh [目标workspace] [选项]
#   或在 workspace 根目录: bash /path/to/sdd-workflow/install/uninstall.sh .
#
# 选项:
#   --dry-run   只列出将删除什么,不实际删除(强烈建议先跑一次)
#   --yes, -y   跳过确认提示
#   --purge     额外删除“空的”骨架目录(knowledge-base/specs/docs/services);
#               非空则一律保留,绝不误删你的成果
#   -h, --help  帮助
#
# 安全原则:
#   • 只按“确切文件名”删除本工具装的 skills/agents/hooks/settings,
#     不整目录 rm,避免误删你自己新增的 skill/agent。
#   • 默认保留 knowledge-base/ specs/ docs/ services/(你的产出与代码)。
#   • settings.json 删除前自动备份为 settings.json.bak-<时间戳>。
# ============================================================================
set -uo pipefail

TARGET="."
DRY=0; YES=0; PURGE=0
for a in "$@"; do
  case "$a" in
    --dry-run) DRY=1 ;;
    --yes|-y)  YES=1 ;;
    --purge)   PURGE=1 ;;
    -h|--help)
      grep -E '^#( |!)' "$0" | sed 's/^#!\?//'; exit 0 ;;
    -*)
      echo "未知选项: $a"; exit 1 ;;
    *) TARGET="$a" ;;
  esac
done

TARGET="$(cd "$TARGET" 2>/dev/null && pwd)" || { echo "✗ 目标目录不存在: $TARGET"; exit 1; }
echo "▶ 目标 workspace: $TARGET"
[ "$DRY" = 1 ] && echo "▶ 模式: DRY-RUN(仅预览,不删除)"
echo ""

# --- 本工具包安装的确切清单 ---
SKILLS=(explore-service extract-style spec db-design api-design call-chain \
        code-design gen-tests gen-code teach-me red-team-review)
AGENTS=(blue-designer code-author red-critic service-expert test-author)
HOOKS=(verify-citations.sh dod-reminder.sh post-codegen-gate.sh)

# --- 收集实际存在的待删项 ---
to_remove=()
for s in "${SKILLS[@]}"; do [ -d "$TARGET/.claude/skills/$s" ] && to_remove+=("$TARGET/.claude/skills/$s"); done
for a in "${AGENTS[@]}"; do [ -f "$TARGET/.claude/agents/$a.md" ] && to_remove+=("$TARGET/.claude/agents/$a.md"); done
for h in "${HOOKS[@]}";  do [ -f "$TARGET/.claude/hooks/$h" ]  && to_remove+=("$TARGET/.claude/hooks/$h"); done
[ -f "$TARGET/.claude/settings.json.new" ] && to_remove+=("$TARGET/.claude/settings.json.new")
[ -d "$TARGET/checklists" ] && to_remove+=("$TARGET/checklists")
[ -d "$TARGET/templates" ]  && to_remove+=("$TARGET/templates")

SETTINGS="$TARGET/.claude/settings.json"

if [ "${#to_remove[@]}" -eq 0 ] && [ ! -f "$SETTINGS" ]; then
  echo "ℹ 未发现本工具包的安装痕迹,无需卸载。"
  exit 0
fi

# --- 预览 ---
echo "将删除以下【工具包】文件:"
for p in "${to_remove[@]}"; do echo "  - ${p#$TARGET/}"; done
[ -f "$SETTINGS" ] && echo "  - .claude/settings.json  (删除前备份为 settings.json.bak-<时间戳>)"
echo ""
echo "将【保留】以下你的成果(不动):"
for d in knowledge-base specs docs services; do
  if [ -d "$TARGET/$d" ]; then
    n="$(find "$TARGET/$d" -type f 2>/dev/null | wc -l | tr -d ' ')"
    echo "  ✓ $d/  ($n 个文件)"
  fi
done
echo ""

# --- DRY-RUN 到此为止 ---
if [ "$DRY" = 1 ]; then echo "DRY-RUN 结束,未删除任何文件。去掉 --dry-run 即执行。"; exit 0; fi

# --- 确认 ---
if [ "$YES" != 1 ]; then
  printf "确认卸载?(只删工具包,保留你的成果) [y/N] "
  read -r ans
  case "$ans" in y|Y|yes|YES) ;; *) echo "已取消。"; exit 0 ;; esac
fi

# --- 执行删除 ---
for p in "${to_remove[@]}"; do rm -rf "$p" && echo "  ✗ 删除 ${p#$TARGET/}"; done

if [ -f "$SETTINGS" ]; then
  ts="$(date +%Y%m%d-%H%M%S 2>/dev/null || echo backup)"
  cp "$SETTINGS" "$TARGET/.claude/settings.json.bak-$ts" 2>/dev/null || true
  rm -f "$SETTINGS"
  echo "  ✗ 删除 .claude/settings.json (已备份为 settings.json.bak-$ts)"
fi

# --- 清理空的 .claude 子目录(非空则保留,不碰你自己加的东西)---
for d in skills agents hooks; do rmdir "$TARGET/.claude/$d" 2>/dev/null && echo "  ✗ 清理空目录 .claude/$d"; done
rmdir "$TARGET/.claude" 2>/dev/null && echo "  ✗ 清理空目录 .claude"

# --- --purge:仅删“空的”骨架目录 ---
if [ "$PURGE" = 1 ]; then
  rmdir "$TARGET/docs/db-schema" 2>/dev/null || true
  for d in knowledge-base specs docs services; do
    if rmdir "$TARGET/$d" 2>/dev/null; then echo "  ✗ 清理空骨架 $d/"; fi
  done
fi

echo ""
echo "✅ 卸载完成。你的 knowledge-base / specs / docs / services 已原样保留。"
echo "   如需彻底清空(含空骨架目录),可加 --purge 重跑。"
