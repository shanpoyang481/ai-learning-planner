import { common } from '@kit.AbilityKit';
import { AppError } from '../common/AppError';
import { ErrorCode } from '../common/ErrorCode';
import { ErrorMessages } from '../common/ErrorMessages';
import { SavedPlanEvents } from '../common/SavedPlanEvents';
import { SavedPlanRecord } from '../model/LocalModels';
import { PlanOutcome, PlanOutcomeResult } from '../model/PlanOutcome';
import { PlanResponse, StudentInfo } from '../model/Models';
import { ApiService } from '../service/ApiService';
import { LocalStore } from '../service/LocalStore';
import { SettingsRepository } from './SettingsRepository';

export class PlanRepository {
  static async generatePlan(context: common.Context | undefined,
    student: StudentInfo): Promise<PlanOutcomeResult> {
    const serverUrl: string = await SettingsRepository.loadServerUrl(context);
    const response: PlanResponse = await ApiService.requestPlan(serverUrl, student);

    if (response.success && response.resultType === 'rejected') {
      const rejected: PlanOutcomeResult = new PlanOutcomeResult();
      rejected.outcome = PlanOutcome.REJECTED;
      rejected.message = response.message;
      rejected.starterSteps = response.starterSteps;
      return rejected;
    }

    if (response.success && response.resultType === 'plan' && response.plan !== null) {
      const record: SavedPlanRecord = new SavedPlanRecord();
      record.plan = response.plan;
      record.student = student;
      record.savedAt = Date.now();
      await LocalStore.saveLastPlan(context, record);
      SavedPlanEvents.notifyChanged();

      const result: PlanOutcomeResult = new PlanOutcomeResult();
      result.outcome = PlanOutcome.PLAN;
      result.plan = response.plan;
      return result;
    }

    const message: string = response.message.length > 0
      ? response.message : ErrorMessages.of(ErrorCode.SERVER_BUSINESS);
    throw new AppError(ErrorCode.SERVER_BUSINESS, message);
  }

  static async loadSavedPlan(context: common.Context | undefined): Promise<SavedPlanRecord | null> {
    return await LocalStore.loadLastPlan(context);
  }
}
