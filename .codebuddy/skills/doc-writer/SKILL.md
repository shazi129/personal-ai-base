---
name: doc-writer
description: 写各类项目文档：README、CHANGELOG、API 文档、代码注释、架构说明。当用户说 "写 README"/"写文档"/"写注释"/"写 changelog"/"补 docstring"/"写 API doc" 时使用。覆盖：结构、风格、信息密度、示例代码、reader 视角。不要用于：决策记录（用 ADR 工具）、用户手册（需要 UX 视角）、API 自动生成（用 Sphinx/TypeDoc）。
---

# Doc Writer

## 触发场景

- 写 / 补 README.md
- 写 / 补 CHANGELOG.md
- 写函数 / 类的 docstring / 注释
- 写 API 文档
- 写架构说明 / 设计文档
- 重写已有文档（结构混乱 / 过时）

## 通用原则

### 1. 永远问"读者是谁"

| 文档类型 | 读者 | 关注点 |
|---|---|---|
| README | 第一次看这个仓库的人 | 是什么 / 怎么跑起来 / 怎么贡献 |
| API 文档 | 调用者 | 输入 / 输出 / 错误 / 边界条件 |
| 架构文档 | 维护者 / 新加入者 | 为什么这么设计 / 模块边界 / 依赖图 |
| CHANGELOG | 升级用户 | 破坏性改动 / 新功能 / 修复 |
| 代码注释 | 6 个月后的自己 / 同事 | 这段代码为什么存在（不是它做什么） |
| Commit message | git log 浏览者 | 这次改动的 why |

**写之前先确认读者**。读者不同，详略和措辞完全不同。

### 2. 信息密度第一，篇幅第二

- 一句能说清不写两句
- 没新信息的废话删（"接下来我将说明" / "众所周知"）
- 但**关键决策必须解释 why**，不只是 what

### 3. 示例代码必须能跑

文档里的代码片段必须**真的能复制粘贴跑起来**。imports / 上下文都要有。看似 trivial 的省略会让 reader 卡 30 分钟。

## README 标准结构

```markdown
# 项目名

> 一行说明：解决什么问题，给谁用。

## 这是什么 / 为什么

2-3 段。**说"解决什么问题"，不要说"我用了什么技术栈"**（技术栈放后面）。

## 快速开始

最少步骤跑起来。复制粘贴能 work。

## 主要功能

bullet list，不超过 7 条。每条一行。

## 安装

依赖、平台要求、常见安装错误。

## 使用

最常见的 3-5 个用例，每个一段 + 代码示例。

## 配置（如果有）

环境变量 / 配置文件 / 命令行参数。表格优于散文。

## 常见问题

3-5 条 FAQ。

## 贡献（如果是开源）

issue / PR / 测试 / 风格。

## License

一行说明 + 链接。
```

## CHANGELOG 标准格式

