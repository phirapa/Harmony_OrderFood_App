import { promptAction } from '@kit.ArkUI';
import { StatusBar } from '../components/StatusBar';
import { Icons } from '../common/Icons';
import { C } from '../common/Theme';
import { formatPrice } from '../common/Format';
import { Addon, StoreInfo } from '../model/Models';
import { ADDONS, STORES } from '../model/Data';
import { cartStore, CartItem, CartStore } from '../model/CartStore';

// 购物车页（按店铺分组的商品列表 + 优惠配送信息 + 凑单推荐 + 结算栏）
@ComponentV2
export struct CartView {
  @Event onGoHome: () => void = () => {};
  @Local store: CartStore = cartStore;
  @Local editing: boolean = false;

  private confirmDelete(item: CartItem): void {
    AlertDialog.show({
      title: '删除商品',
      message: '确定要删除「' + item.name + '」吗？',
      primaryButton: {
        value: '取消',
        fontColor: C.textGray6,
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: C.danger,
        action: () => {
          this.store.removeItem(item.key);
          promptAction.showToast({ message: '已删除' });
        }
      }
    });
  }

  private handleCheckout(): void {
    if (this.store.selectedCount === 0) {
      promptAction.showToast({ message: '请选择要结算的商品' });
      return;
    }
    const count: number = this.store.selectedCount;
    const amount: string = formatPrice(this.store.payable);
    AlertDialog.show({
      title: '确认订单',
      message: '共 ' + count + ' 件商品，合计 ¥' + amount + '，是否立即支付？',
      primaryButton: {
        value: '取消',
        fontColor: C.textGray6,
        action: () => {
        }
      },
      secondaryButton: {
        value: '立即支付',
        fontColor: C.primary,
        action: () => {
          this.store.removeSelected();
          promptAction.showToast({ message: '支付成功，预计 25 分钟送达' });
        }
      }
    });
  }

