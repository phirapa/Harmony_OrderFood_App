import { Icons } from '../common/Icons';
import { C } from '../common/Theme';
import { cartStore, CartStore } from '../model/CartStore';

const NAV_LABELS: string[] = ['主页', '分类', '购物车', '我的'];

// 底部导航栏（主页 / 分类 / 购物车 / 我的）
@ComponentV2
export struct BottomNav {
  @Param active: number = 0;
  @Event onSwitch: (index: number) => void = (index: number) => {};
  @Local store: CartStore = cartStore;

  private iconOf(index: number, isActive: boolean): string {
    if (index === 0) {
      return isActive ? Icons.homeFill : Icons.homeLine;
    }
    if (index === 1) {
      return isActive ? Icons.gridFill : Icons.gridLine;
    }
    if (index === 2) {
      return isActive ? Icons.cartFill : Icons.cartLine;
    }
    return isActive ? Icons.userFill : Icons.userLine;
  }

  build() {
    Row() {
      ForEach([0, 1, 2, 3], (index: number) => {
        Column() {
          Stack() {
            Text(this.iconOf(index, this.active === index))
              .fontFamily('remixicon')
              .fontSize(22)
              .fontColor(this.active === index ? C.primary : C.textMuted)
            if (index === 2 && this.store.totalCount > 0) {
              Text(this.store.totalCount.toString())
                .width(16)
                .height(16)
                .borderRadius(8)
                .backgroundColor(C.badge)
                .fontSize(9)
                .fontWeight(FontWeight.Bold)
                .fontColor(C.white)
                .textAlign(TextAlign.Center)
                .lineHeight(16)
                .position({ x: 17, y: -4 })
            }
          }
          .width(23)
          .height(33)

          Text(NAV_LABELS[index])
            .fontSize(10)
            .fontWeight(this.active === index ? FontWeight.Bold : FontWeight.Normal)
            .fontColor(this.active === index ? C.primary : C.textMuted)
            .lineHeight(14)
            .margin({ top: 4 })
        }
        .width(64)
        .height(51)
        .onClick(() => {
          this.onSwitch(index);
        })
      }, (index: number) => index.toString())
    }
    .width('100%')
    .height(72)
    .padding({ left: 22, right: 22, top: 8, bottom: 13 })
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(VerticalAlign.Top)
    .backgroundColor(C.white)
    .border({ width: { top: 1 }, color: C.divider })
  }
}
