#!/usr/bin/env bash
# ============================================================================
# bootstrap.sh —— 初始化 SDD workspace 并把工具包安装到 .claude/
#
# 用法:
#   bash sdd-workflow/install/bootstrap.sh [目标workspace目录]
#   目标目录缺省为当前目录。
#
# 做了什么:
#   1. 建 workspace 目录骨架(knowledge-base / specs / docs / services)
#   2. 把 11 个 skill 转成带 frontmatter 的 .claude/skills/<name>/SKILL.md
#   3. 复制 5 个 subagent 到 .claude/agents/
#   4. 安装 hook 脚本 + .claude/settings.json
#   5. 复制 checklists / templates 供 skill 引用
# 幂等:重复运行安全;已存在的 settings.json 不覆盖(写 .new 让你手动合并)。
# ============================================================================
set -euo pipefail

# --- 定位源工具包目录(本脚本在 sdd-workflow/install/ 下)---
INSTALL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="$(cd "$INSTALL_DIR/.." && pwd)"          # .../sdd-workflow

# --- 目标 workspace ---
TARGET="${1:-$(pwd)}"
mkdir -p "$TARGET"
TARGET="$(cd "$TARGET" && pwd)"

echo "▶ 源工具包 : $SRC_DIR"
echo "▶ 目标workspace: $TARGET"
echo ""

# --- 1. 目录骨架 ---
echo "[1/5] 建目录骨架..."
mkdir -p "$TARGET"/knowledge-base
mkdir -p "$TARGET"/specs
mkdir -p "$TARGET"/docs/db-schema
mkdir -p "$TARGET"/services
mkdir -p "$TARGET"/.claude/skills
mkdir -p "$TARGET"/.claude/agents
mkdir -p "$TARGET"/.claude/hooks

# --- 2. 转换安装 skills(加 frontmatter)---
echo "[2/5] 安装 skills(转换为 .claude/skills/<name>/SKILL.md)..."
# 每行:name|description|源文件相对路径
SKILLS=(
  "explore-service|探索微服务,产出服务画像(职责边界/接口/上下游依赖/领域模型),每条结论附代码引用。知识底座第一步。|skills/00-explore-service.md"
  "extract-style|从现有代码归纳12维度代码风格宪法(constitution.md),以多数派写法为规范,产出可放进各服务 CLAUDE.md 的风格约束。|skills/01-extract-style.md"
  "spec|需求分析:先澄清歧义,再拆解功能点,产出 Given-When-Then 验收标准。需求流水线第一步,产出需人工定稿。|skills/02-spec.md"
  "db-design|数据库变更设计:只读DDL快照/数据字典,给≥2方案+评分矩阵,每个变更配变更/回滚/校验三件套。绝不连生产库。|skills/03-db-design.md"
  "api-design|接口设计:按向后兼容决策树判定新增vs扩展vs升版本,给≥2方案+评分矩阵,先查接口清单的消费方。|skills/04-api-design.md"
  "call-chain|调用链分析:识别需求涉及哪些微服务、调用时序、事务与一致性边界、分布式风险与反模式。|skills/05-call-chain.md"
  "code-design|生成代码修改清单(改哪、怎么改),每处回链设计条款+代码引用,遵循风格宪法。须在红蓝对抗收敛后执行。|skills/06-code-design.md"
  "gen-tests|测试先行(Red):由独立测试作者从人工批准的验收标准派生验收/契约/单元测试,初始必须全红。与代码作者隔离。|skills/07-gen-tests.md"
  "gen-code|生成代码让测试变绿(Green)再重构(Refactor),严格遵循风格宪法。禁止改测试凑绿。与测试作者隔离。|skills/08-gen-code.md"
  "teach-me|新手补上下文:让AI先讲课,列出看懂某决策所需的前置知识并附代码引用,帮你边核对边把自己垫高到能评估。|skills/teach-me.md"
  "red-team-review|红蓝对抗设计评审:红方专职挑刺(异常分支/兼容性/一致性/与底座冲突/未验证假设),只找问题不附和。|skills/red-team-review.md"
)
for entry in "${SKILLS[@]}"; do
  IFS='|' read -r name desc src <<< "$entry"
  if [ ! -f "$SRC_DIR/$src" ]; then echo "  ✗ 缺源文件: $src"; continue; fi
  dest="$TARGET/.claude/skills/$name"
  mkdir -p "$dest"
  {
    echo "---"
    echo "name: $name"
    echo "description: $desc"
    echo "---"
    echo ""
    cat "$SRC_DIR/$src"
  } > "$dest/SKILL.md"
  echo "  ✓ /$name"
done

# --- 3. 安装 agents(已有 frontmatter,直接复制)---
echo "[3/5] 安装 agents..."
cp "$SRC_DIR"/agents/*.md "$TARGET/.claude/agents/"
echo "  ✓ $(ls "$SRC_DIR"/agents/*.md | wc -l) 个 subagent"

# --- 4. 安装 hooks + settings.json ---
echo "[4/5] 安装 hooks 与 settings.json..."
cp "$INSTALL_DIR"/hooks/*.sh "$TARGET/.claude/hooks/"
chmod +x "$TARGET/.claude/hooks/"*.sh 2>/dev/null || true
if [ -f "$TARGET/.claude/settings.json" ]; then
  cp "$INSTALL_DIR/settings.json" "$TARGET/.claude/settings.json.new"
  echo "  ⚠ 已存在 settings.json,新配置写入 settings.json.new,请手动合并 hooks/permissions 段"
else
  cp "$INSTALL_DIR/settings.json" "$TARGET/.claude/settings.json"
  echo "  ✓ .claude/settings.json"
fi

# --- 5. 复制 checklists / templates 供 skill 引用 ---
echo "[5/5] 复制 checklists 与 templates..."
cp -r "$SRC_DIR/checklists" "$TARGET/checklists"
cp -r "$SRC_DIR/templates"  "$TARGET/templates"
echo "  ✓ checklists/  templates/"

# --- 完成 ---
cat <<EOF

============================================================
✅ Workspace 初始化完成: $TARGET

已安装:
  .claude/skills/   11 个斜杠命令(/explore-service … /red-team-review)
  .claude/agents/   5 个子代理(蓝方/红方/测试作者/代码作者/服务专家)
  .claude/hooks/    引用校验 / 门禁 / DoD 提醒
  .claude/settings.json  hook 与 permissions 配置
  knowledge-base/   (空,待第3步用 /explore-service /extract-style 填充)
  specs/            (空,每条需求一个子目录)
  docs/db-schema/   (空,待 DBA 导出 DDL 快照)
  services/         (空,把微服务仓库 clone / submodule 到这里)

下一步(详见 DEPLOY.md):
  第2步 接数据源:导出 DDL、扫 @FeignClient 生成 service-graph
  第3步 建底座  :对试点服务跑 /explore-service 和 /extract-style
============================================================
EOF
