import { AppColors } from '../common/Theme';

@Component
export struct LoadingOverlay {
  build() {
    Column() {
      Column() {
        Stack({ alignContent: Alignment.Center }) {
          LoadingProgress()
            .width(42)
            .height(42)
            .color(AppColors.PRIMARY)
        }
        .width(72)
        .height(72)
        .borderRadius(24)
        .backgroundColor(AppColors.PRIMARY_SOFT)

        Text('AI 正在规划你的学习路线')
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.TEXT_PRIMARY)
          .margin({ top: 16 })

        Text('正在结合你的知识基础与作息习惯生成方案\n通常需要 10–30 秒，请稍候')
          .fontSize(12.5)
          .lineHeight(20)
          .fontColor(AppColors.TEXT_SECONDARY)
          .textAlign(TextAlign.Center)
          .margin({ top: 8 })
      }
      .width('82%')
      .padding({ left: 20, right: 20, top: 26, bottom: 26 })
      .backgroundColor(AppColors.CARD)
      .borderRadius(26)
      .alignItems(HorizontalAlign.Center)
      .shadow({ radius: 32, color: 'rgba(10, 12, 40, 0.25)', offsetX: 0, offsetY: 14 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor('rgba(15, 17, 38, 0.48)')
    .onClick(() => {
    })
  }
}
