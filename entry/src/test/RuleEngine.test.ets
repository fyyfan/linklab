import { describe, it, expect } from '@ohos/hypium';
import {
  AutomationRule,
  CompareOp,
  Device,
  DeviceType,
  EnvironmentState,
  MatchMode,
  Metric,
  RuleAction,
  RuleCondition
} from '../main/ets/model/Models';
import { defaultDevices } from '../main/ets/model/Defaults';
import { evaluateRule, runRules, validateRule } from '../main/ets/engine/RuleEngine';

function env(temperature: number, humidity: number, illuminance: number): EnvironmentState {
  return new EnvironmentState(temperature, humidity, illuminance);
}

function andRule(id: string, priority: number, createdAt: number): AutomationRule {
  return new AutomationRule(id, '闷热联动', true, priority, MatchMode.ALL,
    [
      new RuleCondition(Metric.TEMPERATURE, CompareOp.GTE, 26),
      new RuleCondition(Metric.HUMIDITY, CompareOp.GTE, 65)
    ],
    [
      new RuleAction(DeviceType.AC, true, 0, 25),
      new RuleAction(DeviceType.FAN, true, 80, 0)
    ], createdAt, createdAt);
}

function acRule(id: string, name: string, priority: number, target: number, createdAt: number): AutomationRule {
  return new AutomationRule(id, name, true, priority, MatchMode.ALL,
    [new RuleCondition(Metric.TEMPERATURE, CompareOp.GTE, 28)],
    [new RuleAction(DeviceType.AC, true, 0, target)], createdAt, createdAt);
}

export default function ruleEngineTest() {
  describe('RuleEngine', () => {
    it('normal_andRuleMatchesWhenBothConditionsHold', 0, () => {
      const rule: AutomationRule = andRule('r1', 100, 1);
      expect(evaluateRule(rule, env(30, 70, 500))).assertTrue();
    });

    it('boundary_andRuleRejectsWhenOnlyOneConditionHolds', 0, () => {
      const rule: AutomationRule = andRule('r1', 100, 1);
      expect(evaluateRule(rule, env(30, 50, 500))).assertFalse();
    });

    it('boundary_thresholdEqualityIsInclusive', 0, () => {
      const rule: AutomationRule = andRule('r1', 100, 1);
      expect(evaluateRule(rule, env(26, 65, 0))).assertTrue();
    });

    it('normal_higherPriorityWinsDeviceConflict', 0, () => {
      const high: AutomationRule = acRule('high', '高温优先', 100, 22, 100);
      const low: AutomationRule = acRule('low', '节能制冷', 80, 26, 200);
      const result = runRules([low, high], defaultDevices(), env(33, 60, 600), '冲突测试', 1000);
      const acSteps = result.steps.filter((step) => step.deviceType === DeviceType.AC);
      expect(acSteps.length).assertEqual(1);
      expect(acSteps[0].ruleName).assertEqual('高温优先');
      expect(result.conflicts.length).assertEqual(1);
      expect(result.conflicts[0].winnerRuleName).assertEqual('高温优先');
      expect(result.conflicts[0].loserRuleName).assertEqual('节能制冷');
    });

    it('boundary_equalPriorityUsesEarlierCreatedRule', 0, () => {
      const later: AutomationRule = acRule('later', '后创建', 50, 24, 200);
      const earlier: AutomationRule = acRule('earlier', '先创建', 50, 22, 100);
      const result = runRules([later, earlier], defaultDevices(), env(31, 50, 100), '同优先级', 1000);
      expect(result.steps[0].ruleName).assertEqual('先创建');
      expect(result.conflicts.length).assertEqual(1);
    });

    it('boundary_noEnabledRulesProducesEmptyResult', 0, () => {
      const rule: AutomationRule = acRule('disabled', '停用规则', 90, 24, 100);
      rule.enabled = false;
      const result = runRules([rule], defaultDevices(), env(35, 80, 100), '空规则', 1000);
      expect(result.steps.length).assertEqual(0);
      expect(result.conflicts.length).assertEqual(0);
      expect(result.summary.indexOf('没有启用规则') >= 0).assertTrue();
    });

    it('exception_invalidRuleIsRejectedWithReason', 0, () => {
      const noCondition: AutomationRule = new AutomationRule('bad1', '无条件', true, 50, MatchMode.ALL,
        [], [new RuleAction(DeviceType.LIGHT, true, 60, 0)], 1, 1);
      expect(validateRule(noCondition).indexOf('至少需要 1 个触发条件') >= 0).assertTrue();

      const noAction: AutomationRule = new AutomationRule('bad2', '无动作', true, 50, MatchMode.ALL,
        [new RuleCondition(Metric.TEMPERATURE, CompareOp.GTE, 26)], [], 1, 1);
      expect(validateRule(noAction).indexOf('至少需要 1 个设备动作') >= 0).assertTrue();

      const badTarget: AutomationRule = new AutomationRule('bad3', '温度越界', true, 50, MatchMode.ALL,
        [new RuleCondition(Metric.TEMPERATURE, CompareOp.GTE, 26)],
        [new RuleAction(DeviceType.AC, true, 0, 40)], 1, 1);
      expect(validateRule(badTarget).indexOf('16—30') >= 0).assertTrue();

      const duplicate: AutomationRule = new AutomationRule('bad4', '重复设备', true, 50, MatchMode.ALL,
        [new RuleCondition(Metric.TEMPERATURE, CompareOp.GTE, 26)],
        [
          new RuleAction(DeviceType.FAN, true, 60, 0),
          new RuleAction(DeviceType.FAN, false, 0, 0)
        ], 1, 1);
      expect(validateRule(duplicate).indexOf('同一设备') >= 0).assertTrue();
    });

    it('normal_runDoesNotMutateInputDeviceObjects', 0, () => {
      const devices: Device[] = defaultDevices();
      const beforeAc: boolean = devices[2].isOn;
      runRules([acRule('r', '制冷', 90, 24, 1)], devices, env(33, 60, 400), '不可变输入', 1000);
      expect(devices[2].isOn).assertEqual(beforeAc);
      expect(devices[2].isOn).assertFalse();
    });

    it('exception_missingDeviceIsRecordedAndSkipped', 0, () => {
      const devices: Device[] = defaultDevices();
      const noAc: Device[] = devices.filter((device) => device.type !== DeviceType.AC);
      const result = runRules([acRule('r', '制冷', 90, 24, 1)], noAc, env(35, 60, 500), '设备离线', 1000);
      expect(result.steps.length).assertEqual(0);
      expect(result.conflicts.length).assertEqual(1);
      expect(result.conflicts[0].reason.indexOf('不在线') >= 0).assertTrue();
    });
  });
}
