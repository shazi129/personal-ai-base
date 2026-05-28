---
name: svg-icon-gen
description: 用 SVG 程序化生成 2D 图标（line icon / filled icon / 简单图形）。当用户说 "生成图标"/"画一个 icon"/"做个 SVG"/"need an icon for X" 时使用。覆盖：viewBox 规范、stroke vs fill、单色/多色策略、命名规范、可访问性、批量生成。不要用于：复杂插画（用 Figma / Illustrator）、栅格图（PNG/JPG，用图像生成 API）、动画（需要专门工具链）。
---

# SVG Icon Generation

## 触发场景

- 用户要一个 icon（搜索 / 关闭 / 用户 / 设置 / 自定义概念图标）
- 项目缺图标想程序化生成而非下载素材
- 批量生成同一组风格统一的图标

## 输出形态

通常是：

1. **单文件 .svg**：直接写到磁盘
2. **嵌入代码**：JSX / Vue template / HTML inline（按用户需求）

默认产出独立 `.svg` 文件，除非用户明说要嵌入。

## SVG 标准模板

```svg
<svg
  xmlns="http://www.w3.org/2000/svg"
  viewBox="0 0 24 24"
  width="24"
  height="24"
  fill="none"
  stroke="currentColor"
  stroke-width="2"
  stroke-linecap="round"
  stroke-linejoin="round"
  aria-hidden="true"
>
  <!-- 图形内容 -->
</svg>
```

### 关键属性解释

| 属性 | 推荐值 | 原因 |
|---|---|---|
| `viewBox` | `0 0 24 24` | 跟 Heroicons / Tabler 等主流库对齐，缩放无损 |
| `width/height` | 不写 / 写默认值 | 让使用方靠 CSS 控制大小，更灵活 |
| `fill="currentColor"` 或 `stroke="currentColor"` | currentColor | 跟 CSS `color` 联动，主题切换无需改 svg |
| `stroke-width` | 2（24x24） / 1.5（20x20） | 视觉饱满又不过粗 |
| `stroke-linecap` | round | 端点圆润，现代风格 |
| `stroke-linejoin` | round | 拐角圆润 |
| `aria-hidden="true"` | 装饰性 icon 用 | 屏幕阅读器跳过 |
| `role="img"` + `<title>` | 语义化 icon 用 | 对无障碍友好 |

### viewBox 选择

- **`0 0 24 24`**：通用 UI icon（Heroicons / Tabler / Lucide 风格）
- **`0 0 20 20`**：紧凑场景（密集表格 / 工具栏）
- **`0 0 16 16`**：极小场景（GitHub Octicon 风格）
- **`0 0 48 48`** / 更大：复杂插画 icon

## 两大风格选型

### Line（线条）icon

- 用 `stroke`，不填充：`fill="none" stroke="currentColor"`
- 现代、轻量、好缩放
- 适合工具栏、菜单、列表项

### Filled（填充）icon

- 用 `fill`，不描边：`fill="currentColor" stroke="none"`
- 醒目、有重量感
- 适合按钮内、强调状态、selected 态

**一套 icon 风格统一**：项目里要么全 line 要么全 filled，不混。如果 user 要"已激活"状态用 filled、未激活用 line，也行，但成对出现。

## 设计原则

### 1. 视觉对齐

- **图形居中于 viewBox**：检查 bounding box 在 (4,4)~(20,20) 之间留出 margin
- **stroke 方向一致**：连续路径用一条 `<path>`，避免接缝
- **关键点对齐到整数 / 半整数**：`12.5` 而非 `12.4837`，渲染清晰

### 2. 简洁度

- **元素数量 ≤ 5 个 path/shape**：超过 5 个说明图标太复杂
- **不要细节装饰**：眼睛、纹理、阴影都省（24x24 看不见）
- **去掉冗余 group**：`<g>` 嵌套只在真的有共同 transform 时用

### 3. 可访问性

- **装饰性**：`aria-hidden="true"`
- **语义性**（用作按钮、含义独立）：`role="img"` + `<title>` + 可选 `<desc>`

```svg
<svg ... role="img" aria-labelledby="searchTitle">
  <title id="searchTitle">Search</title>
  <path .../>
</svg>
```

## 命名规范

### 文件名

- **kebab-case**：`user-circle.svg` / `arrow-up-right.svg`
- **动作词在前，对象在后**：`add-user.svg` 而非 `user-add.svg`（取决于团队约定，保持一致）
- **变体后缀**：`user.svg` / `user-filled.svg` / `user-outline.svg`
- **避免缩写**：`magnifying-glass.svg` 而非 `mg.svg`

### 嵌入代码（React 等）

- **PascalCase + Icon 后缀**：`SearchIcon` / `UserCircleIcon`
- **作为命名 export**：`export const SearchIcon = (...) => <svg>...</svg>`

