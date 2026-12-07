import { common } from '@kit.AbilityKit';
import {
  AutomationRule,
  Device,
  EnvironmentState,
  ExecutionLog,
  ExecutionResult,
  PersistedState,
  Scenario,
  cloneDevice,
  cloneEnvironment,
  cloneRule,
  newId
} from '../model/Models';
import { defaultDevices, defaultEnvironment, defaultRules, defaultScenarios, SCHEMA_VERSION } from '../model/Defaults';
import { runRules } from '../engine/RuleEngine';
import { decodeState, encodeState } from '../engine/StateCodec';
import { PreferencesStore } from '../data/PreferencesStore';
import { emitRuleExecuted } from '../common/EventBus';

const MAX_LOGS: number = 30;

export class LinkLabStore {
  rules: AutomationRule[] = [];
  devices: Device[] = [];
  environment: EnvironmentState = defaultEnvironment();
  scenarios: Scenario[] = [];
  logs: ExecutionLog[] = [];
  lastResult: ExecutionResult | undefined = undefined;
  lastScenario: string = '';
  storageNote: string = '';
  lastSavedAt: number = 0;
  loaded: boolean = false;

  private prefs: PreferencesStore = new PreferencesStore();

  async init(context: common.Context): Promise<void> {
    await this.prefs.init(context);
    const raw: string = await this.prefs.read();
    const decoded = decodeState(raw);
    this.applyState(decoded.state);
    this.storageNote = decoded.message;
    this.loaded = true;
    console.info(`[LINKLAB] loaded rules=${this.rules.length} devices=${this.devices.length} raw=${raw.length} recovered=${decoded.recovered}`);
    if (raw.trim().length === 0) {
      await this.persist();
    }
  }

  private applyState(state: PersistedState): void {
    this.rules = [];
    for (let i = 0; i < state.rules.length; i++) {
      this.rules.push(cloneRule(state.rules[i]));
    }
    this.devices = [];
    for (let i = 0; i < state.devices.length; i++) {
      this.devices.push(cloneDevice(state.devices[i]));
    }
    this.scenarios = state.scenarios.slice();
    this.logs = state.logs.slice();
    this.environment = cloneEnvironment(state.environment);
    this.lastScenario = state.lastScenario;
    if (state.logs.length > 0) {
      const log: ExecutionLog = state.logs[0];
      this.lastResult = new ExecutionResult(log.ranAt, log.scenarioName, cloneEnvironment(log.environment),
        log.evaluations, log.steps, log.conflicts, log.summary, this.devices);
    }
  }

  toState(): PersistedState {
    return new PersistedState(SCHEMA_VERSION, this.rules.slice(), this.devices.slice(),
      cloneEnvironment(this.environment), this.scenarios.slice(), this.logs.slice(), this.lastScenario);
  }

  async persist(): Promise<void> {
    await this.prefs.write(encodeState(this.toState()));
    this.lastSavedAt = Date.now();
  }

  findRule(id: string): AutomationRule | undefined {
    for (let i = 0; i < this.rules.length; i++) {
      if (this.rules[i].id === id) {
        return this.rules[i];
      }
    }
    return undefined;
  }

  upsertRule(rule: AutomationRule): void {
    const copy: AutomationRule = cloneRule(rule);
    let replaced: boolean = false;
    for (let i = 0; i < this.rules.length; i++) {
      if (this.rules[i].id === copy.id) {
        this.rules[i] = copy;
        replaced = true;
        break;
      }
    }
    if (!replaced) {
      this.rules.push(copy);
    }
  }

  deleteRule(id: string): void {
    const next: AutomationRule[] = [];
    for (let i = 0; i < this.rules.length; i++) {
      if (this.rules[i].id !== id) {
        next.push(this.rules[i]);
      }
    }
    this.rules = next;
  }

  setRuleEnabled(id: string, enabled: boolean): void {
    for (let i = 0; i < this.rules.length; i++) {
      if (this.rules[i].id === id) {
        this.rules[i].enabled = enabled;
        this.rules[i].updatedAt = Date.now();
        return;
      }
    }
  }

  setEnvironment(temperature: number, humidity: number, illuminance: number): void {
    this.environment = new EnvironmentState(temperature, humidity, illuminance);
  }

  resetEnvironment(): void {
    this.environment = defaultEnvironment();
  }

  toggleDevice(id: string): void {
    for (let i = 0; i < this.devices.length; i++) {
      if (this.devices[i].id === id) {
        this.devices[i].isOn = !this.devices[i].isOn;
        this.devices[i].updatedAt = Date.now();
        return;
      }
    }
  }

  setDeviceLevel(id: string, level: number): void {
    for (let i = 0; i < this.devices.length; i++) {
      if (this.devices[i].id === id) {
        this.devices[i].level = level;
        this.devices[i].updatedAt = Date.now();
        return;
      }
    }
  }

  setDeviceTarget(id: string, target: number): void {
    for (let i = 0; i < this.devices.length; i++) {
      if (this.devices[i].id === id) {
        this.devices[i].target = target;
        this.devices[i].updatedAt = Date.now();
        return;
      }
    }
  }

  run(scenarioName: string): ExecutionResult {
    const result: ExecutionResult = runRules(this.rules, this.devices, this.environment, scenarioName, Date.now());
    this.devices = result.devices;
    this.lastResult = result;
    const log: ExecutionLog = new ExecutionLog(newId('log'), result.ranAt, result.scenarioName,
      result.environment, result.evaluations, result.steps, result.conflicts, result.summary);
    const nextLogs: ExecutionLog[] = [log];
    for (let i = 0; i < this.logs.length && nextLogs.length < MAX_LOGS; i++) {
      nextLogs.push(this.logs[i]);
    }
    this.logs = nextLogs;
    emitRuleExecuted(result);
    return result;
  }

  applyScenario(scenario: Scenario): ExecutionResult {
    this.environment = new EnvironmentState(scenario.temperature, scenario.humidity, scenario.illuminance);
    this.lastScenario = scenario.name;
    return this.run(scenario.name);
  }

  clearLogs(): void {
    this.logs = [];
    this.lastResult = undefined;
    this.lastScenario = '';
  }

  resetDemo(): void {
    this.rules = defaultRules();
    this.devices = defaultDevices();
    this.environment = defaultEnvironment();
    this.scenarios = defaultScenarios();
    this.logs = [];
    this.lastResult = undefined;
    this.lastScenario = '';
  }
}
