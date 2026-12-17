import { AppColors } from '../common/Theme';

@Component
export struct PlanTipsCard {
  @Prop tips: string[] = [];

  build() {
    Column() {
      ForEach(this.tips, (tip: string, index: number) => {
        Row() {
          Stack() {
            SymbolGlyph($r('sys.symbol.checkmark'))
              .fontSize(11)
              .fontColor([AppColors.WHITE])
          }
          .width(20)
          .height(20)
          .borderRadius(10)
          .backgroundColor(AppColors.PRIMARY)
          .margin({ top: 1, right: 10 })

          Text(tip)
            .fontSize(13.5)
            .lineHeight(21)
            .fontColor(AppColors.TEXT_SECONDARY)
            .layoutWeight(1)
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)
        .margin({ top: index === 0 ? 0 : 12 })
      }, (tip: string, index: number) => index.toString() + '-' + tip)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(AppColors.CARD)
    .borderRadius(20)
    .shadow({ radius: 16, color: 'rgba(28, 33, 80, 0.05)', offsetX: 0, offsetY: 5 })
  }
}
