import { pasteboard } from '@kit.BasicServicesKit';
import { AppColors } from '../common/Theme';
import { PlanStage, StudentInfo, StudentPlan, WeeklyPlanItem } from '../model/Models';
import { StageCard } from './StageCard';
import { PlanSummaryCard } from './PlanSummaryCard';
import { WeeklyPlanCard } from './WeeklyPlanCard';
import { PlanTipsCard } from './PlanTipsCard';

@Component
export struct PlanResultView {
  @Prop plan: StudentPlan = new StudentPlan();
  @Prop student: StudentInfo = new StudentInfo();
  onBack: () => void = () => {};
  onRegenerate: () => void = () => {};

  private planToMarkdown(): string {
    const lines: string[] = [];
    lines.push('# ' + (this.plan.title.length > 0 ? this.plan.title : '我的学习计划'));
    lines.push('');
    if (this.plan.summary.length > 0) {
      lines.push(this.plan.summary);
      lines.push('');
    }
    if (this.plan.tags.length > 0) {
      lines.push('标签：' + this.plan.tags.join(' · '));
      lines.push('');
    }
    if (this.plan.stages.length > 0) {
      lines.push('## 学习路线');
      for (let i = 0; i < this.plan.stages.length; i++) {
        const stage: PlanStage = this.plan.stages[i];
        const duration: string = stage.duration.length > 0 ? '（' + stage.duration + '）' : '';
        lines.push('### ' + (i + 1).toString() + '. ' + stage.name + duration);
        if (stage.goal.length > 0) {
          lines.push('- 目标：' + stage.goal);
        }
        if (stage.topics.length > 0) {
          lines.push('- 学习重点：' + stage.topics.join('、'));
        }
        if (stage.practice.length > 0) {
          lines.push('- 实战产出：' + stage.practice);
        }
        lines.push('');
      }
    }
    if (this.plan.weeklyPlan.length > 0) {
      lines.push('## 每周学习节奏');
      for (let i = 0; i < this.plan.weeklyPlan.length; i++) {
        const item: WeeklyPlanItem = this.plan.weeklyPlan[i];
        lines.push('- ' + item.day + ' · ' + item.focus + '：' + item.tasks);
      }
      lines.push('');
    }
    if (this.plan.tips.length > 0) {
      lines.push('## 学习建议');
      for (let i = 0; i < this.plan.tips.length; i++) {
        lines.push('- ' + this.plan.tips[i]);
      }
      lines.push('');
    }
    if (this.plan.stages.length === 0 && this.plan.rawText.length > 0) {
      lines.push(this.plan.rawText);
    }
    lines.push('（内容由 AI 生成，仅供学习规划参考）');
    return lines.join('\n');
  }

