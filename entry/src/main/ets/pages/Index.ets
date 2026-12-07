import { common } from '@kit.AbilityKit';
import {
  AutomationRule,
  CompareOp,
  ConflictRecord,
  Device,
  DeviceType,
  ExecutionLog,
  ExecutionResult,
  ExecutionStep,
  MatchMode,
  Metric,
  RuleAction,
  RuleCondition,
  RuleEvaluation,
  Scenario,
  actionsText,
  cloneDevice,
  cloneRule,
  conditionsText,
  deviceAccent,
  deviceGlyph,
  deviceStateText,
  deviceTypeLabel,
  formatClock,
  matchModeLabel,
  metricLabel,
  metricMax,
  metricMin,
  metricStep,
  metricUnit,
  newId,
  opLabel
} from '../model/Models';
import { clamp, validateRule } from '../engine/RuleEngine';
import { defaultDevices, defaultEnvironment, defaultRules, defaultScenarios } from '../model/Defaults';
import { LinkLabStore } from '../store/LinkLabStore';
import { onRuleExecuted } from '../common/EventBus';

const C_BG: string = '#07111B';
const C_SURFACE: string = '#0D1B2A';
const C_SURFACE_2: string = '#12263A';
const C_BORDER: string = '#1C3A4D';
const C_TEXT: string = '#EAF6FF';
const C_MUTED: string = '#7E9BB0';
const C_ACCENT: string = '#4FE3C1';
const C_AMBER: string = '#FFB86B';
const C_RED: string = '#FF7B7B';
const C_BLUE: string = '#7FB6FF';

@Entry
@Component
struct Index {
  @State activeTab: number = 0;
  @State ready: boolean = false;
  @State loadError: string = '';
  @State storageText: string = '正在载入本地存档';
  @State toastText: string = '';
  @State eventText: string = '事件总线待命';

  @State rules: AutomationRule[] = defaultRules();
  @State devices: Device[] = defaultDevices();
  @State scenarios: Scenario[] = defaultScenarios();
  @State logs: ExecutionLog[] = [];
  @State temperature: number = defaultEnvironment().temperature;
  @State humidity: number = defaultEnvironment().humidity;
  @State illuminance: number = defaultEnvironment().illuminance;
  @State lastResult: ExecutionResult | undefined = undefined;
  @State lastScenario: string = '';

  @State editorVisible: boolean = false;
  @State editorIsNew: boolean = true;
  @State editingId: string = '';
  @State draftName: string = '';
  @State draftPriority: number = 50;
  @State draftMode: MatchMode = MatchMode.ALL;
  @State draftEnabled: boolean = true;
  @State draftConditions: RuleCondition[] = [];
  @State draftActions: RuleAction[] = [];
  @State draftError: string = '';

  @State expandedLogId: string = '';

  @State confirmVisible: boolean = false;
  @State confirmKind: number = 0;
  @State confirmRuleId: string = '';
  @State confirmTitle: string = '';
  @State confirmMessage: string = '';

  private store: LinkLabStore = new LinkLabStore();
  private toastTimer: number = -1;

  aboutToAppear(): void {
    this.bootstrap();
    onRuleExecuted((summary: string, stepCount: number): void => {
      this.eventText = `${summary} · ${stepCount} 个动作`;
    });
  }

  aboutToDisappear(): void {
    if (this.toastTimer !== -1) {
      clearTimeout(this.toastTimer);
    }
  }

  private bootstrap(): void {
    const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
    this.store.init(context).then((): void => {
      this.syncFromStore();
      this.ready = true;
      this.storageText = this.store.lastSavedAt > 0
        ? `已保存 ${formatClock(this.store.lastSavedAt)}` : '本地自动保存';
      if (this.store.storageNote.length > 0) {
        this.showToast(this.store.storageNote);
      }
    }).catch((error: Error): void => {
      this.store.resetDemo();
      this.syncFromStore();
      this.ready = true;
      this.loadError = `存档载入失败：${error.message}`;
      this.storageText = '内存模式';
      this.showToast(this.loadError);
    });
  }

  private syncFromStore(): void {
    this.rules = this.store.rules.map((rule: AutomationRule): AutomationRule => cloneRule(rule));
    this.devices = this.store.devices.map((device: Device): Device => cloneDevice(device));
    this.scenarios = this.store.scenarios.slice();
    this.logs = this.store.logs.slice();
    this.temperature = this.store.environment.temperature;
    this.humidity = this.store.environment.humidity;
    this.illuminance = this.store.environment.illuminance;
    this.lastResult = this.store.lastResult;
    this.lastScenario = this.store.lastScenario;
    console.info(`[LINKLAB] sync rules=${this.rules.length} devices=${this.devices.length}`);
  }

  private persistNow(): void {
    this.store.persist().then((): void => {
      this.storageText = `已保存 ${formatClock(this.store.lastSavedAt)}`;
    }).catch((error: Error): void => {
      this.storageText = '保存失败';
      this.showToast(`本地保存失败：${error.message}`);
    });
  }

  private showToast(text: string): void {
    this.toastText = text;
    if (this.toastTimer !== -1) {
      clearTimeout(this.toastTimer);
    }
    this.toastTimer = setTimeout((): void => {
      this.toastText = '';
    }, 2400);
  }

  private activeCount(): number {
    let count: number = 0;
    for (let i = 0; i < this.devices.length; i++) {
      if (this.devices[i].isOn) {
        count++;
      }
    }
    return count;
  }

  private enabledRuleCount(): number {
    let count: number = 0;
    for (let i = 0; i < this.rules.length; i++) {
      if (this.rules[i].enabled) {
        count++;
      }
    }
    return count;
  }

  private metricCurrent(metric: Metric): number {
    if (metric === Metric.TEMPERATURE) {
      return this.temperature;
    }
    if (metric === Metric.HUMIDITY) {
      return this.humidity;
    }
    return this.illuminance;
  }

  private metricDisplay(metric: Metric): string {
    if (metric === Metric.TEMPERATURE) {
      return this.temperature.toFixed(1);
    }
    if (metric === Metric.HUMIDITY) {
      return `${Math.round(this.humidity)}`;
    }
    return `${Math.round(this.illuminance)}`;
  }

  private onMetricChange(metric: Metric, value: number, mode: SliderChangeMode): void {
    if (metric === Metric.TEMPERATURE) {
      this.temperature = Math.round(value * 2) / 2;
    } else if (metric === Metric.HUMIDITY) {
      this.humidity = Math.round(value);
    } else {
      this.illuminance = Math.round(value);
    }
    this.store.setEnvironment(this.temperature, this.humidity, this.illuminance);
    if (mode === SliderChangeMode.End) {
      this.persistNow();
    }
  }

  private resetEnvironment(): void {
    this.store.resetEnvironment();
    this.syncFromStore();
    this.persistNow();
    this.showToast('环境已重置为默认读数');
  }

  private runNow(scenarioName: string, goToResult: boolean): void {
    if (!this.ready) {
      return;
    }
    const result: ExecutionResult = this.store.run(scenarioName);
    this.syncFromStore();
    this.persistNow();
    if (goToResult) {
      this.activeTab = 2;
    }
    this.showToast(result.summary);
  }

