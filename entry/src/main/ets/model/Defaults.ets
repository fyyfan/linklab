import {
  AutomationRule,
  CompareOp,
  Device,
  DeviceType,
  EnvironmentState,
  MatchMode,
  Metric,
  PersistedState,
  RuleAction,
  RuleCondition,
  Scenario
} from './Models';

export const SCHEMA_VERSION: number = 1;

export function defaultDevices(): Device[] {
  return [
    new Device('dev-light', DeviceType.LIGHT, '主灯', 'A-302', false, 0, 0, 0),
    new Device('dev-fan', DeviceType.FAN, '循环扇', 'A-302', false, 0, 0, 0),
    new Device('dev-ac', DeviceType.AC, '空调', 'A-302', false, 56, 26, 0),
    new Device('dev-humidifier', DeviceType.HUMIDIFIER, '加湿器', 'A-302', false, 0, 0, 0)
  ];
}

export function defaultEnvironment(): EnvironmentState {
  return new EnvironmentState(29, 68, 520);
}

export function defaultRules(): AutomationRule[] {
  const hotStuff: RuleCondition[] = [
    new RuleCondition(Metric.TEMPERATURE, CompareOp.GTE, 26),
    new RuleCondition(Metric.HUMIDITY, CompareOp.GTE, 65)
  ];
  const hotActions: RuleAction[] = [
    new RuleAction(DeviceType.AC, true, 0, 25),
    new RuleAction(DeviceType.FAN, true, 80, 0)
  ];
  const highTemp: RuleCondition[] = [
    new RuleCondition(Metric.TEMPERATURE, CompareOp.GTE, 30)
  ];
  const highTempActions: RuleAction[] = [
    new RuleAction(DeviceType.AC, true, 0, 23),
    new RuleAction(DeviceType.FAN, true, 60, 0)
  ];
  const wet: RuleCondition[] = [
    new RuleCondition(Metric.HUMIDITY, CompareOp.GTE, 80)
  ];
  const wetActions: RuleAction[] = [
    new RuleAction(DeviceType.AC, true, 0, 26),
    new RuleAction(DeviceType.HUMIDIFIER, false, 0, 0)
  ];
  const dark: RuleCondition[] = [
    new RuleCondition(Metric.ILLUMINANCE, CompareOp.LT, 150)
  ];
  const darkActions: RuleAction[] = [
    new RuleAction(DeviceType.LIGHT, true, 70, 0)
  ];
  const sunny: RuleCondition[] = [
    new RuleCondition(Metric.ILLUMINANCE, CompareOp.GTE, 700),
    new RuleCondition(Metric.TEMPERATURE, CompareOp.LT, 26)
  ];
  const sunnyActions: RuleAction[] = [
    new RuleAction(DeviceType.LIGHT, false, 0, 0),
    new RuleAction(DeviceType.FAN, false, 0, 0),
    new RuleAction(DeviceType.AC, false, 0, 0),
    new RuleAction(DeviceType.HUMIDIFIER, false, 0, 0)
  ];
  return [
    new AutomationRule('rule-hot-stuff', '闷热通风', true, 100, MatchMode.ALL,
      hotStuff, hotActions, 1000, 1000),
    new AutomationRule('rule-high-temp', '高温制冷', true, 80, MatchMode.ALL,
      highTemp, highTempActions, 1100, 1100),
    new AutomationRule('rule-wet', '梅雨除湿', true, 70, MatchMode.ALL,
      wet, wetActions, 1200, 1200),
    new AutomationRule('rule-dark', '暗光照明', true, 50, MatchMode.ALL,
      dark, darkActions, 1300, 1300),
    new AutomationRule('rule-sunny', '晴日节能', true, 30, MatchMode.ALL,
      sunny, sunnyActions, 1400, 1400)
  ];
}

export function defaultScenarios(): Scenario[] {
  return [
    new Scenario('scene-summer', '盛夏午后', '高温叠高湿，检验优先级覆盖', 34, 71, 850, '#FFB86B'),
    new Scenario('scene-rainy', '梅雨深夜', '除湿与暗光照明同时触发', 24, 88, 35, '#4FE3C1'),
    new Scenario('scene-clear', '晴日空房', '光照充足且凉爽，执行节能关闭', 23, 48, 920, '#7FB6FF')
  ];
}

export function defaultState(): PersistedState {
  return new PersistedState(SCHEMA_VERSION, defaultRules(), defaultDevices(),
    defaultEnvironment(), defaultScenarios(), [], '');
}
