/**
 * 智舍联动 - 领域模型
 * 所有可持久化对象均为纯数据类，便于 JSON 编解码与单元测试。
 */

export enum DeviceType {
  LIGHT = 'light',
  FAN = 'fan',
  AC = 'ac',
  HUMIDIFIER = 'humidifier'
}

export enum Metric {
  TEMPERATURE = 'temperature',
  HUMIDITY = 'humidity',
  ILLUMINANCE = 'illuminance'
}

export enum CompareOp {
  GT = '>',
  GTE = '>=',
  LT = '<',
  LTE = '<='
}

export enum MatchMode {
  ALL = 'all',
  ANY = 'any'
}

export class RuleCondition {
  metric: Metric;
  op: CompareOp;
  value: number;

  constructor(metric: Metric, op: CompareOp, value: number) {
    this.metric = metric;
    this.op = op;
    this.value = value;
  }
}

export class RuleAction {
  deviceType: DeviceType;
  power: boolean;
  level: number;
  target: number;

  constructor(deviceType: DeviceType, power: boolean, level: number, target: number) {
    this.deviceType = deviceType;
    this.power = power;
    this.level = level;
    this.target = target;
  }
}

export class AutomationRule {
  id: string;
  name: string;
  enabled: boolean;
  priority: number;
  matchMode: MatchMode;
  conditions: RuleCondition[];
  actions: RuleAction[];
  createdAt: number;
  updatedAt: number;

  constructor(id: string, name: string, enabled: boolean, priority: number, matchMode: MatchMode,
    conditions: RuleCondition[], actions: RuleAction[], createdAt: number, updatedAt: number) {
    this.id = id;
    this.name = name;
    this.enabled = enabled;
    this.priority = priority;
    this.matchMode = matchMode;
    this.conditions = conditions;
    this.actions = actions;
    this.createdAt = createdAt;
    this.updatedAt = updatedAt;
  }
}

export class Device {
  id: string;
  type: DeviceType;
  name: string;
  room: string;
  isOn: boolean;
  level: number;
  target: number;
  updatedAt: number;

  constructor(id: string, type: DeviceType, name: string, room: string, isOn: boolean,
    level: number, target: number, updatedAt: number) {
    this.id = id;
    this.type = type;
    this.name = name;
    this.room = room;
    this.isOn = isOn;
    this.level = level;
    this.target = target;
    this.updatedAt = updatedAt;
  }
}

export class EnvironmentState {
  temperature: number;
  humidity: number;
  illuminance: number;

  constructor(temperature: number, humidity: number, illuminance: number) {
    this.temperature = temperature;
    this.humidity = humidity;
    this.illuminance = illuminance;
  }
}

export class Scenario {
  id: string;
  name: string;
  subtitle: string;
  temperature: number;
  humidity: number;
  illuminance: number;
  accent: string;

  constructor(id: string, name: string, subtitle: string, temperature: number,
    humidity: number, illuminance: number, accent: string) {
    this.id = id;
    this.name = name;
    this.subtitle = subtitle;
    this.temperature = temperature;
    this.humidity = humidity;
    this.illuminance = illuminance;
    this.accent = accent;
  }
}

export class RuleEvaluation {
  ruleId: string;
  ruleName: string;
  priority: number;
  matched: boolean;
  conditionText: string;
  actionText: string;

  constructor(ruleId: string, ruleName: string, priority: number, matched: boolean,
    conditionText: string, actionText: string) {
    this.ruleId = ruleId;
    this.ruleName = ruleName;
    this.priority = priority;
    this.matched = matched;
    this.conditionText = conditionText;
    this.actionText = actionText;
  }
}

export class ExecutionStep {
  order: number;
  ruleId: string;
  ruleName: string;
  priority: number;
  deviceType: DeviceType;
  deviceName: string;
  actionText: string;
  beforeText: string;
  afterText: string;

  constructor(order: number, ruleId: string, ruleName: string, priority: number,
    deviceType: DeviceType, deviceName: string, actionText: string, beforeText: string, afterText: string) {
    this.order = order;
    this.ruleId = ruleId;
    this.ruleName = ruleName;
    this.priority = priority;
    this.deviceType = deviceType;
    this.deviceName = deviceName;
    this.actionText = actionText;
    this.beforeText = beforeText;
    this.afterText = afterText;
  }
}

