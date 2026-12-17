import { AppColors } from '../common/Theme';

@Component
export struct FieldLabel {
  @Prop labelTitle: string = '';
  @Prop labelHint: string = '';

  build() {
    Row() {
      Text('*')
        .fontSize(14)
        .fontColor(AppColors.DANGER)
        .margin({ right: 4 })
      Text(this.labelTitle)
        .fontSize(14.5)
        .fontWeight(FontWeight.Medium)
        .fontColor(AppColors.TEXT_PRIMARY)
      Text(this.labelHint)
        .fontSize(11.5)
        .fontColor(AppColors.TEXT_MUTED)
        .margin({ left: 8, top: 1 })
    }
    .width('100%')
    .margin({ bottom: 8 })
    .alignItems(VerticalAlign.Center)
  }
}
