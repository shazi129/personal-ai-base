# Exporters

跨 agent 转换脚本。当前为占位，按需添加。

## 计划支持

| 目标 | 脚本 | 状态 |
|---|---|---|
| Cursor | `to-cursor.ps1`：rules `.md` → `.mdc`，更新 frontmatter | 待实现 |
| Claude Code | `to-claude-code.ps1`：skills 软链 / copy 到 `~/.claude/skills/`；rules 合到 `CLAUDE.md` | 待实现 |
| AGENTS.md | `to-agents-md.ps1`：把 rules 关键摘要合并到工程根 `AGENTS.md` | 待实现 |

## 参考转换规则

### CodeBuddy `.md` → Cursor `.mdc`

frontmatter 字段映射：

| CodeBuddy | Cursor |
|---|---|
| `type: always` | `alwaysApply: true` |
| `type: manual` | `alwaysApply: false`（依赖 `description` 让 agent 决定） |
| `description` | `description`（保留） |
| 无 | `globs`（手动按 rule 内容补） |

文件名加 `.mdc` 后缀，正文不动。

### CodeBuddy SKILL.md → Claude Code SKILL.md

**完全相同**，直接 copy 即可。两家都是 Anthropic 标准。

### Rules → CLAUDE.md（单文件聚合）

Claude Code 当前以单文件 `CLAUDE.md` 为主。需要把 rules 目录下所有 always 文件按某种顺序拼接到一份 `CLAUDE.md`。

实现思路（伪代码）：

```powershell
$rules = Get-ChildItem ~/personal-ai-base/.codebuddy/rules/*.md | Sort-Object Name
$out = @("# 个人通用规则", "")
foreach ($r in $rules) {
    $content = (Get-Content $r -Raw) -replace '(?ms)^---.*?---\s*', ''
    $out += "## $($r.BaseName)`n$content`n"
}
$out -join "`n" | Out-File ~/.claude/CLAUDE.md -Encoding utf8
```

## 触发实现的时机

等你真的切到对应 agent 再写。现在写了也是猜，没法验证。
