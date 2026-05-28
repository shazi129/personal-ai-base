---
type: always
description: Python 编码偏好（个人）。always 加载，写 .py 文件时遵守。
---

# Python 编码偏好

## 类型与风格

- **强制 type hints**：函数签名、类成员、模块级变量都标类型。返回类型即使是 `None` 也写出来。
- **优先 `pathlib.Path`，禁用 `os.path` 字符串拼接**：路径操作一律用 `Path / "xxx"`，跨平台稳。
- **优先 `dataclass` / `pydantic` 而非裸 dict**：数据结构有名字，type checker 看得见。结构稳定用 `@dataclass(frozen=True, slots=True)`；需校验/序列化用 `pydantic.BaseModel`。
- **`f-string` 是默认拼字符串方式**：禁用 `%` 和 `.format()`（除非 i18n / 模板化场景）。
- **避免 `from xxx import *`**：显式 import，让 reader 知道 symbol 来源。

## 错误处理

- **`except Exception:` 必须配 `logger.exception(...)`**：禁止裸 `except:` 和 `except: pass`。如果真的要吞，用 `contextlib.suppress(SpecificError)` 表达"我故意吞这个特定异常"。
- **不抛 `Exception` 基类**：自定义异常继承一个项目级 base（如 `class AppError(Exception): ...`），让调用方能精确 catch。
- **错误信息带上下文**：`raise ValueError(f"invalid config: key={key}, value={value!r}")`，不要只 `raise ValueError("invalid")`。

## 异步

- **不混用 `asyncio` 和阻塞调用**：要么全 async，要么 `asyncio.to_thread(blocking_fn)` 显式包装。
- **`async def` 必须 `await`**：发现 `async def` 函数体里没 `await` 关键字时，问一下"为什么是 async"，多数情况应该是 sync。
- **`asyncio.gather` 优先于裸 `await` 串行**：能并发的 IO 必须并发。

## 测试

- **pytest 优先于 unittest**：fixture / parametrize / 裸 `assert` 简洁。
- **每个 bug fix 配一个回归测试**：先写能复现 bug 的测试（红），再修代码让它绿。
- **测试函数名描述行为**：`test_user_login_with_expired_token_returns_401` 而非 `test_login_1`。

## 工具链

- **format**：black（line-length=100）
- **lint**：ruff（启用 `E,F,W,I,B,UP,SIM,RUF` 规则集起步）
- **type check**：mypy 或 pyright（`strict` 模式起步，逐步放宽）
- **依赖管理**：uv 或 poetry，禁用裸 `pip install` 进 requirements.txt（除非临时实验）

## 反 pattern（agent 不要这么写）

- 用 `dict` 表示固定结构数据（应该 dataclass）
- 在 module top-level 跑副作用代码（IO / 网络 / 配置加载）
- catch `Exception` 之后什么都不做
- 用 `eval` / `exec` 处理用户输入
- 多线程改全局可变状态而不加锁
- 用 mutable 默认参数：`def f(x=[]):` ❌ → `def f(x: list | None = None):` ✅

## 优先级

如果项目有自己的 `.python-version` / `pyproject.toml` / `ruff.toml` 偏好与本规则冲突，**项目配置优先**。本规则是 fallback 默认值。
