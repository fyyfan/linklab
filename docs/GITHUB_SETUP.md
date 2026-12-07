# GitHub 仓库创建与推送指南

> 说明：当前环境没有你的 GitHub 登录凭据，也没有你的手机/邮箱验证权限，因此无法替你注册 GitHub 账号或在你名下创建远程仓库。本目录已经初始化为本地 Git 仓库并完成分主题提交，你只需要用自己的账号创建空仓库并推送。

## 1. 先确定两个信息

1. **GitHub 用户名**：例如 `yangfan`。
2. **GitHub 账号邮箱**：建议使用 GitHub 账号的 `noreply` 邮箱，格式为：

```text
<GitHub数字ID>+<用户名>@users.noreply.github.com
```

在 GitHub → `Settings → Emails` 中可以查到。用它提交，GitHub 才会把 commit 计入你的贡献图。

## 2. 注册 / 登录

- 如果还没有账号：打开 <https://github.com/signup>，用本人邮箱注册，完成邮箱验证。
- 如果已有账号：直接登录。

> 期末提交必须填写**本人账号**，不要使用他人账号或组织账号。

## 3. 创建远程仓库

### 方式 A：网页创建（推荐，最直观）

1. 打开 <https://github.com/new>；
2. Repository name 填 `linklab`（或 `HarmonyOS-LinkLab`）；
3. 选择 `Public`（老师需要能访问；若选 Private，必须给老师添加访问权限）；
4. **不要**勾选 `Add a README file`、`.gitignore`、`license`，保持空仓库；
5. 点击 `Create repository`；
6. 复制页面上的仓库地址，例如：

```text
https://github.com/<你的用户名>/linklab.git
```

### 方式 B：GitHub CLI

安装 GitHub CLI 后：

```powershell
gh auth login
gh repo create linklab --public --source . --remote origin --push
```

## 4. 配置本地作者信息

在 `LinkLab` 根目录执行（把示例换成你的信息）：

```powershell
git config user.name "杨帆"
git config user.email "<你的GitHub noreply 邮箱>"
```

如果之前的本地提交使用了占位邮箱，建议在首次推送前统一改写作者：

```powershell
git rebase -i --root
# 把每条 pick 改成 edit，逐条执行：
git commit --amend --author="杨帆 <你的GitHub noreply 邮箱>" --no-edit
git rebase --continue
```

或者直接重新初始化仓库并按 `docs/COMMIT_PLAN.md` 重新提交。

## 5. 关联远程仓库并推送

```powershell
git remote add origin https://github.com/<你的用户名>/linklab.git
git branch -M main
git push -u origin main
```

如果已经存在 `origin`：

```powershell
git remote set-url origin https://github.com/<你的用户名>/linklab.git
git push -u origin main
```

首次 push 会弹出浏览器登录，按提示授权即可。也可以使用 Personal Access Token 作为密码。

## 6. 推送后核对

```powershell
git log --oneline --decorate -10
git remote -v
```

打开仓库网页，确认：

- 能看到 `README.md`、`entry/src/main/ets/` 源码；
- 能看到 `docs/需求说明书.md`、`docs/测试报告.md`；
- 能看到 `docs/screenshot-home.png` 等截图；
- Commits 页面能看到你的提交；
- 仓库是 Public，或老师账号有访问权限。

## 7. 把链接和账号填到三处

1. **学习通作业答案处**（必须，缺一项记 0 分）：
   - GitHub 仓库链接
   - 本人 GitHub 账号名称
2. **README.md** 第 10 节：把两个【待填写】替换掉；
3. **个人报告 DOCX** 表 1.1：`GitHub账号`、`GitHub仓库链接` 两行。

## 8. 常见问题

### Q1：`git push` 报 403

```powershell
git remote -v
```

确认地址中的用户名是你的账号；清除旧凭据：

```powershell
cmdkey /list | findstr github
cmdkey /delete:git:https://github.com
```

再重新 push，按浏览器提示登录。

### Q2：老师打不开仓库

仓库是 Private。到 `Settings → General → Danger Zone → Change visibility` 改为 Public，或在 `Settings → Collaborators` 添加老师账号。

### Q3：Commit 作者不是自己

```powershell
git log --format="%h %an <%ae>"
```

如果显示的是占位作者，按第 4 节改写后再 push。

### Q4：仓库里没有 `oh_modules`

正常。依赖目录已被 `.gitignore` 排除；老师执行 `ohpm install` 即可恢复。不要提交 `oh_modules`、`build`、`.preview`、`.test`。

## 9. 期末提交检查表

- [ ] GitHub 账号是本人账号
- [ ] 仓库 Public 或老师可访问
- [ ] 源码、README、需求说明书、测试、截图齐全
- [ ] Commit 历史可核验，作者是本人
- [ ] 学习通答案处同时填写仓库链接和账号
- [ ] 报告 DOCX 中链接/账号与学习通一致
- [ ] 报告文件名为 `鸿蒙高级应用开发工程师认证-20230313222-杨帆-期末大作业报告.docx`
