import { StarterStep, StudentInfo, StudentPlan } from '../model/Models';

export class PlanRouteParam {
  plan: StudentPlan = new StudentPlan();
  student: StudentInfo = new StudentInfo();
}

export class RejectRouteParam {
  message: string = '';
  studentName: string = '';
  starterSteps: StarterStep[] = [];
}

export class RouteParams {
  static readPlan(context: NavDestinationContext): PlanRouteParam | null {
    const raw: Object | undefined = context.pathInfo.param as Object | undefined;
    if (raw === undefined || raw === null) {
      return null;
    }
    const param: PlanRouteParam = raw as PlanRouteParam;
    if (!param.plan || !param.student) {
      return null;
    }
    if (!Array.isArray(param.plan.stages)) {
      return null;
    }
    return param;
  }

  static readReject(context: NavDestinationContext): RejectRouteParam | null {
    const raw: Object | undefined = context.pathInfo.param as Object | undefined;
    if (raw === undefined || raw === null) {
      return null;
    }
    const param: RejectRouteParam = raw as RejectRouteParam;
    if (typeof param.message !== 'string' || typeof param.studentName !== 'string') {
      return null;
    }
    if (!Array.isArray(param.starterSteps)) {
      return null;
    }
    return param;
  }
}
