import { AppColors } from '../common/Theme';

@Component
export struct ProfileStat {
  @Prop statLabel: string = '';
  @Prop statValue: string = '';

  build() {
    Column() {
      Text(this.statValue)
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppColors.TEXT_PRIMARY)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      Text(this.statLabel)
        .fontSize(11.5)
        .fontColor(AppColors.TEXT_MUTED)
        .margin({ top: 4 })
    }
    .layoutWeight(1)
  }
}
