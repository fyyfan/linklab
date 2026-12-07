import ruleEngineTest from './RuleEngine.test';
import stateCodecTest from './StateCodec.test';

export default function testsuite() {
  ruleEngineTest();
  stateCodecTest();
}
