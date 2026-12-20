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
struct RegisterPage {
  @Local phone: string = '';
  @Local code: string = '';
  @Local pwd: string = '';
  @Local showPwd: boolean = false;
  @Local agree: boolean = true;
  @Local schoolIndex: number = 0;
  @Local countdown: number = 0;
  @Local loading: boolean = false;
  private schools: string[] = ['兰州大学 · 榆中校区', '兰州大学 · 城关校区', '西北师范大学 · 安宁校区'];
  private timerId: number = -1;

  aboutToAppear(): void {
    Icons.registerFont(this.getUIContext());
  }

  aboutToDisappear(): void {
    if (this.timerId !== -1) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
  }

  private goBack(): void {
    router.back();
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

  private pickSchool(): void {
    TextPickerDialog.show({
      range: this.schools,
      selected: this.schoolIndex,
      onAccept: (result: TextPickerResult) => {
        this.schoolIndex = result.index as number;
      }
    });
  }

  private async handleRegister(): Promise<void> {
    if (!this.agree) {
      promptAction.showToast({ message: '请先阅读并同意用户协议和隐私政策' });
      return;
    }
    if (this.phone.trim().length === 0) {
      promptAction.showToast({ message: '请输入手机号' });
      return;
    }
    if (this.code.trim().length === 0) {
      promptAction.showToast({ message: '请输入验证码' });
      return;
    }
    if (this.pwd.trim().length < 6) {
      promptAction.showToast({ message: '请设置 6-20 位字母或数字密码' });
      return;
    }
    if (this.loading) {
      return;
    }
    this.loading = true;
    try {
      const user: UserInfo | null = await UserApi.register(this.phone, this.pwd);
      if (user === null || user === undefined) {
        promptAction.showToast({ message: '注册失败：未获取到用户信息' });
        return;
      }
      const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
      await sessionStore.save(context, user);
      promptAction.showToast({ message: '注册成功' });
      router.replaceUrl({ url: 'pages/MainPage' });
    } catch (err) {
      const message: string = err instanceof ApiError ? err.message : '注册失败，请稍后重试';
      promptAction.showToast({ message: message });
    } finally {
      this.loading = false;
    }
  }

  build() {
    Scroll() {
      Column() {
        StatusBar({ light: false })

        // 导航行
        Row() {
          Row() {
            Text(Icons.arrowLeft)
              .fontFamily('remixicon')
              .fontSize(20)
              .fontColor(C.textDark)
          }
          .width(36)
          .height(36)
          .borderRadius(18)
          .backgroundColor(C.white)
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.goBack();
          })

          Text('注册账号')
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor(C.textDark)
            .lineHeight(24)
            .margin({ left: 12 })
        }
        .width('100%')
        .height(40)
        .padding({ left: 16, right: 16 })
        .alignItems(VerticalAlign.Center)
        .margin({ top: 8 })

        // 标题
        Column() {
          Text('创建校园美食账号')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(C.textDark)
            .lineHeight(30)
          Text('注册后可收藏菜品、管理订单并领取新人券')
            .fontSize(11)
            .fontColor(C.textGray)
            .lineHeight(16)
            .margin({ top: 4 })
        }
        .width('100%')
        .padding({ left: 20, right: 20 })
        .margin({ top: 20 })
        .alignItems(HorizontalAlign.Start)

        // 注册表单卡片
        Column() {
          Column() {
            // 手机号
            Text('手机号')
              .fontSize(11)
              .fontColor(C.textGray)
              .lineHeight(15)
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
            .margin({ top: 6 })

            // 验证码
            Text('验证码')
              .fontSize(11)
              .fontColor(C.textGray)
              .lineHeight(15)
              .margin({ top: 14 })
            Row() {
              Text(Icons.shieldCheck)
                .fontFamily('remixicon')
                .fontSize(17)
                .fontColor(C.textMuted)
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
            }
            .width('100%')
            .height(48)
            .borderRadius(12)
            .backgroundColor(C.inputBg)
            .padding({ left: 12, right: 12 })
            .alignItems(VerticalAlign.Center)
            .margin({ top: 6 })

            // 设置密码
            Text('设置密码')
              .fontSize(11)
              .fontColor(C.textGray)
              .lineHeight(15)
              .margin({ top: 14 })
            Row() {
              Text(Icons.lock)
                .fontFamily('remixicon')
                .fontSize(17)
                .fontColor(C.textMuted)
              TextInput({ text: this.pwd, placeholder: '6-20 位字母或数字' })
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
            .width('100%')
            .height(48)
            .borderRadius(12)
            .backgroundColor(C.inputBg)
            .padding({ left: 12, right: 12 })
            .alignItems(VerticalAlign.Center)
            .margin({ top: 6 })

            // 所属学校
            Text('所属学校')
              .fontSize(11)
              .fontColor(C.textGray)
              .lineHeight(15)
              .margin({ top: 14 })
            Row() {
              Text(Icons.building)
                .fontFamily('remixicon')
                .fontSize(17)
                .fontColor(C.primarySoft)
              Text(this.schools[this.schoolIndex])
                .fontSize(13)
                .fontColor(C.textDark)
                .lineHeight(18)
                .margin({ left: 8 })
                .layoutWeight(1)
              Text(Icons.arrowDown)
                .fontFamily('remixicon')
                .fontSize(16)
                .fontColor(C.textMuted)
            }
            .width('100%')
            .height(48)
            .borderRadius(12)
            .backgroundColor(C.inputBg)
            .padding({ left: 12, right: 12 })
            .alignItems(VerticalAlign.Center)
            .margin({ top: 6 })
            .onClick(() => {
              this.pickSchool();
            })

            // 学生认证提示
            Row() {
              Text(Icons.shieldCheck)
                .fontFamily('remixicon')
                .fontSize(15)
                .fontColor(C.primarySoft)
              Text('完成学生认证，可领 5 元新人券')
                .fontSize(10)
                .fontColor('#A5674A')
                .lineHeight(14)
                .margin({ left: 8 })
            }
            .width('100%')
            .height(43)
            .borderRadius(12)
            .backgroundColor('#FFF7F0')
            .padding({ left: 12, right: 12 })
            .alignItems(VerticalAlign.Center)
            .margin({ top: 14 })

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
            .margin({ top: 14 })

            // 注册按钮
            Row() {
              Text(this.loading ? '注册中...' : '注册并登录')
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
            .margin({ top: 14 })
            .opacity(this.loading ? 0.6 : 1)
            .enabled(!this.loading)
            .onClick(() => {
              this.handleRegister();
            })
          }
          .width('100%')
          .height(507)
          .backgroundColor(C.white)
          .borderRadius(24)
          .padding({ left: 20, right: 20, top: 20, bottom: 20 })
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
        .margin({ top: 16 })

        // 登录入口
        Row() {
          Text('已有账号？')
            .fontSize(12)
            .fontColor(C.textMuted)
            .lineHeight(18)
          Text('去登录')
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(C.primary)
            .lineHeight(18)
            .margin({ left: 4 })
            .onClick(() => {
              this.goBack();
            })
        }
        .width('100%')
        .height(66)
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')
      .height(746)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(C.bg)
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
