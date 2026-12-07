import {
  AutomationRule,
  Device,
  EnvironmentState,
  ExecutionLog,
  PersistedState,
  RuleAction,
  RuleCondition,
  Scenario
} from '../model/Models';
import { defaultDevices, defaultEnvironment, defaultRules, defaultScenarios, SCHEMA_VERSION } from '../model/Defaults';
import { clamp, validateRule } from '../engine/RuleEngine';

export class DecodeResult {
  state: PersistedState;
  recovered: boolean;
  message: string;

  constructor(state: PersistedState, recovered: boolean, message: string) {
    this.state = state;
    this.recovered = recovered;
    this.message = message;
  }
}

export function encodeState(state: PersistedState): string {
  return JSON.stringify(state);
}

function validNumber(value: number): boolean {
  return typeof value === 'number' && Number.isFinite(value);
}

function parseEnvironment(value: EnvironmentState): EnvironmentState {
  if (value === undefined || value === null) {
    return defaultEnvironment();
  }
  const fallback: EnvironmentState = defaultEnvironment();
  const temperature: number = validNumber(value.temperature) ? value.temperature : fallback.temperature;
  const humidity: number = validNumber(value.humidity) ? value.humidity : fallback.humidity;
  const illuminance: number = validNumber(value.illuminance) ? value.illuminance : fallback.illuminance;
  return new EnvironmentState(clamp(temperature, 10, 40), clamp(humidity, 0, 100), clamp(illuminance, 0, 1200));
}

function parseDevices(value: Device[]): Device[] | null {
  if (!Array.isArray(value) || value.length === 0) {
    return null;
  }
  const result: Device[] = [];
  for (let i = 0; i < value.length; i++) {
    const item: Device = value[i];
    if (item === undefined || item === null || typeof item.id !== 'string' || typeof item.type !== 'string') {
      return null;
    }
    result.push(new Device(item.id, item.type, typeof item.name === 'string' ? item.name : '设备',
      typeof item.room === 'string' ? item.room : 'A-302', item.isOn === true,
      validNumber(item.level) ? clamp(item.level, 0, 100) : 0,
      validNumber(item.target) ? clamp(item.target, 16, 30) : 26,
      validNumber(item.updatedAt) ? item.updatedAt : 0));
  }
  return result;
}

function parseRules(value: AutomationRule[]): AutomationRule[] | null {
  if (!Array.isArray(value) || value.length === 0) {
    return null;
  }
  const result: AutomationRule[] = [];
  for (let i = 0; i < value.length; i++) {
    const item: AutomationRule = value[i];
    if (item === undefined || item === null || typeof item.id !== 'string' || typeof item.name !== 'string') {
      continue;
    }
    if (!Array.isArray(item.conditions) || !Array.isArray(item.actions)) {
      continue;
    }
    const conditions: RuleCondition[] = [];
    for (let j = 0; j < item.conditions.length; j++) {
      const c: RuleCondition = item.conditions[j];
      if (c === undefined || c === null) {
        continue;
      }
      conditions.push(new RuleCondition(c.metric, c.op, validNumber(c.value) ? c.value : Number.NaN));
    }
    const actions: RuleAction[] = [];
    for (let j = 0; j < item.actions.length; j++) {
      const a: RuleAction = item.actions[j];
      if (a === undefined || a === null) {
        continue;
      }
      actions.push(new RuleAction(a.deviceType, a.power === true,
        validNumber(a.level) ? a.level : 0, validNumber(a.target) ? a.target : 0));
    }
    const rule: AutomationRule = new AutomationRule(item.id, item.name, item.enabled === true,
      validNumber(item.priority) ? item.priority : 50,
      item.matchMode, conditions, actions,
      validNumber(item.createdAt) ? item.createdAt : i + 1,
      validNumber(item.updatedAt) ? item.updatedAt : i + 1);
    if (validateRule(rule) === '') {
      result.push(rule);
    }
  }
  if (value.length > 0 && result.length === 0) {
    return null;
  }
  return result;
}

