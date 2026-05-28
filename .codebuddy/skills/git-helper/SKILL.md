---
name: git-helper
description: 通用 git 工作流辅助。当用户说 "提交"/"commit"/"push"/"merge"/"rebase"/"解冲突"/"撤销"/"创建分支"/"git ..." 等 git 操作时使用。覆盖：commit message 规范、分支策略、冲突解决、危险操作防护、常见救命场景。不要用于：UE 资产 .uasset 冲突（需要专门工具）、git LFS / submodule 复杂场景（先问用户）。
---

# Git Helper

## 触发场景

- 用户要 commit / push / pull / merge / rebase
- 解决冲突
- 撤销操作（reset / revert / restore）
- 分支管理
- 询问 git 历史 / blame

## 通用原则

1. **任何破坏性操作（reset --hard / push --force / branch -D / clean -fdx）执行前必须明示后果并等用户确认**。一句话提示不够，要列出"会丢失什么"。
2. **commit message 用 Conventional Commits**：`type(scope): subject`，type ∈ `feat/fix/refactor/docs/test/chore/perf/style`。subject 用现在时祈使句（"add X" 而非 "added X"）。
3. **commit 单元小而内聚**：一次 commit 解决一件事；混合改动用 `git add -p` 拆。
4. **push 前先 pull --rebase**：避免 merge commit 污染线性历史。
5. **本地分支命名**：`feature/xxx` / `fix/xxx` / `refactor/xxx` / `chore/xxx`，禁用 `tmp` / `test` / `wip` 这类无信息名。

## 标准工作流

### 完整提交流程

```bash
# 1. 看现状
git status
git diff

# 2. 拉最新
git fetch
git pull --rebase

# 3. 暂存
git add <specific-files>      # 不要无脑 git add . 除非你看过 status
# 或者：交互式
git add -p

# 4. 提交
git commit -m "feat(auth): support oauth2 login"

# 5. 推送
git push
```

### 第一次推新分支

```bash
git push -u origin <branch>   # -u 设上游，后续直接 git push
```

## 解冲突 SOP

1. `git status` 看哪些文件冲突
2. 文件里搜 `<<<<<<<`，逐个解
3. 解完 `git add <file>`
4. 全部解完：
   - rebase 中：`git rebase --continue`
   - merge 中：`git commit`（会用预填的 merge commit message）
5. 中途想放弃：
   - rebase：`git rebase --abort`
   - merge：`git merge --abort`

## 撤销场景

| 想做什么 | 命令 | 危险等级 |
|---|---|---|
| 撤销最后一个 commit，保留改动 | `git reset --soft HEAD~1` | 安全 |
| 撤销最后一个 commit，丢弃改动 | `git reset --hard HEAD~1` | ⚠️ 不可逆 |
| 修改最后一个 commit message | `git commit --amend` | 安全（除非已 push） |
| 加文件到最后一个 commit | `git add <file> && git commit --amend --no-edit` | 安全（除非已 push） |
| 撤销已 push 的 commit | `git revert <hash>` ✅ 推荐 | 安全 |
| 强推覆盖远端 | `git push --force-with-lease` | ⚠️ 团队协作禁用，个人分支可 |
| 单文件回滚到某 commit 版本 | `git checkout <hash> -- <file>` | 安全（改动会进 working tree） |
| 丢弃所有未提交改动 | `git restore .` 或 `git reset --hard` | ⚠️ 不可逆 |
| 找回"以为丢了"的 commit | `git reflog` | 救命 |

## 危险操作清单（执行前必须二次确认）

- `git reset --hard`（丢工作树）
- `git push --force` / `git push -f`（覆盖远端历史）
- `git clean -fdx`（删未追踪文件，包括 .gitignore 里的）
- `git branch -D <branch>`（强删未合并分支）
- `git filter-branch` / `git filter-repo`（重写历史）
- 在 `main` / `master` 上做的任何 reset / rebase

执行前问用户："你确定要 X 吗？这会 Y。"

## 常见救命场景

### "我刚才 reset --hard 了，能找回来吗？"

```bash
git reflog                    # 找到 reset 之前的 hash
git reset --hard <hash>       # 回到那个状态
```

### "我 commit 了不该提的文件"

```bash
git rm --cached <file>        # 从 git 移除但保留本地
echo "<file>" >> .gitignore
git commit --amend            # 如果最近一次 commit 还没 push
# 已 push 的话用 git revert，或者重写历史（危险）
```

### "我在错的分支改了代码"

```bash
git stash                     # 暂存当前改动
git checkout <correct-branch>
git stash pop                 # 恢复改动到正确分支
```

### "我想看某行代码什么时候被谁改的"

```bash
git blame <file>              # 看每行的最后修改人
git log -p -- <file>          # 看文件所有历史
git log -S "some-text" -- <file>   # 找引入/删除某段代码的 commit
```

## commit message 模板

```
<type>(<scope>): <subject 50 字内>

<body 可选，72 字换行，解释 why 而非 what>

<footer 可选>
- Closes #123
- BREAKING CHANGE: <说明>
```

例：

```
fix(auth): handle expired token in refresh flow

Previously the refresh handler treated expired tokens as
network errors, causing infinite retry. Now we detect 401
and redirect to login.

Closes #456
```

## 不该做的事

- 一个 commit 改 N 个无关功能（拆）
- commit message 写 "update" / "fix bug" / "wip"（说清楚）
- 强推共享分支
- 不看 `git diff` 就 `git add .`
- 用 git 存大二进制文件（用 LFS 或对象存储）
- 在公共仓暴露 secret（用 BFG / filter-repo 清，并 rotate secret）