  private applyScenario(scenario: Scenario): void {
    this.store.applyScenario(scenario);
    this.syncFromStore();
    this.persistNow();
    this.activeTab = 2;
    this.showToast(`已载入「${scenario.name}」并完成演练`);
  }

  private toggleDevice(device: Device): void {
    this.store.toggleDevice(device.id);
    this.syncFromStore();
    this.persistNow();
  }

  private adjustDevice(device: Device, delta: number): void {
    if (device.type === DeviceType.AC) {
      this.store.setDeviceTarget(device.id, clamp(device.target + delta, 16, 30));
    } else {
      this.store.setDeviceLevel(device.id, clamp(device.level + delta, 0, 100));
    }
    this.syncFromStore();
    this.persistNow();
  }

  private toggleRule(rule: AutomationRule, enabled: boolean): void {
    this.store.setRuleEnabled(rule.id, enabled);
    this.syncFromStore();
    this.persistNow();
    this.showToast(`「${rule.name}」已${enabled ? '启用' : '停用'}`);
  }

  private openNewRule(): void {
    this.editorIsNew = true;
    this.editingId = '';
    this.draftName = '';
    this.draftPriority = 60;
    this.draftMode = MatchMode.ALL;
    this.draftEnabled = true;
    this.draftConditions = [new RuleCondition(Metric.ILLUMINANCE, CompareOp.LT, 150)];
    this.draftActions = [new RuleAction(DeviceType.LIGHT, true, 70, 0)];
    this.draftError = '';
    this.editorVisible = true;
  }

  private openEditRule(rule: AutomationRule): void {
    this.editorIsNew = false;
    this.editingId = rule.id;
    this.draftName = rule.name;
    this.draftPriority = rule.priority;
    this.draftMode = rule.matchMode;
    this.draftEnabled = rule.enabled;
    const conditions: RuleCondition[] = [];
    for (let i = 0; i < rule.conditions.length; i++) {
      conditions.push(new RuleCondition(rule.conditions[i].metric, rule.conditions[i].op, rule.conditions[i].value));
    }
    const actions: RuleAction[] = [];
    for (let i = 0; i < rule.actions.length; i++) {
      actions.push(new RuleAction(rule.actions[i].deviceType, rule.actions[i].power,
        rule.actions[i].level, rule.actions[i].target));
    }
    this.draftConditions = conditions;
    this.draftActions = actions;
    this.draftError = '';
    this.editorVisible = true;
  }

  private addCondition(): void {
    if (this.draftConditions.length >= 4) {
      this.draftError = '最多支持 4 个触发条件';
      return;
    }
    const metric: Metric = this.draftConditions.length % 2 === 0 ? Metric.HUMIDITY : Metric.TEMPERATURE;
    this.draftConditions = this.draftConditions.concat([
      new RuleCondition(metric, CompareOp.GTE, metric === Metric.HUMIDITY ? 70 : 28)
    ]);
    this.draftError = '';
  }

  private removeCondition(index: number): void {
    if (this.draftConditions.length <= 1) {
      this.draftError = '至少保留 1 个触发条件';
      return;
    }
    const next: RuleCondition[] = [];
    for (let i = 0; i < this.draftConditions.length; i++) {
      if (i !== index) {
        next.push(this.draftConditions[i]);
      }
    }
    this.draftConditions = next;
    this.draftError = '';
  }

  private updateConditionMetric(index: number, metric: Metric): void {
    const next: RuleCondition[] = this.draftConditions.slice();
    const old: RuleCondition = next[index];
    next[index] = new RuleCondition(metric, old.op, clamp(old.value, metricMin(metric), metricMax(metric)));
    this.draftConditions = next;
    this.draftError = '';
  }

  private updateConditionOp(index: number, op: CompareOp): void {
    const next: RuleCondition[] = this.draftConditions.slice();
    const old: RuleCondition = next[index];
    next[index] = new RuleCondition(old.metric, op, old.value);
    this.draftConditions = next;
    this.draftError = '';
  }

  private updateConditionValue(index: number, value: number): void {
    const next: RuleCondition[] = this.draftConditions.slice();
    const old: RuleCondition = next[index];
    next[index] = new RuleCondition(old.metric, old.op, value);
    this.draftConditions = next;
    this.draftError = '';
  }

  private nextActionDevice(): DeviceType | undefined {
    const types: DeviceType[] = [DeviceType.LIGHT, DeviceType.FAN, DeviceType.AC, DeviceType.HUMIDIFIER];
    for (let i = 0; i < types.length; i++) {
      let used: boolean = false;
      for (let j = 0; j < this.draftActions.length; j++) {
        if (this.draftActions[j].deviceType === types[i]) {
          used = true;
          break;
        }
      }
      if (!used) {
        return types[i];
      }
    }
    return undefined;
  }

  private addAction(): void {
    if (this.draftActions.length >= 4) {
      this.draftError = '最多支持 4 个设备动作';
      return;
    }
    const type: DeviceType | undefined = this.nextActionDevice();
    if (type === undefined) {
      this.draftError = '4 类设备都已配置动作';
      return;
    }
    const action: RuleAction = type === DeviceType.AC
      ? new RuleAction(type, true, 0, 26)
      : new RuleAction(type, true, 60, 0);
    this.draftActions = this.draftActions.concat([action]);
    this.draftError = '';
  }

  private removeAction(index: number): void {
    if (this.draftActions.length <= 1) {
      this.draftError = '至少保留 1 个设备动作';
      return;
    }
    const next: RuleAction[] = [];
    for (let i = 0; i < this.draftActions.length; i++) {
      if (i !== index) {
        next.push(this.draftActions[i]);
      }
    }
    this.draftActions = next;
    this.draftError = '';
  }

  private updateActionDevice(index: number, type: DeviceType): void {
    const next: RuleAction[] = this.draftActions.slice();
    const old: RuleAction = next[index];
    next[index] = new RuleAction(type, old.power, type === DeviceType.AC ? 0 : old.level,
      type === DeviceType.AC ? 26 : 0);
    this.draftActions = next;
    this.draftError = '';
  }

  private updateActionPower(index: number, power: boolean): void {
    const next: RuleAction[] = this.draftActions.slice();
    const old: RuleAction = next[index];
    next[index] = new RuleAction(old.deviceType, power, old.level, old.target);
    this.draftActions = next;
    this.draftError = '';
  }

  private updateActionLevel(index: number, level: number): void {
    const next: RuleAction[] = this.draftActions.slice();
    const old: RuleAction = next[index];
    next[index] = new RuleAction(old.deviceType, old.power, level, old.target);
    this.draftActions = next;
    this.draftError = '';
  }

  private updateActionTarget(index: number, target: number): void {
    const next: RuleAction[] = this.draftActions.slice();
    const old: RuleAction = next[index];
    next[index] = new RuleAction(old.deviceType, old.power, old.level, target);
    this.draftActions = next;
    this.draftError = '';
  }

