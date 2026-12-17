import { AppError } from '../common/AppError';
import { ErrorCode } from '../common/ErrorCode';
import { DraftData, SavedPlanRecord } from '../model/LocalModels';
import {
  HealthResponse,
  LlmStatus,
  PlanResponse,
  PlanStage,
  StarterStep,
  StudentInfo,
  StudentPlan,
  WeeklyPlanItem
} from '../model/Models';

export class JsonMapper {
  static parsePlanResponse(text: string): PlanResponse {
    const raw: PlanResponse = JsonMapper.parseObject(text) as PlanResponse;
    const hasEnvelope: boolean = typeof raw.success === 'boolean'
      || typeof raw.resultType === 'string'
      || typeof raw.message === 'string';
    if (!hasEnvelope) {
      throw new AppError(ErrorCode.INVALID_RESPONSE);
    }
    const out: PlanResponse = new PlanResponse();
    out.success = raw.success === true;
    out.message = typeof raw.message === 'string' ? raw.message : '';
    out.resultType = typeof raw.resultType === 'string'
      ? raw.resultType : (out.success ? 'plan' : 'error');
    out.starterSteps = [];
    if (Array.isArray(raw.starterSteps)) {
      for (let i = 0; i < raw.starterSteps.length; i++) {
        const rawStep: StarterStep = raw.starterSteps[i];
        const step: StarterStep = new StarterStep();
        step.title = typeof rawStep.title === 'string' ? rawStep.title : '';
        step.detail = typeof rawStep.detail === 'string' ? rawStep.detail : '';
        if (step.title.length > 0 || step.detail.length > 0) {
          out.starterSteps.push(step);
        }
      }
    }
    out.plan = raw.plan !== null && typeof raw.plan === 'object'
      ? JsonMapper.normalizePlan(raw.plan) : null;
    if (out.success && out.resultType === 'plan' && out.plan === null) {
      out.success = false;
      out.resultType = 'error';
      out.message = '后端未返回学习计划内容，请稍后重试';
    }
    return out;
  }

  static parseHealthResponse(text: string): HealthResponse {
    const raw: HealthResponse = JsonMapper.parseObject(text) as HealthResponse;
    const out: HealthResponse = new HealthResponse();
    out.status = typeof raw.status === 'string' ? raw.status : '';
    out.service = typeof raw.service === 'string' ? raw.service : '';
    out.curriculumCount = typeof raw.curriculumCount === 'number' ? raw.curriculumCount : 0;
    const llm: LlmStatus = new LlmStatus();
    if (raw.llm) {
      llm.configured = raw.llm.configured === true;
      llm.mock = raw.llm.mock === true;
      llm.model = typeof raw.llm.model === 'string' ? raw.llm.model : '';
    }
    out.llm = llm;
    return out;
  }

  static parseDraft(text: string): DraftData | null {
    const raw: DraftData = JsonMapper.parseObject(text) as DraftData;
    const hasField: boolean = typeof raw.name === 'string'
      || typeof raw.gender === 'string'
      || typeof raw.age === 'string'
      || typeof raw.educationIndex === 'number'
      || typeof raw.knowledge === 'string'
      || typeof raw.habits === 'string';
    if (!hasField) {
      return null;
    }
    const draft: DraftData = new DraftData();
    draft.name = typeof raw.name === 'string' ? raw.name : '';
    draft.gender = raw.gender === '女' ? '女' : '男';
    draft.age = typeof raw.age === 'string' ? raw.age : '';
    draft.educationIndex = typeof raw.educationIndex === 'number' ? raw.educationIndex : 1;
    draft.knowledge = typeof raw.knowledge === 'string' ? raw.knowledge : '';
    draft.habits = typeof raw.habits === 'string' ? raw.habits : '';
    return draft;
  }

  static parseSavedPlan(text: string): SavedPlanRecord | null {
    const raw: SavedPlanRecord = JsonMapper.parseObject(text) as SavedPlanRecord;
    if (!raw.plan || !Array.isArray(raw.plan.stages) || raw.plan.stages.length === 0) {
      return null;
    }
    const record: SavedPlanRecord = new SavedPlanRecord();
    record.plan = JsonMapper.normalizePlan(raw.plan);
    record.student = JsonMapper.normalizeStudent(raw.student);
    record.savedAt = typeof raw.savedAt === 'number' ? raw.savedAt : 0;
    return record;
  }

  private static parseObject(text: string): Object {
    if (text.length === 0) {
      throw new AppError(ErrorCode.INVALID_RESPONSE);
    }
    let parsed: Object | null = null;
    try {
      parsed = JSON.parse(text);
    } catch (err) {
      throw new AppError(ErrorCode.INVALID_RESPONSE);
    }
    if (parsed === null || parsed === undefined) {
      throw new AppError(ErrorCode.INVALID_RESPONSE);
    }
    return parsed;
  }

  private static normalizePlan(source: StudentPlan): StudentPlan {
    const plan: StudentPlan = new StudentPlan();
    plan.title = typeof source.title === 'string' && source.title.length > 0
      ? source.title : '你的专属学习计划';
    plan.summary = typeof source.summary === 'string' ? source.summary : '';
    plan.tags = JsonMapper.readStringArray(source.tags);
    plan.tips = JsonMapper.readStringArray(source.tips);
    plan.rawText = typeof source.rawText === 'string' ? source.rawText : '';
    plan.stages = [];
    if (Array.isArray(source.stages)) {
      for (let i = 0; i < source.stages.length; i++) {
        const rawStage: PlanStage = source.stages[i];
        const stage: PlanStage = new PlanStage();
        stage.name = typeof rawStage.name === 'string' ? rawStage.name : '';
        stage.duration = typeof rawStage.duration === 'string' ? rawStage.duration : '';
        stage.goal = typeof rawStage.goal === 'string' ? rawStage.goal : '';
        stage.practice = typeof rawStage.practice === 'string' ? rawStage.practice : '';
        stage.topics = JsonMapper.readStringArray(rawStage.topics);
        if (stage.name.length > 0) {
          plan.stages.push(stage);
        }
      }
    }
    plan.weeklyPlan = [];
    if (Array.isArray(source.weeklyPlan)) {
      for (let i = 0; i < source.weeklyPlan.length; i++) {
        const rawItem: WeeklyPlanItem = source.weeklyPlan[i];
        const item: WeeklyPlanItem = new WeeklyPlanItem();
        item.day = typeof rawItem.day === 'string' ? rawItem.day : '';
        item.focus = typeof rawItem.focus === 'string' ? rawItem.focus : '';
        item.tasks = typeof rawItem.tasks === 'string' ? rawItem.tasks : '';
        if (item.day.length > 0) {
          plan.weeklyPlan.push(item);
        }
      }
    }
    return plan;
  }

  private static normalizeStudent(source: StudentInfo): StudentInfo {
    const student: StudentInfo = new StudentInfo();
    if (!source) {
      return student;
    }
    student.name = typeof source.name === 'string' ? source.name : '';
    student.gender = typeof source.gender === 'string' ? source.gender : '男';
    student.age = typeof source.age === 'number' ? source.age : 0;
    student.education = typeof source.education === 'string' ? source.education : '本科';
    student.knowledge = typeof source.knowledge === 'string' ? source.knowledge : '';
    student.habits = typeof source.habits === 'string' ? source.habits : '';
    return student;
  }

  private static readStringArray(source: string[]): string[] {
    const result: string[] = [];
    if (!Array.isArray(source)) {
      return result;
    }
    for (let i = 0; i < source.length; i++) {
      if (typeof source[i] === 'string') {
        result.push(source[i]);
      }
    }
    return result;
  }
}
