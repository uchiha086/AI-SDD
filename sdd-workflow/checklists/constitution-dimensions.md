# 代码风格宪法:12 个维度清单

> `skills/01-extract-style.md` 逐维度归纳时的检查表。核心:**从现有代码统计「多数派写法」,不是凭空规定。**
> 每个维度产出:规范(多数派)+ 证据引用 + ⚠️技术债(少数派)+(尽量)可校验规则。

| # | 维度 | 要归纳什么 | 怎么统计 | 可否自动校验 |
|---|---|---|---|---|
| 1 | 分层架构 | Controller/Service/Manager/Mapper 分层;谁不能调谁 | 扫调用关系 | ArchUnit ✅ |
| 2 | 命名规范 | Service/Impl、DO/DTO/VO/Query 后缀约定 | 类名后缀频率 | checkstyle ✅ |
| 3 | 包结构 | 标准包路径划分 | 包路径频率 | ArchUnit ✅ |
| 4 | DTO/VO/Entity 转换 | MapStruct vs BeanUtils | import 统计 | 部分 |
| 5 | 统一响应体 | Result\<T> 结构、错误码规范 | 找基类/枚举 | 部分 |
| 6 | 异常处理 | BizException + @RestControllerAdvice、错误码位置 | 定位 Handler | 部分 |
| 7 | 事务管理 | @Transactional 加在哪层、传播行为 | 注解位置统计 | ArchUnit 部分 |
| 8 | 日志规范 | slf4j、traceId、格式模板 | 采样日志语句 | 部分 |
| 9 | 参数校验 | @Valid + JSR-303 vs 手写 | 注解扫描 | checkstyle 部分 |
| 10 | 分页规范 | PageHelper vs MyBatis-Plus Page、出参结构 | 依赖+用法 | 难 |
| 11 | Feign 调用 | 接口定义位置、fallback、超时配置 | 扫 @FeignClient | 部分 |
| 12 | 注释与文档 | Swagger 注解规范、类头注释要求 | 采样 | checkstyle 部分 |

## 使用要点
- **多数派 = 规范**:出现频率最高的写法作为标准,附代表性引用。
- **少数派 = 技术债**:偏离处标 ⚠️,附引用,**不自动改**,交团队决定是否统一。
- **分歧维度**:若无明显多数派(如 50/50),标为「需团队拍板」,不擅自定。
- 共性抽到 `global-constitution.md`,各服务只写差异。
