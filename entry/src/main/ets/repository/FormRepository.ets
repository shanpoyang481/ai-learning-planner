import { common } from '@kit.AbilityKit';
import { DraftData } from '../model/LocalModels';
import { LocalStore } from '../service/LocalStore';

export class FormRepository {
  static async loadDraft(context: common.Context | undefined): Promise<DraftData | null> {
    return await LocalStore.loadDraft(context);
  }

  static async saveDraft(context: common.Context | undefined, draft: DraftData): Promise<void> {
    await LocalStore.saveDraft(context, draft);
  }

  static async loadConsent(context: common.Context | undefined): Promise<boolean> {
    return await LocalStore.loadConsent(context);
  }

  static async saveConsent(context: common.Context | undefined, agreed: boolean): Promise<void> {
    await LocalStore.saveConsent(context, agreed);
  }

  static async clearLocalRecords(context: common.Context | undefined): Promise<void> {
    await LocalStore.clearRecords(context);
  }
}