function parseScenarios(value: Scenario[]): Scenario[] | null {
  if (!Array.isArray(value) || value.length === 0) {
    return null;
  }
  const result: Scenario[] = [];
  for (let i = 0; i < value.length; i++) {
    const item: Scenario = value[i];
    if (item === undefined || item === null || typeof item.id !== 'string' || typeof item.name !== 'string') {
      continue;
    }
    result.push(new Scenario(item.id, item.name, typeof item.subtitle === 'string' ? item.subtitle : '',
      validNumber(item.temperature) ? clamp(item.temperature, 10, 40) : 26,
      validNumber(item.humidity) ? clamp(item.humidity, 0, 100) : 60,
      validNumber(item.illuminance) ? clamp(item.illuminance, 0, 1200) : 300,
      typeof item.accent === 'string' ? item.accent : '#4FE3C1'));
  }
  return result.length > 0 ? result : null;
}

function parseLogs(value: ExecutionLog[]): ExecutionLog[] {
  if (!Array.isArray(value)) {
    return [];
  }
  const result: ExecutionLog[] = [];
  for (let i = 0; i < value.length && result.length < 30; i++) {
    const item: ExecutionLog = value[i];
    if (item === undefined || item === null || typeof item.id !== 'string') {
      continue;
    }
    if (!validNumber(item.ranAt) || !Array.isArray(item.steps)) {
      continue;
    }
    result.push(new ExecutionLog(item.id, item.ranAt,
      typeof item.scenarioName === 'string' ? item.scenarioName : '手动演练',
      parseEnvironment(item.environment),
      Array.isArray(item.evaluations) ? item.evaluations : [],
      item.steps,
      Array.isArray(item.conflicts) ? item.conflicts : [],
      typeof item.summary === 'string' ? item.summary : ''));
  }
  return result;
}

export function decodeState(raw: string): DecodeResult {
  if (raw === undefined || raw === null || raw.trim().length === 0) {
    return new DecodeResult(defaultStateWithFreshIds(), false, '');
  }
  try {
    const parsed: PersistedState = JSON.parse(raw) as PersistedState;
    if (parsed === null || parsed === undefined || parsed.schemaVersion !== SCHEMA_VERSION) {
      return new DecodeResult(defaultStateWithFreshIds(), true, '存档版本不兼容，已载入演示数据');
    }
    const rules: AutomationRule[] | null = parseRules(parsed.rules);
    const devices: Device[] | null = parseDevices(parsed.devices);
    const scenarios: Scenario[] | null = parseScenarios(parsed.scenarios);
    let recovered: boolean = false;
    const messages: string[] = [];
    if (rules === null) {
      recovered = true;
      messages.push(Array.isArray(parsed.rules) && parsed.rules.length === 0 ? '规则列表为空' : '规则数据损坏');
    }
    if (devices === null) {
      recovered = true;
      messages.push('设备数据损坏');
    }
    if (scenarios === null) {
      recovered = true;
      messages.push('场景数据损坏');
    }
    const finalRules: AutomationRule[] = rules === null ? defaultRules() : rules;
    const finalDevices: Device[] = devices === null ? defaultDevices() : devices;
    const finalScenarios: Scenario[] = scenarios === null ? defaultScenarios() : scenarios;
    const logs: ExecutionLog[] = parseLogs(parsed.logs);
    const state: PersistedState = new PersistedState(SCHEMA_VERSION, finalRules, finalDevices,
      parseEnvironment(parsed.environment), finalScenarios, logs,
      typeof parsed.lastScenario === 'string' ? parsed.lastScenario : '');
    return new DecodeResult(state, recovered, recovered ? `部分${messages.join('、')}，已使用默认值修复` : '');
  } catch (error) {
    return new DecodeResult(defaultStateWithFreshIds(), true, '本地存档无法解析，已恢复默认数据');
  }
}

export function defaultStateWithFreshIds(): PersistedState {
  return new PersistedState(SCHEMA_VERSION, defaultRules(), defaultDevices(),
    defaultEnvironment(), defaultScenarios(), [], '');
}
