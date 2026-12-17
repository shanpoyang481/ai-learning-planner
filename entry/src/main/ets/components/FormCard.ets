import { AppColors, AppSizes } from '../common/Theme';
import { FormOptions } from '../common/FormOptions';
import { FormRules } from '../common/FormRules';
import { FieldLabel } from './FieldLabel';
import { ChipItem } from './ChipItem';
import { ErrorBanner } from './ErrorBanner';
import { FORM_INPUT_MODIFIER, FORM_TEXT_AREA_MODIFIER } from './InputModifiers';

@Component
export struct FormCard {
  @Prop inputName: string = '';
  @Prop gender: string = '男';
  @Prop age: string = '';
  @Prop educationIndex: number = FormOptions.DEFAULT_EDUCATION_INDEX;
  @Prop knowledge: string = '';
  @Prop habits: string = '';
  @Prop consent: boolean = false;
  @Prop consentError: boolean = false;
  @Prop errorMessage: string = '';
  @Prop loading: boolean = false;
  @Prop minor: boolean = false;
  onNameChange: (value: string) => void = () => {};
  onGenderChange: (value: string) => void = () => {};
  onAgeChange: (value: string) => void = () => {};
  onEducationChange: (index: number) => void = () => {};
  onKnowledgeChange: (value: string) => void = () => {};
  onHabitsChange: (value: string) => void = () => {};
  onConsentChange: (checked: boolean) => void = () => {};
  onOpenPrivacy: () => void = () => {};
  onSubmit: () => void = () => {};

