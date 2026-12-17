import { AppColors } from '../common/Theme';
import { FormPage } from './FormPage';

@Entry
@Component
struct Index {
  private pathStack: NavPathStack = new NavPathStack();

  build() {
    Navigation(this.pathStack) {
      FormPage({ pathStack: this.pathStack })
    }
    .mode(NavigationMode.Stack)
    .hideTitleBar(true)
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.BG)
  }
}
