import { emitter } from '@kit.BasicServicesKit';
import { ExecutionResult } from '../model/Models';

export const RULE_EXECUTED_EVENT: number = 10021;

export function emitRuleExecuted(result: ExecutionResult): void {
  const event: emitter.InnerEvent = { eventId: RULE_EXECUTED_EVENT };
  const data: emitter.EventData = {
    data: {
      summary: result.summary,
      stepCount: result.steps.length,
      conflictCount: result.conflicts.length,
      ranAt: result.ranAt
    }
  };
  emitter.emit(event, data);
}

export function onRuleExecuted(callback: (summary: string, stepCount: number) => void): void {
  const event: emitter.InnerEvent = { eventId: RULE_EXECUTED_EVENT };
  emitter.on(event, (data: emitter.EventData) => {
    const payload: Record<string, Object> = data.data as Record<string, Object>;
    const summary: Object = payload.summary;
    const stepCount: Object = payload.stepCount;
    callback(typeof summary === 'string' ? summary : '',
      typeof stepCount === 'number' ? stepCount : 0);
  });
}
