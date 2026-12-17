import { AppColors } from '../common/Theme';

@Component
export struct HomeHero {
  onOpenServer: () => void = () => {};

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Circle()
        .width(210)
        .height(210)
        .fill('rgba(255,255,255,0.07)')
        .position({ x: 232, y: -82 })
        .hitTestBehavior(HitTestMode.None)
      Circle()
        .width(128)
        .height(128)
        .fill('rgba(255,255,255,0.06)')
        .position({ x: -38, y: 122 })
        .hitTestBehavior(HitTestMode.None)

      Column() {
        Row() {
          Row() {
            Stack() {
              SymbolGlyph($r('sys.symbol.wand_and_stars_fill'))
                .fontSize(20)
                .fontColor([AppColors.WHITE])
            }
            .width(38)
            .height(38)
            .borderRadius(12)
            .backgroundColor('rgba(255,255,255,0.18)')

            Column() {
              Text('AI 学习规划师')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppColors.WHITE)
              Text('LEARNING PATH STUDIO')
                .fontSize(8.5)
                .letterSpacing(1.4)
                .fontColor('rgba(255,255,255,0.62)')
                .margin({ top: 2 })
            }
            .alignItems(HorizontalAlign.Start)
            .margin({ left: 10 })
          }

          Blank()

          Row() {
            SymbolGlyph($r('sys.symbol.gearshape'))
              .fontSize(15)
              .fontColor([AppColors.WHITE])
            Text('服务器')
              .fontSize(12.5)
              .fontColor(AppColors.WHITE)
              .margin({ left: 5 })
          }
          .padding({ left: 11, right: 12, top: 7, bottom: 7 })
          .borderRadius(17)
          .backgroundColor('rgba(255,255,255,0.16)')
          .onClick(() => {
            this.onOpenServer();
          })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        Text('把目标，变成\n每天可执行的计划')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.WHITE)
          .lineHeight(37)
          .margin({ top: 24 })
          .width('100%')

        Text('8 大课程阶段 · 结合你的基础与作息 · 大模型一对一规划')
          .fontSize(12.5)
          .fontColor('rgba(255,255,255,0.80)')
          .margin({ top: 10 })
          .width('100%')
      }
      .width('100%')
      .padding({ left: 22, right: 22, top: 14, bottom: 62 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .borderRadius({ bottomLeft: 34, bottomRight: 34 })
    .clip(true)
    .linearGradient({
      angle: 150,
      colors: [[AppColors.PRIMARY_DEEP, 0.0], ['#6D55F4', 0.55], [AppColors.PRIMARY_LIGHT, 1.0]]
    })
  }
}
