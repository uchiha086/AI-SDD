# GUIDE:一条需求从头到尾怎么跑

本指南把工具包串成一条可执行的流水线。分**两个阶段**:一次性的「建地基」,和每条需求都要走的「跑流程」。

---

## 阶段零:建地基(每组微服务只做一次,持续增量维护)

> 目标:把散落在代码和老员工脑子里的隐性知识,变成 AI 可读、可引用的知识底座。**没有地基,后面的设计全是空中楼阁。**

| 步 | 用什么 | 产出 | 存放 |
|---|---|---|---|
| 0.1 | `skills/00-explore-service.md` | 每个服务的画像 | `knowledge-base/<service>/service-profile.md` |
| 0.2 | `skills/01-extract-style.md` | 代码风格宪法(12 维度) | `<repo>/CLAUDE.md` + `knowledge-base/constitution.md` |
| 0.3 | 静态扫描 `@FeignClient` | 服务依赖图谱 | `knowledge-base/service-graph.md` |
| 0.4 | 扫 `@RequestMapping`/Swagger | 接口清单(含消费方) | `knowledge-base/api-inventory.md` |
| 0.5 | DBA 导出 `--no-data` DDL | 数据字典 / schema 快照 | `knowledge-base/data-dictionary.md` + `docs/db-schema/*.sql` |
| 0.6 | 架构师 + AI 共建 | 架构模式手册(隐性约定) | `knowledge-base/architecture-patterns.md` |

> 建议先挑 **2-3 个核心服务**试点,别一次铺开。

---

## 阶段一:跑一条需求(每条需求走一遍)

为需求建目录 `specs/REQ-<年>-<编号>-<简述>/`,逐步产出。**每一步产出都进入下一步作为输入,形成可追溯链条。**

```
需求原文
   │
   ▼  /spec            (skills/02-spec.md)
10-analysis.md ──────────────────────────────┐  含 Given-When-Then 验收标准
   │                                          │
   ▼  /db-design       (skills/03)            │
20-db-design.md   ← 多方案 + 评分矩阵          │
   │                                          │
   ▼  /api-design      (skills/04)            │
30-api-design.md  ← 新增vs扩展决策 + 多方案     │
   │                                          │
   ▼  /call-chain      (skills/05)            │
40-call-chain.md  ← 涉及哪些服务 + 时序        │
   │                                          │
   ▼  🔴 红蓝对抗       (skills/red-team-review.md)
   │   蓝方设计 → 红方挑刺 → 修订收敛
   │                                          │
   ▼  /code-design     (skills/06)            │
50-code-design.md ← 改哪、怎么改、回链设计条款  │
   │                                          │
   ▼  🔴 /gen-tests    (skills/07)  ◄─────────┘  测试作者 agent,从①③⑤生成测试
55-tests/         ← 验收/契约/单元测试(全红)
   │
   ▼  🟢 /gen-code     (skills/08)   代码作者 agent(与测试作者隔离)
代码 ← 让 55-tests 变绿
   │
   ▼  🔵 重构          (skills/08 尾段 / /simplify)
   │
   ▼  门禁            (hooks/post-codegen-gate.md)
PR ← 引用校验 + checkstyle + 测试 + 契约测试 全绿才合并
```

### 每一步的强制质量约束(贯穿全程)

1. **引用溯源**:每条事实性陈述必须附 `文件:行号` / DDL / trace 引用。给不出的标 `⚠️ AI 假设,待核实`。
2. **不确定性分级**:每步产出末尾更新 `confidence.md`,标 ✅已验证 / ⚠️推测 / 🚫待人工确认。
3. **多方案**:`03/04/05` 三步禁止只给一个答案,必须 ≥2 方案 + 评分矩阵,人拍板。
4. **角色隔离**:红方(挑刺)≠ 蓝方(设计);测试作者 ≠ 代码作者。这是防"自查失灵/自己写测试自己过"的硬约束。
5. **人工卡点**:`10-analysis` 定稿、关键方案拍板、`confidence.md` 的 🚫 项,必须人参与。新手把材料准备到"资深扫一眼能判断",判断权交资深。

---

## 新手专用:先让 AI 讲课(任何时候都能用)

看不懂某步产出时,别硬审。先用 `skills/teach-me.md`:

> 「要看懂 `30-api-design.md` 的这个决策,我需要先知道哪 3 件事?把相关现有逻辑讲给我听,并附代码引用。」

拿它的讲解去点引用核对,边验证边把自己垫高到能评估的水平。

---

## 一次需求的产出清单(Definition of Done)

- [ ] `specs/<需求>/10-analysis.md` 已人工定稿
- [ ] `20/30/40` 关键决策均为多方案 + 已拍板,被否方案入 `adr/`
- [ ] 红蓝对抗至少一轮,红方问题已回应
- [ ] `55-tests/` 先于代码生成,初始全红
- [ ] 代码让测试全绿,重构后仍绿
- [ ] `confidence.md` 无遗留 🚫(或已找人确认并降级)
- [ ] 门禁通过:引用校验 + checkstyle + 单测 + 契约测试
- [ ] PR 附 `specs/<需求>/` 链接,可追溯需求→设计→测试→代码
