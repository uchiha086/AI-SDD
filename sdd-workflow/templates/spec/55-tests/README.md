# 55-tests/ —— 🔴 先于代码生成的测试

> 产出 skill:`skills/07-gen-tests.md` · 执行者:`agents/test-author.md`(与 code-author 隔离)
> **本目录的测试必须在写实现代码之前生成,且初始全部失败(Red)。**

## 目录结构建议
```
55-tests/
├── README.md              # 本文件:测试 ↔ 需求 追溯表
├── acceptance/            # 验收测试(Cucumber/JUnit5)← 10-analysis 的 GWT
├── contract/              # 契约测试(Spring Cloud Contract/Pact)← 30-api-design
└── unit/                  # 单元测试(JUnit5+Mockito)← 50-code-design
```
> 实际落地时测试通常放各服务的 `src/test`;本目录可只放追溯表 + 契约定义,或作为暂存。

## 测试 ↔ 需求 追溯表
| 测试 | 类型 | 覆盖 | 初始状态 |
|---|---|---|---|
| BatchCancelAcceptanceTest#all_pending_cancelled | 验收 | 10-analysis F1 场景1 | 🔴 Red |
| BatchCancelAcceptanceTest#partial_success | 验收 | 10-analysis F1 场景2(部分失败) | 🔴 Red |
| BatchCancelAcceptanceTest#idempotent | 验收 | 10-analysis F1 场景3(幂等) | 🔴 Red |
| BatchCancelApiContractTest | 契约 | 30-api-design §3(消费方=BFF) | 🔴 Red |
| OrderServiceImplTest#doCancel_* | 单元 | 50-code-design 各分支+异常 | 🔴 Red |

## 断言强度自检(红方会审)
- [ ] 每个验收用例断言了**具体值**,不是只断非空
- [ ] 异常分支(空/并发/超时/部分失败)均有独立用例
- [ ] 契约测试覆盖了现有消费方的全部期望字段
- [ ] (可选)通过后跑 PIT 变异测试,变异存活率达标
