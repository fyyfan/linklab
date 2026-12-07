import {
  AutomationRule,
  CompareOp,
  ConflictRecord,
  Device,
  DeviceType,
  EnvironmentState,
  ExecutionResult,
  ExecutionStep,
  MatchMode,
  Metric,
  RuleAction,
  RuleCondition,
  RuleEvaluation,
  actionText,
  cloneDevice,
  cloneEnvironment,
  conditionText,
  conditionsText,
  deviceStateText,
  deviceTypeLabel,
  metricMax,
  metricMin
} from '../model/Models';

function isValidMetric(metric: Metric): boolean {
  return metric === Metric.TEMPERATURE || metric === Metric.HUMIDITY || metric === Metric.ILLUMINANCE;
}

function isValidOp(op: CompareOp): boolean {
  return op === CompareOp.GT || op === CompareOp.GTE || op === CompareOp.LT || op === CompareOp.LTE;
}

function isValidDeviceType(type: DeviceType): boolean {
  return type === DeviceType.LIGHT || type === DeviceType.FAN ||
    type === DeviceType.AC || type === DeviceType.HUMIDIFIER;
}

export function metricValue(environment: EnvironmentState, metric: Metric): number {
  if (metric === Metric.TEMPERATURE) {
    return environment.temperature;
  }
  if (metric === Metric.HUMIDITY) {
    return environment.humidity;
  }
  if (metric === Metric.ILLUMINANCE) {
    return environment.illuminance;
  }
  return Number.NaN;
}

export function compare(left: number, op: CompareOp, right: number): boolean {
  if (!Number.isFinite(left) || !Number.isFinite(right)) {
    return false;
  }
  if (op === CompareOp.GT) {
    return left > right;
  }
  if (op === CompareOp.GTE) {
    return left >= right;
  }
  if (op === CompareOp.LT) {
    return left < right;
  }
  if (op === CompareOp.LTE) {
    return left <= right;
  }
  return false;
}

export function evaluateCondition(condition: RuleCondition, environment: EnvironmentState): boolean {
  if (!isValidMetric(condition.metric) || !isValidOp(condition.op)) {
    return false;
  }
  return compare(metricValue(environment, condition.metric), condition.op, condition.value);
}

export function evaluateRule(rule: AutomationRule, environment: EnvironmentState): boolean {
  if (rule.conditions.length === 0) {
    return false;
  }
  if (rule.matchMode === MatchMode.ANY) {
    for (let i = 0; i < rule.conditions.length; i++) {
      if (evaluateCondition(rule.conditions[i], environment)) {
        return true;
      }
    }
    return false;
  }
  for (let i = 0; i < rule.conditions.length; i++) {
    if (!evaluateCondition(rule.conditions[i], environment)) {
      return false;
    }
  }
  return true;
}

/** 返回空字符串表示合法，否则返回可直接展示给用户的中文错误。 */
export function validateRule(rule: AutomationRule): string {
  const name: string = rule.name.trim();
  if (name.length === 0) {
    return '规则名称不能为空';
  }
  if (name.length > 20) {
    return '规则名称不能超过 20 个字符';
  }
  if (!Number.isInteger(rule.priority) || rule.priority < 1 || rule.priority > 100) {
    return '优先级必须是 1—100 的整数';
  }
  if (rule.matchMode !== MatchMode.ALL && rule.matchMode !== MatchMode.ANY) {
    return '匹配方式不合法';
  }
  if (rule.conditions.length < 1) {
    return '至少需要 1 个触发条件';
  }
  if (rule.conditions.length > 4) {
    return '最多支持 4 个触发条件';
  }
  for (let i = 0; i < rule.conditions.length; i++) {
    const condition: RuleCondition = rule.conditions[i];
    if (!isValidMetric(condition.metric)) {
      return `第 ${i + 1} 个条件的监测项不合法`;
    }
    if (!isValidOp(condition.op)) {
      return `第 ${i + 1} 个条件的比较符不合法`;
    }
    if (!Number.isFinite(condition.value)) {
      return `第 ${i + 1} 个条件的阈值必须是数字`;
    }
    if (condition.value < metricMin(condition.metric) || condition.value > metricMax(condition.metric)) {
      return `第 ${i + 1} 个条件的阈值超出合理范围`;
    }
  }
  if (rule.actions.length < 1) {
    return '至少需要 1 个设备动作';
  }
  if (rule.actions.length > 4) {
    return '最多支持 4 个设备动作';
  }
  const usedTypes: string[] = [];
  for (let i = 0; i < rule.actions.length; i++) {
    const action: RuleAction = rule.actions[i];
    if (!isValidDeviceType(action.deviceType)) {
      return `第 ${i + 1} 个动作的设备类型不合法`;
    }
    if (usedTypes.indexOf(action.deviceType) >= 0) {
      return '同一设备只能配置一个动作';
    }
    usedTypes.push(action.deviceType);
    if (action.power && (action.deviceType === DeviceType.LIGHT || action.deviceType === DeviceType.FAN)) {
      if (!Number.isFinite(action.level) || action.level < 0 || action.level > 100) {
        return `${deviceTypeLabel(action.deviceType)}的档位必须在 0—100 之间`;
      }
    }
    if (action.power && action.deviceType === DeviceType.AC) {
      if (!Number.isFinite(action.target) || action.target < 16 || action.target > 30) {
        return '空调目标温度必须在 16—30℃ 之间';
      }
    }
  }
  return '';
}

