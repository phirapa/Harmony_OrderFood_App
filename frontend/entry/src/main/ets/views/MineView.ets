import { promptAction, router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { StatusBar } from '../components/StatusBar';
import { Icons } from '../common/Icons';
import { C } from '../common/Theme';
import { MenuItem, OrderTab } from '../model/Models';
import { MENU_ITEMS, ORDER_TABS } from '../model/Data';
import { SessionStore, sessionStore } from '../model/SessionStore';

class StatItem {
  value: string;
  label: string;

  constructor(value: string, label: string) {
    this.value = value;
    this.label = label;
  }
}

const STATS: StatItem[] = [
  new StatItem('8', '优惠券'),
  new StatItem('12', '收藏'),
  new StatItem('860', '积分'),
  new StatItem('36', '足迹')
];

// 我的页（渐变个人信息头部 + 账户数据 + 订单 / 会员 / 功能菜单 / 退出登录）
@ComponentV2
export struct MineView {
  @Local session: SessionStore = sessionStore;

  private displayName(): string {
    const user = this.session.user;
    if (user !== null && user.username.length > 0) {
      return user.username;
    }
    return '李同学';
  }

  private toast(message: string): void {
    promptAction.showToast({ message: message });
  }

  // 清理本地会话后再跳回登录页
  private async logout(): Promise<void> {
    const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
    await sessionStore.clear(context);
    router.replaceUrl({ url: 'pages/Index' });
  }

  private confirmLogout(): void {
    AlertDialog.show({
      title: '退出登录',
      message: '确定要退出当前账号吗？',
      primaryButton: {
        value: '取消',
        fontColor: C.textGray6,
        action: () => {
        }
      },
      secondaryButton: {
        value: '退出',
        fontColor: C.danger,
        action: () => {
          this.logout();
        }
      }
    });
  }

  build() {
    Column() {
      // 固定个人信息头部
      Column() {
        StatusBar({ light: true })

        Row() {
          Text('我的')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(C.white)
            .lineHeight(28)
          Blank()
          Row() {
            Text(Icons.settings)
              .fontFamily('remixicon')
              .fontSize(18)
              .fontColor(C.white)
          }
          .width(36)
          .height(36)
          .borderRadius(18)
          .backgroundColor('rgba(255, 255, 255, 0.18)')
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.toast('设置');
          })
        }
        .width('100%')
        .height(40)
        .padding({ left: 16, right: 16 })
        .margin({ top: 12 })
        .alignItems(VerticalAlign.Center)

        Row() {
          Row() {
            Text(Icons.userFill)
              .fontFamily('remixicon')
              .fontSize(30)
              .fontColor(C.primarySoft)
          }
          .width(64)
          .height(64)
          .borderRadius(32)
          .backgroundColor(C.white)
          .justifyContent(FlexAlign.Center)

          Column() {
            Row() {
              Text(this.displayName())
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor(C.white)
                .lineHeight(26)
              Text('学生认证')
                .fontSize(9)
                .fontColor(C.white)
                .lineHeight(13)
                .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                .backgroundColor('rgba(255, 255, 255, 0.22)')
                .borderRadius(8.5)
                .margin({ left: 8 })
            }
            .height(26)
            .alignItems(VerticalAlign.Center)

            Row() {
              Text(Icons.building)
                .fontFamily('remixicon')
                .fontSize(12)
                .fontColor(C.white)
              Text('兰州大学 · 榆中校区')
                .fontSize(11)
                .fontColor('rgba(255, 255, 255, 0.9)')
                .lineHeight(16)
                .margin({ left: 4 })
            }
            .height(18)
            .margin({ top: 6 })
            .alignItems(VerticalAlign.Center)
          }
          .layoutWeight(1)
          .margin({ left: 12 })
          .alignItems(HorizontalAlign.Start)

          Text(Icons.arrowRight)
            .fontFamily('remixicon')
            .fontSize(20)
            .fontColor(C.white)
        }
        .width('100%')
        .height(64)
        .padding({ left: 16, right: 16 })
        .margin({ top: 16 })
        .alignItems(VerticalAlign.Center)
        .onClick(() => {
          this.toast('个人资料');
        })

        Row() {
          ForEach(STATS, (stat: StatItem) => {
            Column() {
              Text(stat.value)
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor(C.white)
                .lineHeight(24)
              Text(stat.label)
                .fontSize(10)
                .fontColor('rgba(255, 255, 255, 0.8)')
                .lineHeight(14)
                .margin({ top: 4 })
            }
            .layoutWeight(1)
            .onClick(() => {
              this.toast(stat.label + '：' + stat.value);
            })
          }, (stat: StatItem) => stat.label)
        }
        .width('100%')
        .height(42)
        .padding({ left: 16, right: 16 })
        .margin({ top: 16 })
        .alignItems(VerticalAlign.Top)
      }
      .width('100%')
      .height(253)
      .linearGradient({ angle: 120, colors: [[C.primaryLight, 0], [C.primaryDark, 1]] })
      .borderRadius({ bottomLeft: 28, bottomRight: 28 })
      .clip(true)

      // 可滚动内容
      Scroll() {
        Column({ space: 12 }) {
          // 我的订单
          Column() {
            Row() {
              Text('我的订单')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor(C.textDark)
                .lineHeight(20)
              Blank()
              Row() {
                Text('全部订单')
                  .fontSize(11)
                  .fontColor(C.textMuted)
                  .lineHeight(16)
                Text(Icons.arrowRight)
                  .fontFamily('remixicon')
                  .fontSize(14)
                  .fontColor(C.chevron)
                  .margin({ left: 2 })
              }
              .alignItems(VerticalAlign.Center)
              .onClick(() => {
                this.toast('查看全部订单');
              })
            }
            .width('100%')
            .height(21)
            .alignItems(VerticalAlign.Center)

            Row() {
              ForEach(ORDER_TABS, (tab: OrderTab) => {
                Column() {
                  Stack({ alignContent: Alignment.TopStart }) {
                    Text(tab.icon)
                      .fontFamily('remixicon')
                      .fontSize(22)
                      .fontColor(tab.color)
                      .width(23)
                      .textAlign(TextAlign.Center)
                    if (tab.badge > 0) {
                      Text(tab.badge.toString())
                        .width(16)
                        .height(16)
                        .borderRadius(8)
                        .backgroundColor(C.badge)
                        .fontSize(9)
                        .fontWeight(FontWeight.Bold)
                        .fontColor(C.white)
                        .textAlign(TextAlign.Center)
                        .lineHeight(16)
                        .position({ x: 17, y: -6 })
                    }
                  }
                  .width(39)
                  .height(33)

                  Text(tab.label)
                    .fontSize(11)
                    .fontColor(C.textGray4)
                    .lineHeight(16)
                    .margin({ top: 6 })
                }
                .layoutWeight(1)
                .onClick(() => {
                  this.toast(tab.message);
                })
              }, (tab: OrderTab) => tab.label)
            }
            .width('100%')
            .height(55)
            .margin({ top: 16 })
            .alignItems(VerticalAlign.Top)
          }
          .width('100%')
          .backgroundColor(C.white)
          .borderRadius(16)
          .padding(16)
          .alignItems(HorizontalAlign.Start)

          // 会员卡片
          Row() {
            Row() {
              Text(Icons.vipCrown)
                .fontFamily('remixicon')
                .fontSize(18)
                .fontColor(C.golden)
            }
            .width(36)
            .height(36)
            .borderRadius(12)
            .backgroundColor('rgba(246, 199, 106, 0.15)')
            .justifyContent(FlexAlign.Center)

            Column() {
              Text('校园会员')
                .fontSize(13)
                .fontWeight(FontWeight.Bold)
                .fontColor(C.golden)
                .lineHeight(18)
              Text('每月立省 ¥30，免配送费')
                .fontSize(10)
                .fontColor('#D9C9B8')
                .lineHeight(14)
                .margin({ top: 2 })
            }
            .margin({ left: 12 })
            .alignItems(HorizontalAlign.Start)

            Blank()

            Row() {
              Text('立即开通')
                .fontSize(11)
                .fontWeight(FontWeight.Bold)
                .fontColor('#3A2A1C')
                .lineHeight(16)
            }
            .width(68)
            .height(32)
            .borderRadius(16)
            .backgroundColor(C.golden)
            .justifyContent(FlexAlign.Center)
            .onClick(() => {
              this.toast('校园会员即将上线，敬请期待');
            })
          }
          .width('100%')
          .height(68)
          .borderRadius(16)
          .linearGradient({ angle: 120, colors: [['#2E2A28', 0], ['#4A3B32', 1]] })
          .padding({ left: 16, right: 16 })
          .alignItems(VerticalAlign.Center)

          // 功能菜单
          Column() {
            ForEach(MENU_ITEMS, (item: MenuItem, index: number) => {
              Column() {
                Row() {
                  Text(item.icon)
                    .fontFamily('remixicon')
                    .fontSize(18)
                    .fontColor(C.primarySoft)
                    .width(19)
                    .textAlign(TextAlign.Center)
                  Text(item.label)
                    .fontSize(13)
                    .fontColor(C.textDark)
                    .lineHeight(18)
                    .margin({ left: 12 })
                    .layoutWeight(1)
                  if (item.extra.length > 0) {
                    Text(item.extra)
                      .fontSize(10)
                      .fontColor(item.extraColor)
                      .lineHeight(14)
                  }
                  Text(Icons.arrowRight)
                    .fontFamily('remixicon')
                    .fontSize(16)
                    .fontColor(C.chevron)
                    .margin({ left: 12 })
                }
                .width('100%')
                .height(52)
                .alignItems(VerticalAlign.Center)
                .onClick(() => {
                  this.toast(item.message);
                })
                if (index < MENU_ITEMS.length - 1) {
                  Divider()
                    .color(C.line)
                    .strokeWidth(1)
                }
              }
            }, (item: MenuItem) => item.label)
          }
          .width('100%')
          .backgroundColor(C.white)
          .borderRadius(16)
          .padding({ left: 16, right: 16 })

          // 退出登录
          Row() {
            Text('退出登录')
              .fontSize(13)
              .fontColor(C.textGray6)
              .lineHeight(18)
          }
          .width('100%')
          .height(44)
          .backgroundColor(C.white)
          .borderRadius(16)
          .justifyContent(FlexAlign.Center)
          .alignItems(VerticalAlign.Center)
          .onClick(() => {
            this.confirmLogout();
          })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16, bottom: 20 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(C.bg)
  }
}
