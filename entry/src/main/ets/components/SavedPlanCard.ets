import { AppColors } from '../common/Theme';

@Component
export struct SavedPlanCard {
  @Prop planTitle: string = '';
  @Prop planTime: string = '';
  onOpen: () => void = () => {};

  build() {
    Row() {
      Stack() {
        SymbolGlyph($r('sys.symbol.book_pages'))
          .fontSize(18)
          .fontColor([AppColors.PRIMARY])
      }
      .width(40)
      .height(40)
      .borderRadius(13)
      .backgroundColor(AppColors.PRIMARY_SOFT)

      Column() {
        Text('继续查看上次的学习计划')
          .fontSize(13.5)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.TEXT_PRIMARY)
          .width('100%')
        Text(this.planTitle + (this.planTime.length > 0 ? ' · ' + this.planTime : ''))
          .fontSize(11.5)
          .fontColor(AppColors.TEXT_MUTED)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .margin({ top: 3 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 11 })

      SymbolGlyph($r('sys.symbol.chevron_right'))
        .fontSize(16)
        .fontColor([AppColors.TEXT_MUTED])
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 12, bottom: 12 })
    .margin({ top: 16 })
    .backgroundColor(AppColors.CARD)
    .borderRadius(18)
    .alignItems(VerticalAlign.Center)
    .shadow({ radius: 16, color: 'rgba(28, 33, 80, 0.06)', offsetX: 0, offsetY: 5 })
    .onClick(() => {
      this.onOpen();
    })
  }
}
