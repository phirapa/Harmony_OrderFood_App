import { promptAction, router } from '@kit.ArkUI';
import { StatusBar } from '../components/StatusBar';
import { Icons } from '../common/Icons';
import { C } from '../common/Theme';
import { formatPrice } from '../common/Format';
import { Dish, HomeCategory } from '../model/Models';
import { HOME_CATEGORIES, RECOMMEND_DISHES } from '../model/Data';
import { cartStore, CartStore } from '../model/CartStore';

// 主页（含顶部定位/搜索/消息、美食分类、今日推荐菜品列表）
@ComponentV2
export struct HomeView {
  @Event onOpenCategory: (index: number) => void = (index: number) => {};
  @Event onOpenSearch: () => void = () => {};
  private store: CartStore = cartStore;

  build() {
    Column() {
      // 固定顶部：状态栏 + 工具栏 + 顶部渐变
      Column() {
        StatusBar({ light: false })

        Row() {
          // 定位信息
          Row({ space: 4 }) {
            Text(Icons.mapPinFill)
              .fontFamily('remixicon')
              .fontSize(18)
              .fontColor(C.primary)
            Text('榆中校区')
              .fontSize(13)
              .fontWeight(FontWeight.Bold)
              .fontColor(C.textDark)
              .lineHeight(18)
            Text(Icons.arrowDown)
              .fontFamily('remixicon')
              .fontSize(15)
              .fontColor(C.textGray6)
          }
          .alignItems(VerticalAlign.Center)
          .onClick(() => {
            promptAction.showToast({ message: '当前配送位置：榆中校区' });
          })

          // 搜索框
          Row() {
            Text(Icons.search)
              .fontFamily('remixicon')
              .fontSize(16)
              .fontColor(C.textMuted)
            Text('搜索菜品、口味')
              .fontSize(12)
              .fontColor(C.textMuted)
              .lineHeight(16)
              .margin({ left: 8 })
          }
          .layoutWeight(1)
          .height(40)
          .margin({ left: 12, right: 12 })
          .padding({ left: 12, right: 12 })
          .backgroundColor(C.white)
          .borderRadius(20)
          .alignItems(VerticalAlign.Center)
          .onClick(() => {
            this.onOpenSearch();
          })

          // 消息入口
          Stack() {
            Row() {
              Text(Icons.notification)
                .fontFamily('remixicon')
                .fontSize(19)
                .fontColor(C.textDark)
            }
            .width(40)
            .height(40)
            .borderRadius(20)
            .backgroundColor(C.white)
            .justifyContent(FlexAlign.Center)

            Text('3')
              .width(18)
              .height(18)
              .borderRadius(9)
              .backgroundColor(C.badge)
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor(C.white)
              .textAlign(TextAlign.Center)
              .lineHeight(18)
              .position({ x: 31, y: -6 })
          }
          .width(40)
          .height(40)
          .onClick(() => {
            promptAction.showToast({ message: '你有 3 条未读消息' });
          })
        }
        .width('100%')
        .height(60)
        .padding({ left: 16, right: 34 })
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')
      .height(99)
      .linearGradient({ direction: GradientDirection.Bottom, colors: [['#FFE9DB', 0], ['#00F5F6F8', 1]] })

      // 可滚动内容
      Scroll() {
        Column() {
          // 美食分类
          Column() {
            Row() {
              Text('美食分类')
                .fontSize(17)
                .fontWeight(FontWeight.Bold)
                .fontColor(C.textDark)
                .lineHeight(24)
              Blank()
              Row() {
                Text('查看全部')
                  .fontSize(11)
                  .fontColor(C.textMuted)
                  .lineHeight(16)
                Text(Icons.arrowRight)
                  .fontFamily('remixicon')
                  .fontSize(14)
                  .fontColor(C.textMuted)
                  .margin({ left: 2 })
              }
              .alignItems(VerticalAlign.Center)
              .onClick(() => {
                this.onOpenCategory(0);
              })
            }
            .width('100%')
            .height(24)
            .alignItems(VerticalAlign.Center)

            Row() {
              ForEach(HOME_CATEGORIES, (category: HomeCategory) => {
                Column() {
                  Stack() {
                    Text(category.icon)
                      .fontFamily('remixicon')
                      .fontSize(23)
                      .fontColor(category.color)
                  }
                  .width(48)
                  .height(48)
                  .borderRadius(16)
                  .backgroundColor(category.bg)

                  Text(category.name)
                    .fontSize(11)
                    .fontColor(C.textGray4)
                    .lineHeight(16)
                    .margin({ top: 6 })
                }
                .onClick(() => {
                  this.onOpenCategory(category.targetIndex);
                })
              }, (category: HomeCategory) => category.name)
            }
            .width('100%')
            .height(70)
            .margin({ top: 12 })
            .justifyContent(FlexAlign.SpaceBetween)
            .alignItems(VerticalAlign.Top)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 12 })

          // AI 美食助手入口
          Column() {
            Row() {
              Row() {
                Text(Icons.chatSmile)
                  .fontFamily('remixicon')
                  .fontSize(20)
                  .fontColor(C.white)
              }
              .width(40)
              .height(40)
              .borderRadius(12)
              .backgroundColor('rgba(255, 255, 255, 0.22)')
              .justifyContent(FlexAlign.Center)

              Column() {
                Text('AI 美食助手')
                  .fontSize(14)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(C.white)
                  .lineHeight(20)
                Text('不知道吃什么？问问 AI，获取今日推荐')
                  .fontSize(11)
                  .fontColor('rgba(255, 255, 255, 0.9)')
                  .lineHeight(16)
                  .margin({ top: 2 })
              }
              .layoutWeight(1)
              .margin({ left: 10 })
              .alignItems(HorizontalAlign.Start)

              Text(Icons.arrowRight)
                .fontFamily('remixicon')
                .fontSize(18)
                .fontColor(C.white)
            }
            .width('100%')
            .height(64)
            .padding({ left: 14, right: 14 })
            .borderRadius(16)
            .linearGradient({ angle: 135, colors: [[C.primaryLight, 0], [C.primaryDark, 1]] })
            .alignItems(VerticalAlign.Center)
            .onClick(() => {
              router.pushUrl({ url: 'pages/AiChatPage' });
            })
          }
          .width('100%')
          .padding({ left: 16, right: 16 })
          .margin({ top: 16 })

          // 今日推荐标题行
          Row() {
            Row() {
              Row() {
                Text(Icons.fireFill)
                  .fontFamily('remixicon')
                  .fontSize(16)
                  .fontColor(C.white)
              }
              .width(28)
              .height(28)
              .borderRadius(8)
              .linearGradient({ angle: 135, colors: [[C.primaryLight, 0], [C.primaryDark, 1]] })
              .justifyContent(FlexAlign.Center)

              Text('今日推荐')
                .fontSize(17)
                .fontWeight(FontWeight.Bold)
                .fontColor(C.textDark)
                .lineHeight(24)
                .margin({ left: 8 })
            }
            .alignItems(VerticalAlign.Center)

            Blank()

            Row() {
              Text('更多')
                .fontSize(11)
                .fontColor(C.textMuted)
                .lineHeight(16)
              Text(Icons.arrowRight)
                .fontFamily('remixicon')
                .fontSize(14)
                .fontColor(C.textMuted)
                .margin({ left: 2 })
            }
            .alignItems(VerticalAlign.Center)
            .onClick(() => {
              this.onOpenCategory(0);
            })
          }
          .width('100%')
          .height(28)
          .padding({ left: 16, right: 16 })
          .margin({ top: 24 })
          .alignItems(VerticalAlign.Center)

          // 推荐菜品列表
          Column({ space: 12 }) {
            ForEach(RECOMMEND_DISHES, (dish: Dish) => {
              Row() {
                Image(dish.image)
                  .width(96)
                  .height(96)
                  .borderRadius(12)
                  .objectFit(ImageFit.Cover)

                Column() {
                  Row() {
                    Text(dish.name)
                      .fontSize(15)
                      .fontWeight(FontWeight.Bold)
                      .fontColor(C.textDark)
                      .lineHeight(20)
                    if (dish.hot) {
                      Text('热销')
                        .fontSize(9)
                        .fontColor(C.primaryDark)
                        .lineHeight(12)
                        .padding({ left: 4, right: 4, top: 2, bottom: 2 })
                        .backgroundColor('#FFF0E6')
                        .borderRadius(4)
                        .margin({ left: 6 })
                    }
                  }
                  .height(20)
                  .alignItems(VerticalAlign.Center)

                  Text(dish.desc)
                    .fontSize(11)
                    .fontColor(C.textGray)
                    .lineHeight(15)
                    .margin({ top: 4 })
                  Text(dish.sales)
                    .fontSize(10)
                    .fontColor(C.textLight)
                    .lineHeight(14)
                    .margin({ top: 4 })

                  Row() {
                    Row() {
                      Text('¥')
                        .fontSize(12)
                        .fontWeight(FontWeight.Bold)
                        .fontColor(C.primaryDark)
                        .lineHeight(16)
                      Text(formatPrice(dish.price))
                        .fontSize(18)
                        .fontWeight(FontWeight.Bold)
                        .fontColor(C.primaryDark)
                        .lineHeight(22)
                        .margin({ left: 2 })
                    }
                    .alignItems(VerticalAlign.Bottom)

                    Blank()

                    Row() {
                      Text(Icons.add)
                        .fontFamily('remixicon')
                        .fontSize(16)
                        .fontColor(C.white)
                    }
                    .width(28)
                    .height(28)
                    .borderRadius(14)
                    .linearGradient({ angle: 135, colors: [[C.primaryLight, 0], [C.primaryDark, 1]] })
                    .justifyContent(FlexAlign.Center)
                    .onClick(() => {
                      this.store.addDish(dish);
                    })
                  }
                  .width('100%')
                  .height(32)
                  .margin({ top: 4 })
                  .alignItems(VerticalAlign.Center)
                }
                .layoutWeight(1)
                .margin({ left: 12 })
                .alignItems(HorizontalAlign.Start)
              }
              .width('100%')
              .height(120)
              .backgroundColor(C.white)
              .borderRadius(16)
              .padding({ left: 12, right: 12 })
              .alignItems(VerticalAlign.Center)
            }, (dish: Dish) => dish.id)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 12, bottom: 20 })
        }
        .width('100%')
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
