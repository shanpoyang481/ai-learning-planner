import { AppColors } from '../common/Theme';

@Component
export struct LaunchCover {
  @Prop coverOpacity: number = 1;

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Circle()
        .width(340)
        .height(340)
        .fill('rgba(255,255,255,0.06)')
        .position({ x: 190, y: -120 })
        .hitTestBehavior(HitTestMode.None)
      Circle()
        .width(200)
        .height(200)
        .fill('rgba(255,255,255,0.05)')
        .position({ x: -70, y: 210 })
        .hitTestBehavior(HitTestMode.None)
      Circle()
        .width(96)
        .height(96)
        .fill('rgba(255,255,255,0.07)')
        .position({ x: 300, y: 560 })
        .hitTestBehavior(HitTestMode.None)
      SymbolGlyph($r('sys.symbol.star_fill'))
        .fontSize(16)
        .fontColor(['rgba(255,255,255,0.75)'])
        .position({ x: 58, y: 132 })
        .hitTestBehavior(HitTestMode.None)
      SymbolGlyph($r('sys.symbol.star_fill'))
        .fontSize(10)
        .fontColor(['rgba(255,255,255,0.50)'])
        .position({ x: 96, y: 176 })
        .hitTestBehavior(HitTestMode.None)

      Column() {
        Stack() {
          SymbolGlyph($r('sys.symbol.wand_and_stars_fill'))
            .fontSize(38)
            .fontColor([AppColors.WHITE])
        }
        .width(84)
        .height(84)
        .borderRadius(26)
        .backgroundColor('rgba(255,255,255,0.16)')
        .border({ width: 1, color: 'rgba(255,255,255,0.30)' })

        Text('AI 学习规划师')
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.WHITE)
          .margin({ top: 20 })

        Text('LEARNING PATH STUDIO')
          .fontSize(10)
          .letterSpacing(2.6)
          .fontColor('rgba(255,255,255,0.62)')
          .margin({ top: 7 })

        Text('把目标，变成每天可执行的计划')
          .fontSize(14)
          .fontColor('rgba(255,255,255,0.85)')
          .margin({ top: 30 })

        Row({ space: 9 }) {
          Circle()
            .width(6)
            .height(6)
            .fill('rgba(255,255,255,0.35)')
          Circle()
            .width(6)
            .height(6)
            .fill('rgba(255,255,255,0.48)')
          Circle()
            .width(6)
            .height(6)
            .fill('rgba(255,255,255,0.62)')
          Circle()
            .width(6)
            .height(6)
            .fill('rgba(255,255,255,0.78)')
          SymbolGlyph($r('sys.symbol.star_fill'))
            .fontSize(17)
            .fontColor([AppColors.WHITE])
        }
        .alignItems(VerticalAlign.Center)
        .margin({ top: 30 })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
      .padding({ bottom: 46 })

      Text('8 大课程阶段 · 大模型一对一规划')
        .fontSize(11.5)
        .fontColor('rgba(255,255,255,0.58)')
        .letterSpacing(0.4)
        .margin({ bottom: 30 })
    }
    .width('100%')
    .height('100%')
    .clip(true)
    .linearGradient({
      angle: 150,
      colors: [[AppColors.PRIMARY_DEEP, 0.0], ['#6D55F4', 0.55], [AppColors.PRIMARY_LIGHT, 1.0]]
    })
    .opacity(this.coverOpacity)
  }
}
