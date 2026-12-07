import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';

const STORE_NAME: string = 'linklab_preferences';
const STATE_KEY: string = 'linklab_state_v1';

export class PreferencesStore {
  private store: preferences.Preferences | undefined = undefined;

  async init(context: common.Context): Promise<void> {
    this.store = await preferences.getPreferences(context, STORE_NAME);
  }

  async read(): Promise<string> {
    if (this.store === undefined) {
      return '';
    }
    const value: preferences.ValueType = await this.store.get(STATE_KEY, '');
    return typeof value === 'string' ? value : '';
  }

  async write(raw: string): Promise<void> {
    if (this.store === undefined) {
      throw new Error('Preferences 尚未初始化');
    }
    await this.store.put(STATE_KEY, raw);
    await this.store.flush();
  }

  async remove(): Promise<void> {
    if (this.store !== undefined) {
      await this.store.delete(STATE_KEY);
      await this.store.flush();
    }
  }
}
