import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { UserInfo } from '../model/Dto';
import { sessionStore } from '../model/SessionStore';

// 启动页展示时长（毫秒）
const SPLASH_DURATION: number = 1200;

@Entry
@ComponentV2
struct SplashPage {
  private timerId: number = -1;

  aboutToAppear(): void {
    this.timerId = setTimeout(() => {
      this.timerId = -1;
      this.enterApp();
    }, SPLASH_DURATION);
  }

  aboutToDisappear(): void {
    if (this.timerId !== -1) {
      clearTimeout(this.timerId);
      this.timerId = -1;
    }
  }

  // 启动页结束后按本地登录状态进入主页或登录页
  private async enterApp(): Promise<void> {
    const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
    const user: UserInfo | null = await sessionStore.restore(context);
    router.replaceUrl({ url: user !== null ? 'pages/MainPage' : 'pages/Index' });
  }

  build() {
    Stack() {
      Image($r('app.media.splash'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FDFAEF')
  }
}
