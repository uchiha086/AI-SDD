# DEPLOY —— 部署手册

> 把 `sdd-workflow/` 的纯文件蓝图,变成团队可共享、Claude Code 能自动加载、CI 能强制执行的活系统。
> 环境:Windows + Git Bash / macOS / Linux 均可 · 工具:Claude Code · 技术栈:Java Spring Cloud
> 配套自动化:[install/bootstrap.sh](install/bootstrap.sh)、[install/settings.json](install/settings.json)、[install/hooks/](install/hooks/)

---

## 总览:五步

| 步 | 目标 | 主要产物 | 谁做 |
|---|---|---|---|
| 0 | 定拓扑,建 workspace | `sdd-workspace/` 仓库 | 你 / 平台组 |
| 1 | 安装工具包到 `.claude/` | skills / agents / hooks | `bootstrap.sh` 一键 |
| 2 | 接数据源 | DDL 快照 / service-graph / 接口清单 | DBA + 平台组(需安全评审) |
| 3 | 建知识底座 | 画像 / 风格宪法 / 架构模式 | 开发 + 架构师 |
| 4 | 门禁接入 CI | 流水线强制关卡 | CI 负责人 |
| 5 | 试点 + 治理 | 跑通一条真实需求 | 试点小组 |

---

## 第 0 步:定拓扑,建 workspace

这套流程横跨多个微服务仓库,而 Claude Code 按工作目录读文件。所以建一个**专用共享仓库** `sdd-workspace`,让 Claude Code 从这里打开——既能跨服务 grep,又能读底座和 spec。

```bash
# 1) 建 workspace 仓库
mkdir sdd-workspace && cd sdd-workspace
git init

# 2) 把微服务仓库挂到 services/ 下(推荐 submodule,版本可锁)
git submodule add <git@your.git/order-service.git>      services/order-service
git submodule add <git@your.git/inventory-service.git>  services/inventory-service
# ...其余服务
# (若嫌 submodule 麻烦,也可以直接 git clone 到 services/ 下,自己保持更新)
```

目标结构(第 1 步执行后会补全 `.claude/` 等):

```
sdd-workspace/
├── .claude/            # 工具包(第1步生成)
├── knowledge-base/     # 横向底座(第3步填充)
├── specs/              # 每条需求一个子目录
├── docs/db-schema/     # DDL 快照(第2步)
├── checklists/  templates/   # skill 引用的资料(第1步复制)
└── services/           # 各微服务仓库
    ├── order-service/       (含自己的 CLAUDE.md = 风格宪法)
    └── inventory-service/
```

> **关键决策**:多人协作用 **submodule**(干净、锁版本);个人试用用 **clone**(灵活)。

---

## 第 1 步:一键安装工具包

把本工具包(`sdd-workflow/`)放到能访问的位置(可作为 sdd-workspace 的一个子目录或并列目录),然后在 workspace 根目录运行:

```bash
cd sdd-workspace
bash /path/to/sdd-workflow/install/bootstrap.sh .
```

脚本会:
1. 建目录骨架(`knowledge-base/ specs/ docs/db-schema/ services/`)
2. 把 11 个 skill 转成带 frontmatter 的 `.claude/skills/<name>/SKILL.md`
3. 复制 5 个 subagent 到 `.claude/agents/`
4. 安装 hook 脚本 + `.claude/settings.json`
5. 复制 `checklists/ templates/` 供 skill 引用

**验证安装:**

```bash
ls .claude/skills          # 应看到 explore-service … red-team-review 共 11 个
ls .claude/agents          # 5 个 .md
cat .claude/settings.json  # hooks + permissions
```

在该目录打开 Claude Code,输入 `/` 应能看到 `/explore-service`、`/spec` 等命令。各服务仓库的风格宪法(第 3 步产出)会作为各自的 `CLAUDE.md` 自动加载。

