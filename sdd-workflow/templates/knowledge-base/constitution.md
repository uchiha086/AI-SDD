# 代码风格宪法:<service-name>

> 产出 skill:`skills/01-extract-style.md` · 从现有代码**归纳**多数派写法,非主观规定
> 放置位置:本服务仓库 `CLAUDE.md`(供代码生成自动加载)
> 全公司共性见 `global-constitution.md`,本文件只写差异

对每个维度:**规范(多数派)** + **证据引用** + **⚠️ 技术债(少数派偏离)**。维度全集见 `checklists/constitution-dimensions.md`。

---

## 1. 分层架构
- **规范**:Controller → Service → Manager → Mapper;Controller 禁止直接依赖 Mapper。
- **证据**:`OrderController.java:20`(仅依赖 Service)
- **可校验**:ArchUnit 规则 `controller 不得 access mapper`
- ⚠️ 技术债:<偏离处> ← 引用

## 2. 命名规范
- **规范**:接口 `XxxService` + 实现 `XxxServiceImpl`;DO/DTO/VO/Query 后缀约定。
- **证据**:<引用>
- ⚠️ 技术债:<...>

## 3. 包结构
- **规范**:`com.company.order.{controller,service,manager,dao,domain,dto,config}`
- **证据**:<引用>

## 4. DTO/VO/Entity 转换
- **规范**:<MapStruct / BeanUtils.copyProperties>
- **证据**:<引用>

## 5. 统一响应体
- **规范**:`Result<T>` 包装;错误码枚举位于 `<位置>`
- **证据**:<引用>

## 6. 异常处理
- **规范**:业务异常 `BizException` + 全局 `@RestControllerAdvice`
- **证据**:<引用>

## 7. 事务管理
- **规范**:`@Transactional` 加在 Service 层;传播行为 <约定>
- **证据**:<引用>

## 8. 日志规范
- **规范**:slf4j;关键链路带 traceId;格式 <模板>
- **证据**:<引用>

## 9. 参数校验
- **规范**:`@Valid` + JSR-303
- **证据**:<引用>

## 10. 分页规范
- **规范**:<PageHelper / MyBatis-Plus Page>;出参结构 <...>
- **证据**:<引用>

## 11. Feign 调用
- **规范**:接口定义位置 <独立 api 模块?>;fallback 约定;超时配置
- **证据**:<引用>

## 12. 注释与文档
- **规范**:Swagger 注解规范;类头注释要求
- **证据**:<引用>

---

## 需团队拍板统一的分歧维度
- <维度>:存在 A/B 两种写法,占比 <x/y>,建议统一为 <A>。
