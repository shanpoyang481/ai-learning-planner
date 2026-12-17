import { AppColors } from '../common/Theme';

@Component
export struct EmptyState {
  @Prop emptyTitle: string = '';
  @Prop emptyDescription: string = '';
  @Prop actionText: string = '';
  onAction: () => void = () => {};

  build() {
    Column() {
      Stack() {
        SymbolGlyph($r('sys.symbol.doc_plaintext_fill_1'))
          .fontSize(30)
          .fontColor([AppColors.PRIMARY])
      }
      .width(72)
      .height(72)
      .borderRadius(24)
      .backgroundColor(AppColors.PRIMARY_SOFT)

      Text(this.emptyTitle)
        .fontSize(17)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppColors.TEXT_PRIMARY)
        .margin({ top: 16 })

      if (this.emptyDescription.length > 0) {
        Text(this.emptyDescription)
          .fontSize(12.5)
          .lineHeight(20)
          .fontColor(AppColors.TEXT_SECONDARY)
          .textAlign(TextAlign.Center)
          .margin({ top: 8 })
      }

      if (this.actionText.length > 0) {
        Button(this.actionText)
          .height(44)
          .margin({ top: 18 })
          .fontSize(14)
          .fontColor(AppColors.WHITE)
          .backgroundColor(AppColors.PRIMARY)
          .onClick(() => {
            this.onAction();
          })
      }
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .padding({ left: 32, right: 32 })
    .backgroundColor(AppColors.BG)
  }
}