  private async copyPlan(): Promise<void> {
    try {
      const data: pasteboard.PasteData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, this.planToMarkdown());
      await pasteboard.getSystemPasteboard().setData(data);
      this.getUIContext().getPromptAction().showToast({ message: '已复制学习计划，可粘贴到备忘录或分享给朋友', duration: 2200 });
    } catch (err) {
      try {
        this.getUIContext().getPromptAction().showToast({ message: '复制失败，请稍后重试', duration: 2200 });
      } catch (toastErr) {
        // 忽略 Toast 异常
      }
    }
  }

  @Builder
  SectionHeader(symbol: Resource, title: string, subtitle: string) {
    Row() {
      Stack() {
        SymbolGlyph(symbol)
          .fontSize(16)
          .fontColor([AppColors.PRIMARY])
      }
      .width(32)
      .height(32)
      .borderRadius(10)
      .backgroundColor(AppColors.PRIMARY_SOFT)

      Text(title)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppColors.TEXT_PRIMARY)
        .margin({ left: 10 })

      Text(subtitle)
        .fontSize(12)
        .fontColor(AppColors.TEXT_MUTED)
        .margin({ left: 8, top: 2 })
    }
    .width('100%')
    .margin({ top: 24, bottom: 12 })
    .alignItems(VerticalAlign.Center)
  }

  build() {
    Column() {
      // 顶部导航栏：与系统状态栏同色，视觉上连成一体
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

        Text('专属学习计划')
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.WHITE)
          .margin({ left: 12 })

        Blank()

        Row() {
          SymbolGlyph($r('sys.symbol.arrow_clockwise'))
            .fontSize(15)
            .fontColor([AppColors.WHITE])
          Text('重新生成')
            .fontSize(13)
            .fontColor(AppColors.WHITE)
            .margin({ left: 5 })
        }
        .padding({ left: 12, right: 12, top: 7, bottom: 7 })
        .borderRadius(17)
        .backgroundColor('rgba(255,255,255,0.16)')
        .onClick(() => {
          this.onRegenerate();
        })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor(AppColors.PRIMARY_DEEP)

      Scroll() {
        Column() {
          PlanSummaryCard({ plan: this.plan, student: this.student })

          // 学习路线
          if (this.plan.stages.length > 0) {
            this.SectionHeader($r('sys.symbol.book_pages'), '学习路线', '共 ' + this.plan.stages.length.toString() + ' 个阶段')
            ForEach(this.plan.stages, (stage: PlanStage, index: number) => {
              StageCard({ stage: stage, stageIndex: index })
            }, (stage: PlanStage, index: number) => index.toString() + '-' + stage.name)
          }

          // 每周节奏
          if (this.plan.weeklyPlan.length > 0) {
            this.SectionHeader($r('sys.symbol.calendar'), '每周学习节奏', '贴合你的作息习惯')
            WeeklyPlanCard({ weeklyPlan: this.plan.weeklyPlan })
          }

          // 学习建议
          if (this.plan.tips.length > 0) {
            this.SectionHeader($r('sys.symbol.lightbulb_1'), '给你的学习建议', '来自规划师')
            PlanTipsCard({ tips: this.plan.tips })
          }

          // 模型未返回 JSON 时的原文兜底
          if (this.plan.stages.length === 0 && this.plan.rawText.length > 0) {
            this.SectionHeader($r('sys.symbol.doc_plaintext_fill_1'), '学习计划原文', '可长按复制')
            Column() {
              Text(this.plan.rawText)
                .fontSize(14)
                .lineHeight(24)
                .fontColor(AppColors.TEXT_PRIMARY)
                .copyOption(CopyOptions.LocalDevice)
                .width('100%')
            }
            .width('100%')
            .padding(18)
            .backgroundColor(AppColors.CARD)
            .borderRadius(20)
            .shadow({ radius: 16, color: 'rgba(28, 33, 80, 0.05)', offsetX: 0, offsetY: 5 })
          }

          // 复制计划为文本
          Row() {
            Text('复制计划为文本')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.PRIMARY)
          }
          .width('100%')
          .height(46)
          .justifyContent(FlexAlign.Center)
          .margin({ top: 20 })
          .backgroundColor(AppColors.CARD)
          .borderRadius(23)
          .border({ width: 1.2, color: '#DCDDF5' })
          .onClick(() => {
            this.copyPlan();
          })

          // 底部操作
          Row({ space: 12 }) {
            Button('返回修改')
              .layoutWeight(1)
              .height(52)
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.PRIMARY)
              .backgroundColor(AppColors.CARD)
              .borderRadius(26)
              .border({ width: 1.2, color: '#DCDDF5' })
              .onClick(() => {
                this.onBack();
              })

            Row() {
              SymbolGlyph($r('sys.symbol.arrow_clockwise'))
                .fontSize(17)
                .fontColor([AppColors.WHITE])
              Text('重新生成')
                .fontSize(15)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppColors.WHITE)
                .margin({ left: 6 })
            }
            .layoutWeight(1.2)
            .height(52)
            .justifyContent(FlexAlign.Center)
            .borderRadius(26)
            .linearGradient({
              angle: 90,
              colors: [[AppColors.PRIMARY, 0.0], [AppColors.PRIMARY_LIGHT, 1.0]]
            })
            .shadow({ radius: 16, color: 'rgba(91, 92, 240, 0.28)', offsetX: 0, offsetY: 6 })
            .onClick(() => {
              this.onRegenerate();
            })
          }
          .width('100%')
          .margin({ top: 12 })

          // AI 生成内容提示
          Row() {
            SymbolGlyph($r('sys.symbol.info_circle'))
              .fontSize(13)
              .fontColor([AppColors.TEXT_MUTED])
              .margin({ top: 1 })
            Text('内容由 AI 生成，仅供学习规划参考，请结合自身实际情况合理安排；如感到压力较大，可适当休息或向身边人求助。')
              .fontSize(11.5)
              .lineHeight(18)
              .fontColor(AppColors.TEXT_MUTED)
              .layoutWeight(1)
              .margin({ left: 6 })
          }
          .width('100%')
          .margin({ top: 20 })
          .alignItems(VerticalAlign.Top)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 14, bottom: 36 })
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
