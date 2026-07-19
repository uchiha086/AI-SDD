# Skill: /call-chain —— 调用链分析

> 阶段:流水线第 ⑤ 步 · 输入:`30-api-design.md` + `service-graph.md` · 输出:`specs/<需求>/40-call-chain.md`

## 目标

回答:这个需求**涉及哪些微服务**、它们按什么**顺序/同步异步**交互、**事务与一致性边界**在哪、有哪些**风险点**。

## 知识来源(三源融合)

1. **静态**:`service-graph.md`(从 `@FeignClient` 扫出的依赖图)——最可靠。
2. **运行时**:SkyWalking/Zipkin trace(如可得)——补「谁先谁后、哪些是异步 MQ」。
3. **隐性约定**:`architecture-patterns.md`(如「跨服务写一律走 MQ 最终一致」)——最懂业务,static 看不出。

## 过程

1. 基于 `30-api-design.md` 的接口,推演端到端调用链,列出涉及的每个服务及其改动点。
2. 画调用时序图:标清同步/异步、事务边界、补偿/回滚逻辑。
3. 标注**分布式一致性风险**:哪里需要幂等、重试、最终一致、分布式锁。
4. 对照 `architecture-patterns.md`,检查设计是否符合团队既有约定;不符处显式提示。
5. **反模式检查**:是否引入 N+1 跨服务调用、循环依赖、超长链路。

## 输出规范

按 `templates/spec/40-call-chain.md` 模板。**硬约束:**

- 每条「A 调用 B」的断言附 `service-graph.md` 或 `@FeignClient` 代码引用。
- 每个一致性风险点写明缓解手段(幂等键/补偿/重试策略)。
- 与 `architecture-patterns.md` 冲突处,或无既有约定可依处,进 `confidence.md`(⚠️/🚫)。

## 完成标准

- 涉及服务清单 + 时序图 + 一致性风险清单 + 反模式检查结论齐备,可作为红蓝对抗的输入。