  private saveDraft(): void {
    const now: number = Date.now();
    const existing: AutomationRule | undefined = this.editorIsNew ? undefined : this.store.findRule(this.editingId);
    const id: string = existing === undefined ? newId('rule') : existing.id;
    const createdAt: number = existing === undefined ? now : existing.createdAt;
    const enabled: boolean = existing === undefined ? this.draftEnabled : existing.enabled;
    const rule: AutomationRule = new AutomationRule(id, this.draftName.trim(), enabled, this.draftPriority,
      this.draftMode, this.draftConditions, this.draftActions, createdAt, now);
    const error: string = validateRule(rule);
    if (error.length > 0) {
      this.draftError = error;
      return;
    }
    this.store.upsertRule(rule);
    this.syncFromStore();
    this.persistNow();
    this.editorVisible = false;
    this.showToast(existing === undefined ? '新规则已创建' : '规则修改已保存');
  }

  private askDeleteRule(rule: AutomationRule): void {
    this.confirmKind = 1;
    this.confirmRuleId = rule.id;
    this.confirmTitle = '删除规则';
    this.confirmMessage = `确定删除「${rule.name}」？该操作会立即写入本地存档。`;
    this.confirmVisible = true;
  }

  private askClearLogs(): void {
    this.confirmKind = 2;
    this.confirmRuleId = '';
    this.confirmTitle = '清空执行日志';
    this.confirmMessage = '将删除全部联动记录，规则与设备状态不受影响。';
    this.confirmVisible = true;
  }

  private doConfirm(): void {
    if (this.confirmKind === 1) {
      this.store.deleteRule(this.confirmRuleId);
      this.syncFromStore();
      this.persistNow();
      this.showToast('规则已删除');
    } else if (this.confirmKind === 2) {
      this.store.clearLogs();
      this.syncFromStore();
      this.persistNow();
      this.showToast('执行日志已清空');
    }
    this.confirmVisible = false;
  }

  private switchTab(index: number): void {
    if (this.activeTab === index) {
      return;
    }
    animateTo({ duration: 220, curve: Curve.EaseOut }, (): void => {
      this.activeTab = index;
    });
  }

  private matchedEvaluations(result: ExecutionResult): RuleEvaluation[] {
    const matched: RuleEvaluation[] = [];
    for (let i = 0; i < result.evaluations.length; i++) {
      if (result.evaluations[i].matched) {
        matched.push(result.evaluations[i]);
      }
    }
    return matched;
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Column() {
        this.Header()
        Scroll() {
          if (this.activeTab === 0) {
            this.Overview()
          } else if (this.activeTab === 1) {
            this.RulesPage()
          } else if (this.activeTab === 2) {
            this.SimulationPage()
          } else {
            this.LogsPage()
          }
        }
        .layoutWeight(1)
        .width('100%')
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)

        this.BottomNav()
      }
      .width('100%')
      .height('100%')
      .backgroundColor(C_BG)

      if (this.editorVisible) {
        this.RuleEditorSheet()
      }
      if (this.confirmVisible) {
        this.ConfirmSheet()
      }
      if (this.toastText.length > 0) {
        this.Toast()
      }
      if (!this.ready) {
        this.LoadingOverlay()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(C_BG)
  }

  @Builder
  Header() {
    Column({ space: 6 }) {
      Row() {
        Column({ space: 3 }) {
          Row({ space: 8 }) {
            Text('LINK / LAB')
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor(C_ACCENT)
              .letterSpacing(2)
            Text('● LOCAL')
              .fontSize(9)
              .fontColor(C_MUTED)
              .letterSpacing(1)
          }
          Text('智舍联动')
            .fontSize(27)
            .fontWeight(FontWeight.Bold)
            .fontColor(C_TEXT)
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        Column({ space: 2 }) {
          Text(`${this.activeCount()}`)
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(C_ACCENT)
          Text('设备运行')
            .fontSize(9)
            .fontColor(C_MUTED)
        }
        .alignItems(HorizontalAlign.End)
      }
      .width('100%')

      Row() {
        Text('A-302 · 智能宿舍')
          .fontSize(11)
          .fontColor(C_MUTED)
        Blank()
        Text(this.storageText)
          .fontSize(10)
          .fontColor(C_MUTED)
          .maxLines(1)
      }
      .width('100%')
    }
    .width('100%')
    .padding({ left: 18, right: 18, top: 12, bottom: 10 })
    .backgroundColor(C_BG)
  }

  @Builder
  SectionTitle(title: string, subtitle: string) {
    Column({ space: 3 }) {
      Text(title)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(C_TEXT)
      Text(subtitle)
        .fontSize(11)
        .fontColor(C_MUTED)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .margin({ top: 10, bottom: 2 })
  }

  @Builder
  Overview() {
    Column({ space: 12 }) {
      Column({ space: 12 }) {
        Row() {
          Column({ space: 2 }) {
            Text('全屋联动')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor(C_TEXT)
            Text(this.lastResult === undefined ? '规则引擎待命，等待一次演练'
              : `上次：${this.lastScenario.length > 0 ? this.lastScenario : '手动演练'}`)
              .fontSize(11)
              .fontColor(C_MUTED)
          }
          .alignItems(HorizontalAlign.Start)
          Blank()
          Text('AUTO')
            .fontSize(10)
            .fontWeight(FontWeight.Bold)
            .fontColor(C_ACCENT)
            .padding({ left: 9, right: 9, top: 5, bottom: 5 })
            .backgroundColor('#1A4FE3C1')
            .borderRadius(9)
        }
        .width('100%')

        Row({ space: 8 }) {
          this.StatPill(`${this.enabledRuleCount()}`, '启用规则')
          this.StatPill(`${this.activeCount()}`, '运行设备')
          this.StatPill(`${this.logs.length}`, '执行记录')
        }
        .width('100%')
      }
      .width('100%')
      .padding(16)
      .backgroundColor(C_SURFACE)
      .borderRadius(18)
      .border({ width: 1, color: C_BORDER })

      this.SectionTitle('环境舱', '拖动滑块模拟传感器读数，松手后自动保存')
      Column({ space: 8 }) {
        Row() {
          Text('MOCK SENSOR')
            .fontSize(9)
            .fontWeight(FontWeight.Bold)
            .fontColor(C_ACCENT)
            .letterSpacing(1.5)
          Blank()
          Text('A-302 / 室内')
            .fontSize(9)
            .fontColor(C_MUTED)
        }
        .width('100%')
        this.EnvironmentControl(Metric.TEMPERATURE, C_AMBER)
        Divider().color(C_BORDER)
        this.EnvironmentControl(Metric.HUMIDITY, C_ACCENT)
        Divider().color(C_BORDER)
        this.EnvironmentControl(Metric.ILLUMINANCE, C_BLUE)

        Row({ space: 10 }) {
          Button('运行一次联动')
            .layoutWeight(1)
            .height(44)
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor(C_BG)
            .backgroundColor(C_ACCENT)
            .borderRadius(13)
            .onClick((): void => {
              this.runNow('手动演练', true);
            })
          Button('重置')
            .width(74)
            .height(44)
            .fontSize(12)
            .fontColor(C_MUTED)
            .backgroundColor(C_SURFACE_2)
            .borderRadius(13)
            .onClick((): void => {
              this.resetEnvironment();
            })
        }
        .width('100%')
        .margin({ top: 4 })
      }
      .width('100%')
      .padding(15)
      .backgroundColor(C_SURFACE)
      .borderRadius(18)
      .border({ width: 1, color: C_BORDER })

      Row() {
        Text('设备控制')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_TEXT)
        Blank()
        Text(`${this.activeCount()} / ${this.devices.length} 运行中`)
          .fontSize(10)
          .fontColor(C_MUTED)
      }
      .width('100%')
      .margin({ top: 4 })

      Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
        ForEach(this.devices, (device: Device) => {
          this.DeviceCard(device)
        }, (device: Device): string => device.id)
      }
      .width('100%')

      this.ResultMini()
    }
    .width('100%')
    .padding({ left: 18, right: 18, bottom: 24 })
  }

