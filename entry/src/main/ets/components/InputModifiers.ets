import { AppColors, AppSizes } from '../common/Theme';

export class FormInputModifier implements AttributeModifier<TextInputAttribute> {
  applyNormalAttribute(instance: TextInputAttribute): void {
    instance
      .height(AppSizes.CONTROL_HEIGHT)
      .width('100%')
      .fontSize(15)
      .fontColor(AppColors.TEXT_PRIMARY)
      .placeholderColor(AppColors.TEXT_MUTED)
      .placeholderFont({ size: 14.5 })
      .backgroundColor(AppColors.INPUT_BG)
      .borderRadius(AppSizes.INPUT_RADIUS)
      .padding({ left: 14, right: 14 })
      .caretColor(AppColors.PRIMARY);
  }
}

export class FormTextAreaModifier implements AttributeModifier<TextAreaAttribute> {
  applyNormalAttribute(instance: TextAreaAttribute): void {
    instance
      .width('100%')
      .height(96)
      .fontSize(14.5)
      .lineHeight(21)
      .fontColor(AppColors.TEXT_PRIMARY)
      .placeholderColor(AppColors.TEXT_MUTED)
      .placeholderFont({ size: 13.5 })
      .backgroundColor(AppColors.INPUT_BG)
      .borderRadius(AppSizes.INPUT_RADIUS)
      .padding({ left: 14, right: 14, top: 12, bottom: 12 })
      .caretColor(AppColors.PRIMARY);
  }
}

export const FORM_INPUT_MODIFIER: FormInputModifier = new FormInputModifier();
export const FORM_TEXT_AREA_MODIFIER: FormTextAreaModifier = new FormTextAreaModifier();
