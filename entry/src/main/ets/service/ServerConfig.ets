import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { DEFAULT_SERVER_URL } from '../common/AppDefaults';
import { UrlUtil } from '../common/UrlUtil';

const STORE_NAME: string = 'learning_plan_settings';
const KEY_SERVER_URL: string = 'server_url';

export class ServerConfig {
  static async load(context: common.Context | undefined): Promise<string> {
    if (!context) {
      return DEFAULT_SERVER_URL;
    }
    try {
      const store: preferences.Preferences = await preferences.getPreferences(context, STORE_NAME);
      const value: preferences.ValueType = await store.get(KEY_SERVER_URL, DEFAULT_SERVER_URL);
      if (typeof value === 'string' && UrlUtil.isHttpUrl(value)) {
        return UrlUtil.normalize(value);
      }
    } catch (err) {
    }
    return DEFAULT_SERVER_URL;
  }

  static async save(context: common.Context | undefined, url: string): Promise<void> {
    if (!context) {
      return;
    }
    try {
      const store: preferences.Preferences = await preferences.getPreferences(context, STORE_NAME);
      await store.put(KEY_SERVER_URL, UrlUtil.normalize(url));
      await store.flush();
    } catch (err) {
    }
  }
}
