import { AppColors } from '../common/Theme';
import { StarterStep } from '../model/Models';

@Component
export struct RejectView {
  message: string = '';
  studentName: string = '';
  starterSteps: StarterStep[] = [];
  onBack: () => void = () => {};

  private defaultSteps(): StarterStep[] {
    const steps: StarterStep[] = [];
    const first: StarterStep = new StarterStep();
    first.title = '打好基础';
    first.detail = '先熟悉电脑基本操作与打字，了解文件、文件夹和浏览器搜索技巧。';
    steps.push(first);
    const second: StarterStep = new StarterStep();
    second.title = '选一门入门语言';
    second.detail = '从 Python 或 JavaScript 入手，每天投入 30–60 分钟跟练基础语法。';
    steps.push(second);
    const third: StarterStep = new StarterStep();
    third.title = '做一个小作品';
    third.detail = '用学到的知识完成一个计算器、待办清单或简单网页，并记录学习过程。';
    steps.push(third);
    const fourth: StarterStep = new StarterStep();
    fourth.title = '之后再系统进阶';
    fourth.detail = '基础扎实后回到这里重新规划，我们会按你的实际情况安排 8 个学习阶段。';
    steps.push(fourth);
    return steps;
  }

  private displaySteps(): StarterStep[] {
    return this.starterSteps.length > 0 ? this.starterSteps : this.defaultSteps();
  }

  @Builder
  StepRow(step: StarterStep, index: number) {
    Row() {
      Stack() {
        Text((index + 1).toString())
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.WHITE)
      }
      .width(26)
      .height(26)
      .borderRadius(13)
      .linearGradient({
        angle: 135,
        colors: [[AppColors.PRIMARY, 0.0], [AppColors.PRIMARY_LIGHT, 1.0]]
      })
      .margin({ top: 1, right: 12 })

      Column() {
        Text(step.title)
          .fontSize(14.5)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.TEXT_PRIMARY)
          .width('100%')
        Text(step.detail)
          .fontSize(13)
          .lineHeight(20)
          .fontColor(AppColors.TEXT_SECONDARY)
          .margin({ top: 4 })
          .width('100%')
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
    .margin({ top: index === 0 ? 0 : 16 })
  }

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Row() {
          SymbolGlyph($r('sys.symbol.chevron_left'))
            .fontSize(20)
            .fontColor([AppColors.WHITE])
        }
        .width(38)
        .height(38)
        .borderRadius(19)
        .justifyContent(FlexAlign.Center)
        .backgroundColor('rgba(255,255,255,0.16)')
        .onClick(() => {
          this.onBack();
        })

        Text('起步建议')
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.WHITE)
          .margin({ left: 12 })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor(AppColors.PRIMARY_DEEP)

      Scroll() {
        Column() {
          // 插画
          Stack() {
            Circle()
              .width(150)
              .height(150)
              .fill('#ECEBFF')
            Circle()
              .width(104)
              .height(104)
              .fill('#DCDAFF')
            SymbolGlyph($r('sys.symbol.compass'))
              .fontSize(52)
              .fontColor([AppColors.PRIMARY])
          }
          .margin({ top: 36 })

          Text('一份适合你的起步建议')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.TEXT_PRIMARY)
            .margin({ top: 20 })

          Text(this.studentName.length > 0
            ? (this.studentName.endsWith('同学') ? this.studentName : this.studentName + '同学') + '，感谢你认真填写学习档案'
            : '感谢你认真填写学习档案')
            .fontSize(13)
            .fontColor(AppColors.TEXT_MUTED)
            .margin({ top: 8 })

          // 后端返回的温和提示
          Column() {
            Text('“')
              .fontSize(40)
              .fontWeight(FontWeight.Bold)
              .fontColor('#C9C7FA')
              .height(34)
              .width('100%')
              .textAlign(TextAlign.Start)

            Text(this.message)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.TEXT_PRIMARY)
              .lineHeight(27)
              .textAlign(TextAlign.Center)
              .width('100%')
              .margin({ top: 4 })
          }
          .width('100%')
          .padding({ left: 22, right: 22, top: 16, bottom: 24 })
          .margin({ top: 22 })
          .backgroundColor(AppColors.CARD)
          .borderRadius(24)
          .shadow({ radius: 22, color: 'rgba(28, 33, 80, 0.07)', offsetX: 0, offsetY: 8 })

          // 可执行的起步路线
          Column() {
            Row() {
              Stack() {
                SymbolGlyph($r('sys.symbol.lightbulb_1'))
                  .fontSize(15)
                  .fontColor([AppColors.WARNING])
              }
              .width(28)
              .height(28)
              .borderRadius(9)
              .backgroundColor('#FFF6E5')

              Text('可以这样开始')
                .fontSize(14.5)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppColors.TEXT_PRIMARY)
                .margin({ left: 9 })
            }
            .width('100%')
            .margin({ bottom: 16 })

            ForEach(this.displaySteps(), (step: StarterStep, index: number) => {
              this.StepRow(step, index)
            }, (step: StarterStep, index: number) => index.toString() + '-' + step.title)
          }
          .width('100%')
          .padding(18)
          .margin({ top: 14 })
          .backgroundColor(AppColors.CARD)
          .borderRadius(20)
          .alignItems(HorizontalAlign.Start)
          .shadow({ radius: 16, color: 'rgba(28, 33, 80, 0.05)', offsetX: 0, offsetY: 5 })

          Text('起点不能决定终点，持续学习的人总会走得更远。')
            .fontSize(12.5)
            .fontColor(AppColors.TEXT_MUTED)
            .textAlign(TextAlign.Center)
            .width('100%')
            .margin({ top: 18 })

          Row() {
            Text('返回修改信息')
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.WHITE)
          }
          .width('100%')
          .height(52)
          .justifyContent(FlexAlign.Center)
          .margin({ top: 16 })
          .borderRadius(26)
          .linearGradient({
            angle: 90,
            colors: [[AppColors.PRIMARY, 0.0], [AppColors.PRIMARY_LIGHT, 1.0]]
          })
          .shadow({ radius: 16, color: 'rgba(91, 92, 240, 0.28)', offsetX: 0, offsetY: 6 })
          .onClick(() => {
            this.onBack();
          })
        }
        .width('100%')
        .padding({ left: 22, right: 22, bottom: 36 })
      }
      .layoutWeight(1)
      .width('100%')
      .align(Alignment.Top)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.BG)
  }
}