> **团队分发**:把 `sdd-workspace`(含 `.claude/`)提交到 git,同事 `clone` 即得同一套工具,无需各自安装。

---

## 第 2 步:接数据源(务必先过安全评审)

> 🔴 红线:**AI 绝不直连生产库**。`settings.json` 已默认 `deny` 掉 `mysql`/`mysqldump` 和读取 `*.env`、`application-prod*.yml`。

### 2.1 数据库 —— DDL 快照(首选,零生产风险)

让 DBA 配定时任务,从**非生产环境**导出「只有结构、无数据」的 DDL:

```bash
# 由 DBA/CI 在受控环境执行,产物提交到 workspace
mysqldump --no-data -h <测试库host> -u <只读账号> -p order_db > docs/db-schema/order_db.sql
```

AI 只读 `docs/db-schema/*.sql` 和 `knowledge-base/data-dictionary.md`。需要查数据分布时,再单独配**只读、脱敏、测试库**的 MySQL MCP(见 2.4),不走本流程默认路径。

### 2.2 调用链图谱 —— 静态扫 @FeignClient

先手动/脚本扫出依赖,填进 `knowledge-base/service-graph.md`(模板已在 `templates/knowledge-base/`):

```bash
# 快速看有哪些 Feign 调用(后续可脚本化生成 service-graph.md)
grep -rn "@FeignClient" services/ | sed 's/^/  /'
```
有 SkyWalking/Zipkin 的话,导出 trace 或配其 MCP,补运行时时序。

### 2.3 接口清单 —— 抓 Swagger + 网关日志补消费方

```bash
# 若各服务暴露 openapi
curl -s http://<service>/v3/api-docs -o docs/openapi/order.json
```
把接口填进 `knowledge-base/api-inventory.md`;**消费方**字段从 API 网关访问日志反推(判断新增vs扩展的命门)。

### 2.4 (可选)MCP 服务器

如需让 AI 实时查测试库/注册中心,在 `.claude/settings.json` 同级建 `.mcp.json`(示例,按贵司实际填):

```jsonc
{
  "mcpServers": {
    "mysql-readonly-test": {
      "command": "npx", "args": ["-y", "@your/mysql-mcp"],
      "env": { "DSN": "readonly-user@tcp(TEST-host:3306)/order_db?readonly=1" }
    }
  }
}
```
> 只连测试库、只读账号、脱敏。生产连接串永不进配置与上下文。

---

## 第 3 步:建知识底座(真正的成本)

挑 **2–3 个试点服务**,在 workspace 打开 Claude Code:

```text
# 对 order-service 生成画像
/explore-service  services/order-service

# 归纳该服务的代码风格宪法
/extract-style    services/order-service
```

产物:
- `knowledge-base/order-service/service-profile.md`
- `services/order-service/CLAUDE.md`(风格宪法,后续代码生成自动遵循)

**必做的人工环节:**
- 评审 AI 归纳的画像/风格是否属实(顺着引用抽查)。
- `knowledge-base/architecture-patterns.md` 的隐性约定(如「跨服务写走 MQ」)**由架构师填写**——AI 学不全。
- 底座每份文件顶部标注「最后验证日期 / 置信度」,并纳入定期维护。

> 别跳过、别图快。底座的可信度 = 整套系统的可信度。

---

## 第 4 步:门禁接入 CI(从"建议"变"强制")

本地 hook 只是提醒(`settings.json` 里的 `verify-citations` / `dod-reminder`,非阻断)。真正拦住问题靠 CI 调用 [install/hooks/post-codegen-gate.sh](install/hooks/post-codegen-gate.sh):

**GitLab CI 示例**(`.gitlab-ci.yml`):

```yaml
sdd-gate:
  stage: test
  script:
    - bash .claude/hooks/post-codegen-gate.sh services/${SERVICE} ${REQ_ID}
  rules:
    - if: '$CI_MERGE_REQUEST_IID'   # MR 时强制
```