export function sortRules(rules: AutomationRule[]): AutomationRule[] {
  const copied: AutomationRule[] = rules.slice();
  copied.sort((a: AutomationRule, b: AutomationRule): number => {
    if (a.priority !== b.priority) {
      return b.priority - a.priority;
    }
    if (a.createdAt !== b.createdAt) {
      return a.createdAt - b.createdAt;
    }
    return a.id < b.id ? -1 : 1;
  });
  return copied;
}

function findDevice(devices: Device[], type: DeviceType): Device | undefined {
  for (let i = 0; i < devices.length; i++) {
    if (devices[i].type === type) {
      return devices[i];
    }
  }
  return undefined;
}

function conflictReason(winner: AutomationRule, loser: AutomationRule): string {
  if (winner.priority > loser.priority) {
    return `同一设备被多条规则控制，优先级 ${winner.priority} > ${loser.priority}，保留「${winner.name}」`;
  }
  if (winner.createdAt !== loser.createdAt) {
    return `优先级相同，按创建时间较早的规则执行，保留「${winner.name}」`;
  }
  return `优先级与创建时间相同，按规则编号稳定排序，保留「${winner.name}」`;
}

export function runRules(rules: AutomationRule[], devices: Device[], environment: EnvironmentState,
  scenarioName: string, now: number = Date.now()): ExecutionResult {
  const workingDevices: Device[] = [];
  for (let i = 0; i < devices.length; i++) {
    workingDevices.push(cloneDevice(devices[i]));
  }

  const enabledRules: AutomationRule[] = [];
  for (let i = 0; i < rules.length; i++) {
    if (rules[i].enabled) {
      enabledRules.push(rules[i]);
    }
  }
  const orderedRules: AutomationRule[] = sortRules(enabledRules);
  const evaluations: RuleEvaluation[] = [];
  const matchedRules: AutomationRule[] = [];
  for (let i = 0; i < orderedRules.length; i++) {
    const rule: AutomationRule = orderedRules[i];
    const matched: boolean = evaluateRule(rule, environment);
    evaluations.push(new RuleEvaluation(rule.id, rule.name, rule.priority, matched,
      conditionsText(rule), rule.actions.length > 0 ? actionText(rule.actions[0]) : '无动作'));
    if (matched) {
      matchedRules.push(rule);
    }
  }

  const steps: ExecutionStep[] = [];
  const conflicts: ConflictRecord[] = [];
  const claims: Map<string, ExecutionStep> = new Map<string, ExecutionStep>();
  const claimOwners: Map<string, AutomationRule> = new Map<string, AutomationRule>();

  for (let i = 0; i < matchedRules.length; i++) {
    const rule: AutomationRule = matchedRules[i];
    for (let j = 0; j < rule.actions.length; j++) {
      const action: RuleAction = rule.actions[j];
      const target: Device | undefined = findDevice(workingDevices, action.deviceType);
      if (target === undefined) {
        conflicts.push(new ConflictRecord(action.deviceType, deviceTypeLabel(action.deviceType),
          '', '', 0, rule.id, rule.name, rule.priority, '目标设备不在线，动作被跳过'));
        continue;
      }
      const key: string = action.deviceType;
      const owner: ExecutionStep | undefined = claims.get(key);
      if (owner !== undefined) {
        const winner: AutomationRule | undefined = claimOwners.get(key);
        const winnerRule: AutomationRule = winner === undefined ? rule : winner;
        conflicts.push(new ConflictRecord(action.deviceType, target.name,
          winnerRule.id, winnerRule.name, winnerRule.priority, rule.id, rule.name, rule.priority,
          conflictReason(winnerRule, rule)));
        continue;
      }

      const beforeText: string = deviceStateText(target);
      target.isOn = action.power;
      if (action.power) {
        if (action.deviceType === DeviceType.LIGHT || action.deviceType === DeviceType.FAN) {
          target.level = action.level;
        }
        if (action.deviceType === DeviceType.AC && action.target > 0) {
          target.target = action.target;
        }
      }
      target.updatedAt = now;
      const afterText: string = deviceStateText(target);
      const step: ExecutionStep = new ExecutionStep(steps.length + 1, rule.id, rule.name, rule.priority,
        action.deviceType, target.name, actionText(action), beforeText, afterText);
      steps.push(step);
      claims.set(key, step);
      claimOwners.set(key, rule);
    }
  }

  let summary: string = '';
  if (orderedRules.length === 0) {
    summary = '当前没有启用规则，本次未执行任何动作';
  } else if (matchedRules.length === 0) {
    summary = '环境读数未命中任何规则，设备保持原状';
  } else {
    summary = `命中 ${matchedRules.length} 条规则，执行 ${steps.length} 个设备动作`;
    if (conflicts.length > 0) {
      summary += `，${conflicts.length} 个冲突动作被覆盖`;
    }
  }

  return new ExecutionResult(now, scenarioName.trim().length > 0 ? scenarioName : '手动演练',
    cloneEnvironment(environment), evaluations, steps, conflicts, summary, workingDevices);
}

export function clamp(value: number, min: number, max: number): number {
  if (!Number.isFinite(value)) {
    return min;
  }
  if (value < min) {
    return min;
  }
  if (value > max) {
    return max;
  }
  return value;
}

export function deviceByType(devices: Device[], type: DeviceType): Device | undefined {
  return findDevice(devices, type);
}
