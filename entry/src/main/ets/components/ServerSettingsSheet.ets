import { AppColors } from '../common/Theme';
import { AppErrors } from '../common/AppError';
import { DEFAULT_SERVER_URL } from '../common/AppDefaults';
import { HealthResponse } from '../model/Models';
import { SettingsRepository } from '../repository/SettingsRepository';
import { FORM_INPUT_MODIFIER } from './InputModifiers';

@Component
export struct ServerSettingsSheet {
  @Prop currentUrl: string = DEFAULT_SERVER_URL;
  @Prop @Watch('onActiveChanged') active: boolean = false;
  onSave: (url: string) => void = () => {};
  onClearRecords: () => void = () => {};
  @State inputUrl: string = DEFAULT_SERVER_URL;
  @State testing: boolean = false;
  @State testMessage: string = '';
  @State testOk: boolean = false;

  aboutToAppear(): void {
    this.resetState();
  }

  onActiveChanged(): void {
    if (this.active) {
      this.resetState();
    }
  }

  private resetState(): void {
    this.inputUrl = this.currentUrl;
    this.testMessage = '';
    this.testOk = false;
  }

  private async testServer(): Promise<void> {
    if (this.testing) {
      return;
    }
    this.testing = true;
    this.testMessage = '';
    try {
      const health: HealthResponse = await SettingsRepository.testConnection(this.inputUrl);
      if (health.llm.mock) {
        this.testOk = true;
        this.testMessage = '连接成功 · 当前为演示模式（不调用大模型）';
      } else if (health.llm.configured) {
        this.testOk = true;
        this.testMessage = '连接成功 · 大模型 ' + health.llm.model + ' 已配置';
      } else {
        this.testOk = false;
        this.testMessage = '后端在线，但尚未配置 LLM_API_KEY';
      }
    } catch (err) {
      this.testOk = false;
      this.testMessage = AppErrors.message(err);
    } finally {
      this.testing = false;
    }
  }

  build() {
    Column() {
      Text('后端服务设置')
        .fontSize(19)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppColors.TEXT_PRIMARY)
        .width('100%')
        .margin({ top: 6 })

      Text('鸿蒙模拟器默认使用 http://10.0.2.2:8000 访问电脑上的后端；真机调试请填写电脑的局域网 IP，例如 http://192.168.1.10:8000。')
        .fontSize(12.5)
        .lineHeight(20)
        .fontColor(AppColors.TEXT_SECONDARY)
        .width('100%')
        .margin({ top: 10 })

      TextInput({ text: this.inputUrl, placeholder: DEFAULT_SERVER_URL })
        .attributeModifier(FORM_INPUT_MODIFIER)
        .margin({ top: 16 })
        .onChange((value: string) => {
          this.inputUrl = value;
        })

      Row() {
        Text('恢复默认')
          .fontSize(13)
          .fontColor(AppColors.PRIMARY)
          .padding({ top: 10, bottom: 10 })
          .onClick(() => {
            this.inputUrl = DEFAULT_SERVER_URL;
            this.testMessage = '';
          })
        Blank()
        Text('当前：' + this.currentUrl)
          .fontSize(11.5)
          .fontColor(AppColors.TEXT_MUTED)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .constraintSize({ maxWidth: '70%' })
          .margin({ top: 10, bottom: 10 })
      }
      .width('100%')
      .margin({ top: 4 })

      Row() {
        Text(this.testing ? '正在测试…' : '测试连接')
          .fontSize(13.5)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.PRIMARY)
      }
      .height(42)
      .padding({ left: 16, right: 16 })
      .justifyContent(FlexAlign.Center)
      .backgroundColor(AppColors.PRIMARY_SOFT)
      .borderRadius(21)
      .margin({ top: 4 })
      .onClick(() => {
        this.testServer();
      })

      if (this.testMessage.length > 0) {
        Row() {
          SymbolGlyph(this.testOk ? $r('sys.symbol.checkmark_circle_fill') : $r('sys.symbol.xmark_circle_fill'))
            .fontSize(14)
            .fontColor([this.testOk ? AppColors.SUCCESS : AppColors.DANGER])
            .margin({ top: 1 })
          Text(this.testMessage)
            .fontSize(12)
            .lineHeight(18)
            .fontColor(this.testOk ? AppColors.SUCCESS : AppColors.DANGER)
            .layoutWeight(1)
            .margin({ left: 6 })
        }
        .width('100%')
        .margin({ top: 10 })
        .alignItems(VerticalAlign.Top)
      }

      Row() {
        Text('清除本机保存的档案与计划')
          .fontSize(12.5)
          .fontColor(AppColors.DANGER)
          .padding({ top: 8, bottom: 8 })
          .onClick(() => {
            this.onClearRecords();
          })
        Blank()
      }
      .width('100%')
      .margin({ top: 6 })

      Row() {
        Text('保存并关闭')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.WHITE)
      }
      .width('100%')
      .height(50)
      .justifyContent(FlexAlign.Center)
      .borderRadius(25)
      .margin({ top: 8 })
      .linearGradient({
        angle: 90,
        colors: [[AppColors.PRIMARY, 0.0], [AppColors.PRIMARY_LIGHT, 1.0]]
      })
      .onClick(() => {
        this.onSave(this.inputUrl);
      })
    }
    .width('100%')
    .padding({ left: 22, right: 22, top: 10, bottom: 24 })
    .alignItems(HorizontalAlign.Start)
  }
}
