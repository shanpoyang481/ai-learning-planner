import { AppColors } from '../common/Theme';
import { WeeklyPlanItem } from '../model/Models';

@Component
export struct WeeklyPlanCard {
  @Prop weeklyPlan: WeeklyPlanItem[] = [];

  private todayWeekday(): string {
    const labels: string[] = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
    return labels[new Date().getDay()];
  }

  private isToday(day: string): boolean {
    return day.indexOf(this.todayWeekday()) >= 0;
  }

  build() {
    Column() {
      ForEach(this.weeklyPlan, (item: WeeklyPlanItem, index: number) => {
        Column() {
          Row() {
            Row() {
              Text(item.day)
                .fontSize(12.5)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.isToday(item.day) ? AppColors.WHITE : AppColors.PRIMARY)
                .maxLines(1)
            }
            .width(56)
            .height(30)
            .justifyContent(FlexAlign.Center)
            .backgroundColor(this.isToday(item.day) ? AppColors.PRIMARY : AppColors.PRIMARY_SOFT)
            .borderRadius(10)
            .margin({ right: 12 })

            Column() {
              Row() {
                Text(item.focus)
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(AppColors.TEXT_PRIMARY)
                if (this.isToday(item.day)) {
                  Text('今天')
                    .fontSize(10.5)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(AppColors.SUCCESS)
                    .backgroundColor(AppColors.SUCCESS_SOFT)
                    .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                    .borderRadius(7)
                    .margin({ left: 8 })
                }
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)

              if (item.tasks.length > 0) {
                Text(item.tasks)
                  .fontSize(12.5)
                  .lineHeight(19)
                  .fontColor(AppColors.TEXT_SECONDARY)
                  .margin({ top: 3 })
                  .width('100%')
              }
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .alignItems(VerticalAlign.Top)

          if (index < this.weeklyPlan.length - 1) {
            Divider()
              .color(AppColors.BORDER)
              .strokeWidth(1)
              .margin({ top: 12, bottom: 12 })
          }
        }
        .width('100%')
      }, (item: WeeklyPlanItem, index: number) => index.toString() + '-' + item.day + '-' + item.focus + '-' + item.tasks)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(AppColors.CARD)
    .borderRadius(20)
    .shadow({ radius: 16, color: 'rgba(28, 33, 80, 0.05)', offsetX: 0, offsetY: 5 })
  }
}
