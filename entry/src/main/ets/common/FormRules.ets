import { StudentInfo } from '../model/Models';
import { FormOptions } from './FormOptions';

export class FormRules {
  static isValidEducationIndex(index: number): boolean {
    return index >= 0 && index < FormOptions.EDUCATIONS.length;
  }

  static isMinorAge(ageText: string): boolean {
    const ageNumber: number = Number.parseInt(ageText.trim(), 10);
    return !isNaN(ageNumber) && ageNumber >= 10 && ageNumber < 14;
  }

  static validate(name: string, gender: string, ageText: string, knowledge: string, habits: string): string {
    if (name.trim().length === 0) {
      return '请先填写姓名';
    }
    if (gender.length === 0) {
      return '请选择性别';
    }
    const age: string = ageText.trim();
    if (!/^[0-9]{1,3}$/.test(age)) {
      return '年龄请填写 10–80 之间的数字';
    }
    const ageNumber: number = Number.parseInt(age, 10);
    if (ageNumber < 10 || ageNumber > 80) {
      return '年龄请填写 10–80 之间的数字';
    }
    if (knowledge.trim().length === 0) {
      return '请填写知识基础，零基础可填「0基础」';
    }
    if (habits.trim().length === 0) {
      return '请填写学习习惯，方便为你安排节奏';
    }
    return '';
  }

  static buildStudent(name: string, gender: string, ageText: string, educationIndex: number,
    knowledge: string, habits: string): StudentInfo {
    const student: StudentInfo = new StudentInfo();
    const index: number = FormRules.isValidEducationIndex(educationIndex)
      ? educationIndex : FormOptions.DEFAULT_EDUCATION_INDEX;
    student.name = name.trim();
    student.gender = gender;
    student.age = Number.parseInt(ageText.trim(), 10);
    student.education = FormOptions.EDUCATIONS[index];
    student.knowledge = knowledge.trim();
    student.habits = habits.trim();
    return student;
  }

  static appendKnowledgeChip(current: string, chip: string): string {
    if (chip === '0基础') {
      return '0基础';
    }
    const value: string = current.trim();
    if (value.length === 0 || value === '0基础') {
      return chip;
    }
    if (value.includes(chip)) {
      return current;
    }
    return current + '，' + chip;
  }

  static appendHabitChip(current: string, chip: string): string {
    const value: string = current.trim();
    if (value.length === 0) {
      return chip;
    }
    if (value.includes(chip)) {
      return current;
    }
    return current + '，' + chip;
  }

  static isKnowledgeChipActive(value: string, chip: string): boolean {
    const text: string = value.trim();
    if (chip === '0基础') {
      return text === '0基础';
    }
    return text.length > 0 && text !== '0基础' && text.includes(chip);
  }

  static isHabitChipActive(value: string, chip: string): boolean {
    return value.includes(chip);
  }
}
