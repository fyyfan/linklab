# 智舍联动 · LinkLab

面向智能宿舍的自动化规则编排与联动演练 App，课程期末大作业「主题三：联动实验室」。

> 独立完成：杨帆（20230313222，23物联2）  
> 开发环境：DevEco Studio 5.0.5 / HarmonyOS SDK 5.0.5(17) / ArkTS + ArkUI  
> 应用包名：`com.yangfan.linklab`

## 1. 项目简介

宿舍里同时存在灯光、风扇、空调、加湿器四类设备，温度、湿度、光照三类环境数据不断变化。若只靠人工逐个开关，既麻烦又容易冲突：高温时空调要制冷，潮湿时空调又要除湿，两个规则同时命中时究竟听谁的？

「智舍联动」把这件事做成一个可演练的规则实验室：

1. 在总览页拖动温度、湿度、光照滑块，或载入「盛夏午后」「梅雨深夜」「晴日空房」三组 Mock 场景；
2. 规则引擎按优先级检查所有启用规则，支持「全部满足 AND / 任一满足 OR」；
3. 同一设备被多条规则控制时，高优先级规则获胜，低优先级动作被覆盖并写入冲突记录；
4. 设备状态、执行顺序、条件判定、冲突原因写入日志；
5. 规则、设备、环境、场景、日志通过 Preferences 持久化，重新打开应用后恢复。

## 2. 功能清单

| 能力 | 实现 |
| --- | --- |
| 4 类设备 | 主灯、循环扇、空调、加湿器，支持开关、档位/目标温度调节 |
| 3 项环境 | 温度、湿度、光照，滑块实时调节并写入存档 |
| 规则管理 | 新增、编辑、删除、启停；1—4 个条件；1—4 个设备动作 |
| 双条件规则 | 内置「闷热通风」「晴日节能」两条 AND 规则，条件共同决定是否触发 |
| 冲突处理 | priority 降序；同优先级按 createdAt 升序；再按 id 稳定排序 |
| 执行记录 | 条件、动作、执行顺序、前后状态、冲突覆盖原因，最多 30 条 |
| 场景演练 | 3 组 Mock 环境，一键载入并运行 |
| 持久化 | Preferences JSON 存档；启动时解码、校验、损坏修复 |
| 自动化测试 | 17 条 Hypium 本地单元测试，正常/边界/异常全覆盖 |

## 3. 运行截图

| 总览 | 规则 | 场景演练 |
| --- | --- | --- |
| ![总览](docs/screenshot-home.png) | ![规则](docs/screenshot-rules.png) | ![演练](docs/screenshot-simulation.png) |

截图由 HarmonyOS Previewer 实际渲染后从图像通道导出，分辨率 540×1170；不是静态设计稿。

## 4. 开发与运行

### 4.1 环境

- DevEco Studio 5.0.5 或兼容版本
- HarmonyOS SDK API 17（5.0.5）
- Node.js（DevEco 自带即可）、ohpm
- 建议设备：Phone，API 17

### 4.2 打开工程

1. DevEco Studio → `File → Open`，选择本仓库根目录 `LinkLab/`；
2. 等待 `Sync` 完成；如依赖缺失，在工程根目录执行：

```bash
ohpm install
```

3. 选择 `entry` 模块，`Run 'entry'` 到模拟器或真机。

### 4.3 命令行编译

```powershell
$env:NODE_HOME = 'E:\DevEco Studio\tools\node'
$env:DEVECO_SDK_HOME = 'E:\DevEco Studio\sdk'
& "$env:NODE_HOME\node.exe" "E:\DevEco Studio\tools\hvigor\bin\hvigorw.js" `
  assembleHap --mode module -p product=default -p module=entry@default -p buildMode=debug --no-daemon
```

产物：`entry/build/default/outputs/default/entry-default-unsigned.hap`。未配置签名，安装到真机前需在 DevEco 中配置自动签名。

### 4.4 单元测试

```powershell
& "$env:NODE_HOME\node.exe" "E:\DevEco Studio\tools\hvigor\bin\hvigorw.js" `
  test --mode module -p module=entry@default -p product=default --no-daemon
```

实际结果（2026-12-07）：

```text
Tests run: 17, Failure: 0, Error: 0, Pass: 17, Ignore: 0
```

测试源码：`entry/src/test/`。测试直接调用纯 ArkTS 规则引擎与存档编解码，不依赖 UI 或真实设备。

## 5. 架构

![系统架构](docs/architecture.png)

四层结构：

- **表现层**：`pages/Index.ets`，总览/规则/演练/日志四个页签，规则编辑使用全屏 Sheet；`@State` 驱动刷新，`animateTo` 与组件 `animation` 提供过渡。
- **状态与用例层**：`LinkLabStore` 统一编排初始化、规则 CRUD、环境设置、演练、日志裁剪和持久化；`RuleEventBus` 用 `@ohos.events.emitter` 发布执行事件。
- **领域引擎层**：`RuleEngine.ets` 负责条件求值、排序、设备占用、冲突裁决、执行步骤生成；`StateCodec.ets` 负责 JSON 编解码、版本检查、损坏修复。
- **数据层**：`PreferencesStore.ets` 封装 `@kit.ArkData` 的 Preferences 读写，key 为 `linklab_state_v1`。

