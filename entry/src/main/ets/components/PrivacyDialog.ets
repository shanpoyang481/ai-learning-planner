import { AppColors } from '../common/Theme';

@Component
export struct PrivacyDialog {
  onClose: () => void = () => {};

  @Builder
  PrivacyItem(itemTitle: string, itemBody: string) {
    Column() {
      Text(itemTitle)
        .fontSize(13.5)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppColors.TEXT_PRIMARY)
        .width('100%')
      Text(itemBody)
        .fontSize(12.5)
        .lineHeight(20)
        .fontColor(AppColors.TEXT_SECONDARY)
        .margin({ top: 4 })
        .width('100%')
    }
    .width('100%')
    .margin({ top: 14 })
    .alignItems(HorizontalAlign.Start)
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Column() {
        Text('隐私说明')
          .fontSize(19)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.TEXT_PRIMARY)
          .width('100%')

        Scroll() {
          Column() {
            this.PrivacyItem(
              '我们收集哪些信息',
              '姓名（或昵称）、性别、年龄、学历、知识基础、学习习惯。这些信息仅用于为你生成个性化学习计划。'
            )
            this.PrivacyItem(
              '信息如何流转',
              '后端校验后会调用应用配置的大模型服务生成计划内容。真实姓名不会发送给大模型；后端日志只记录性别、年龄、学历等非身份字段，不保存你的档案。'
            )
            this.PrivacyItem(
              '本机保存了什么',
              '本机仅保存服务器地址、隐私同意状态、表单草稿与最近一次学习计划，方便你下次继续使用。可在首页右上角「服务器」面板中一键清除档案与计划。'
            )
            this.PrivacyItem(
              '未成年人保护',
              '未满 14 周岁的用户请在监护人阅读并同意本说明后再使用，建议仅填写昵称，不要填写真实姓名或其他联系方式。'
            )
            this.PrivacyItem(
              '关于 AI 生成内容',
              '学习计划由大模型生成，仅供学习规划参考，可能存在不准确之处，不构成就业、薪资或考试结果的承诺。'
            )
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .constraintSize({ maxHeight: 520 })
        .scrollBar(BarState.Off)
        .margin({ top: 4 })

        Row() {
          Text('我已知晓')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.WHITE)
        }
        .width('100%')
        .height(48)
        .justifyContent(FlexAlign.Center)
        .borderRadius(24)
        .margin({ top: 18 })
        .linearGradient({
          angle: 90,
          colors: [[AppColors.PRIMARY, 0.0], [AppColors.PRIMARY_LIGHT, 1.0]]
        })
        .onClick(() => {
          this.onClose();
        })
      }
      .width('88%')
      .padding({ left: 20, right: 20, top: 22, bottom: 20 })
      .backgroundColor(AppColors.CARD)
      .borderRadius(26)
      .alignItems(HorizontalAlign.Start)
      .shadow({ radius: 32, color: 'rgba(10, 12, 40, 0.25)', offsetX: 0, offsetY: 14 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('rgba(15, 17, 38, 0.52)')
  }
}
