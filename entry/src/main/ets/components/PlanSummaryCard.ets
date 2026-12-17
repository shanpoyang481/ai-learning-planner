import { AppColors } from '../common/Theme';
import { StudentInfo, StudentPlan } from '../model/Models';
import { ProfileStat } from './ProfileStat';

@Component
export struct PlanSummaryCard {
  @Prop plan: StudentPlan = new StudentPlan();
  @Prop student: StudentInfo = new StudentInfo();

  build() {
    Column() {
      Column() {
        Row() {
          Text('为你定制 · ' + this.student.name)
            .fontSize(12.5)
            .fontColor('rgba(255,255,255,0.86)')
          Blank()
          SymbolGlyph($r('sys.symbol.wand_and_stars_fill'))
            .fontSize(20)
            .fontColor(['rgba(255,255,255,0.92)'])
        }
        .width('100%')

        Text(this.plan.title)
          .fontSize(25)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.WHITE)
          .lineHeight(33)
          .margin({ top: 12 })
          .width('100%')

        if (this.plan.summary.length > 0) {
          Text(this.plan.summary)
            .fontSize(13.5)
            .lineHeight(22)
            .fontColor('rgba(255,255,255,0.88)')
            .margin({ top: 10 })
            .width('100%')
        }

        if (this.plan.tags.length > 0) {
          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(this.plan.tags, (tag: string, index: number) => {
              Text(tag)
                .fontSize(12)
                .fontColor(AppColors.WHITE)
                .padding({ left: 10, right: 10, top: 5, bottom: 5 })
                .backgroundColor('rgba(255,255,255,0.18)')
                .borderRadius(12)
                .margin({ right: 8, top: 10 })
            }, (tag: string, index: number) => index.toString() + '-' + tag)
          }
          .width('100%')
        }
      }
      .width('100%')
      .padding(22)
      .borderRadius(26)
      .alignItems(HorizontalAlign.Start)
      .linearGradient({
        angle: 135,
        colors: [[AppColors.PRIMARY, 0.0], [AppColors.PRIMARY_LIGHT, 1.0]]
      })
      .shadow({ radius: 24, color: 'rgba(91, 92, 240, 0.25)', offsetX: 0, offsetY: 10 })

      Row() {
        ProfileStat({ statLabel: '学历背景', statValue: this.student.education })
        Divider()
          .vertical(true)
          .height(26)
          .color(AppColors.BORDER)
        ProfileStat({ statLabel: '年龄', statValue: this.student.age.toString() + ' 岁' })
        Divider()
          .vertical(true)
          .height(26)
          .color(AppColors.BORDER)
        ProfileStat({ statLabel: '课程阶段', statValue: this.plan.stages.length.toString() + ' 个' })
      }
      .width('100%')
      .padding({ top: 15, bottom: 15 })
      .margin({ top: 14 })
      .backgroundColor(AppColors.CARD)
      .borderRadius(18)
      .shadow({ radius: 14, color: 'rgba(28, 33, 80, 0.04)', offsetX: 0, offsetY: 4 })
    }
    .width('100%')
  }
}
