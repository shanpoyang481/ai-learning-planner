import { common } from '@kit.AbilityKit';
import { AppColors, AppSizes } from '../common/Theme';
import { AppErrors } from '../common/AppError';
import { DEFAULT_SERVER_URL } from '../common/AppDefaults';
import { Formatters } from '../common/Formatters';
import { FormOptions } from '../common/FormOptions';
import { FormRules } from '../common/FormRules';
import { UiFeedback } from '../common/UiFeedback';
import { DraftData, SavedPlanRecord } from '../model/LocalModels';
import { StudentInfo } from '../model/Models';
import { PlanOutcome } from '../model/PlanOutcome';
import { PlanRouteParam, RejectRouteParam } from '../model/RouteParams';
import { FormRepository } from '../repository/FormRepository';
import { PlanRepository } from '../repository/PlanRepository';
import { SettingsRepository } from '../repository/SettingsRepository';
import { HomeHero } from '../components/HomeHero';
import { FormCard } from '../components/FormCard';
import { SavedPlanCard } from '../components/SavedPlanCard';
import { PrivacyDialog } from '../components/PrivacyDialog';
import { ServerSettingsSheet } from '../components/ServerSettingsSheet';
import { LoadingOverlay } from '../components/LoadingOverlay';

@Component
export struct FormPage {
  pathStack: NavPathStack = new NavPathStack();
  @State inputName: string = '';
  @State gender: string = '男';
  @State age: string = '';
  @State educationIndex: number = FormOptions.DEFAULT_EDUCATION_INDEX;
  @State knowledge: string = '';
  @State habits: string = '';
  @State serverUrl: string = DEFAULT_SERVER_URL;
  @State showServerSheet: boolean = false;
  @State loading: boolean = false;
  @State errorMessage: string = '';
  @State consent: boolean = false;
  @State consentError: boolean = false;
  @State showPrivacy: boolean = false;
  @State savedPlanTitle: string = '';
  @State savedPlanTime: string = '';
  @State hasSavedPlan: boolean = false;
  @StorageLink('savedPlanVersion') @Watch('onSavedPlanVersionChanged') savedPlanVersion: number = 0;
  private formScroller: Scroller = new Scroller();

  aboutToAppear(): void {
    const host: common.Context | undefined = this.getUIContext().getHostContext();
    SettingsRepository.loadServerUrl(host).then((url: string) => {
      this.serverUrl = url;
    });
    FormRepository.loadConsent(host).then((agreed: boolean) => {
      this.consent = agreed;
    });
    FormRepository.loadDraft(host).then((draft: DraftData | null) => {
      if (draft) {
        this.applyDraft(draft);
      }
    });
    this.refreshSavedPlan();
  }

  private applyDraft(draft: DraftData): void {
    this.inputName = typeof draft.name === 'string' ? draft.name : '';
    this.gender = draft.gender === '女' ? '女' : '男';
    this.age = typeof draft.age === 'string' ? draft.age : '';
    this.educationIndex = typeof draft.educationIndex === 'number'
      && FormRules.isValidEducationIndex(draft.educationIndex)
      ? draft.educationIndex : FormOptions.DEFAULT_EDUCATION_INDEX;
    this.knowledge = typeof draft.knowledge === 'string' ? draft.knowledge : '';
    this.habits = typeof draft.habits === 'string' ? draft.habits : '';
  }

  private async refreshSavedPlan(): Promise<void> {
    const record: SavedPlanRecord | null = await PlanRepository.loadSavedPlan(this.getUIContext().getHostContext());
    if (record !== null) {
      this.hasSavedPlan = true;
      this.savedPlanTitle = record.plan.title.length > 0 ? record.plan.title : '上次的学习计划';
      this.savedPlanTime = Formatters.formatTimestamp(record.savedAt);
    } else {
      this.hasSavedPlan = false;
      this.savedPlanTitle = '';
      this.savedPlanTime = '';
    }
  }