export class ConflictRecord {
  deviceType: DeviceType;
  deviceName: string;
  winnerRuleId: string;
  winnerRuleName: string;
  winnerPriority: number;
  loserRuleId: string;
  loserRuleName: string;
  loserPriority: number;
  reason: string;

  constructor(deviceType: DeviceType, deviceName: string, winnerRuleId: string, winnerRuleName: string,
    winnerPriority: number, loserRuleId: string, loserRuleName: string, loserPriority: number, reason: string) {
    this.deviceType = deviceType;
    this.deviceName = deviceName;
    this.winnerRuleId = winnerRuleId;
    this.winnerRuleName = winnerRuleName;
    this.winnerPriority = winnerPriority;
    this.loserRuleId = loserRuleId;
    this.loserRuleName = loserRuleName;
    this.loserPriority = loserPriority;
    this.reason = reason;
  }
}

export class ExecutionResult {
  ranAt: number;
  scenarioName: string;
  environment: EnvironmentState;
  evaluations: RuleEvaluation[];
  steps: ExecutionStep[];
  conflicts: ConflictRecord[];
  summary: string;
  devices: Device[];

  constructor(ranAt: number, scenarioName: string, environment: EnvironmentState,
    evaluations: RuleEvaluation[], steps: ExecutionStep[], conflicts: ConflictRecord[],
    summary: string, devices: Device[]) {
    this.ranAt = ranAt;
    this.scenarioName = scenarioName;
    this.environment = environment;
    this.evaluations = evaluations;
    this.steps = steps;
    this.conflicts = conflicts;
    this.summary = summary;
    this.devices = devices;
  }
}

export class ExecutionLog {
  id: string;
  ranAt: number;
  scenarioName: string;
  environment: EnvironmentState;
  evaluations: RuleEvaluation[];
  steps: ExecutionStep[];
  conflicts: ConflictRecord[];
  summary: string;

  constructor(id: string, ranAt: number, scenarioName: string, environment: EnvironmentState,
    evaluations: RuleEvaluation[], steps: ExecutionStep[], conflicts: ConflictRecord[], summary: string) {
    this.id = id;
    this.ranAt = ranAt;
    this.scenarioName = scenarioName;
    this.environment = environment;
    this.evaluations = evaluations;
    this.steps = steps;
    this.conflicts = conflicts;
    this.summary = summary;
  }
}

export class PersistedState {
  schemaVersion: number;
  rules: AutomationRule[];
  devices: Device[];
  environment: EnvironmentState;
  scenarios: Scenario[];
  logs: ExecutionLog[];
  lastScenario: string;

  constructor(schemaVersion: number, rules: AutomationRule[], devices: Device[],
    environment: EnvironmentState, scenarios: Scenario[], logs: ExecutionLog[], lastScenario: string) {
    this.schemaVersion = schemaVersion;
    this.rules = rules;
    this.devices = devices;
    this.environment = environment;
    this.scenarios = scenarios;
    this.logs = logs;
    this.lastScenario = lastScenario;
  }
}

export function deviceTypeLabel(type: DeviceType): string {
  if (type === DeviceType.LIGHT) {
    return '主灯';
  }
  if (type === DeviceType.FAN) {
    return '循环扇';
  }
  if (type === DeviceType.AC) {
    return '空调';
  }
  return '加湿器';
}

export function deviceGlyph(type: DeviceType): string {
  if (type === DeviceType.LIGHT) {
    return '☀';
  }
  if (type === DeviceType.FAN) {
    return '✳';
  }
  if (type === DeviceType.AC) {
    return '❄';
  }
  return '◌';
}

export function deviceAccent(type: DeviceType): string {
  if (type === DeviceType.LIGHT) {
    return '#FFB86B';
  }
  if (type === DeviceType.FAN) {
    return '#4FE3C1';
  }
  if (type === DeviceType.AC) {
    return '#7FB6FF';
  }
  return '#B69CFF';
}

export function metricLabel(metric: Metric): string {
  if (metric === Metric.TEMPERATURE) {
    return '温度';
  }
  if (metric === Metric.HUMIDITY) {
    return '湿度';
  }
  return '光照';
}

export function metricUnit(metric: Metric): string {
  if (metric === Metric.TEMPERATURE) {
    return '℃';
  }
  if (metric === Metric.HUMIDITY) {
    return '%';
  }
  return 'lx';
}