  @Builder
  StoreCard(storeInfo: StoreInfo) {
    Column() {
      Row() {
        Row() {
          Text(storeInfo.icon)
            .fontFamily('remixicon')
            .fontSize(14)
            .fontColor(storeInfo.iconColor)
        }
        .width(24)
        .height(24)
        .borderRadius(8)
        .backgroundColor(storeInfo.iconBg)
        .justifyContent(FlexAlign.Center)

        Text(storeInfo.name)
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(C.textDark)
          .lineHeight(18)
          .margin({ left: 8 })

        Blank()

        if (storeInfo.tag.length > 0) {
          Text(storeInfo.tag)
            .fontSize(9)
            .fontColor(C.primary)
            .lineHeight(12)
            .padding({ left: 4, right: 4, top: 2, bottom: 2 })
            .backgroundColor('#FFF3E9')
            .borderRadius(4)
            .margin({ right: 8 })
        }

        Text(Icons.arrowRight)
          .fontFamily('remixicon')
          .fontSize(16)
          .fontColor(C.chevron)
      }
      .width('100%')
      .height(24)
      .alignItems(VerticalAlign.Center)

      ForEach(this.store.itemsOf(storeInfo.id), (item: CartItem, index: number) => {
        if (index > 0) {
          Divider()
            .color(C.line)
            .strokeWidth(1)
            .margin({ top: 12 })
        }
        Row() {
          // 选择商品
          Row() {
            if (item.selected) {
              Text(Icons.check)
                .fontFamily('remixicon')
                .fontSize(13)
                .fontColor(C.white)
            }
          }
          .width(20)
          .height(20)
          .borderRadius(10)
          .backgroundColor(item.selected ? C.primary : Color.Transparent)
          .border({ width: item.selected ? 0 : 1, color: C.checkboxBorder })
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.store.toggleItem(item);
          })

          // 商品图片
          if (item.image !== null) {
            Image(item.image)
              .width(68)
              .height(68)
              .borderRadius(12)
              .objectFit(ImageFit.Cover)
              .margin({ left: 10 })
          } else {
            Row() {
              Text(Icons.restaurant2Fill)
                .fontFamily('remixicon')
                .fontSize(24)
                .fontColor(C.primarySoft)
            }
            .width(68)
            .height(68)
            .borderRadius(12)
            .backgroundColor('#FFF0E6')
            .justifyContent(FlexAlign.Center)
            .margin({ left: 10 })
          }

          // 商品信息
          Column() {
            Text(item.name)
              .fontSize(13)
              .fontWeight(FontWeight.Bold)
              .fontColor(C.textDark)
              .lineHeight(18)
            Text(item.spec)
              .fontSize(10)
              .fontColor(C.textLight)
              .lineHeight(14)
              .margin({ top: 4 })

            Row() {
              Row() {
                Text('¥')
                  .fontSize(11)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(C.primaryDark)
                  .lineHeight(15)
                Text(formatPrice(item.price))
                  .fontSize(15)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(C.primaryDark)
                  .lineHeight(19)
                  .margin({ left: 2 })
              }
              .alignItems(VerticalAlign.Bottom)

              Blank()

              Row() {
                Row() {
                  Text(Icons.subtract)
                    .fontFamily('remixicon')
                    .fontSize(12)
                    .fontColor(C.textMuted)
                }
                .width(20)
                .height(20)
                .borderRadius(10)
                .border({ width: 1, color: C.border })
                .justifyContent(FlexAlign.Center)
                .onClick(() => {
                  this.store.decrease(item);
                })

                Text(item.qty.toString())
                  .width(28)
                  .textAlign(TextAlign.Center)
                  .fontSize(12)
                  .fontColor(C.textDark)
                  .lineHeight(16)

                Row() {
                  Text(Icons.add)
                    .fontFamily('remixicon')
                    .fontSize(12)
                    .fontColor(C.white)
                }
                .width(20)
                .height(20)
                .borderRadius(10)
                .backgroundColor(C.primary)
                .justifyContent(FlexAlign.Center)
                .onClick(() => {
                  this.store.increase(item);
                })
              }
              .alignItems(VerticalAlign.Center)
            }
            .width('100%')
            .height(22)
            .margin({ top: 4 })
            .alignItems(VerticalAlign.Center)
          }
          .layoutWeight(1)
          .margin({ left: 10 })
          .alignItems(HorizontalAlign.Start)
          .onClick(() => {
            if (this.editing) {
              this.confirmDelete(item);
            }
          })
        }
        .width('100%')
        .height(68)
        .margin({ top: 12 })
        .alignItems(VerticalAlign.Center)
      }, (item: CartItem) => item.key)
    }
    .width('100%')
    .backgroundColor(C.white)
    .borderRadius(16)
    .padding(14)
  }

  @Builder
  InfoCard() {
    Column() {
      Row() {
        Text(Icons.coupon)
          .fontFamily('remixicon')
          .fontSize(15)
          .fontColor(C.primarySoft)
          .width(16)
        Text(this.store.discount > 0 ? '已享「满 30 减 5」校园专享' : '满 30 减 5 校园专享')
          .fontSize(12)
          .fontColor(C.textGray4)
          .lineHeight(17)
          .margin({ left: 8 })
          .layoutWeight(1)
        Text('去看看')
          .fontSize(11)
          .fontColor(C.primary)
          .lineHeight(16)
          .onClick(() => {
            this.onGoHome();
          })
      }
      .width('100%')
      .height(23)
      .alignItems(VerticalAlign.Center)

      Row() {
        Text(Icons.ebike)
          .fontFamily('remixicon')
          .fontSize(15)
          .fontColor(C.textMuted)
          .width(16)
        Text('配送费 ¥2 · 预计 25 分钟送达')
          .fontSize(11)
          .fontColor(C.textGray)
          .lineHeight(16)
          .margin({ left: 8 })
      }
      .width('100%')
      .height(23)
      .margin({ top: 8 })
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .backgroundColor(C.white)
    .borderRadius(16)
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  AddonCard() {
    Column() {
      Row() {
        Text('你可能还想加')
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(C.textDark)
          .lineHeight(18)
        Blank()
        Text('凑单更划算')
          .fontSize(10)
          .fontColor(C.textLight)
          .lineHeight(14)
      }
      .width('100%')
      .height(18)
      .alignItems(VerticalAlign.Center)

      Row({ space: 8 }) {
        ForEach(ADDONS, (addon: Addon) => {
          Row() {
            Text(addon.name)
              .fontSize(11)
              .fontColor(C.textGray4)
              .lineHeight(16)
            Text('+' + addon.price.toString())
              .fontSize(11)
              .fontWeight(FontWeight.Bold)
              .fontColor(C.primary)
              .lineHeight(16)
              .margin({ left: 4 })
          }
          .layoutWeight(1)
          .height(36)
          .backgroundColor(C.inputBg)
          .borderRadius(12)
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.store.addAddon(addon);
          })
        }, (addon: Addon) => addon.id)
      }
      .width('100%')
      .margin({ top: 10 })
    }
    .width('100%')
    .backgroundColor(C.white)
    .borderRadius(16)
    .padding(14)
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  CheckoutBar() {
    Column() {
      Divider()
        .color(C.divider)
        .strokeWidth(1)
      Row() {
        Row() {
          Row() {
            if (this.store.allSelected) {
              Text(Icons.check)
                .fontFamily('remixicon')
                .fontSize(12)
                .fontColor(C.white)
            }
          }
          .width(18)
          .height(18)
          .borderRadius(9)
          .backgroundColor(this.store.allSelected ? C.primary : Color.Transparent)
          .border({ width: this.store.allSelected ? 0 : 1, color: C.checkboxBorder })
          .justifyContent(FlexAlign.Center)

          Text('全选')
            .fontSize(12)
            .fontColor(C.textGray4)
            .lineHeight(17)
            .margin({ left: 6 })
        }
        .alignItems(VerticalAlign.Center)
        .onClick(() => {
          this.store.toggleAll();
        })

        Blank()

        Column() {
          Row() {
            Text('合计')
              .fontSize(10)
              .fontColor(C.textGray6)
              .lineHeight(14)
            Text('¥')
              .fontSize(11)
              .fontWeight(FontWeight.Bold)
              .fontColor(C.primaryDark)
              .lineHeight(15)
              .margin({ left: 2 })
            Text(formatPrice(this.store.payable))
              .fontSize(19)
              .fontWeight(FontWeight.Bold)
              .fontColor(C.primaryDark)
              .lineHeight(24)
              .margin({ left: 2 })
          }
          .alignItems(VerticalAlign.Bottom)

          if (this.store.discount > 0) {
            Text('已优惠 ¥' + formatPrice(this.store.discount))
              .fontSize(9)
              .fontColor(C.primary)
              .lineHeight(12)
              .textAlign(TextAlign.End)
          }
        }
        .alignItems(HorizontalAlign.End)
        .margin({ right: 8 })

        Row() {
          Text('去结算(' + this.store.selectedCount.toString() + ')')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor(C.white)
            .lineHeight(20)
        }
        .width(104)
        .height(44)
        .borderRadius(22)
        .linearGradient({ angle: 135, colors: [[C.primaryLight, 0], [C.primaryDark, 1]] })
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.handleCheckout();
        })
      }
      .width('100%')
      .height(68)
      .padding({ left: 16, right: 16 })
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .backgroundColor(C.white)
  }

  build() {
    Column() {
      // 固定头部
      StatusBar({ light: false })

      Row() {
        Text('购物车')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(C.textDark)
          .lineHeight(32)
        Blank()
        Row() {
          Text(Icons.edit)
            .fontFamily('remixicon')
            .fontSize(14)
            .fontColor(C.textMuted)
          Text(this.editing ? '完成' : '编辑')
            .fontSize(12)
            .fontColor(C.textMuted)
            .lineHeight(18)
            .margin({ left: 4 })
        }
        .height(40)
        .alignItems(VerticalAlign.Center)
        .onClick(() => {
          this.editing = !this.editing;
        })
      }
      .width('100%')
      .height(52)
      .padding({ left: 16, right: 16 })
      .alignItems(VerticalAlign.Center)

      if (this.store.items.length === 0) {
        // 空购物车
        Column() {
          Text(Icons.cartLine)
            .fontFamily('remixicon')
            .fontSize(56)
            .fontColor(C.chevron)
          Text('购物车还是空的')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor(C.textDark)
            .lineHeight(21)
            .margin({ top: 14 })
          Text('去主页挑选喜欢的校园美食吧')
            .fontSize(12)
            .fontColor(C.textLight)
            .lineHeight(17)
            .margin({ top: 6 })
          Row() {
            Text('去逛逛')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor(C.white)
              .lineHeight(20)
          }
          .height(40)
          .padding({ left: 28, right: 28 })
          .borderRadius(20)
          .linearGradient({ angle: 135, colors: [[C.primaryLight, 0], [C.primaryDark, 1]] })
          .justifyContent(FlexAlign.Center)
          .margin({ top: 20 })
          .onClick(() => {
            this.onGoHome();
          })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else {
        // 购物车列表
        Scroll() {
          Column({ space: 12 }) {
            ForEach(STORES, (storeInfo: StoreInfo) => {
              if (this.store.itemsOf(storeInfo.id).length > 0) {
                this.StoreCard(storeInfo)
              }
            }, (storeInfo: StoreInfo) => storeInfo.id)

            this.InfoCard()
            this.AddonCard()
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 0, bottom: 16 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
      }

      // 结算栏
      this.CheckoutBar()
    }
    .width('100%')
    .height('100%')
    .backgroundColor(C.bg)
  }
}
