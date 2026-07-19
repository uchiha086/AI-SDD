# 全公司通用代码风格宪法(global-constitution.md)

> 各服务共性的风格约定。单个服务只在自己的 `constitution.md` 里写「差异/例外」。
> 变更需架构组评审。

## 通用约定(示例,按贵司实际填充)

### 统一响应与错误码
- 全司统一 `Result<T>` 结构:`{ code, message, data, traceId }`
- 错误码分段规范:<如 1xxxx 通用 / 2xxxx 订单域 / 3xxxx 支付域>

### 日志与链路
- 统一接入 <SkyWalking>,MDC 透传 traceId
- 日志分级规范:ERROR 必须可告警、可定位

### 跨服务调用
- 统一超时/重试/熔断基线(如 Feign + Sentinel)
- 跨服务写操作的一致性基线(见 `architecture-patterns.md`)

### 安全基线
- 对外接口鉴权约定;敏感字段脱敏规范;禁止日志打印明文敏感信息

### 提交与可追溯
- commit message 关联需求号;PR 必须附 `specs/<需求>/` 链接

## 校验清单(可接入 CI)
- [ ] checkstyle / spotless 配置统一
- [ ] ArchUnit 分层规则
- [ ] 依赖版本收敛(BOM)
