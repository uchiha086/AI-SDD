#!/usr/bin/env bash
# ============================================================================
# post-codegen-gate.sh —— 代码生成后质量门禁(本地手动 / CI 调用)
# 用法: bash .claude/hooks/post-codegen-gate.sh <服务目录> <需求号>
#   例: bash .claude/hooks/post-codegen-gate.sh services/order-service REQ-2026-042
# 任一硬门禁失败即 exit 1(CI 会因此阻断合并)。
# ============================================================================
set -uo pipefail

SERVICE_DIR="${1:-.}"
REQ="${2:-}"
ROOT="$(pwd)"
fail=0

echo "===== 质量门禁: $SERVICE_DIR ${REQ:+($REQ)} ====="

run() { # 描述  命令...
  local desc="$1"; shift
  echo "▶ $desc"
  if "$@"; then echo "  ✓ 通过"; else echo "  ✗ 失败: $desc"; fail=1; fi
}

# --- 构建工具探测 ---
if [ -f "$SERVICE_DIR/pom.xml" ]; then
  MVN="mvn"; [ -f "$SERVICE_DIR/mvnw" ] && MVN="./mvnw"
  ( cd "$SERVICE_DIR" && run "编译+全部测试(含验收/契约)" $MVN -q clean verify )
  ( cd "$SERVICE_DIR" && run "代码风格 checkstyle" $MVN -q checkstyle:check )
elif [ -f "$SERVICE_DIR/build.gradle" ]; then
  GRADLE="gradle"; [ -f "$SERVICE_DIR/gradlew" ] && GRADLE="./gradlew"
  ( cd "$SERVICE_DIR" && run "编译+测试" $GRADLE test )
else
  echo "  ⚠ 未识别构建工具(无 pom.xml/build.gradle),跳过编译测试"
fi

# --- 引用真实性 ---
if [ -f "$ROOT/.claude/hooks/verify-citations.sh" ]; then
  echo "▶ 引用真实性校验"
  out="$(bash "$ROOT/.claude/hooks/verify-citations.sh" </dev/null)"
  if echo "$out" | grep -q '⚠'; then echo "$out"; echo "  ✗ 存在可疑引用"; fail=1; else echo "  ✓ 通过"; fi
fi

# --- confidence.md 无遗留 🚫 ---
if [ -n "$REQ" ] && [ -f "$ROOT/specs/$REQ/confidence.md" ]; then
  echo "▶ confidence.md 待确认项已闭环?"
  if grep -qE '🚫.*待确认' "$ROOT/specs/$REQ/confidence.md"; then
    echo "  ✗ 仍有未闭环的 🚫 待人工确认项"; fail=1
  else echo "  ✓ 通过"; fi
fi

echo "==============================================="
if [ "$fail" -eq 0 ]; then
  echo "✅ 门禁全绿,可提交 PR(记得附 specs/$REQ/ 链接)"
  exit 0
else
  echo "❌ 门禁未通过,禁止合并"
  exit 1
fi
