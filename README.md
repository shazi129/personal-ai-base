# personal-ai-base

> 个人 AI 基建包：rules / skills / MCP 配置，一键安装到任意一台机器，跨工程通用。

## 这是什么

把你常用的 AI agent 配置（行为偏好、可复用 SOP、MCP 服务）打包到一个 git 仓库，跨机器同步、跨工程通用。

**当前形态**：以 CodeBuddy 为主体。仓里的 `.codebuddy/` 是源；运行时通过 `install.ps1` 复制到 `~/.codebuddy/`（用户级全局，自动对所有工程生效）。

设计原则：

- **零工程侵入**：你新开任何工程，不需要 copy 任何东西，CodeBuddy 自动从 `~/.codebuddy/` 读
- **跨机器同步**：`git pull` + 重跑 `install.ps1` 即可
- **仓库本身是测试床**：用 CodeBuddy 直接打开本仓，仓里的 `.codebuddy/` 会作为项目级配置加载，方便实时调试 rules / skills
- **跨 agent 友好**：未来想切到 Claude Code / Cursor，提供 `exporters/` 转换脚本（待实现）

## 两个 `.codebuddy/` 别搞混

| 位置 | 性质 | 干什么 |
|---|---|---|
| **仓里 `<repo>/.codebuddy/`** | git 受控的源文件 | 你编辑这里。CodeBuddy 在本仓打开时也会读它（项目级配置） |
| **`~/.codebuddy/`**（家目录下） | 由 `install.ps1` 复制产出 | CodeBuddy 在**任何工程**打开时都会读它（用户级全局配置） |

两者**内容几乎相同**，但用途不同：仓里的是"管理 + 测试"，家目录的是"全局生效"。

## 目录结构

```
personal-ai-base/                  <- 用 CodeBuddy 直接打开本仓即可作"测试工程"
├── README.md                      <- 本文
├── install.ps1                    <- 一键安装到 ~/.codebuddy/（Windows）
├── update.ps1                     <- 反向同步：把 ~/.codebuddy/ 改动拉回仓库
├── .codebuddy/                    <- 仓内源（同时是本仓的项目级配置）
│   ├── rules/                     <- 项目无关的行为偏好
│   ├── skills/                    <- 可复用 SOP
│   └── .mcp.json                  <- 个人常用 MCP 配置
├── templates/                     <- 给"新工程"用的 AGENTS.md 模板（可选）
│   └── AGENTS.md.minimal
└── exporters/                     <- 跨 agent 转换脚本（占位，未来扩展）
    └── README.md
```

## 安装

### 首次安装

```powershell
git clone <你的仓库地址> ~/personal-ai-base
cd ~/personal-ai-base
.\install.ps1 -DryRun           # 先看会装什么
.\install.ps1                   # 实跑
```

`install.ps1` 行为：

1. 检测 `~/.codebuddy/` 是否存在，不存在就建
2. **合并模式**：已有文件不动，仓里新增的添加进去
3. 复制 `<repo>/.codebuddy/rules/*` → `~/.codebuddy/rules/`
4. 复制 `<repo>/.codebuddy/skills/*` → `~/.codebuddy/skills/`
5. 复制 `<repo>/.codebuddy/.mcp.json` → `~/.codebuddy/.mcp.json`（已存在则跳过）
6. 输出 added/skipped 清单
7. 用 `-Force` 可覆盖已存在文件（谨慎）

### 跨机器更新

```powershell
cd ~/personal-ai-base
git pull
.\install.ps1                   # 合并新增的部分
.\install.ps1 -Force            # 如果想用仓里的版本完全覆盖本地
```

### 反向同步（你直接改了 ~/.codebuddy/，想推回仓）

```powershell
cd ~/personal-ai-base
.\update.ps1 -DryRun            # 先看哪些会变
.\update.ps1                    # 实跑
git diff
git commit -am "update: <说明>"
git push
```

`update.ps1` 只更新仓里**已有**的文件。如果你在 `~/.codebuddy/` 里**新增**了文件想推回仓，需要手动 `cp` 到仓里 `.codebuddy/` 下再 `git add`。

## 在本仓做测试

直接在 CodeBuddy 里打开 `personal-ai-base/`，仓内的 `.codebuddy/rules/` `.codebuddy/skills/` 会作为**项目级配置**自动加载。改完起新会话验证，无需先 `install.ps1`。

验证 OK 后，跑 `install.ps1` 推到 `~/.codebuddy/` 让所有工程吃到。

> ⚠️ **本仓作测试工程时不加载 MCP**。CodeBuddy 项目级 MCP 要求文件放在仓根 `<repo>/.mcp.json`，而本仓 MCP 配置只放在 `<repo>/.codebuddy/.mcp.json`（作为"安装到 `~/.codebuddy/.mcp.json` 的源"），不重复一份在仓根，避免漂移。
>
> **测试 MCP 的方式**：跑一次 `.\install.ps1`，让 `~/.codebuddy/.mcp.json` 生效，然后在任意工程（包括本仓）打开 CodeBuddy 都能用到全局 MCP。

## Rules 当前清单

`<repo>/.codebuddy/rules/` 目录下，仅技术偏好类（你写代码时希望 AI 遵守的代码风格 / 工具偏好）。

| 文件 | 适用语言 | 加载方式 |
|---|---|---|
| `python-preferences.md` | Python | always |
| `cpp-preferences.md` | C++（含 UE5） | always |
| `typescript-preferences.md` | TypeScript / JavaScript | always |

## Skills 当前清单

`<repo>/.codebuddy/skills/` 目录下，每个 skill 一个独立子目录，含 `SKILL.md`：

| Skill | 用途 |
|---|---|
| `git-helper/` | 常用 git 工作流（commit / 分支 / 解冲突 / 危险操作防护） |
| `doc-writer/` | 写 README / changelog / 注释 / API 文档 |
| `code-review/` | 自我 code review checklist |
| `svg-icon-gen/` | 用 SVG 程序化生成 2D 图标 |
| `pdf-toolkit/` | PDF 解析 / 生成 / 操作（pymupdf / weasyprint / pdftk） |

## MCP 当前清单

`<repo>/.codebuddy/.mcp.json`：

| Server | 用途 |
|---|---|
| `git` | 让 agent 直接读 / 操作 git 仓 |

## 维护守则

- **改 rules 或 skills**：直接改 `<repo>/.codebuddy/` 下的文件，仓里直接测试 → 提交 → 其他机器 `git pull && install.ps1`
- **不要直接编辑 `~/.codebuddy/` 后忘记同步**：用 `update.ps1` 把改动拉回仓再 commit
- **`install.ps1` 默认合并**：不会覆盖你 `~/.codebuddy/` 里已有的文件；要替换用 `-Force`
- **`.gitignore`**：仓内 `.codebuddy/` 必须**入 git**（这是源），不要放 `.gitignore`
