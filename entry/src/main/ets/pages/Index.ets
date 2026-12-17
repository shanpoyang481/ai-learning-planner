import { AppColors } from '../common/Theme';
import { LaunchCover } from '../components/LaunchCover';
import { FormPage } from './FormPage';

@Entry
@Component
struct Index {
  private pathStack: NavPathStack = new NavPathStack();
  @State coverVisible: boolean = true;
  @State coverOpacity: number = 1;

  aboutToAppear(): void {
    setTimeout((): void => {
      this.getUIContext().animateTo({
        duration: 480,
        curve: Curve.EaseOut,
        onFinish: (): void => {
          this.coverVisible = false;
        }
      }, (): void => {
        this.coverOpacity = 0;
      });
    }, 1500);
  }

  build() {
    Stack() {
      Navigation(this.pathStack) {
        FormPage({ pathStack: this.pathStack })
      }
      .mode(NavigationMode.Stack)
      .hideTitleBar(true)
      .width('100%')
      .height('100%')
      .backgroundColor(AppColors.BG)

      if (this.coverVisible) {
        LaunchCover({ coverOpacity: this.coverOpacity })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.PRIMARY_DEEP)
  }
}