  @Builder
  StatPill(value: string, label: string) {
    Column({ space: 2 }) {
      Text(value)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(C_TEXT)
      Text(label)
        .fontSize(9)
        .fontColor(C_MUTED)
    }
    .layoutWeight(1)
    .padding({ top: 9, bottom: 9 })
    .backgroundColor(C_SURFACE_2)
    .borderRadius(11)
  }

  @Builder
  EnvironmentControl(metric: Metric, accent: string) {
    Column({ space: 2 }) {
      Row() {
        Text(metricLabel(metric))
          .fontSize(12)
          .fontColor(C_MUTED)
        Blank()
        Text(`${this.metricDisplay(metric)}${metricUnit(metric)}`)
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor(accent)
      }
      .width('100%')
      Slider({
        value: this.metricCurrent(metric),
        min: metricMin(metric),
        max: metricMax(metric),
        step: metricStep(metric),
        style: SliderStyle.OutSet
      })
        .width('100%')
        .selectedColor(accent)
        .trackColor(C_SURFACE_2)
        .blockColor(C_TEXT)
        .trackThickness(4)
        .onChange((value: number, mode: SliderChangeMode): void => {
          this.onMetricChange(metric, value, mode);
        })
    }
    .width('100%')
  }

  @Builder
  DeviceCard(device: Device) {
    Column({ space: 7 }) {
      Row() {
        Text(deviceGlyph(device.type))
          .fontSize(22)
          .fontColor(deviceAccent(device.type))
        Blank()
        Text(device.isOn ? 'ON' : 'STANDBY')
          .fontSize(8)
          .fontWeight(FontWeight.Bold)
          .fontColor(device.isOn ? C_ACCENT : C_MUTED)
          .letterSpacing(1)
      }
      .width('100%')

      Column({ space: 2 }) {
        Text(device.name)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_TEXT)
        Text(deviceStateText(device))
          .fontSize(10)
          .fontColor(device.isOn ? deviceAccent(device.type) : C_MUTED)
          .maxLines(1)
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)

      if (device.isOn && (device.type === DeviceType.LIGHT || device.type === DeviceType.FAN)) {
        Row({ space: 5 }) {
          Text('−')
            .fontSize(15)
            .fontColor(C_TEXT)
            .width(24)
            .height(24)
            .textAlign(TextAlign.Center)
            .backgroundColor(C_SURFACE_2)
            .borderRadius(7)
            .onClick((): void => {
              this.adjustDevice(device, -10);
            })
          Text(`${device.level}%`)
            .fontSize(10)
            .fontColor(C_MUTED)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
          Text('+')
            .fontSize(15)
            .fontColor(C_TEXT)
            .width(24)
            .height(24)
            .textAlign(TextAlign.Center)
            .backgroundColor(C_SURFACE_2)
            .borderRadius(7)
            .onClick((): void => {
              this.adjustDevice(device, 10);
            })
        }
        .width('100%')
      } else if (device.isOn && device.type === DeviceType.AC) {
        Row({ space: 5 }) {
          Text('−')
            .fontSize(15)
            .fontColor(C_TEXT)
            .width(24)
            .height(24)
            .textAlign(TextAlign.Center)
            .backgroundColor(C_SURFACE_2)
            .borderRadius(7)
            .onClick((): void => {
              this.adjustDevice(device, -1);
            })
          Text(`${device.target}℃`)
            .fontSize(10)
            .fontColor(C_MUTED)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
          Text('+')
            .fontSize(15)
            .fontColor(C_TEXT)
            .width(24)
            .height(24)
            .textAlign(TextAlign.Center)
            .backgroundColor(C_SURFACE_2)
            .borderRadius(7)
            .onClick((): void => {
              this.adjustDevice(device, 1);
            })
        }
        .width('100%')
      } else {
        Text(device.type === DeviceType.HUMIDIFIER ? '湿度联动设备' : '点击下方按钮控制')
          .fontSize(9)
          .fontColor(C_MUTED)
          .width('100%')
      }

      Button(device.isOn ? '关闭' : '开启')
        .width('100%')
        .height(29)
        .fontSize(10)
        .fontColor(device.isOn ? C_BG : deviceAccent(device.type))
        .backgroundColor(device.isOn ? deviceAccent(device.type) : C_SURFACE_2)
        .borderRadius(8)
        .onClick((): void => {
          this.toggleDevice(device);
        })
    }
    .width('48.2%')
    .padding(12)
    .margin({ bottom: 10 })
    .backgroundColor(C_SURFACE)
    .borderRadius(16)
    .border({ width: 1, color: device.isOn ? deviceAccent(device.type) : C_BORDER })
    .animation({ duration: 220, curve: Curve.EaseOut })
  }

  @Builder
  ResultMini() {
    if (this.lastResult !== undefined) {
      this.ResultMiniContent(this.lastResult)
    } else {
      Column({ space: 7 }) {
        Text('等待第一次联动')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_TEXT)
        Text('规则引擎会按优先级依次检查条件；同一设备出现冲突时，保留高优先级动作并写入执行日志。')
          .fontSize(11)
          .fontColor(C_MUTED)
          .lineHeight(17)
        Text(this.eventText)
          .fontSize(9)
          .fontColor(C_ACCENT)
          .maxLines(1)
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding(15)
      .backgroundColor(C_SURFACE)
      .borderRadius(16)
      .border({ width: 1, color: C_BORDER })
    }
  }

  @Builder
  ResultMiniContent(result: ExecutionResult) {
    Column({ space: 9 }) {
      Row() {
        Text('最近一次联动')
          .fontSize(10)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_ACCENT)
          .letterSpacing(1)
        Blank()
        Text(formatClock(result.ranAt))
          .fontSize(9)
          .fontColor(C_MUTED)
      }
      .width('100%')
      Text(result.summary)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor(C_TEXT)
        .width('100%')
      if (result.steps.length > 0) {
        Text(`${result.steps[0].ruleName} → ${result.steps[0].deviceName} ${result.steps[0].afterText}`)
          .fontSize(10)
          .fontColor(C_MUTED)
          .maxLines(1)
          .width('100%')
      }
      Row() {
        Text(this.eventText)
          .fontSize(9)
          .fontColor(C_ACCENT)
          .maxLines(1)
          .layoutWeight(1)
        Text('查看详情 →')
          .fontSize(10)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_TEXT)
          .onClick((): void => {
            this.switchTab(2);
          })
      }
      .width('100%')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .padding(15)
    .backgroundColor(C_SURFACE)
    .borderRadius(16)
    .border({ width: 1, color: C_BORDER })
  }

  @Builder
  RulesPage() {
    Column({ space: 12 }) {
      Row() {
        Column({ space: 3 }) {
          Text('规则编排')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(C_TEXT)
          Text(`${this.rules.length} 条规则 · ${this.enabledRuleCount()} 条启用`)
            .fontSize(11)
            .fontColor(C_MUTED)
        }
        .alignItems(HorizontalAlign.Start)
        Blank()
        Button('+ 新建')
          .height(36)
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_BG)
          .backgroundColor(C_ACCENT)
          .borderRadius(11)
          .onClick((): void => {
            this.openNewRule();
          })
      }
      .width('100%')

      Row({ space: 10 }) {
        Text('P')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_AMBER)
        Column({ space: 2 }) {
          Text('优先级决定冲突胜负')
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(C_TEXT)
          Text('规则按优先级从高到低执行；同优先级时，创建时间更早的规则先占用设备。')
            .fontSize(10)
            .fontColor(C_MUTED)
            .lineHeight(15)
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .padding(13)
      .backgroundColor('#14FFB86B')
      .borderRadius(13)
      .border({ width: 1, color: '#33FFB86B' })

      if (this.rules.length === 0) {
        Column({ space: 8 }) {
          Text('还没有规则')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor(C_TEXT)
          Text('点击右上角“新建”，配置触发条件和设备动作。')
            .fontSize(11)
            .fontColor(C_MUTED)
        }
        .width('100%')
        .padding(22)
        .backgroundColor(C_SURFACE)
        .borderRadius(16)
      } else {
        ForEach(this.rules, (rule: AutomationRule) => {
          this.RuleCard(rule)
        }, (rule: AutomationRule): string => rule.id)
      }
    }
    .width('100%')
    .padding({ left: 18, right: 18, top: 4, bottom: 24 })
  }

  @Builder
  RuleCard(rule: AutomationRule) {
    Column({ space: 9 }) {
      Row({ space: 8 }) {
        Text(`P${rule.priority}`)
          .fontSize(10)
          .fontWeight(FontWeight.Bold)
          .fontColor(rule.enabled ? C_BG : C_MUTED)
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .backgroundColor(rule.enabled ? C_ACCENT : C_SURFACE_2)
          .borderRadius(7)
        Text(rule.name)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(rule.enabled ? C_TEXT : C_MUTED)
          .layoutWeight(1)
          .maxLines(1)
        Text(rule.matchMode === MatchMode.ALL ? 'AND' : 'OR')
          .fontSize(8)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_MUTED)
          .letterSpacing(1)
        Toggle({ type: ToggleType.Switch, isOn: rule.enabled })
          .selectedColor(C_ACCENT)
          .switchPointColor(C_TEXT)
          .width(39)
          .height(22)
          .onChange((isOn: boolean): void => {
            this.toggleRule(rule, isOn);
          })
      }
      .width('100%')

      Text(conditionsText(rule))
        .fontSize(11)
        .fontColor(rule.enabled ? C_ACCENT : C_MUTED)
        .width('100%')
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      Text(actionsText(rule))
        .fontSize(11)
        .fontColor(C_MUTED)
        .width('100%')
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

      Row({ space: 8 }) {
        Text(matchModeLabel(rule.matchMode))
          .fontSize(9)
          .fontColor(C_MUTED)
          .padding({ left: 7, right: 7, top: 3, bottom: 3 })
          .backgroundColor(C_SURFACE_2)
          .borderRadius(6)
        Blank()
        Text('编辑')
          .fontSize(10)
          .fontColor(C_TEXT)
          .padding({ left: 10, right: 10, top: 6, bottom: 6 })
          .backgroundColor(C_SURFACE_2)
          .borderRadius(8)
          .onClick((): void => {
            this.openEditRule(rule);
          })
        Text('删除')
          .fontSize(10)
          .fontColor(C_RED)
          .padding({ left: 10, right: 10, top: 6, bottom: 6 })
          .backgroundColor('#16FF7B7B')
          .borderRadius(8)
          .onClick((): void => {
            this.askDeleteRule(rule);
          })
      }
      .width('100%')
    }
    .width('100%')
    .padding(14)
    .backgroundColor(C_SURFACE)
    .borderRadius(16)
    .border({ width: 1, color: rule.enabled ? '#3354E3C1' : C_BORDER })
  }

  @Builder
  SimulationPage() {
    Column({ space: 12 }) {
      this.SectionTitle('场景演练', '选择一组 Mock 环境，立即运行规则引擎并记录执行顺序')
      ForEach(this.scenarios, (scenario: Scenario) => {
        this.ScenarioCard(scenario)
      }, (scenario: Scenario): string => scenario.id)

      this.SectionTitle('执行回放', '条件判定、设备变化与冲突覆盖都会进入持久化日志')
      if (this.lastResult === undefined) {
        Column({ space: 7 }) {
          Text('尚无执行结果')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor(C_TEXT)
          Text('载入上方场景，或回到总览点击“运行一次联动”。')
            .fontSize(11)
            .fontColor(C_MUTED)
        }
        .width('100%')
        .padding(22)
        .backgroundColor(C_SURFACE)
        .borderRadius(16)
      } else {
        this.ResultPanel(this.lastResult)
      }
    }
    .width('100%')
    .padding({ left: 18, right: 18, top: 4, bottom: 24 })
  }

  @Builder
  ScenarioCard(scenario: Scenario) {
    Column({ space: 9 }) {
      Row() {
        Column({ space: 2 }) {
          Text(scenario.name)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(C_TEXT)
          Text(scenario.subtitle)
            .fontSize(10)
            .fontColor(C_MUTED)
            .maxLines(1)
        }
        .alignItems(HorizontalAlign.Start)
        Blank()
        Text('MOCK')
          .fontSize(8)
          .fontWeight(FontWeight.Bold)
          .fontColor(scenario.accent)
          .letterSpacing(1)
      }
      .width('100%')

      Row({ space: 7 }) {
        this.SceneChip(`${scenario.temperature}℃`, C_AMBER)
        this.SceneChip(`${scenario.humidity}%`, C_ACCENT)
        this.SceneChip(`${scenario.illuminance}lx`, C_BLUE)
      }
      .width('100%')

      Button('载入并演练')
        .width('100%')
        .height(36)
        .fontSize(11)
        .fontWeight(FontWeight.Bold)
        .fontColor(C_BG)
        .backgroundColor(scenario.accent)
        .borderRadius(10)
        .onClick((): void => {
          this.applyScenario(scenario);
        })
    }
    .width('100%')
    .padding(14)
    .linearGradient({
      angle: 120,
      colors: [[`#22${scenario.accent.substring(1)}`, 0], [C_SURFACE, 0.72]]
    })
    .borderRadius(16)
    .border({ width: 1, color: `#44${scenario.accent.substring(1)}` })
  }

  @Builder
  SceneChip(text: string, color: string) {
    Text(text)
      .fontSize(10)
      .fontColor(color)
      .padding({ left: 8, right: 8, top: 4, bottom: 4 })
      .backgroundColor('#19000000')
      .borderRadius(7)
  }

  @Builder
  ResultPanel(result: ExecutionResult) {
    Column({ space: 11 }) {
      Row() {
        Text(result.summary)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_TEXT)
          .layoutWeight(1)
        Text(formatClock(result.ranAt))
          .fontSize(9)
          .fontColor(C_MUTED)
      }
      .width('100%')

      Row({ space: 7 }) {
        this.SceneChip(`${result.environment.temperature}℃`, C_AMBER)
        this.SceneChip(`${result.environment.humidity}%`, C_ACCENT)
        this.SceneChip(`${result.environment.illuminance}lx`, C_BLUE)
        this.SceneChip(`${result.steps.length} 动作`, C_TEXT)
      }
      .width('100%')

      if (result.steps.length > 0) {
        Text('执行顺序')
          .fontSize(10)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_MUTED)
          .letterSpacing(1)
          .width('100%')
        ForEach(result.steps, (step: ExecutionStep) => {
          Row({ space: 9 }) {
            Text(`${step.order}`)
              .fontSize(11)
              .fontWeight(FontWeight.Bold)
              .fontColor(C_BG)
              .width(23)
              .height(23)
              .textAlign(TextAlign.Center)
              .backgroundColor(C_ACCENT)
              .borderRadius(12)
            Column({ space: 2 }) {
              Text(`${step.ruleName} → ${step.deviceName}`)
                .fontSize(11)
                .fontWeight(FontWeight.Bold)
                .fontColor(C_TEXT)
                .maxLines(1)
              Text(`${step.beforeText} → ${step.afterText}`)
                .fontSize(9)
                .fontColor(C_MUTED)
                .maxLines(1)
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
            Text(`P${step.priority}`)
              .fontSize(8)
              .fontColor(C_MUTED)
          }
          .width('100%')
          .padding({ top: 5, bottom: 5 })
        }, (step: ExecutionStep): string => `${step.order}-${step.ruleId}`)
      }

      if (result.conflicts.length > 0) {
        Column({ space: 6 }) {
          Row({ space: 6 }) {
            Text('!')
              .fontSize(11)
              .fontWeight(FontWeight.Bold)
              .fontColor(C_BG)
              .width(18)
              .height(18)
              .textAlign(TextAlign.Center)
              .backgroundColor(C_AMBER)
              .borderRadius(9)
            Text(`${result.conflicts.length} 个冲突动作被高优先级覆盖`)
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor(C_AMBER)
          }
          .width('100%')
          ForEach(result.conflicts, (conflict: ConflictRecord) => {
            Text(`· ${conflict.deviceName}：${conflict.reason}`)
              .fontSize(9)
              .fontColor(C_MUTED)
              .lineHeight(15)
              .width('100%')
          }, (conflict: ConflictRecord): string => `${conflict.deviceType}-${conflict.loserRuleId}`)
        }
        .width('100%')
        .padding(10)
        .backgroundColor('#12FFB86B')
        .borderRadius(10)
      }

      Text('规则判定')
        .fontSize(10)
        .fontWeight(FontWeight.Bold)
        .fontColor(C_MUTED)
        .letterSpacing(1)
        .width('100%')
      ForEach(this.matchedEvaluations(result), (evaluation: RuleEvaluation) => {
        Row({ space: 7 }) {
          Text('●')
            .fontSize(8)
            .fontColor(C_ACCENT)
          Text(evaluation.ruleName)
            .fontSize(10)
            .fontColor(C_TEXT)
          Text(evaluation.conditionText)
            .fontSize(9)
            .fontColor(C_MUTED)
            .layoutWeight(1)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(`P${evaluation.priority}`)
            .fontSize(8)
            .fontColor(C_MUTED)
        }
        .width('100%')
      }, (evaluation: RuleEvaluation): string => evaluation.ruleId)
    }
    .width('100%')
    .padding(15)
    .backgroundColor(C_SURFACE)
    .borderRadius(16)
    .border({ width: 1, color: C_BORDER })
  }

  @Builder
  LogsPage() {
    Column({ space: 12 }) {
      Row() {
        Column({ space: 3 }) {
          Text('执行日志')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(C_TEXT)
          Text(`${this.logs.length} 条记录 · 最多保留 30 条`)
            .fontSize(11)
            .fontColor(C_MUTED)
        }
        .alignItems(HorizontalAlign.Start)
        Blank()
        Text('清空')
          .fontSize(11)
          .fontColor(C_RED)
          .padding({ left: 10, right: 10, top: 7, bottom: 7 })
          .backgroundColor('#16FF7B7B')
          .borderRadius(8)
          .onClick((): void => {
            if (this.logs.length > 0) {
              this.askClearLogs();
            }
          })
      }
      .width('100%')

      if (this.logs.length === 0) {
        Column({ space: 8 }) {
          Text('暂无执行日志')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor(C_TEXT)
          Text('每次点击“运行一次联动”或载入场景，都会记录条件、动作和冲突。')
            .fontSize(11)
            .fontColor(C_MUTED)
            .lineHeight(16)
        }
        .width('100%')
        .padding(22)
        .backgroundColor(C_SURFACE)
        .borderRadius(16)
      } else {
        ForEach(this.logs, (log: ExecutionLog) => {
          this.LogCard(log)
        }, (log: ExecutionLog): string => log.id)
      }
    }
    .width('100%')
    .height('100%')
    .padding({ left: 18, right: 18, top: 4, bottom: 24 })
  }

  @Builder
  LogCard(log: ExecutionLog) {
    Column({ space: 8 }) {
      Row() {
        Column({ space: 2 }) {
          Text(log.scenarioName)
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor(C_TEXT)
          Text(formatClock(log.ranAt))
            .fontSize(9)
            .fontColor(C_MUTED)
        }
        .alignItems(HorizontalAlign.Start)
        Blank()
        Text(`${log.steps.length} 动作`)
          .fontSize(9)
          .fontColor(C_ACCENT)
        Text(this.expandedLogId === log.id ? '收起' : '展开')
          .fontSize(9)
          .fontColor(C_MUTED)
          .margin({ left: 8 })
      }
      .width('100%')
      Text(log.summary)
        .fontSize(10)
        .fontColor(C_MUTED)
        .width('100%')
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

      if (this.expandedLogId === log.id) {
        Divider().color(C_BORDER)
        ForEach(log.steps, (step: ExecutionStep) => {
          Text(`${step.order}. ${step.ruleName} · ${step.deviceName} · ${step.beforeText} → ${step.afterText}`)
            .fontSize(9)
            .fontColor(C_TEXT)
            .lineHeight(15)
            .width('100%')
        }, (step: ExecutionStep): string => `${log.id}-${step.order}`)
        if (log.conflicts.length > 0) {
          Text(`${log.conflicts.length} 个冲突被覆盖`)
            .fontSize(9)
            .fontColor(C_AMBER)
            .width('100%')
        }
      }
    }
    .width('100%')
    .padding(13)
    .backgroundColor(C_SURFACE)
    .borderRadius(14)
    .border({ width: 1, color: this.expandedLogId === log.id ? '#3354E3C1' : C_BORDER })
    .onClick((): void => {
      this.expandedLogId = this.expandedLogId === log.id ? '' : log.id;
    })
  }

  @Builder
  BottomNav() {
    Row() {
      this.NavItem(0, '总览', '◈')
      this.NavItem(1, '规则', '☰')
      this.NavItem(2, '演练', '▶')
      this.NavItem(3, '日志', '◷')
    }
    .width('100%')
    .height(64)
    .backgroundColor('#091522')
    .border({ width: { top: 1 }, color: C_BORDER })
  }

  @Builder
  NavItem(index: number, label: string, glyph: string) {
    Column({ space: 3 }) {
      Text(glyph)
        .fontSize(17)
        .fontColor(this.activeTab === index ? C_ACCENT : C_MUTED)
      Text(label)
        .fontSize(9)
        .fontWeight(this.activeTab === index ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.activeTab === index ? C_TEXT : C_MUTED)
    }
    .width('25%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .onClick((): void => {
      this.switchTab(index);
    })
  }

  @Builder
  RuleEditorSheet() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#B3000000')
        .onClick((): void => {
          this.editorVisible = false;
        })
      Column() {
        Row() {
          Column({ space: 2 }) {
            Text(this.editorIsNew ? '新建规则' : '编辑规则')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor(C_TEXT)
            Text('优先级越高，冲突时越先占用设备')
              .fontSize(9)
              .fontColor(C_MUTED)
          }
          .alignItems(HorizontalAlign.Start)
          Blank()
          Text('取消')
            .fontSize(11)
            .fontColor(C_MUTED)
            .padding(8)
            .onClick((): void => {
              this.editorVisible = false;
            })
        }
        .width('100%')
        .padding({ left: 18, right: 18, top: 16, bottom: 10 })

        Scroll() {
          Column({ space: 12 }) {
            Column({ space: 6 }) {
              Text('规则名称')
                .fontSize(10)
                .fontColor(C_MUTED)
              TextInput({ text: this.draftName, placeholder: '例如：闷热通风' })
                .height(42)
                .fontSize(13)
                .fontColor(C_TEXT)
                .placeholderColor(C_MUTED)
                .caretColor(C_ACCENT)
                .backgroundColor(C_SURFACE_2)
                .borderRadius(10)
                .onChange((value: string): void => {
                  this.draftName = value;
                  this.draftError = '';
                })
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)

            Row({ space: 8 }) {
              Column({ space: 6 }) {
                Text('匹配方式')
                  .fontSize(10)
                  .fontColor(C_MUTED)
                Row({ space: 7 }) {
                  this.ModeChip(MatchMode.ALL, '全部满足 AND')
                  this.ModeChip(MatchMode.ANY, '任一满足 OR')
                }
              }
              .alignItems(HorizontalAlign.Start)
              Blank()
              Toggle({ type: ToggleType.Switch, isOn: this.draftEnabled })
                .selectedColor(C_ACCENT)
                .switchPointColor(C_TEXT)
                .onChange((isOn: boolean): void => {
                  this.draftEnabled = isOn;
                })
            }
            .width('100%')

            Column({ space: 4 }) {
              Row() {
                Text('优先级')
                  .fontSize(10)
                  .fontColor(C_MUTED)
                Blank()
                Text(`${this.draftPriority}`)
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(C_AMBER)
              }
              .width('100%')
              Slider({ value: this.draftPriority, min: 1, max: 100, step: 1, style: SliderStyle.OutSet })
                .width('100%')
                .selectedColor(C_AMBER)
                .trackColor(C_SURFACE_2)
                .blockColor(C_TEXT)
                .trackThickness(4)
                .onChange((value: number): void => {
                  this.draftPriority = Math.round(value);
                })
            }
            .width('100%')

            Row() {
              Text(`触发条件 · ${this.draftConditions.length}/4`)
                .fontSize(12)
                .fontWeight(FontWeight.Bold)
                .fontColor(C_TEXT)
              Blank()
              Text('+ 添加')
                .fontSize(10)
                .fontColor(this.draftConditions.length >= 4 ? C_MUTED : C_ACCENT)
                .onClick((): void => {
                  this.addCondition();
                })
            }
            .width('100%')

            ForEach(this.draftConditions, (condition: RuleCondition, index: number) => {
              this.ConditionEditor(condition, index)
            }, (condition: RuleCondition, index: number): string => `condition-${index}`)

            Row() {
              Text(`设备动作 · ${this.draftActions.length}/4`)
                .fontSize(12)
                .fontWeight(FontWeight.Bold)
                .fontColor(C_TEXT)
              Blank()
              Text('+ 添加')
                .fontSize(10)
                .fontColor(this.draftActions.length >= 4 ? C_MUTED : C_ACCENT)
                .onClick((): void => {
                  this.addAction();
                })
            }
            .width('100%')

            ForEach(this.draftActions, (action: RuleAction, index: number) => {
              this.ActionEditor(action, index)
            }, (action: RuleAction, index: number): string => `action-${index}`)

            if (this.draftError.length > 0) {
              Text(this.draftError)
                .fontSize(10)
                .fontColor(C_RED)
                .width('100%')
                .padding(10)
                .backgroundColor('#16FF7B7B')
                .borderRadius(9)
            }
            Column().height(8)
          }
          .width('100%')
          .padding({ left: 18, right: 18, bottom: 12 })
        }
        .layoutWeight(1)
        .width('100%')
        .scrollBar(BarState.Off)

        Row({ space: 10 }) {
          Button('取消')
            .layoutWeight(1)
            .height(44)
            .fontSize(12)
            .fontColor(C_MUTED)
            .backgroundColor(C_SURFACE_2)
            .borderRadius(13)
            .onClick((): void => {
              this.editorVisible = false;
            })
          Button('保存规则')
            .layoutWeight(2)
            .height(44)
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor(C_BG)
            .backgroundColor(C_ACCENT)
            .borderRadius(13)
            .onClick((): void => {
              this.saveDraft();
            })
        }
        .width('100%')
        .padding({ left: 18, right: 18, top: 10, bottom: 16 })
        .backgroundColor('#0A1724')
      }
      .width('100%')
      .height('92%')
      .backgroundColor('#0A1724')
      .borderRadius({ topLeft: 26, topRight: 26 })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  ModeChip(mode: MatchMode, label: string) {
    Text(label)
      .fontSize(10)
      .fontColor(this.draftMode === mode ? C_BG : C_MUTED)
      .padding({ left: 10, right: 10, top: 7, bottom: 7 })
      .backgroundColor(this.draftMode === mode ? C_ACCENT : C_SURFACE_2)
      .borderRadius(9)
      .onClick((): void => {
        this.draftMode = mode;
        this.draftError = '';
      })
  }

  @Builder
  MetricChip(index: number, metric: Metric, selected: boolean) {
    Text(metricLabel(metric))
      .fontSize(10)
      .fontColor(selected ? C_BG : C_MUTED)
      .padding({ left: 10, right: 10, top: 6, bottom: 6 })
      .backgroundColor(selected ? C_ACCENT : C_SURFACE_2)
      .borderRadius(9)
      .onClick((): void => {
        this.updateConditionMetric(index, metric);
      })
  }

  @Builder
  OpChip(index: number, op: CompareOp, selected: boolean) {
    Text(opLabel(op))
      .fontSize(11)
      .fontColor(selected ? C_BG : C_MUTED)
      .width(34)
      .height(28)
      .textAlign(TextAlign.Center)
      .backgroundColor(selected ? C_BLUE : C_SURFACE_2)
      .borderRadius(8)
      .onClick((): void => {
        this.updateConditionOp(index, op);
      })
  }

  @Builder
  ConditionEditor(condition: RuleCondition, index: number) {
    Column({ space: 7 }) {
      Row() {
        Text(`条件 ${index + 1}`)
          .fontSize(10)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_ACCENT)
        Blank()
        Text('删除')
          .fontSize(9)
          .fontColor(C_RED)
          .onClick((): void => {
            this.removeCondition(index);
          })
      }
      .width('100%')

      Row({ space: 6 }) {
        this.MetricChip(index, Metric.TEMPERATURE, condition.metric === Metric.TEMPERATURE)
        this.MetricChip(index, Metric.HUMIDITY, condition.metric === Metric.HUMIDITY)
        this.MetricChip(index, Metric.ILLUMINANCE, condition.metric === Metric.ILLUMINANCE)
      }
      .width('100%')

      Row({ space: 6 }) {
        this.OpChip(index, CompareOp.GTE, condition.op === CompareOp.GTE)
        this.OpChip(index, CompareOp.GT, condition.op === CompareOp.GT)
        this.OpChip(index, CompareOp.LTE, condition.op === CompareOp.LTE)
        this.OpChip(index, CompareOp.LT, condition.op === CompareOp.LT)
        Blank()
        Text(`${condition.value}${metricUnit(condition.metric)}`)
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_TEXT)
      }
      .width('100%')

      Slider({
        value: condition.value,
        min: metricMin(condition.metric),
        max: metricMax(condition.metric),
        step: metricStep(condition.metric),
        style: SliderStyle.OutSet
      })
        .width('100%')
        .selectedColor(C_ACCENT)
        .trackColor(C_SURFACE_2)
        .blockColor(C_TEXT)
        .trackThickness(3)
        .onChange((value: number): void => {
          this.updateConditionValue(index, value);
        })
    }
    .width('100%')
    .padding(12)
    .backgroundColor(C_SURFACE)
    .borderRadius(12)
    .border({ width: 1, color: C_BORDER })
  }

  @Builder
  ActionDeviceChip(index: number, type: DeviceType, selected: boolean) {
    Text(deviceTypeLabel(type))
      .fontSize(10)
      .fontColor(selected ? C_BG : C_MUTED)
      .padding({ left: 9, right: 9, top: 6, bottom: 6 })
      .backgroundColor(selected ? deviceAccent(type) : C_SURFACE_2)
      .borderRadius(9)
      .onClick((): void => {
        this.updateActionDevice(index, type);
      })
  }

  @Builder
  ActionEditor(action: RuleAction, index: number) {
    Column({ space: 7 }) {
      Row() {
        Text(`动作 ${index + 1}`)
          .fontSize(10)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_AMBER)
        Blank()
        Text('删除')
          .fontSize(9)
          .fontColor(C_RED)
          .onClick((): void => {
            this.removeAction(index);
          })
      }
      .width('100%')

      Row({ space: 5 }) {
        this.ActionDeviceChip(index, DeviceType.LIGHT, action.deviceType === DeviceType.LIGHT)
        this.ActionDeviceChip(index, DeviceType.FAN, action.deviceType === DeviceType.FAN)
        this.ActionDeviceChip(index, DeviceType.AC, action.deviceType === DeviceType.AC)
        this.ActionDeviceChip(index, DeviceType.HUMIDIFIER, action.deviceType === DeviceType.HUMIDIFIER)
      }
      .width('100%')

      Row({ space: 8 }) {
        Toggle({ type: ToggleType.Switch, isOn: action.power })
          .selectedColor(C_ACCENT)
          .switchPointColor(C_TEXT)
          .width(40)
          .height(22)
          .onChange((isOn: boolean): void => {
            this.updateActionPower(index, isOn);
          })
        Text(action.power ? '开启设备' : '关闭设备')
          .fontSize(11)
          .fontColor(action.power ? C_TEXT : C_MUTED)
        Blank()
        if (action.power && action.deviceType === DeviceType.AC) {
          Text(`目标 ${action.target}℃`)
            .fontSize(10)
            .fontColor(C_BLUE)
        } else if (action.power && (action.deviceType === DeviceType.LIGHT || action.deviceType === DeviceType.FAN)) {
          Text(`档位 ${action.level}%`)
            .fontSize(10)
            .fontColor(deviceAccent(action.deviceType))
        }
      }
      .width('100%')

      if (action.power && action.deviceType === DeviceType.AC) {
        Slider({ value: action.target, min: 16, max: 30, step: 1, style: SliderStyle.OutSet })
          .width('100%')
          .selectedColor(C_BLUE)
          .trackColor(C_SURFACE_2)
          .blockColor(C_TEXT)
          .trackThickness(3)
          .onChange((value: number): void => {
            this.updateActionTarget(index, value);
          })
      } else if (action.power && (action.deviceType === DeviceType.LIGHT || action.deviceType === DeviceType.FAN)) {
        Slider({ value: action.level, min: 0, max: 100, step: 5, style: SliderStyle.OutSet })
          .width('100%')
          .selectedColor(deviceAccent(action.deviceType))
          .trackColor(C_SURFACE_2)
          .blockColor(C_TEXT)
          .trackThickness(3)
          .onChange((value: number): void => {
            this.updateActionLevel(index, value);
          })
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor(C_SURFACE)
    .borderRadius(12)
    .border({ width: 1, color: C_BORDER })
  }

  @Builder
  ConfirmSheet() {
    Stack({ alignContent: Alignment.Center }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#B3000000')
        .onClick((): void => {
          this.confirmVisible = false;
        })
      Column({ space: 12 }) {
        Text(this.confirmTitle)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_TEXT)
          .width('100%')
        Text(this.confirmMessage)
          .fontSize(11)
          .fontColor(C_MUTED)
          .lineHeight(17)
          .width('100%')
        Row({ space: 10 }) {
          Button('取消')
            .layoutWeight(1)
            .height(40)
            .fontSize(12)
            .fontColor(C_MUTED)
            .backgroundColor(C_SURFACE_2)
            .borderRadius(11)
            .onClick((): void => {
              this.confirmVisible = false;
            })
          Button('确认')
            .layoutWeight(1)
            .height(40)
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(C_TEXT)
            .backgroundColor(C_RED)
            .borderRadius(11)
            .onClick((): void => {
              this.doConfirm();
            })
        }
        .width('100%')
      }
      .width('82%')
      .padding(18)
      .backgroundColor('#0D1B2A')
      .borderRadius(18)
      .border({ width: 1, color: C_BORDER })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  Toast() {
    Column() {
      Text(this.toastText)
        .fontSize(11)
        .fontColor(C_TEXT)
        .maxLines(3)
        .padding({ left: 15, right: 15, top: 10, bottom: 10 })
        .backgroundColor('#F20D1B2A')
        .borderRadius(11)
        .border({ width: 1, color: C_BORDER })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.End)
    .alignItems(HorizontalAlign.Center)
    .padding({ left: 24, right: 24, bottom: 84 })
    .hitTestBehavior(HitTestMode.None)
  }

  @Builder
  LoadingOverlay() {
    Column({ space: 12 }) {
      LoadingProgress()
        .width(42)
        .height(42)
        .color(C_ACCENT)
      Text('正在载入本地存档')
        .fontSize(12)
        .fontColor(C_MUTED)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor(C_BG)
  }
}