规则执行流程见 [docs/flow.png](docs/flow.png)。

## 6. 目录结构

```text
LinkLab/
├─ AppScope/                        应用级配置与图标
├─ entry/
│  ├─ src/main/ets/
│  │  ├─ model/Models.ets           领域模型、枚举、格式化函数
│  │  ├─ model/Defaults.ets         5 条种子规则、4 台设备、3 组场景
│  │  ├─ engine/RuleEngine.ets      条件求值、校验、排序、冲突裁决
│  │  ├─ engine/StateCodec.ets      JSON 编解码、版本与损坏恢复
│  │  ├─ data/PreferencesStore.ets  Preferences 适配
│  │  ├─ store/LinkLabStore.ets     用例编排与持久化
│  │  ├─ common/EventBus.ets        emitter 事件
│  │  ├─ entryability/              应用入口
│  │  └─ pages/Index.ets            全部页面与交互
│  ├─ src/test/                     17 条 Hypium 单元测试
│  └─ src/main/resources/           字符串、颜色、图标、页面配置
├─ docs/                            需求说明书、架构图、流程图、截图、证据
├─ tools/                           架构图/流程图生成脚本
└─ README.md
```

## 7. 数据与持久化

存档对象 `PersistedState`：

```text
schemaVersion + rules[] + devices[] + environment + scenarios[] + logs[] + lastScenario
```

每次规则增删改、设备开关/调节、环境滑块松手、场景演练后调用 `LinkLabStore.persist()`：

```text
toState() → encodeState() → Preferences.put('linklab_state_v1', json) → flush()
```

启动时：

```text
Preferences.get → decodeState() → 版本/结构校验 → 损坏则回退默认值 → applyState() → syncFromStore() → UI
```

`decodeState()` 会处理空存档、非法 JSON、版本不匹配、规则/设备/场景字段损坏、环境值越界，并在 `DecodeResult.message` 中给出可展示的修复说明。

## 8. 核心规则示例

内置「闷热通风」（P100，AND）：

```text
温度 ≥ 26℃ 且 湿度 ≥ 65%
→ 空调开启 25℃；循环扇开启 80%
```

「高温制冷」（P80）只按温度触发。盛夏午后（34℃/71%/850lx）下两条规则都命中空调，P100 获胜，P80 的空调动作被覆盖，日志记录冲突；P100 的风扇动作正常执行。这样既能看到联动，也能看到冲突裁决。

## 9. 已知限制

- 环境数据为 Mock，不连接真实传感器；设备控制为本地状态模拟，不接入真实硬件或云平台。
- 采用单机 Preferences，未实现多端同步；日志最多保留 30 条，超出后丢弃最旧记录。
- 规则条件限制为 1—4 个、动作限制为 1—4 个；暂不支持延时、定时、通知等动作。
- 未配置签名，仓库中的 HAP 为 unsigned；真机运行需在 DevEco 中配置签名。

## 10. GitHub 与提交

- GitHub 账号：**fyyfan**
- 仓库地址：**https://github.com/fyyfan/linklab**
- 本地仓库已初始化，提交记录见 `docs/evidence/git-log.txt`；推送步骤见 `docs/GITHUB_SETUP.md`。

> 学习通答案处必须同时填写上述仓库链接和 GitHub 账号 `fyyfan`，否则期末成绩计 0 分。

## 11. 学术说明

本项目为课程期末大作业，独立完成。规则引擎、持久化、测试与文档均在本仓库中可核验；截图来自实际 Previewer 渲染，测试结果来自实际 `hvigorw test` 运行。

## 12. 交付件

| 交付件 | 位置/说明 |
| --- | --- |
| 个人报告 DOCX | 电子版单独提交，文件名为 `鸿蒙高级应用开发工程师认证-20230313222-杨帆-期末大作业报告.docx`；不纳入公开仓库，避免个人信息公开 |
| GitHub 仓库 | 见第 10 节；创建/推送步骤见 `docs/GITHUB_SETUP.md` |
| 需求说明书 | `docs/需求说明书.md` |
| 测试报告与证据 | `docs/测试报告.md`、`docs/evidence/` |
| 运行录屏 | [docs/video/linklab-demo.mp4](docs/video/linklab-demo.mp4)（75 秒，1080p，约 3.7 MB） |

## 13. 运行录屏

实际录屏已放入仓库：[linklab-demo.mp4](docs/video/linklab-demo.mp4)

- 时长：约 75 秒
- 分辨率：1920×1080
- 内容：启动 → 调整环境 → 运行联动 → 冲突结果 → 规则页 → 演练页 → 日志页 → 重启恢复
- 原始录屏由 Windows 桌面录制，压缩后上传；未做内容剪辑。

