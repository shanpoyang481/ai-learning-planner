import { AppColors } from '../common/Theme';

@Component
export struct ErrorBanner {
  @Prop message: string = '';

  build() {
    Row() {
      SymbolGlyph($r('sys.symbol.xmark_circle_fill'))
        .fontSize(16)
        .fontColor([AppColors.DANGER])
        .margin({ top: 1 })
      Text(this.message)
        .fontSize(12.5)
        .lineHeight(19)
        .fontColor('#B83236')
        .layoutWeight(1)
        .margin({ left: 8 })
    }
    .width('100%')
    .padding(11)
    .backgroundColor(AppColors.DANGER_SOFT)
    .borderRadius(12)
    .margin({ top: 16 })
    .alignItems(VerticalAlign.Top)
  }
}
