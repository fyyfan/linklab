# Git 提交计划与模块对应

本仓库按“一个提交一个主题”拆分，既方便老师核验，也方便个人报告引用 Commit 哈希。

| 顺序 | Commit 说明 | 主要文件 | 对应报告章节 |
| --- | --- | --- | --- |
| 1 | `chore: 初始化 HarmonyOS 工程与应用资源` | `AppScope/`、`build-profile.json5`、`entry/src/main/module.json5`、资源与图标 | 4.2 |
| 2 | `feat(model): 建立规则/设备/场景领域模型` | `model/Models.ets`、`model/Defaults.ets` | 3.2 |
| 3 | `feat(engine): 实现条件求值、校验与冲突裁决` | `engine/RuleEngine.ets` | 4.1 |
| 4 | `feat(data): 实现 Preferences 存档与损坏恢复` | `engine/StateCodec.ets`、`data/PreferencesStore.ets` | 3.3 / 6.2 |
| 5 | `feat(store): 编排规则用例与执行日志` | `store/LinkLabStore.ets`、`common/EventBus.ets` | 3.1 / 4.1 |
| 6 | `feat(ui): 完成总览/规则/演练/日志交互` | `pages/Index.ets`、`entryability/EntryAbility.ets` | 4.2 / 6.1 |
| 7 | `test: 增加 17 条 Hypium 规则与存档测试` | `entry/src/test/` | 5 |
| 8 | `docs: 补充需求说明书、README、架构图与运行截图` | `README.md`、`docs/` | 全篇 |

## 提交命令（如尚未初始化）

```powershell
git init
git config user.name "杨帆"
git config user.email "<你的GitHub noreply 邮箱>"

git add AppScope build-profile.json5 hvigorfile.ts hvigorw hvigorw.bat hvigorw.js oh-package.json5 oh-package-lock.json5 .npmrc .gitignore .clang-format code-linter.json5 hvigor entry/build-profile.json5 entry/oh-package.json5 entry/hvigorfile.ts entry/src/main/module.json5 entry/src/main/resources entry/src/main/ets/entryability
git commit -m "chore: 初始化 HarmonyOS 工程与应用资源"

git add entry/src/main/ets/model
git commit -m "feat(model): 建立规则/设备/场景领域模型"

git add entry/src/main/ets/engine/RuleEngine.ets
git commit -m "feat(engine): 实现条件求值、校验与冲突裁决"

git add entry/src/main/ets/engine/StateCodec.ets entry/src/main/ets/data/PreferencesStore.ets
git commit -m "feat(data): 实现 Preferences 存档与损坏恢复"

git add entry/src/main/ets/store entry/src/main/ets/common
git commit -m "feat(store): 编排规则用例与执行日志"

git add entry/src/main/ets/pages/Index.ets entry/src/main/ets/entryability
git commit -m "feat(ui): 完成总览/规则/演练/日志交互"

git add entry/src/test
git commit -m "test: 增加 17 条 Hypium 规则与存档测试"

git add README.md docs tools
git commit -m "docs: 补充需求说明书、README、架构图与运行截图"
```

## 注意

- `oh_modules/`、`build/`、`.preview/`、`.test/`、`local.properties` 已被忽略，不要提交。
- 推送前把 `README.md` 和报告中的 GitHub 占位信息替换为真实信息。
- 如果重新生成报告或截图，先提交代码，再单独提交 `docs/`，保证 Commit 可回溯。