  onSavedPlanVersionChanged(): void {
    this.refreshSavedPlan();
  }

  private saveDraftNow(): void {
    const draft: DraftData = new DraftData();
    draft.name = this.inputName;
    draft.gender = this.gender;
    draft.age = this.age;
    draft.educationIndex = this.educationIndex;
    draft.knowledge = this.knowledge;
    draft.habits = this.habits;
    FormRepository.saveDraft(this.getUIContext().getHostContext(), draft);
  }

  private onConsentChange(checked: boolean): void {
    this.consent = checked;
    if (checked) {
      this.consentError = false;
    }
    FormRepository.saveConsent(this.getUIContext().getHostContext(), checked);
  }

  private showToast(message: string): void {
    UiFeedback.showToast(this.getUIContext(), message);
  }

  private onNameChange(value: string): void {
    this.inputName = value;
    this.clearFormError();
  }

  private onAgeChange(value: string): void {
    this.age = value;
    this.clearFormError();
  }

  private onKnowledgeChange(value: string): void {
    this.knowledge = value;
    this.clearFormError();
  }

  private onHabitsChange(value: string): void {
    this.habits = value;
    this.clearFormError();
  }

  private clearFormError(): void {
    if (this.errorMessage.length > 0) {
      this.errorMessage = '';
    }
  }

  private async onGenerate(): Promise<void> {
    if (this.loading) {
      return;
    }
    const message: string = FormRules.validate(this.inputName, this.gender, this.age, this.knowledge, this.habits);
    if (message.length > 0) {
      this.errorMessage = message;
      this.showToast(message);
      this.formScroller.scrollEdge(Edge.Top);
      return;
    }
    if (!this.consent) {
      this.consentError = true;
      this.showToast('请先阅读并勾选同意隐私说明');
      this.formScroller.scrollEdge(Edge.Bottom);
      return;
    }
    this.consentError = false;
    this.saveDraftNow();
    const student: StudentInfo = FormRules.buildStudent(this.inputName, this.gender, this.age,
      this.educationIndex, this.knowledge, this.habits);
    await this.requestPlan(student);
  }

  private async requestPlan(student: StudentInfo): Promise<void> {
    this.errorMessage = '';
    this.loading = true;
    try {
      const result = await PlanRepository.generatePlan(this.getUIContext().getHostContext(), student);
      if (result.outcome === PlanOutcome.REJECTED) {
        const param: RejectRouteParam = new RejectRouteParam();
        param.message = result.message;
        param.studentName = student.name;
        param.starterSteps = result.starterSteps;
        this.pathStack.pushPathByName('RejectPage', param, true);
      } else {
        const param: PlanRouteParam = new PlanRouteParam();
        param.plan = result.plan;
        param.student = student;
        this.pathStack.pushPathByName('PlanPage', param, true);
      }
    } catch (err) {
      const message: string = AppErrors.message(err);
      this.errorMessage = message;
      this.showToast(message);
    } finally {
      this.loading = false;
    }
  }

  private async viewSavedPlan(): Promise<void> {
    const record: SavedPlanRecord | null = await PlanRepository.loadSavedPlan(this.getUIContext().getHostContext());
    if (record === null) {
      this.hasSavedPlan = false;
      this.showToast('未找到上次的学习计划');
      return;
    }
    const param: PlanRouteParam = new PlanRouteParam();
    param.plan = record.plan;
    param.student = record.student;
    this.pathStack.pushPathByName('PlanPage', param, true);
  }

  private openServerSheet(): void {
    this.showServerSheet = true;
  }

