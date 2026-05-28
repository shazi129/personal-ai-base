---
name: code-review
description: 自我 code review checklist，提交前 / PR 前 / 给同事看前对自己的代码做最后一遍检查。当用户说 "review 一下"/"检查一下"/"准备提交"/"PR 前看下"/"code review" 时使用。覆盖：正确性、安全、性能、可读性、测试、文档六大维度。不要用于：架构 review（更高维度，用 RFC 流程）、UI/UX review（需要设计师视角）。
---

# Code Review

## 触发场景

- 即将 commit / push / 开 PR
- 用户主动说"review 一下我刚才的改动"
- agent 自己写完一段实质代码（≥30 行）后主动跑

## 六大维度 Checklist

按顺序过：先正确性，最后才是风格。前面通过才看后面。

### 维度 1: 正确性（最高优先级）

- [ ] **业务逻辑确实做了用户要求的事**？复读一下 user query，对照改动看 intent 是否对齐。
- [ ] **边界条件**：空输入 / 单元素 / 极大值 / null/undefined / 0 / 负数 / 重复元素？
- [ ] **错误路径**：异常 / 网络失败 / 超时 / 文件不存在？是抛、吞、还是显式处理？
- [ ] **并发**：多线程 / async 共享状态？race condition？锁的粒度对吗？
- [ ] **资源释放**：文件 / 连接 / 锁 / 订阅 / event listener / 定时器，配对的 close/unsubscribe 在哪？
- [ ] **状态一致性**：跨多个改动是否原子？失败回滚到哪？
- [ ] **类型正确**：TS 没用 `any` / Python 没漏 type hint / C++ 没隐式转换丢精度

### 维度 2: 安全

- [ ] **用户输入不直接拼 SQL / shell / HTML / regex**：参数化查询、转义、白名单校验
- [ ] **secret 没硬编码**：API key / password / token 走 env / secret manager
- [ ] **日志没记敏感信息**：密码、token、手机号、身份证
- [ ] **权限检查在服务端**（不能只靠前端隐藏按钮）
- [ ] **依赖没引入已知漏洞**：新加的包查一眼 advisory
- [ ] **反序列化外部数据走 schema 校验**（pydantic / zod / JSON Schema），不直接 `as Foo` / `cast`
- [ ] **CSRF / SSRF / 路径穿越**：URL / 文件路径来自用户输入要校验

### 维度 3: 性能

- [ ] **算法复杂度**：循环嵌套有没有 O(N²) 该 O(N) 的地方？
- [ ] **数据库**：N+1 query？缺索引？事务范围过大？
- [ ] **网络**：能并发的 IO 是否并发？请求是否合并？缓存策略？
- [ ] **内存**：大列表全加载 vs streaming？无界缓存导致 leak？
- [ ] **热路径**：循环里别每次构造 regex / 每次 string format / 每次 GetComponent
- [ ] **不要过早优化**：上面问题没出现就别加复杂的 cache / pool / 异步队列

### 维度 4: 可读性

- [ ] **函数职责单一**：一个函数做一件事；超过 50 行 / 嵌套 > 3 层考虑拆
- [ ] **命名表达意图**：`processData` ❌ → `normalizeUserInput` ✅
- [ ] **魔法数字 / 字符串提取常量**：`if (status == 7)` ❌ → `if (status == ORDER_STATUS_PAID)` ✅
- [ ] **注释解释 why 不解释 what**：代码自己能看懂的别加注释
- [ ] **早返回**：扁平 `if early return` 优于深层嵌套
- [ ] **删了死代码 / 注释掉的代码**：git log 里有，不用留在源码

### 维度 5: 测试

- [ ] **新增逻辑有单元测试**？（业务逻辑必须；纯 UI / 配置可商量）
- [ ] **bug fix 配回归测试**：先写能复现 bug 的测试再改
- [ ] **测试覆盖 happy path + 至少 1 个 error path**
- [ ] **测试名描述行为**：`test_login_with_expired_token_returns_401` 而非 `test_1`
- [ ] **测试不依赖运行顺序 / 共享状态**：每个测试自己 setup/teardown
- [ ] **不 mock 一切**：mock 真正的外部边界（HTTP、DB），不要 mock 自己写的 helper

### 维度 6: 文档与上下文

- [ ] **公共 API 改了 → docstring 改了**？
- [ ] **配置项加了 → README / 配置文档加了**？
- [ ] **CHANGELOG 加一行**？（如果项目用 changelog）
- [ ] **PR description / commit message 说清楚 why**？
- [ ] **TODO / FIXME 带日期 + 上下文**：`# TODO(2026-06): switch to streaming when API supports it`

## Review 输出格式

如果发现问题，按"严重度"分组报告：

```markdown
## Review 结果：<文件路径>

### 🔴 必改（正确性 / 安全）
- [行号] 描述：xxx
  - 原因：xxx
  - 建议：xxx

### 🟡 应改（性能 / 可读性）
- ...

### 🟢 可选（风格 / 微优化）
- ...

### ✅ 已 OK 的点（如果想强调）
- ...
```

**不要把所有问题混在一起**——必改和"加个空行"放一起，reviewer 没法快速决策。

## Review 时的常见盲点

agent 容易漏的点（自己 review 时刻意问自己）：

1. **改动是否破坏了别处的调用方**？grep 一下被改函数的引用。
2. **新增依赖是否真的需要**？能否用标准库 / 已有依赖代替？
3. **改动是否需要数据迁移**？schema 变了老数据怎么办？
4. **回滚预案**：如果上线发现问题，怎么 revert？feature flag 还是直接 rollback？
5. **测试在本地真的跑过了吗**？还是只看代码觉得"应该过"？

## 反 pattern（review 时也要标记）

agent 自己写代码时容易引入的：

- 新增 helper 函数但只用一次
- 提前抽象（"未来可能要 X" 但 X 没需求）
- catch all 异常然后 log 完继续跑
- 把同步代码包成 async 但里面没 IO
- 用 dict / map 表示固定 schema 数据
- 函数参数 > 5 个（应该用 struct / dataclass）
- 改了 A 顺手 refactor B（PR 范围爆炸）

## 优先级判断

- 必改：上线会引发线上问题（数据丢失 / 安全漏洞 / 崩溃 / 业务逻辑错）
- 应改：维护期会拖慢人（可读性差 / 缺测试 / 性能隐患）
- 可选：风格 / 微优化 / nice-to-have

**用户决定哪些必改、哪些应改、哪些算可选**。agent 提建议，不强制。