门禁 9 项(任一失败即阻断合并):编译 → 单测 → 验收测试 → 契约测试 → checkstyle → ArchUnit → 引用真实性 → confidence 无遗留 🚫。

**再配 PR/MR 模板**,强制附 `specs/<需求>/` 链接,让评审者聚焦争议决策,不必逐行看代码:

```markdown
## 关联规约
- specs/REQ-____/  （需求→设计→测试→代码 可追溯)
## 门禁
- [ ] post-codegen-gate 全绿
- [ ] confidence.md 无遗留 🚫
```

---

## 第 5 步:试点一条真实需求 + 定治理

1. 挑一条**小而完整**的需求,建 `specs/REQ-2026-xxx/`,把 `templates/spec/*` 复制进去当骨架。
2. 按 [GUIDE.md](GUIDE.md) 从 `/spec` 跑到 `/gen-code`,全程遵守人工卡点。
3. 复盘:哪一步 AI 产出可信、哪一步需人工补,迭代 skill 的 prompt。
4. 定治理规则:
   - **人工卡点**:需求定稿、关键方案拍板、🚫 项确认——不可省。
   - **归属**:每个服务指定 owner 维护其画像/宪法;架构组维护 `architecture-patterns.md`。
   - **底座保鲜**:代码合并后增量更新受影响的画像/接口清单/调用链(可后续做成 Hook)。
5. 试点顺了,再逐步扩到更多服务。

---

## 升级与回滚

- **升级工具包**:更新 `sdd-workflow/` 后,重跑 `bootstrap.sh .`。已存在的 `settings.json` 不会被覆盖(生成 `.new` 供手动合并);skills/agents 会被刷新为最新。
- **回滚**:`.claude/` 全在 git 里,`git revert` 即可。知识底座与 spec 同样版本化,可追溯任意历史状态。

## 卸载

一键卸载脚本 [install/uninstall.sh](install/uninstall.sh) 与 `bootstrap.sh` 对应,**只删工具包自己装的东西,默认保留你的全部成果**(knowledge-base / specs / docs / services)。

```bash
# 先预览(强烈建议):列出将删什么、保留什么,不动一根毫毛
bash /path/to/sdd-workflow/install/uninstall.sh . --dry-run

# 确认无误后执行(会二次确认;--yes 跳过确认)
bash /path/to/sdd-workflow/install/uninstall.sh .

# 若想连“空的”骨架目录也清掉(非空目录一律保留)
bash /path/to/sdd-workflow/install/uninstall.sh . --purge
```

安全设计:
- **按确切文件名删除**本工具装的 11 skills / 5 agents / 3 hooks / settings.json,**不整目录 rm**——你自己新增的 skill/agent 不会被误删。
- `settings.json` 删除前自动备份为 `settings.json.bak-<时间戳>`(以防你在里面合并过自定义配置)。
- `knowledge-base/ specs/ docs/ services/` **永远保留**;`--purge` 也只删其中「空」的。

---

## 常见问题

**Q:一定要建 sdd-workspace 吗?能否直接在单个服务仓库里用?**
可以,但跨服务的调用链分析、接口清单会受限(看不到其他服务)。单服务需求够用;跨服务需求强烈建议 workspace。

**Q:Windows 上 hook 脚本能跑吗?**
能。Claude Code 在本环境用 Git Bash,`settings.json` 里以 `bash .claude/hooks/xxx.sh` 调用,已适配。

**Q:skill 里引用的 `checklists/`、`templates/` 路径从哪解析?**
`bootstrap.sh` 已把它们复制到 workspace 根目录,skill 正文里的相对路径从 workspace 根解析。

**Q:能不装进 Claude Code,只当文档用吗?**
可以。不跑 `bootstrap.sh`,直接照着 `skills/*.md` 的 prompt 手动喂给 AI 也能用,只是少了斜杠命令和自动加载的便利。