  build() {
    Column() {
      Row() {
        Column() {
          Text('填写学习档案')
            .fontSize(19)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.TEXT_PRIMARY)
          Text('信息越真实，计划越贴合你')
            .fontSize(12)
            .fontColor(AppColors.TEXT_MUTED)
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        Row() {
          SymbolGlyph($r('sys.symbol.clock'))
            .fontSize(13)
            .fontColor([AppColors.PRIMARY])
          Text('约 30 秒')
            .fontSize(12)
            .fontColor(AppColors.PRIMARY)
            .margin({ left: 4 })
        }
        .padding({ left: 9, right: 10, top: 5, bottom: 5 })
        .backgroundColor(AppColors.PRIMARY_SOFT)
        .borderRadius(11)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      if (this.errorMessage.length > 0) {
        ErrorBanner({ message: this.errorMessage })
      }

      Column() {
        FieldLabel({ labelTitle: '姓名', labelHint: '怎么称呼你' })
        TextInput({ text: this.inputName, placeholder: '请输入你的姓名' })
          .attributeModifier(FORM_INPUT_MODIFIER)
          .maxLength(20)
          .onChange((value: string) => {
            this.onNameChange(value);
          })
      }
      .width('100%')
      .margin({ top: 20 })
      .alignItems(HorizontalAlign.Start)

      Column() {
        FieldLabel({ labelTitle: '性别', labelHint: '请选择' })
        Row({ space: 10 }) {
          ForEach(FormOptions.GENDERS, (item: string) => {
            Row() {
              Radio({ value: item, group: 'gender' })
                .checked(this.gender === item)
                .radioStyle({
                  checkedBackgroundColor: AppColors.PRIMARY,
                  uncheckedBorderColor: '#C8CCE0',
                  indicatorColor: AppColors.WHITE
                })
                .width(21)
                .height(21)
                .onChange((isChecked: boolean) => {
                  if (isChecked) {
                    this.onGenderChange(item);
                  }
                })
              Text(item)
                .fontSize(14.5)
                .fontWeight(this.gender === item ? FontWeight.Medium : FontWeight.Normal)
                .fontColor(this.gender === item ? '#4642D6' : AppColors.TEXT_SECONDARY)
                .margin({ left: 8 })
              Blank()
            }
            .layoutWeight(1)
            .height(48)
            .padding({ left: 13, right: 10 })
            .backgroundColor(this.gender === item ? AppColors.PRIMARY_SOFT : AppColors.INPUT_BG)
            .borderRadius(AppSizes.INPUT_RADIUS)
            .border({ width: 1.2, color: this.gender === item ? '#6C63F5' : AppColors.INPUT_BG })
            .onClick(() => {
              this.onGenderChange(item);
            })
          }, (item: string) => 'gender-' + item)
        }
        .width('100%')
      }
      .width('100%')
      .margin({ top: 18 })
      .alignItems(HorizontalAlign.Start)

      Column() {
        FieldLabel({ labelTitle: '年龄', labelHint: '10–80 岁' })
        TextInput({ text: this.age, placeholder: '请输入年龄，例如 21' })
          .attributeModifier(FORM_INPUT_MODIFIER)
          .type(InputType.Number)
          .maxLength(3)
          .onChange((value: string) => {
            this.onAgeChange(value);
          })
      }
      .width('100%')
      .margin({ top: 18 })
      .alignItems(HorizontalAlign.Start)

      Column() {
        FieldLabel({ labelTitle: '学历', labelHint: '默认本科' })
        Select(FormOptions.educationSelectOptions())
          .selected(this.educationIndex)
          .value(FormOptions.EDUCATIONS[this.educationIndex])
          .font({ size: 15, weight: FontWeight.Medium })
          .fontColor(AppColors.TEXT_PRIMARY)
          .selectedOptionBgColor(AppColors.PRIMARY_SOFT)
          .selectedOptionFontColor('#4642D6')
          .selectedOptionFont({ size: 15, weight: FontWeight.Medium })
          .optionFont({ size: 15 })
          .optionFontColor(AppColors.TEXT_SECONDARY)
          .menuBackgroundColor(AppColors.CARD)
          .menuAlign(MenuAlignType.START, { dx: 0, dy: 6 })
          .backgroundColor(AppColors.INPUT_BG)
          .borderRadius(AppSizes.INPUT_RADIUS)
          .width('100%')
          .height(48)
          .padding({ left: 6, right: 8 })
          .onSelect((index: number) => {
            this.onEducationChange(index);
          })
        Text('选择「其他」时，将为你提供一份零基础起步建议')
          .fontSize(11.5)
          .fontColor(AppColors.TEXT_MUTED)
          .margin({ top: 7, left: 2 })
      }
      .width('100%')
      .margin({ top: 18 })
      .alignItems(HorizontalAlign.Start)

      Column() {
        FieldLabel({ labelTitle: '知识基础', labelHint: '会什么写什么，不会就填 0基础' })
        TextArea({ text: this.knowledge, placeholder: '例如：MySQL，C语言基础语法；零基础请填写「0基础」' })
          .attributeModifier(FORM_TEXT_AREA_MODIFIER)
          .maxLength(200)
          .onChange((value: string) => {
            this.onKnowledgeChange(value);
          })
        Row() {
          Text('点选快速填入')
            .fontSize(11.5)
            .fontColor(AppColors.TEXT_MUTED)
          Blank()
          Text(this.knowledge.length.toString() + ' / 200')
            .fontSize(11)
            .fontColor(AppColors.TEXT_MUTED)
        }
        .width('100%')
        .margin({ top: 10, left: 2, right: 2 })
        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(FormOptions.KNOWLEDGE_CHIPS, (chip: string) => {
            ChipItem({
              chipText: chip,
              chipActive: FormRules.isKnowledgeChipActive(this.knowledge, chip),
              onSelect: () => {
                this.onKnowledgeChange(FormRules.appendKnowledgeChip(this.knowledge, chip));
              }
            })
          }, (chip: string) => 'k-' + chip)
        }
        .width('100%')
      }
      .width('100%')
      .margin({ top: 18 })
      .alignItems(HorizontalAlign.Start)

      Column() {
        FieldLabel({ labelTitle: '学习习惯', labelHint: '什么时候精力好、什么时候容易困' })
        TextArea({ text: this.habits, placeholder: '例如：早上昏昏欲睡，中午吃完饭犯困，晚上精神百倍' })
          .attributeModifier(FORM_TEXT_AREA_MODIFIER)
          .maxLength(150)
          .onChange((value: string) => {
            this.onHabitsChange(value);
          })
        Row() {
          Text('点选快速填入')
            .fontSize(11.5)
            .fontColor(AppColors.TEXT_MUTED)
          Blank()
          Text(this.habits.length.toString() + ' / 150')
            .fontSize(11)
            .fontColor(AppColors.TEXT_MUTED)
        }
        .width('100%')
        .margin({ top: 10, left: 2, right: 2 })
        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(FormOptions.HABIT_CHIPS, (chip: string) => {
            ChipItem({
              chipText: chip,
              chipActive: FormRules.isHabitChipActive(this.habits, chip),
              onSelect: () => {
                this.onHabitsChange(FormRules.appendHabitChip(this.habits, chip));
              }
            })
          }, (chip: string) => 'h-' + chip)
        }
        .width('100%')
      }
      .width('100%')
      .margin({ top: 18 })
      .alignItems(HorizontalAlign.Start)

      Column() {
        Row() {
          Checkbox({ name: 'privacyConsent', group: 'privacyConsentGroup' })
            .select(this.consent)
            .selectedColor(AppColors.PRIMARY)
            .width(20)
            .height(20)
            .onChange((checked: boolean) => {
              this.onConsentChange(checked);
            })

          Text('我已阅读并同意《隐私说明》，知悉上述信息将用于生成本次学习计划并脱敏发送给后端与大模型服务。')
            .fontSize(12)
            .lineHeight(19)
            .fontColor(AppColors.TEXT_SECONDARY)
            .layoutWeight(1)
            .margin({ left: 4 })
            .onClick(() => {
              this.onConsentChange(!this.consent);
            })
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)

        Text('查看《隐私说明》')
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.PRIMARY)
          .margin({ top: 6, left: 26 })
          .onClick(() => {
            this.onOpenPrivacy();
          })

        if (this.consentError) {
          Text('请先勾选同意隐私说明后再生成')
            .fontSize(11.5)
            .fontColor(AppColors.DANGER)
            .margin({ top: 6, left: 2 })
        }
        if (this.minor) {
          Text('未满 14 周岁：请由监护人阅读隐私说明并同意，建议仅填写昵称')
            .fontSize(11.5)
            .lineHeight(18)
            .fontColor(AppColors.WARNING)
            .margin({ top: 6, left: 2 })
        }
      }
      .width('100%')
      .margin({ top: 20 })
      .alignItems(HorizontalAlign.Start)

