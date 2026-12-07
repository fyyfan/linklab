import { describe, it, expect } from '@ohos/hypium';
import {
  ExecutionLog,
  PersistedState
} from '../main/ets/model/Models';
import { defaultState } from '../main/ets/model/Defaults';
import { decodeState, encodeState } from '../main/ets/engine/StateCodec';
import { runRules } from '../main/ets/engine/RuleEngine';

export default function stateCodecTest() {
  describe('StateCodec', () => {
    it('normal_roundTripKeepsRulesAndChineseText', 0, () => {
      const state: PersistedState = defaultState();
      state.rules[0].name = '闷热通风·测试';
      const raw: string = encodeState(state);
      const decoded = decodeState(raw);
      expect(raw.length > 0).assertTrue();
      expect(decoded.recovered).assertFalse();
      expect(decoded.state.rules.length).assertEqual(5);
      expect(decoded.state.rules[0].name).assertEqual('闷热通风·测试');
      expect(decoded.state.rules[0].conditions.length).assertEqual(2);
    });

    it('normal_roundTripKeepsExecutionLog', 0, () => {
      const state: PersistedState = defaultState();
      const result = runRules(state.rules, state.devices, state.environment, '盛夏午后', 1000);
      const log: ExecutionLog = new ExecutionLog('log-test', result.ranAt, result.scenarioName,
        result.environment, result.evaluations, result.steps, result.conflicts, result.summary);
      state.logs = [log];
      const decoded = decodeState(encodeState(state));
      expect(decoded.state.logs.length).assertEqual(1);
      expect(decoded.state.logs[0].scenarioName).assertEqual('盛夏午后');
      expect(decoded.state.logs[0].steps.length).assertEqual(result.steps.length);
    });

    it('boundary_emptyStoreReturnsDefaultsWithoutRecoveryFlag', 0, () => {
      const decoded = decodeState('');
      expect(decoded.recovered).assertFalse();
      expect(decoded.state.rules.length).assertEqual(5);
    });

    it('exception_corruptJsonFallsBackToDefaults', 0, () => {
      const decoded = decodeState('{not a valid json');
      expect(decoded.recovered).assertTrue();
      expect(decoded.state.rules.length).assertEqual(5);
      expect(decoded.message.indexOf('无法解析') >= 0).assertTrue();
    });

    it('exception_versionMismatchFallsBackToDefaults', 0, () => {
      const decoded = decodeState('{"schemaVersion":99,"rules":[],"devices":[],"environment":{},"scenarios":[],"logs":[]}');
      expect(decoded.recovered).assertTrue();
      expect(decoded.message.indexOf('版本') >= 0).assertTrue();
      expect(decoded.state.rules.length).assertEqual(5);
    });

    it('boundary_environmentValuesAreClamped', 0, () => {
      const raw: string = '{"schemaVersion":1,"rules":[],"devices":[],"scenarios":[],"logs":[],' +
        '"environment":{"temperature":99,"humidity":-8,"illuminance":9999}}';
      const decoded = decodeState(raw);
      expect(decoded.state.environment.temperature).assertEqual(40);
      expect(decoded.state.environment.humidity).assertEqual(0);
      expect(decoded.state.environment.illuminance).assertEqual(1200);
    });

    it('boundary_emptyRuleArrayRebuildsSeedRules', 0, () => {
      const raw: string = '{"schemaVersion":1,"rules":[],"devices":[],"scenarios":[],"logs":[],' +
        '"environment":{"temperature":26,"humidity":60,"illuminance":300}}';
      const decoded = decodeState(raw);
      expect(decoded.recovered).assertTrue();
      expect(decoded.state.rules.length).assertEqual(5);
      expect(decoded.message.indexOf('规则列表为空') >= 0).assertTrue();
    });

    it('exception_brokenRulesFallBackToSeedRules', 0, () => {
      const raw: string = '{"schemaVersion":1,"rules":[{"id":"broken"}],"devices":[],"scenarios":[],"logs":[],' +
        '"environment":{"temperature":26,"humidity":60,"illuminance":300}}';
      const decoded = decodeState(raw);
      expect(decoded.recovered).assertTrue();
      expect(decoded.state.rules.length).assertEqual(5);
      expect(decoded.message.indexOf('规则数据损坏') >= 0).assertTrue();
    });
  });
}
