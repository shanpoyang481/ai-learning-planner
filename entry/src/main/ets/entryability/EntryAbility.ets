import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, 'testTag', 'Succeeded in loading the content.');
      // 封面展示结束后，将底部导航栏恢复为页面背景色。
      setTimeout((): void => {
        this.applySystemBar(windowStage, false);
      }, 2100);
    });

    // 页面采用固定的浅色设计，避免系统深色模式影响配色。
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT);
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }

    // 启动阶段：状态栏与导航栏都使用封面渐变的靛蓝色系。
    this.applySystemBar(windowStage, true);
  }

  private applySystemBar(windowStage: window.WindowStage, isCover: boolean): void {
    try {
      windowStage.getMainWindowSync().setWindowSystemBarProperties({
        statusBarColor: '#4B45D6',
        statusBarContentColor: '#FFFFFF',
        navigationBarColor: isCover ? '#8B6CF7' : '#F4F5FB',
        navigationBarContentColor: isCover ? '#FFFFFF' : '#2A2E45'
      }).catch(() => {
        hilog.warn(DOMAIN, 'testTag', 'Failed to set system bar properties.');
      });
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to set system bar properties. Cause: %{public}s', JSON.stringify(err));
    }
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
  }
}
