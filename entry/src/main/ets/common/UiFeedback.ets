import { UIContext } from '@kit.ArkUI';

export class UiFeedback {
  static showToast(uiContext: UIContext, message: string): void {
    try {
      uiContext.getPromptAction().showToast({ message: message, duration: 2200 });
    } catch (err) {
    }
  }
}