用 [Keep a Changelog](https://keepachangelog.com) 格式：

```markdown
# Changelog

## [Unreleased]

### Added
- 新功能 1

### Changed
- 改动 1

### Fixed
- 修复 1

## [1.2.0] - 2026-01-15

### Added
- 新功能...

### Changed
- ...
```

**type 优先级**：`Added` / `Changed` / `Deprecated` / `Removed` / `Fixed` / `Security`

**破坏性改动必须显著标注**：

```markdown
### Changed
- ⚠️ **BREAKING**: `parseConfig()` now returns `Result<T, E>` instead of throwing
  - migration: `try { parseConfig(x) } catch (e)` → `parseConfig(x).match({ ok, err })`
```

## 代码注释原则

### 写注释解释 why，不解释 what

```python
# ❌ 解释 what（代码自己能看懂）
# Increment counter by 1
counter += 1

# ✅ 解释 why
# Counter must be incremented before publish() to ensure
# subscribers see the new state (publish is async on next tick)
counter += 1
publish()
```

### 必须写注释的场景

- **非显然的性能优化**（"这里手动展开循环因为编译器不会 inline"）
- **绕开 bug 的 workaround**（带 issue 链接 / 日期）
- **奇怪的边界条件处理**（"当 X==0 时 Y 必须是 -1，因为下游 API 文档错了，实际接受 -1"）
- **跨函数的隐式契约**（"调用方必须先 init() 否则崩"）
- **TODO / FIXME 必须带日期 + 上下文**：`# TODO(2026-05): handle empty list when API stabilizes`

### 不要写注释的场景

- 函数名已经说清楚的功能
- "这是个 for 循环"这种废话
- 已经过期的注释（删比留更好）

## docstring 模板

### Python

```python
def transform_data(records: list[Record], strict: bool = False) -> list[Record]:
    """转换数据记录，处理缺失字段。

    Args:
        records: 输入记录列表，每条必须包含 `id` 字段。
        strict: True 时遇到缺失字段抛 ValidationError；False 时填默认值。

    Returns:
        转换后的记录列表，长度与输入相同。

    Raises:
        ValidationError: strict=True 且记录缺字段时。
        ValueError: records 为空时。

    Example:
        >>> records = [{"id": 1, "name": "a"}]
        >>> transform_data(records)
        [{"id": 1, "name": "a", "normalized_name": "A"}]
    """
```

### TypeScript

```typescript
/**
 * 转换数据记录，处理缺失字段。
 *
 * @param records - 输入记录列表，每条必须包含 `id` 字段
 * @param strict - true 时缺字段抛错；false 时填默认值
 * @returns 转换后的记录列表，长度与输入相同
 * @throws {ValidationError} strict=true 且缺字段时
 *
 * @example
 * ```ts
 * transformData([{ id: 1, name: "a" }])
 * // => [{ id: 1, name: "a", normalizedName: "A" }]
 * ```
 */
function transformData(records: Record[], strict = false): Record[] { ... }
```

### C++（含 UE5）

```cpp
/**
 * 转换数据记录，处理缺失字段。
 *
 * @param Records 输入记录列表
 * @param bStrict true 时缺字段抛错；false 时填默认值
 * @return 转换后的记录列表
 *
 * @note 调用方负责 Records 生命周期，本函数不持有引用
 */
TArray<FRecord> TransformData(const TArray<FRecord>& Records, bool bStrict = false);
```

## 架构文档结构

```markdown
# 架构：<模块名>

## 解决什么问题

为什么需要这个模块。

## 关键决策

### 决策 1: <名称>

**选项**：A / B / C
**选了**: B
**理由**: 主要 trade-off
**代价**: 接受 X 不能做（备忘）

## 模块边界

```
[输入] → [Module A] → [Module B] → [输出]
              ↓
         [副作用 / 持久化]
```

## 数据流

具体调用链：从外部入口到内部出口的一次完整流转。

## 扩展点

未来想加 X 时改哪里。
```

## 反 pattern

- README 第一句话讲技术栈而非问题（reader 还不知道为什么要看这个仓）
- 文档说"参见代码"而代码没注释（链断了）
- 用 emoji 替代标题层级（搜索不到）
- 列出所有 feature 但不说哪个最常用
- 改了功能不更 CHANGELOG
- API 文档只列签名不列错误码
- 架构图用截图（不能搜，过期没人改）

## 文档更新触发器

什么时候要写 / 改文档：

- ✅ 公共 API 签名变了 → 改 docstring + CHANGELOG
- ✅ 配置项加了 / 改了 → 改 README 配置章节
- ✅ 安装步骤变了 → 改 README 快速开始
- ✅ 引入了新概念 / 模块 → 写架构说明
- ✅ Bug fix 涉及非显然原因 → 代码里加注释 + CHANGELOG
- ❌ 实现细节优化 → 不需要文档（除非 API 变化）
- ❌ 重命名内部变量 → 不需要文档

每次改代码 commit 前问："文档会因此过期吗？" 会就一起改。
