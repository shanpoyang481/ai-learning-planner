import { StudentInfo, StudentPlan } from './Models';

export class DraftData {
  name: string = '';
  gender: string = '男';
  age: string = '';
  educationIndex: number = 1;
  knowledge: string = '';
  habits: string = '';
}

export class SavedPlanRecord {
  plan: StudentPlan = new StudentPlan();
  student: StudentInfo = new StudentInfo();
  savedAt: number = 0;
}