export function metricMin(metric: Metric): number {
  if (metric === Metric.TEMPERATURE) {
    return 10;
  }
  if (metric === Metric.HUMIDITY) {
    return 0;
  }
  return 0;
}

export function metricMax(metric: Metric): number {
  if (metric === Metric.TEMPERATURE) {
    return 40;
  }
  if (metric === Metric.HUMIDITY) {
    return 100;
  }
  return 1200;
}

export function metricStep(metric: Metric): number {
  if (metric === Metric.ILLUMINANCE) {
    return 10;
  }
  return 1;
}

export function opLabel(op: CompareOp): string {
  if (op === CompareOp.GT) {
    return '>';
  }
  if (op === CompareOp.GTE) {
    return '≥';
  }
  if (op === CompareOp.LT) {
    return '<';
  }
  return '≤';
}

export function matchModeLabel(mode: MatchMode): string {
  return mode === MatchMode.ALL ? '全部满足' : '任一满足';
}

export function conditionText(condition: RuleCondition): string {
  return `${metricLabel(condition.metric)} ${opLabel(condition.op)} ${condition.value}${metricUnit(condition.metric)}`;
}

export function conditionsText(rule: AutomationRule): string {
  const parts: string[] = [];
  for (let i = 0; i < rule.conditions.length; i++) {
    parts.push(conditionText(rule.conditions[i]));
  }
  const joiner: string = rule.matchMode === MatchMode.ALL ? ' 且 ' : ' 或 ';
  return parts.join(joiner);
}

export function actionText(action: RuleAction): string {
  let text: string = `${deviceTypeLabel(action.deviceType)}${action.power ? '开启' : '关闭'}`;
  if (action.power && (action.deviceType === DeviceType.LIGHT || action.deviceType === DeviceType.FAN)) {
    text += ` · ${action.level}%`;
  }
  if (action.power && action.deviceType === DeviceType.AC && action.target > 0) {
    text += ` · ${action.target}℃`;
  }
  return text;
}

export function actionsText(rule: AutomationRule): string {
  const parts: string[] = [];
  for (let i = 0; i < rule.actions.length; i++) {
    parts.push(actionText(rule.actions[i]));
  }
  return parts.join('；');
}

export function deviceStateText(device: Device): string {
  if (!device.isOn) {
    return '已关闭';
  }
  if (device.type === DeviceType.LIGHT) {
    return `亮度 ${device.level}%`;
  }
  if (device.type === DeviceType.FAN) {
    return `风速 ${device.level}%`;
  }
  if (device.type === DeviceType.AC) {
    return `制冷 ${device.target}℃`;
  }
  return '加湿中';
}

export function cloneEnvironment(env: EnvironmentState): EnvironmentState {
  return new EnvironmentState(env.temperature, env.humidity, env.illuminance);
}

export function cloneRule(rule: AutomationRule): AutomationRule {
  const conditions: RuleCondition[] = [];
  for (let i = 0; i < rule.conditions.length; i++) {
    const c: RuleCondition = rule.conditions[i];
    conditions.push(new RuleCondition(c.metric, c.op, c.value));
  }
  const actions: RuleAction[] = [];
  for (let i = 0; i < rule.actions.length; i++) {
    const a: RuleAction = rule.actions[i];
    actions.push(new RuleAction(a.deviceType, a.power, a.level, a.target));
  }
  return new AutomationRule(rule.id, rule.name, rule.enabled, rule.priority, rule.matchMode,
    conditions, actions, rule.createdAt, rule.updatedAt);
}

export function cloneDevice(device: Device): Device {
  return new Device(device.id, device.type, device.name, device.room, device.isOn,
    device.level, device.target, device.updatedAt);
}

export function newId(prefix: string): string {
  return `${prefix}-${Date.now().toString(36)}-${Math.floor(Math.random() * 100000).toString(36)}`;
}

export function formatClock(timestamp: number): string {
  const date: Date = new Date(timestamp);
  const month: number = date.getMonth() + 1;
  const day: number = date.getDate();
  const hour: string = date.getHours() < 10 ? `0${date.getHours()}` : `${date.getHours()}`;
  const minute: string = date.getMinutes() < 10 ? `0${date.getMinutes()}` : `${date.getMinutes()}`;
  return `${month}/${day} ${hour}:${minute}`;
}
