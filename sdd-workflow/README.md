# SDD × TDD 微服务 AI 开发工具包

> 配套方案文档:[../SDD微服务开发工作流方案.md](../SDD微服务开发工作流方案.md)
> 技术栈:Java / Spring Cloud · 工具:Claude Code

这是一套**独立的、尚未安装进 Claude Code** 的工具包。所有内容以纯文件形式存放,你可以先审阅、试用,再决定把哪些安装为正式的 Skill / Subagent / Hook。

## 这套工具包是什么

把方案文档里的 7 步流程 + 5 个横切质量机制,落成**可直接照着执行的 prompt、模板和检查清单**。核心思想:

- **SDD**:让 AI「想清楚再动手」——每一步产出结构化文档,层层作为下一步输入。
- **TDD**:让 AI「证明自己做对了」——测试先于代码生成,红→绿→重构。
- **可核对性**:每条事实带引用,新手也能验证;不确定的显式标注,交对的人兜底。

## 目录导航

```
sdd-workflow/
├── README.md                 # 本文件:总入口与导航
├── GUIDE.md                  # 端到端:一条需求从头到尾怎么跑
├── DEPLOY.md                 # 部署手册:五步把蓝图变成活系统
│
├── install/                  # ⑥ 可执行安装件(把蓝图装进 Claude Code)
│   ├── bootstrap.bat         #   Windows 双击安装
│   ├── uninstall.bat         #   Windows 双击卸载(保留你的成果)
│   ├── run-gate.bat          #   Windows 双击跑质量门禁
│   ├── bootstrap.ps1  uninstall.ps1  skills.manifest   # .bat 内部调用
│   ├── bootstrap.sh   uninstall.sh    # Linux/Mac/CI 版
│   ├── settings.json         #   .claude/settings.json(hooks + permissions)
│   └── hooks/                #   verify-citations / dod-reminder / post-codegen-gate(.ps1 + .sh)
│
├── skills/                   # ① 各阶段的「标准动作」(prompt + 产出规范)
│   ├── 00-explore-service.md #   探索微服务,产出服务画像
│   ├── 01-extract-style.md   #   从现有代码归纳「代码风格宪法」
│   ├── 02-spec.md            #   需求分析 → 分析文档 + 功能拆解
│   ├── 03-db-design.md       #   数据库变更设计(多方案)
│   ├── 04-api-design.md      #   接口设计(新增 vs 扩展决策 + 多方案)
│   ├── 05-call-chain.md      #   调用链分析
│   ├── 06-code-design.md     #   代码修改清单(可追溯)
│   ├── 07-gen-tests.md       #   🔴 测试先行(独立测试作者)
│   ├── 08-gen-code.md        #   🟢 生成代码让测试变绿 + 🔵 重构
│   ├── teach-me.md           #   新手补上下文:让 AI 先讲课
│   └── red-team-review.md    #   🔴 红蓝对抗:红方专职挑刺
│
├── agents/                   # ② 子代理定义(角色隔离,防串通)
│   ├── service-expert.md     #   微服务领域专家
│   ├── blue-designer.md      #   蓝方:设计者
│   ├── red-critic.md         #   红方:挑刺者(只读不写)
│   ├── test-author.md        #   测试作者(与代码作者隔离)
│   └── code-author.md        #   代码作者(看不到「怎么讨好测试」)
│
├── templates/                # ③ 产出物模板
│   ├── knowledge-base/       #   横向知识底座(一次建设,持续维护)
│   │   ├── service-profile.md
│   │   ├── constitution.md
│   │   ├── global-constitution.md
│   │   ├── api-inventory.md
│   │   ├── service-graph.md
│   │   ├── data-dictionary.md
│   │   └── architecture-patterns.md
│   └── spec/                 #   纵向需求流水线(每个需求一份)
│       ├── 00-requirement.md
│       ├── 10-analysis.md
│       ├── 20-db-design.md
│       ├── 30-api-design.md
│       ├── 40-call-chain.md
│       ├── 50-code-design.md
│       ├── 55-tests/README.md
│       ├── 60-tasks.md
│       ├── confidence.md
│       ├── changelog.md
│       └── adr/ADR-template.md
│
├── checklists/               # ④ 可判定的检查清单
│   ├── constitution-dimensions.md  # 代码风格 12 维度
│   ├── api-decision-tree.md        # 新增 vs 扩展接口决策树
│   └── red-team-checklist.md       # 红方五类挑刺清单
│
└── hooks/                    # ⑤ 门禁脚本(示例,防幻觉/防串通/风格合规)
    ├── verify-citations.md
    └── post-codegen-gate.md
```

## 两条使用路径

### 路径 A:先建地基(第一次接入某组微服务时)
用 `skills/00-explore-service.md` 和 `skills/01-extract-style.md`,对试点服务产出 `templates/knowledge-base/` 下的画像、风格宪法、接口清单、调用链图谱。**这是所有后续质量的前提。**

### 路径 B:跑一条需求(地基就绪后)
按 `GUIDE.md` 从 `02-spec` 一路走到 `08-gen-code`,在 `specs/<需求号>/` 下逐个产出文档与测试。

## 如何「安装」为 Claude Code 正式工具(可选,后续再做)

- **Windows(推荐)**:双击 `install/bootstrap.bat`,按提示输入工作区目录即可。完整图文步骤见 [使用教程.md](使用教程.md)。
- **Linux / Mac / CI**:`bash install/bootstrap.sh <workspace>`。详见 [DEPLOY.md](DEPLOY.md)。
- **卸载**:Windows 双击 `install/uninstall.bat`;其它平台 `bash install/uninstall.sh`。只删工具包,保留你的成果。

> 也可**先不安装**,直接把 `skills/*.md` 的 prompt 手动喂给 AI 使用。

## 五个横切质量机制(贯穿所有 skill)

| 机制 | 在哪落地 | 解决什么 |
|---|---|---|
| 多方案经济学决策 | `03/04/05` skill 强制 ≥2 方案 + 评分矩阵 | AI 是决策黑箱 |
| 红蓝对抗评审 | `red-team-review.md` + `red-critic.md` | 单 AI 自查不可靠 |
| 强制引用溯源 | 所有 skill 产出规范 + `hooks/verify-citations.md` | AI 编造不存在的类/表/接口 |
| 不确定性分级 | 所有产出的 ✅/⚠️/🚫 标注 + `confidence.md` | 新手不知道该盯哪 |
| 测试先行(TDD) | `07-gen-tests` 先于 `08-gen-code` + 角色隔离 | 生成质量无客观标尺 |