      Row() {
        if (this.loading) {
          LoadingProgress()
            .width(20)
            .height(20)
            .color(AppColors.WHITE)
            .margin({ right: 8 })
          Text('正在生成学习计划…')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.WHITE)
        } else {
          SymbolGlyph($r('sys.symbol.wand_and_stars_fill'))
            .fontSize(19)
            .fontColor([AppColors.WHITE])
          Text('生成学习计划')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.WHITE)
            .margin({ left: 8 })
        }
      }
      .width('100%')
      .height(54)
      .margin({ top: 26 })
      .justifyContent(FlexAlign.Center)
      .borderRadius(27)
      .linearGradient({
        angle: 90,
        colors: [[AppColors.PRIMARY, 0.0], [AppColors.PRIMARY_LIGHT, 1.0]]
      })
      .shadow({ radius: 18, color: 'rgba(91, 92, 240, 0.30)', offsetX: 0, offsetY: 8 })
      .opacity(this.loading ? 0.7 : 1)
      .onClick(() => {
        if (!this.loading) {
          this.onSubmit();
        }
      })

      Text('后端不保存你的档案 · 真实姓名不会发送给大模型')
        .fontSize(11.5)
        .fontColor(AppColors.TEXT_MUTED)
        .width('100%')
        .textAlign(TextAlign.Center)
        .margin({ top: 14 })
    }
    .width('100%')
    .padding({ left: 18, right: 18, top: 20, bottom: 18 })
    .backgroundColor(AppColors.CARD)
    .borderRadius(26)
    .alignItems(HorizontalAlign.Start)
    .shadow({ radius: 28, color: 'rgba(28, 33, 80, 0.08)', offsetX: 0, offsetY: 10 })
  }
}