## 常见图形示例

### 圆

```svg
<circle cx="12" cy="12" r="9" />
```

### 圆角矩形

```svg
<rect x="3" y="3" width="18" height="18" rx="3" />
```

### 直线

```svg
<line x1="3" y1="12" x2="21" y2="12" />
```

### 折线（path）

```svg
<path d="M5 12 L10 17 L19 8" />
<!-- M=moveto L=lineto，对勾形 -->
```

### 箭头

```svg
<!-- 右箭头 -->
<path d="M5 12 H19 M13 6 L19 12 L13 18" />
```

### 加号

```svg
<path d="M12 5 V19 M5 12 H19" />
```

## 常见 icon 速查（24x24 viewBox）

| icon | path d 起点 |
|---|---|
| 关闭 X | `M6 6 L18 18 M6 18 L18 6` |
| 对勾 | `M5 12 L10 17 L19 8` |
| 加号 | `M12 5 V19 M5 12 H19` |
| 减号 | `M5 12 H19` |
| 上箭头 | `M12 19 V5 M6 11 L12 5 L18 11` |
| 下箭头 | `M12 5 V19 M6 13 L12 19 L18 13` |
| 左箭头 | `M19 12 H5 M11 6 L5 12 L11 18` |
| 右箭头 | `M5 12 H19 M13 6 L19 12 L13 18` |
| 菜单（汉堡） | `M4 6 H20 M4 12 H20 M4 18 H20` |
| 搜索 | `<circle cx="11" cy="11" r="6"/><path d="M21 21 L16 16"/>` |
| 用户头像 | `<circle cx="12" cy="8" r="4"/><path d="M4 21 C4 16, 8 14, 12 14 C16 14, 20 16, 20 21"/>` |
| 设置（齿轮） | 见下方完整模板 |

### 齿轮完整模板

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"
     fill="none" stroke="currentColor" stroke-width="2"
     stroke-linecap="round" stroke-linejoin="round">
  <circle cx="12" cy="12" r="3"/>
  <path d="M12 2 L12 5 M12 19 L12 22 M2 12 L5 12 M19 12 L22 12
           M4.93 4.93 L7.05 7.05 M16.95 16.95 L19.07 19.07
           M4.93 19.07 L7.05 16.95 M16.95 7.05 L19.07 4.93"/>
</svg>
```

## 批量生成工作流

### 场景：一组主题 icon（10+ 个）

1. **先确定一致性约束**：
   - viewBox 相同
   - stroke-width 相同
   - 风格一致（全 line 或全 filled）
   - 命名 convention 一致

2. **每个 icon 单独 .svg 文件**：方便单独引用和按需打包。

3. **生成索引文件**（可选）：
   ```ts
   // icons/index.ts
   export { default as SearchIcon } from './search.svg';
   export { default as UserIcon } from './user.svg';
   ```

4. **可选：Sprite 合并**：高频 icon 合成一个 `<svg><symbol>` 集合。

## 集成代码示例

### React + Vite

```tsx
// vite-env.d.ts 配置 svg as React component（用 vite-plugin-svgr）
import SearchIcon from './icons/search.svg?react';

<SearchIcon className="w-5 h-5 text-blue-500" />
```

### Next.js + Tailwind

```tsx
import Image from 'next/image';
<Image src="/icons/search.svg" width={20} height={20} alt="Search" />
// 或者直接 inline 成 React 组件以支持 currentColor
```

### Vue 3

```vue
<template>
  <SearchIcon class="w-5 h-5 text-gray-500" />
</template>
<script setup>
import SearchIcon from '~/icons/search.svg';
</script>
```

## 反 pattern

- viewBox 写成 `0 0 100 100` 但 path 数据基于 24x24（图整个偏移）
- 用绝对像素 `width="20px"` 而不让 CSS 控制
- 把 `fill="#333333"` 写死（不能跟主题切换）
- `<path d="...">` 数据里有过多小数位（影响文件大小和清晰度）
- 多个 `<path>` 描述本可以是单条路径的图形（接缝可见）
- 复杂阴影 / 渐变（用 PNG 更合适）
- 把 SVG 当栅格图存（XML 是文本，跟 PNG 大小要 fair 比较）

## 输出 checklist

生成 SVG 后自检：

- [ ] viewBox 标准（0 0 24 24 或类似）
- [ ] 用 `currentColor` 而非硬编码颜色
- [ ] 居中、对齐、视觉重量平衡
- [ ] aria-hidden 或 role+title 二选一
- [ ] 文件名 kebab-case
- [ ] 同组 icon 风格统一
- [ ] 复制到 [SVGOMG](https://jakearchibald.github.io/svgomg/) 或跑 `svgo` 优化（可选）
