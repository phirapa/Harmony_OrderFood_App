import { promptAction, router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { StatusBar } from '../components/StatusBar';
import { Icons } from '../common/Icons';
import { C } from '../common/Theme';
import { ApiError } from '../common/HttpClient';
import { UserApi } from '../service/UserApi';
import { sessionStore } from '../model/SessionStore';
import { UserInfo } from '../model/Dto';

@Entry
@ComponentV2
struct Index {
  @Local mode: number = 0; // 0 验证码登录 1 密码登录
  @Local phone: string = '';
  @Local code: string = '';
  @Local pwd: string = '';
  @Local showPwd: boolean = false;
  @Local agree: boolean = false;
  @Local countdown: number = 0;
  @Local loading: boolean = false;
  private timerId: number = -1;

  aboutToAppear(): void {
    Icons.registerFont(this.getUIContext());
    this.autoLogin();
  }

  // 存在本地登录会话时自动进入主页
  private async autoLogin(): Promise<void> {
    const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
    const user: UserInfo | null = await sessionStore.restore(context);
    if (user !== null) {
      router.replaceUrl({ url: 'pages/MainPage' });
    }
  }

  aboutToDisappear(): void {
    if (this.timerId !== -1) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
  }

  private startCountdown(): void {
    if (this.countdown > 0) {
      return;
    }
    this.countdown = 60;
    promptAction.showToast({ message: '验证码已发送' });
    this.timerId = setInterval(() => {
      this.countdown -= 1;
      if (this.countdown <= 0) {
        this.countdown = 0;
        if (this.timerId !== -1) {
          clearInterval(this.timerId);
          this.timerId = -1;
        }
      }
    }, 1000);
  }

  private async handleLogin(): Promise<void> {
    if (!this.agree) {
      promptAction.showToast({ message: '请先阅读并同意用户协议和隐私政策' });
      return;
    }
    if (this.phone.trim().length === 0) {
      promptAction.showToast({ message: '请输入手机号' });
      return;
    }
    if (this.mode === 0 && this.code.trim().length === 0) {
      promptAction.showToast({ message: '请输入 6 位验证码' });
      return;
    }
    if (this.mode === 1 && this.pwd.trim().length === 0) {
      promptAction.showToast({ message: '请输入密码' });
      return;
    }
    if (this.loading) {
      return;
    }
    this.loading = true;
    try {
      const password: string = this.mode === 1 ? this.pwd : '';
      const user: UserInfo | null = await UserApi.login(this.phone, password);
      if (user === null || user === undefined) {
        promptAction.showToast({ message: '登录失败：未获取到用户信息' });
        return;
      }
      const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
      await sessionStore.save(context, user);
      promptAction.showToast({ message: '登录成功' });
      router.replaceUrl({ url: 'pages/MainPage' });
    } catch (err) {
      const message: string = err instanceof ApiError ? err.message : '登录失败，请稍后重试';
      promptAction.showToast({ message: message });
    } finally {
      this.loading = false;
    }
  }

  private goRegister(): void {
    router.pushUrl({ url: 'pages/RegisterPage' });
  }

  @Builder
  BrandChip(icon: string, label: string) {
    Row({ space: 4 }) {
      Text(icon)
        .fontFamily('remixicon')
        .fontSize(12)
        .fontColor(C.white)
      Text(label)
        .fontSize(10)
        .fontColor(C.white)
        .lineHeight(14)
    }
    .height(26)
    .padding({ left: 10, right: 10 })
    .borderRadius(13)
    .backgroundColor('rgba(255, 255, 255, 0.18)')
    .alignItems(VerticalAlign.Center)
  }

  build() {
    Scroll() {
      Column() {
        // 渐变头部：状态栏 + 品牌区 + 品牌卖点
        Column() {
          StatusBar({ light: true })

          Column() {
            Stack() {
              Text(Icons.restaurant2Fill)
                .fontFamily('remixicon')
                .fontSize(32)
                .fontColor(C.primary)
            }
            .width(64)
            .height(64)
            .borderRadius(20)
            .backgroundColor(C.white)

            Text('校园美食')
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor(C.white)
              .lineHeight(36)
              .margin({ top: 8 })

            Text('校园好味道 · 一键送到手')
              .fontSize(13)
              .fontColor('rgba(255, 255, 255, 0.85)')
              .lineHeight(18)
              .margin({ top: 8 })

            Row({ space: 8 }) {
              this.BrandChip(Icons.ebike, '校园直送')
              this.BrandChip(Icons.fireLine, '食堂现做')
              this.BrandChip(Icons.coupon, '学生专享价')
            }
            .height(26)
            .margin({ top: 24 })
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
          .padding({ left: 24, right: 24, top: 44 })
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .height(307)
        .linearGradient({ angle: 160, colors: [[C.primaryLight, 0], [C.primaryDark, 1]] })
        .borderRadius({ bottomLeft: 28, bottomRight: 28 })
        .clip(true)

        // 登录卡片
        Column() {
          Column() {
            // 登录方式切换
            Row({ space: 24 }) {
              Column() {
                Text('验证码登录')
                  .fontSize(15)
                  .fontWeight(this.mode === 0 ? FontWeight.Bold : FontWeight.Normal)
                  .fontColor(this.mode === 0 ? C.textDark : C.textMuted)
                  .lineHeight(20)
                Row()
                  .width(24)
                  .height(3)
                  .borderRadius(1.5)
                  .backgroundColor(this.mode === 0 ? C.primary : Color.Transparent)
                  .margin({ top: 6 })
              }
              .onClick(() => {
                this.mode = 0;
              })

              Column() {
                Text('密码登录')
                  .fontSize(15)
                  .fontWeight(this.mode === 1 ? FontWeight.Bold : FontWeight.Normal)
                  .fontColor(this.mode === 1 ? C.textDark : C.textMuted)
                  .lineHeight(20)
                Row()
                  .width(24)
                  .height(3)
                  .borderRadius(1.5)
                  .backgroundColor(this.mode === 1 ? C.primary : Color.Transparent)
                  .margin({ top: 6 })
              }
              .onClick(() => {
                this.mode = 1;
              })
            }
            .width('100%')
            .height(29)
            .alignItems(VerticalAlign.Top)

            // 手机号输入框
            Row() {
              Text(Icons.smartphone)
                .fontFamily('remixicon')
                .fontSize(17)
                .fontColor(C.textMuted)
              TextInput({ text: this.phone, placeholder: '请输入手机号' })
                .type(InputType.PhoneNumber)
                .maxLength(13)
                .fontSize(14)
                .fontColor(C.textDark)
                .placeholderColor(C.textMuted)
                .placeholderFont({ size: 14 })
                .caretColor(C.primary)
                .backgroundColor(Color.Transparent)
                .padding(0)
                .height(48)
                .margin({ left: 8 })
                .layoutWeight(1)
                .onChange((value: string) => {
                  this.phone = value;
                })
            }
            .width('100%')
            .height(48)
            .borderRadius(12)
            .backgroundColor(C.inputBg)
            .padding({ left: 12, right: 12 })
            .alignItems(VerticalAlign.Center)
            .margin({ top: 16 })

            // 验证码 / 密码输入框
            Row() {
              Text(this.mode === 0 ? Icons.shieldCheck : Icons.lock)
                .fontFamily('remixicon')
                .fontSize(17)
                .fontColor(C.textMuted)

              if (this.mode === 0) {
                TextInput({ text: this.code, placeholder: '请输入 6 位验证码' })
                  .type(InputType.Number)
                  .maxLength(6)
                  .fontSize(13)
                  .fontColor(C.textDark)
                  .placeholderColor(C.textMuted)
                  .placeholderFont({ size: 13 })
                  .caretColor(C.primary)
                  .backgroundColor(Color.Transparent)
                  .padding(0)
                  .height(48)
                  .margin({ left: 8 })
                  .layoutWeight(1)
                  .onChange((value: string) => {
                    this.code = value;
                  })

                Text(this.countdown > 0 ? this.countdown.toString() + 's' : '获取验证码')
                  .fontSize(12)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.countdown > 0 ? C.textMuted : C.primary)
                  .lineHeight(16)
                  .width(62)
                  .textAlign(TextAlign.End)
                  .margin({ left: 4 })
                  .onClick(() => {
                    this.startCountdown();
                  })
              } else {
                TextInput({ text: this.pwd, placeholder: '请输入密码' })
                  .type(this.showPwd ? InputType.Normal : InputType.Password)
                  .maxLength(20)
                  .fontSize(13)
                  .fontColor(C.textDark)
                  .placeholderColor(C.textMuted)
                  .placeholderFont({ size: 13 })
                  .caretColor(C.primary)
                  .backgroundColor(Color.Transparent)
                  .padding(0)
                  .height(48)
                  .margin({ left: 8 })
                  .layoutWeight(1)
                  .onChange((value: string) => {
                    this.pwd = value;
                  })

                Text(this.showPwd ? Icons.eye : Icons.eyeOff)
                  .fontFamily('remixicon')
                  .fontSize(16)
                  .fontColor(C.textLight)
                  .margin({ left: 8 })
                  .onClick(() => {
                    this.showPwd = !this.showPwd;
                  })
              }
            }
            .width('100%')
            .height(48)
            .borderRadius(12)
            .backgroundColor(C.inputBg)
            .padding({ left: 12, right: 12 })
            .alignItems(VerticalAlign.Center)
            .margin({ top: 16 })

            // 登录按钮
            Row() {
              Text(this.loading ? '登录中...' : '登录')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor(C.white)
                .lineHeight(22)
            }
            .width('100%')
            .height(48)
            .borderRadius(24)
            .linearGradient({ angle: 135, colors: [[C.primaryLight, 0], [C.primaryDark, 1]] })
            .justifyContent(FlexAlign.Center)
            .alignItems(VerticalAlign.Center)
            .margin({ top: 16 })
            .opacity(this.loading ? 0.6 : 1)
            .enabled(!this.loading)
            .onClick(() => {
              this.handleLogin();
            })

            // 协议勾选
            Row() {
              Row() {
                if (this.agree) {
                  Text(Icons.check)
                    .fontFamily('remixicon')
                    .fontSize(11)
                    .fontColor(C.white)
                }
              }
              .width(16)
              .height(16)
              .borderRadius(8)
              .backgroundColor(this.agree ? C.primary : Color.Transparent)
              .border({ width: this.agree ? 0 : 1, color: C.checkboxBorder })
              .justifyContent(FlexAlign.Center)
              .onClick(() => {
                this.agree = !this.agree;
              })

              Text('已阅读并同意')
                .fontSize(10)
                .fontColor(C.textMuted)
                .lineHeight(14)
                .margin({ left: 4 })
              Text('《用户协议》')
                .fontSize(10)
                .fontColor(C.primary)
                .lineHeight(14)
                .onClick(() => {
                  promptAction.showToast({ message: '《用户协议》' });
                })
              Text('和')
                .fontSize(10)
                .fontColor(C.textMuted)
                .lineHeight(14)
              Text('《隐私政策》')
                .fontSize(10)
                .fontColor(C.primary)
                .lineHeight(14)
                .onClick(() => {
                  promptAction.showToast({ message: '《隐私政策》' });
                })
            }
            .width('100%')
            .height(16)
            .alignItems(VerticalAlign.Center)
            .margin({ top: 16 })

            // 其他登录方式
            Row() {
              Row()
                .height(1)
                .layoutWeight(1)
                .backgroundColor(C.divider)
              Text('其他登录方式')
                .fontSize(10)
                .fontColor(C.textLight)
                .lineHeight(14)
                .width(84)
                .textAlign(TextAlign.Center)
              Row()
                .height(1)
                .layoutWeight(1)
                .backgroundColor(C.divider)
            }
            .width('100%')
            .height(18)
            .alignItems(VerticalAlign.Center)
            .margin({ top: 16 })

            // 第三方登录
            Row({ space: 40 }) {
              Column() {
                Stack() {
                  Text(Icons.wechat)
                    .fontFamily('remixicon')
                    .fontSize(21)
                    .fontColor(C.wechat)
                }
                .width(44)
                .height(44)
                .borderRadius(22)
                .backgroundColor(C.wechatBg)

                Text('微信')
                  .fontSize(10)
                  .fontColor(C.textGray)
                  .lineHeight(14)
                  .margin({ top: 6 })
              }
              .onClick(() => {
                promptAction.showToast({ message: '微信登录暂未开放' });
              })

              Column() {
                Stack() {
                  Text(Icons.smartphone)
                    .fontFamily('remixicon')
                    .fontSize(20)
                    .fontColor(C.huawei)
                }
                .width(44)
                .height(44)
                .borderRadius(22)
                .backgroundColor(C.huaweiBg)

                Text('华为账号')
                  .fontSize(10)
                  .fontColor(C.textGray)
                  .lineHeight(14)
                  .margin({ top: 6 })
              }
              .onClick(() => {
                promptAction.showToast({ message: '华为账号登录暂未开放' });
              })
            }
            .width('100%')
            .height(64)
            .justifyContent(FlexAlign.Center)
            .alignItems(VerticalAlign.Top)
            .margin({ top: 16 })
          }
          .width('100%')
          .height(411)
          .backgroundColor(C.white)
          .borderRadius(24)
          .padding({ left: 20, right: 20, top: 20, bottom: 24 })
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
        .margin({ top: 16 })

        // 注册入口
        Row() {
          Text('还没有账号？')
            .fontSize(12)
            .fontColor(C.textMuted)
            .lineHeight(18)
          Text('立即注册')
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(C.primary)
            .lineHeight(18)
            .margin({ left: 4 })
            .onClick(() => {
              this.goRegister();
            })
        }
        .width('100%')
        .height(66)
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')
      .height(800)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(C.bg)
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
