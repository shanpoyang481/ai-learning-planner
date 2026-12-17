import { AppColors } from '../common/Theme';
import { StarterStep } from '../model/Models';
import { RejectRouteParam, RouteParams } from '../model/RouteParams';
import { RejectView } from '../components/RejectView';
import { EmptyState } from '../components/EmptyState';

@Builder
export function RejectPageBuilder(): void {
  RejectPage();
}

@Component
struct RejectPage {
  @State message: string = '';
  @State studentName: string = '';
  @State starterSteps: StarterStep[] = [];
  @State ready: boolean = false;
  private navPathStack: NavPathStack = new NavPathStack();

  build() {
    NavDestination() {
      if (this.ready) {
        RejectView({
          message: this.message,
          studentName: this.studentName,
          starterSteps: this.starterSteps,
          onBack: () => {
            this.navPathStack.pop();
          }
        })
      } else {
        EmptyState({
          emptyTitle: '未获取到起步建议',
          emptyDescription: '数据可能已失效，请返回首页重新提交。',
          actionText: '返回',
          onAction: () => {
            this.navPathStack.pop();
          }
        })
      }
    }
    .hideTitleBar(true)
    .backgroundColor(AppColors.BG)
    .onReady((context: NavDestinationContext) => {
      this.navPathStack = context.pathStack;
      const param: RejectRouteParam | null = RouteParams.readReject(context);
      if (param !== null) {
        this.message = param.message;
        this.studentName = param.studentName;
        this.starterSteps = param.starterSteps;
        this.ready = true;
      }
    })
  }
}
