import { AppColors } from '../common/Theme';
import { PlanStage } from '../model/Models';

@Component
export struct StageCard {
  @Prop stage: PlanStage = new PlanStage();
  @Prop stageIndex: number = 0;

  build() {
    Column() {
      Row() {
        Stack() {
          Text(this.stageIndex + 1 < 10 ? '0' + (this.stageIndex + 1).toString() : (this.stageIndex + 1).toString())
            .fontSize(12.5)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.WHITE)
        }
        .width(32)
        .height(32)
        .borderRadius(16)
        .linearGradient({
          angle: 135,
          colors: [[AppColors.PRIMARY, 0.0], [AppColors.PRIMARY_LIGHT, 1.0]]
        })

        Text(this.stage.name)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.TEXT_PRIMARY)
          .layoutWeight(1)
          .margin({ left: 10, right: 8 })
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        if (this.stage.duration.length > 0) {
          Text(this.stage.duration)
            .fontSize(11.5)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.PRIMARY)
            .backgroundColor(AppColors.PRIMARY_SOFT)
            .padding({ left: 9, right: 9, top: 5, bottom: 5 })
            .borderRadius(9)
        }
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      if (this.stage.goal.length > 0) {
        Text(this.stage.goal)
          .fontSize(13.5)
          .lineHeight(21)
          .fontColor(AppColors.TEXT_SECONDARY)
          .margin({ top: 10 })
          .width('100%')
      }

      if (this.stage.topics.length > 0) {
        Text('学习重点')
          .fontSize(11.5)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.TEXT_MUTED)
          .letterSpacing(0.5)
          .margin({ top: 14, bottom: 8 })
          .width('100%')

        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(this.stage.topics, (topic: string, topicIndex: number) => {
            Text(topic)
              .fontSize(12.5)
              .fontColor('#3B4060')
              .backgroundColor('#F3F4FB')
              .padding({ left: 10, right: 10, top: 6, bottom: 6 })
              .borderRadius(9)
              .margin({ right: 8, bottom: 8 })
          }, (topic: string, topicIndex: number) => topicIndex.toString() + '-' + topic)
        }
        .width('100%')
      }

      if (this.stage.practice.length > 0) {
        Row() {
          Text('实战产出')
            .fontSize(11.5)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.PRIMARY)
            .margin({ right: 8 })
          Text(this.stage.practice)
            .fontSize(12.5)
            .lineHeight(19)
            .fontColor(AppColors.TEXT_SECONDARY)
            .layoutWeight(1)
        }
        .width('100%')
        .padding(11)
        .backgroundColor('#F6F6FE')
        .borderRadius(12)
        .margin({ top: 4 })
        .alignItems(VerticalAlign.Top)
      }
    }
    .width('100%')
    .padding(17)
    .backgroundColor(AppColors.CARD)
    .borderRadius(20)
    .margin({ bottom: 12 })
    .alignItems(HorizontalAlign.Start)
    .shadow({ radius: 16, color: 'rgba(28, 33, 80, 0.05)', offsetX: 0, offsetY: 5 })
  }
}
