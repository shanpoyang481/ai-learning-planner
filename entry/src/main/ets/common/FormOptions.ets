export class FormOptions {
  static readonly GENDERS: string[] = ['男', '女'];
  static readonly EDUCATIONS: string[] = ['硕士及以上', '本科', '专升本', '专科', '其他'];
  static readonly DEFAULT_EDUCATION_INDEX: number = 1;
  static readonly KNOWLEDGE_CHIPS: string[] = ['0基础', 'MySQL', 'C语言基础语法', 'Python基础', 'Java基础'];
  static readonly HABIT_CHIPS: string[] = ['早上犯困，晚上精神好', '上午效率最高', '下午容易走神', '需要人督促', '喜欢边做边学'];

  static educationSelectOptions(): SelectOption[] {
    const options: SelectOption[] = [];
    for (let i = 0; i < FormOptions.EDUCATIONS.length; i++) {
      const option: SelectOption = { value: FormOptions.EDUCATIONS[i] };
      options.push(option);
    }
    return options;
  }
}
