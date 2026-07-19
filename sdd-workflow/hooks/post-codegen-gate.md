# Hook: post-codegen-gate —— 代码生成后质量门禁

> 目的:把「风格合规 + 测试通过 + 契约不破 + 引用真实」变成**强制门禁**,不过不合并。
> 对新手尤其关键:让「行不行」由红绿灯客观回答,而不是靠人判断。

## 门禁项(全绿才可提 PR / 合并)

| # | 检查 | 工具 | 失败后果 |
|---|---|---|---|
| 1 | 代码风格合规 | checkstyle / spotless(依 `constitution.md`) | 阻断 |
| 2 | 分层架构合规 | ArchUnit | 阻断 |
| 3 | 编译通过 | maven/gradle | 阻断 |
| 4 | 单元测试全绿 | JUnit5 | 阻断 |
| 5 | 验收测试全绿 | Cucumber | 阻断 |
| 6 | 契约测试全绿 | Spring Cloud Contract / Pact | 阻断(防破坏消费方) |
| 7 | 引用真实性 | `hooks/verify-citations.md` | 阻断 |
| 8 | 测试有效性(可选) | PIT 变异测试 | 告警/阻断 |
| 9 | confidence.md 无遗留 🚫 | 人工/脚本核对 | 阻断 |

## 触发时机(接入 Claude Code 时)

- 本地:代码作者 agent 完工后自动跑(`Stop` hook 或显式命令)。
- CI:PR 流水线强制门禁。

## 参考 CI 步骤(伪)

```bash
set -e
mvn -q clean verify              # 编译 + 单元/验收/契约测试
mvn -q checkstyle:check          # 风格
mvn -q archunit:test || true     # 分层(按项目配置)
bash hooks/verify-citations.sh   # 引用真实性
# 检查 confidence.md 是否还有未闭环的 🚫
if grep -q '🚫.*待确认' specs/$REQ/confidence.md; then
  echo "❌ 存在未闭环的待人工确认项"; exit 1
fi
echo "✅ 门禁全绿,可提交 PR"
```

## PR 要求
- 必须附 `specs/<需求>/` 目录链接,呈现需求→设计→测试→代码可追溯闭环。
- 评审者只需聚焦:争议决策(见 changelog/ADR)+ confidence.md 的 ⚠️ 项,不必逐行看代码。
