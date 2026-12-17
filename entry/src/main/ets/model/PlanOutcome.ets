import { StarterStep, StudentPlan } from './Models';

export enum PlanOutcome {
  PLAN = 0,
  REJECTED = 1
}

export class PlanOutcomeResult {
  outcome: PlanOutcome = PlanOutcome.PLAN;
  plan: StudentPlan = new StudentPlan();
  message: string = '';
  starterSteps: StarterStep[] = [];
}