  private confirmClearRecords(): void {
    this.getUIContext().showAlertDialog({
      title: '清除本地记录',
      message: '将删除本机保存的表单草稿与最近一次学习计划，服务器地址与隐私同意状态会保留。',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '清除',
        fontColor: AppColors.DANGER,
        action: () => {
          this.clearLocalRecords();
        }
      }
    });
  }

  private async clearLocalRecords(): Promise<void> {
    await FormRepository.clearLocalRecords(this.getUIContext().getHostContext());
    this.hasSavedPlan = false;
    this.savedPlanTitle = '';
    this.savedPlanTime = '';
    this.inputName = '';
    this.gender = '男';
    this.age = '';
    this.educationIndex = FormOptions.DEFAULT_EDUCATION_INDEX;
    this.knowledge = '';
    this.habits = '';
    this.showToast('已清除本机保存的档案草稿与最近一次计划');
  }

  private async saveServerUrl(rawInput: string): Promise<void> {
    try {
      const url: string = await SettingsRepository.saveServerUrl(
        this.getUIContext().getHostContext(), rawInput);
      this.serverUrl = url;
      this.showServerSheet = false;
      this.showToast('服务器地址已保存');
    } catch (err) {
      this.showToast(AppErrors.message(err));
    }
  }

  @Builder
  ServerSheetContent() {
    ServerSettingsSheet({
      currentUrl: this.serverUrl,
      active: this.showServerSheet,
      onSave: (url: string) => {
        this.saveServerUrl(url);
      },
      onClearRecords: () => {
        this.confirmClearRecords();
      }
    })
  }

  build() {
    Stack() {
      Scroll(this.formScroller) {
        Column() {
          HomeHero({
            onOpenServer: () => {
              this.openServerSheet();
            }
          })
          Column() {
            if (this.hasSavedPlan) {
              SavedPlanCard({
                planTitle: this.savedPlanTitle,
                planTime: this.savedPlanTime,
                onOpen: () => {
                  this.viewSavedPlan();
                }
              })
            }
            FormCard({
              inputName: this.inputName,
              gender: this.gender,
              age: this.age,
              educationIndex: this.educationIndex,
              knowledge: this.knowledge,
              habits: this.habits,
              consent: this.consent,
              consentError: this.consentError,
              errorMessage: this.errorMessage,
              loading: this.loading,
              minor: FormRules.isMinorAge(this.age),
              onNameChange: (value: string) => {
                this.onNameChange(value);
              },
              onGenderChange: (value: string) => {
                this.gender = value;
              },
              onAgeChange: (value: string) => {
                this.onAgeChange(value);
              },
              onEducationChange: (index: number) => {
                this.educationIndex = index;
              },
              onKnowledgeChange: (value: string) => {
                this.onKnowledgeChange(value);
              },
              onHabitsChange: (value: string) => {
                this.onHabitsChange(value);
              },
              onConsentChange: (checked: boolean) => {
                this.onConsentChange(checked);
              },
              onOpenPrivacy: () => {
                this.showPrivacy = true;
              },
              onSubmit: () => {
                this.onGenerate();
              }
            })
            Text('AI 学习规划师 · 让每一步学习都有方向')
              .fontSize(11.5)
              .fontColor(AppColors.TEXT_MUTED)
              .margin({ top: 18 })
          }
          .width('100%')
          .padding({ left: AppSizes.PAGE_PADDING, right: AppSizes.PAGE_PADDING })
          .margin({ top: -34 })
        }
        .width('100%')
        .padding({ bottom: 30 })
      }
      .width('100%')
      .height('100%')
      .align(Alignment.Top)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
      .backgroundColor(AppColors.BG)

      if (this.showPrivacy) {
        PrivacyDialog({
          onClose: () => {
            this.showPrivacy = false;
          }
        })
      }

      if (this.loading) {
        LoadingOverlay()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.BG)
    .bindSheet($$this.showServerSheet, this.ServerSheetContent(), {
      height: 500,
      dragBar: true,
      showClose: false,
      backgroundColor: AppColors.CARD,
      maskColor: 'rgba(17, 19, 40, 0.45)'
    })
  }
}
