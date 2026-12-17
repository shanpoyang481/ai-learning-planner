import { AppColors } from '../common/Theme';

@Component
export struct ChipItem {
  @Prop chipText: string = '';
  @Prop chipActive: boolean = false;
  onSelect: () => void = () => {};

  build() {
    Text(this.chipText)
      .fontSize(12)
      .fontColor(this.chipActive ? AppColors.PRIMARY : AppColors.TEXT_SECONDARY)
      .fontWeight(this.chipActive ? FontWeight.Medium : FontWeight.Normal)
      .backgroundColor(this.chipActive ? AppColors.PRIMARY_SOFT : '#F1F2F9')
      .padding({ left: 10, right: 10, top: 6, bottom: 6 })
      .borderRadius(10)
      .margin({ right: 8, top: 8 })
      .onClick(() => {
        this.onSelect();
      })
  }
}
