import { AppColors } from '../common/Theme';
import { AppErrors } from '../common/AppError';
import { UiFeedback } from '../common/UiFeedback';
import { StudentInfo, StudentPlan } from '../model/Models';
import { PlanOutcome } from '../model/PlanOutcome';
import { PlanRouteParam, RejectRouteParam, RouteParams } from '../model/RouteParams';
import { PlanRepository } from '../repository/PlanRepository';
import { PlanResultView } from '../components/PlanResultView';
import { LoadingOverlay } from '../components/LoadingOverlay';
import { EmptyState } from '../components/EmptyState';

@Builder
export function PlanPageBuilder(): void {
  PlanPage();
}

@Component
struct PlanPage {
  @State plan: StudentPlan = new StudentPlan();
  @State student: StudentInfo = new StudentInfo();
  @State ready: boolean = false;
  @State loading: boolean = false;
  private navPathStack: NavPathStack = new NavPathStack();

  private async regenerate(): Promise<void> {
    if (this.loading) {
      return;
    }
    this.loading = true;
    try {
      const result = await PlanRepository.generatePlan(this.getUIContext().getHostContext(), this.student);
      if (result.outcome === PlanOutcome.PLAN) {
        this.plan = result.plan;
        UiFeedback.showToast(this.getUIContext(), '学习计划已更新');
      } else {
        const param: RejectRouteParam = new RejectRouteParam();
        param.message = result.message;
        param.studentName = this.student.name;
        param.starterSteps = result.starterSteps;
        this.navPathStack.replacePathByName('RejectPage', param, true);
      }
    } catch (err) {
      UiFeedback.showToast(this.getUIContext(), AppErrors.message(err));
    } finally {
      this.loading = false;
    }
  }

  build() {
    NavDestination() {
      Stack() {
        if (this.ready) {
          PlanResultView({
            plan: this.plan,
            student: this.student,
            onBack: () => {
              this.navPathStack.pop();
            },
            onRegenerate: () => {
              this.regenerate();
            }
          })
        } else {
          EmptyState({
            emptyTitle: '未获取到学习计划',
            emptyDescription: '计划数据可能已失效，请返回首页重新生成。',
            actionText: '返回',
            onAction: () => {
              this.navPathStack.pop();
            }
          })
        }
        if (this.loading) {
          LoadingOverlay()
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor(AppColors.BG)
    }
    .hideTitleBar(true)
    .backgroundColor(AppColors.BG)
    .onReady((context: NavDestinationContext) => {
      this.navPathStack = context.pathStack;
      const param: PlanRouteParam | null = RouteParams.readPlan(context);
      if (param !== null) {
        this.plan = param.plan;
        this.student = param.student;
        this.ready = true;
      }
    })
  }
}
