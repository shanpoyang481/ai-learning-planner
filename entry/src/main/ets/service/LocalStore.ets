import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { DraftData, SavedPlanRecord } from '../model/LocalModels';
import { JsonMapper } from './JsonMapper';

const STORE_NAME: string = 'learning_plan_local';
const KEY_DRAFT: string = 'draft';
const KEY_LAST_PLAN: string = 'last_plan';
const KEY_CONSENT: string = 'privacy_consent_v1';

export class LocalStore {
  private static async getStore(context: common.Context | undefined): Promise<preferences.Preferences | null> {
    if (!context) {
      return null;
    }
    try {
      return await preferences.getPreferences(context, STORE_NAME);
    } catch (err) {
      return null;
    }
  }

  static async loadDraft(context: common.Context | undefined): Promise<DraftData | null> {
    const store: preferences.Preferences | null = await LocalStore.getStore(context);
    if (!store) {
      return null;
    }
    try {
      const value: preferences.ValueType = await store.get(KEY_DRAFT, '');
      if (typeof value === 'string' && value.length > 0) {
        return JsonMapper.parseDraft(value);
      }
    } catch (err) {
      return null;
    }
    return null;
  }

  static async saveDraft(context: common.Context | undefined, draft: DraftData): Promise<void> {
    const store: preferences.Preferences | null = await LocalStore.getStore(context);
    if (!store) {
      return;
    }
    try {
      await store.put(KEY_DRAFT, JSON.stringify(draft));
      await store.flush();
    } catch (err) {
    }
  }

  static async loadConsent(context: common.Context | undefined): Promise<boolean> {
    const store: preferences.Preferences | null = await LocalStore.getStore(context);
    if (!store) {
      return false;
    }
    try {
      const value: preferences.ValueType = await store.get(KEY_CONSENT, false);
      return value === true;
    } catch (err) {
      return false;
    }
  }

  static async saveConsent(context: common.Context | undefined, agreed: boolean): Promise<void> {
    const store: preferences.Preferences | null = await LocalStore.getStore(context);
    if (!store) {
      return;
    }
    try {
      await store.put(KEY_CONSENT, agreed);
      await store.flush();
    } catch (err) {
    }
  }

  static async loadLastPlan(context: common.Context | undefined): Promise<SavedPlanRecord | null> {
    const store: preferences.Preferences | null = await LocalStore.getStore(context);
    if (!store) {
      return null;
    }
    try {
      const value: preferences.ValueType = await store.get(KEY_LAST_PLAN, '');
      if (typeof value === 'string' && value.length > 0) {
        return JsonMapper.parseSavedPlan(value);
      }
    } catch (err) {
      return null;
    }
    return null;
  }

  static async saveLastPlan(context: common.Context | undefined, record: SavedPlanRecord): Promise<void> {
    const store: preferences.Preferences | null = await LocalStore.getStore(context);
    if (!store) {
      return;
    }
    try {
      await store.put(KEY_LAST_PLAN, JSON.stringify(record));
      await store.flush();
    } catch (err) {
    }
  }

  static async clearRecords(context: common.Context | undefined): Promise<void> {
    const store: preferences.Preferences | null = await LocalStore.getStore(context);
    if (!store) {
      return;
    }
    try {
      await store.delete(KEY_DRAFT);
      await store.delete(KEY_LAST_PLAN);
      await store.flush();
    } catch (err) {
    }
  }
}
