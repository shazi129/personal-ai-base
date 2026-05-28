---
type: always
description: TypeScript / JavaScript 编码偏好（个人）。always 加载，写 .ts/.tsx/.js 文件时遵守。
---

# TypeScript / JavaScript 编码偏好

## TS 优先于 JS

- **新代码默认 `.ts`**，除非项目明确是 JS-only。
- **`tsconfig.json` 启用 `strict: true`**（strictNullChecks / noImplicitAny / strictFunctionTypes 全开）。
- **禁用 `any`**：用 `unknown` + type guard 替代。`any` 仅在迁移历史代码 / 第三方库无类型时临时用，**必须配 `// TODO: type` 注释**。
- **优先 `unknown` 而非 `any`** 接收外部数据：要 narrow 才能用，强制 reviewer 看一眼。

## 类型 vs 接口

- **`type` 优先于 `interface`**：除非明确需要 interface 的"声明合并"特性（库扩展场景）。
  - `type` 灵活：union / intersection / mapped type / conditional type 都行
  - `interface` 只能描述 object shape，扩展用 `extends`
- **避免类型重复**：用 `Pick<T, K>` / `Omit<T, K>` / `Partial<T>` / `Required<T>` 派生。

## Null / Undefined

- **优先 `undefined` 表示"没有"**，避免 null（除非 API 强制）。
- **可选属性 `foo?: string`** 而非 `foo: string | null`。
- **`??` 而非 `||` 做默认值**：`||` 会把 `0` / `""` / `false` 当 falsy 替换掉。

## 函数与异步

- **箭头函数优先**：除非需要 `this` 绑定 / hoisting / 类成员方法。
- **async/await 优先于裸 Promise.then 链**。
- **错误必须捕获或显式抛**：禁止 `await` 后不 try-catch 又不让上层处理。
- **Promise.all 优先于串行 await**：能并发的 IO 不要一个个 await。

## React / 前端

- **函数组件 + hooks**：禁止新增 class 组件。
- **`useState` 类型显式标注**：`useState<User | null>(null)` 而非靠推导。
- **`useEffect` deps 数组完整**：禁止用 `// eslint-disable-next-line react-hooks/exhaustive-deps`（除非有充分理由 + 注释说明）。
- **Props interface 用 `type`**：`type FooProps = { ... }`。
- **避免 `useMemo` / `useCallback` 滥用**：profiler 证明有性能问题再用。

## 数据校验

- **外部数据（API 响应 / form / localStorage）必须 schema 校验**：用 `zod` / `valibot` / `arktype`。**禁止 `as Foo`** 强转外部数据。
- **runtime 校验后才转 TS 类型**：`const user = UserSchema.parse(json)` 比 `const user = json as User` 安全 100 倍。

## 错误处理

- **不要把 try-catch 作为 control flow**：错误是错误，不是分支。
- **catch 块的 `e` 是 `unknown`**：必须 narrow（`if (e instanceof Error)`）才能读 `.message`。
- **不要静默吞错误**：`catch (e) {}` 必须配 log 或重抛。

## 工程

- **导入路径**：用项目配的 `paths` 别名（`@/utils/...`）替代 `../../../utils/...`。
- **禁用默认 export**（除非框架强制如 Next.js page）：命名 export 让 IDE rename 重构能跨文件追。
- **一个文件一个职责**：超过 200 行 / 多个无关 export，拆。

## 工具链

- **lint**：eslint + `@typescript-eslint`（`recommended-type-checked` 起步）
- **format**：prettier（与 eslint 配合用 `eslint-config-prettier`）
- **test**：vitest 优先（速度快，TS 原生），jest 仅用于 React Native 等强依赖项目
- **runtime**：node ≥ 20 / bun 都行，按项目

## 反 pattern

- 用 `Object.assign({}, ...)` 浅拷贝（用 `{...obj}` 或结构化克隆）
- `JSON.parse(JSON.stringify(x))` 深拷贝（用 `structuredClone`）
- `setTimeout(fn, 0)` 强制异步（用 `queueMicrotask` 或 `await null`）
- `==` 比较（除了 `x == null` 同时检查 null/undefined 这一个例外）
- 用 `Array.indexOf >= 0` 做存在性检查（用 `.includes()`）
- mutating array methods 在 React state 上：`arr.push(x); setArr(arr)` ❌

## 优先级

项目的 `.eslintrc` / `tsconfig.json` / `prettier.config` 比本规则优先。本规则是 fallback。
