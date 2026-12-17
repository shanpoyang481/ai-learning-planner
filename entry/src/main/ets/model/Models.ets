/** 前端提交给后端的学生信息 */
export class StudentInfo {
  name: string = '';
  gender: string = '男';
  age: number = 0;
  education: string = '本科';
  knowledge: string = '';
  habits: string = '';
}

/** 学习路线中的单个阶段 */
export class PlanStage {
  name: string = '';
  duration: string = '';
  goal: string = '';
  topics: string[] = [];
  practice: string = '';
}

/** 每周学习节奏中的单日安排 */
export class WeeklyPlanItem {
  day: string = '';
  focus: string = '';
  tasks: string = '';
}

/** 后端返回的结构化学习计划 */
export class StudentPlan {
  title: string = '';
  summary: string = '';
  tags: string[] = [];
  stages: PlanStage[] = [];
  weeklyPlan: WeeklyPlanItem[] = [];
  tips: string[] = [];
  rawText: string = '';
}

/** 起步建议步骤（学历为「其他」时后端下发） */
export class StarterStep {
  title: string = '';
  detail: string = '';
}

/** 后端统一响应体 */
export class PlanResponse {
  success: boolean = false;
  /** plan | rejected | error */
  resultType: string = '';
  message: string = '';
  plan: StudentPlan | null = null;
  starterSteps: StarterStep[] = [];
}

/** 后端健康检查中的大模型状态（不含任何密钥） */
export class LlmStatus {
  configured: boolean = false;
  mock: boolean = false;
  model: string = '';
}

export class HealthResponse {
  status: string = '';
  service: string = '';
  curriculumCount: number = 0;
  llm: LlmStatus = new LlmStatus();
}
