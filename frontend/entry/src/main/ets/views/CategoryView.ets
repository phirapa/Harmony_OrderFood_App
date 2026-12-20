import { StatusBar } from '../components/StatusBar';
import { Icons } from '../common/Icons';
import { C } from '../common/Theme';
import { formatPrice } from '../common/Format';
import { CategoryDef, Dish } from '../model/Models';
import { CATEGORIES } from '../model/Data';
import { cartStore, CartStore } from '../model/CartStore';

// 分类页（左侧分类栏 + 右侧专区横幅与菜品列表）
@ComponentV2
export struct CategoryView {
  @Param categoryIndex: number = 2;
  @Event onCategoryIndexChange: (index: number) => void = (index: number) => {};
  @Local keyword: string = '';
  private store: CartStore = cartStore;

  private filteredDishes(): Dish[] {
    const category: CategoryDef = CATEGORIES[this.categoryIndex];
    const word: string = this.keyword.trim();
    if (word.length === 0) {
      return category.dishes;
    }
    return category.dishes.filter((dish: Dish) => {
      return dish.name.includes(word) || dish.shortDesc.includes(word) || dish.desc.includes(word);
    });
  }

  private bannerSub(): string {
    const word: string = this.keyword.trim();
    if (word.length > 0) {
      return '搜索到 ' + this.filteredDishes().length + ' 款相关菜品';
    }
    return CATEGORIES[this.categoryIndex].bannerSub;
  }

  build() {
    Column() {
      // 固定头部：状态栏 + 标题 + 搜索框
      StatusBar({ light: false })

      Row() {
        Text('分类')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(C.textDark)
          .lineHeight(32)
      }
      .width('100%')
      .height(52)
      .padding({ left: 16, right: 16 })
      .alignItems(VerticalAlign.Center)

      Column() {
        Row() {
          Text(Icons.search)
            .fontFamily('remixicon')
            .fontSize(16)
            .fontColor(C.textMuted)
          TextInput({ text: this.keyword, placeholder: '搜索菜品、口味或店铺' })
            .fontSize(12)
            .fontColor(C.textDark)
            .placeholderColor(C.textMuted)
            .placeholderFont({ size: 12 })
            .caretColor(C.primary)
            .backgroundColor(Color.Transparent)
            .padding(0)
            .height(44)
            .margin({ left: 8 })
            .layoutWeight(1)
            .onChange((value: string) => {
              this.keyword = value;
            })
          if (this.keyword.length > 0) {
            Text(Icons.close)
              .fontFamily('remixicon')
              .fontSize(15)
              .fontColor(C.chevron)
              .margin({ left: 4 })
              .onClick(() => {
                this.keyword = '';
              })
          }
        }
        .width('100%')
        .height(44)
        .padding({ left: 16, right: 16 })
        .backgroundColor(C.white)
        .borderRadius(22)
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')
      .padding({ left: 16, right: 16 })

      // 分类主体
      Row() {
        // 左侧分类栏
        Scroll() {
          Column({ space: 4 }) {
            ForEach(CATEGORIES, (category: CategoryDef, index: number) => {
              Row() {
                Row()
                  .width(3)
                  .height(16)
                  .borderRadius(1.5)
                  .backgroundColor(index === this.categoryIndex ? C.primary : Color.Transparent)
                Text(category.name)
                  .fontSize(13)
                  .fontWeight(index === this.categoryIndex ? FontWeight.Bold : FontWeight.Normal)
                  .fontColor(index === this.categoryIndex ? C.primary : C.textGray6)
                  .lineHeight(18)
                  .margin({ left: 8 })
              }
              .width(86)
              .height(44)
              .backgroundColor(index === this.categoryIndex ? C.white : Color.Transparent)
              .borderRadius(12)
              .padding({ left: 10 })
              .alignItems(VerticalAlign.Center)
              .onClick(() => {
                this.onCategoryIndexChange(index);
              })
            }, (category: CategoryDef) => category.key)
          }
          .width('100%')
          .padding({ top: 16, bottom: 16 })
        }
        .width(86)
        .height('100%')
        .scrollBar(BarState.Off)

        // 右侧菜品区
        Scroll() {
          Column() {
            // 专区横幅
            Column() {
              Text(CATEGORIES[this.categoryIndex].name + '专区')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor('#7A3B1E')
                .lineHeight(20)
              Text(this.bannerSub())
                .fontSize(11)
                .fontColor('#A5674A')
                .lineHeight(15)
                .margin({ top: 4 })
            }
            .width('100%')
            .height(67)
            .padding({ left: 14, right: 14, top: 14 })
            .borderRadius(16)
            .linearGradient({ angle: 135, colors: [['#FFF3E9', 0], ['#FFE2CE', 1]] })
            .alignItems(HorizontalAlign.Start)

            if (this.filteredDishes().length > 0) {
              Column({ space: 12 }) {
                ForEach(this.filteredDishes(), (dish: Dish) => {
                  Row() {
                    Image(dish.image)
                      .width(76)
                      .height(76)
                      .borderRadius(12)
                      .objectFit(ImageFit.Cover)

                    Column() {
                      Text(dish.name)
                        .fontSize(14)
                        .fontWeight(FontWeight.Bold)
                        .fontColor(C.textDark)
                        .lineHeight(19)
                      Text(dish.shortDesc + ' · ' + dish.monthSales)
                        .fontSize(10)
                        .fontColor(C.textLight)
                        .lineHeight(14)
                        .margin({ top: 2 })

                      Row() {
                        Row() {
                          Text('¥')
                            .fontSize(11)
                            .fontWeight(FontWeight.Bold)
                            .fontColor(C.primaryDark)
                            .lineHeight(15)
                          Text(formatPrice(dish.price))
                            .fontSize(16)
                            .fontWeight(FontWeight.Bold)
                            .fontColor(C.primaryDark)
                            .lineHeight(20)
                            .margin({ left: 2 })
                        }
                        .alignItems(VerticalAlign.Bottom)

                        Blank()

                        Row() {
                          Text(Icons.add)
                            .fontFamily('remixicon')
                            .fontSize(14)
                            .fontColor(C.white)
                        }
                        .width(24)
                        .height(24)
                        .borderRadius(12)
                        .linearGradient({ angle: 135, colors: [[C.primaryLight, 0], [C.primaryDark, 1]] })
                        .justifyContent(FlexAlign.Center)
                        .onClick(() => {
                          this.store.addDish(dish);
                        })
                      }
                      .width('100%')
                      .height(28)
                      .margin({ top: 2 })
                      .alignItems(VerticalAlign.Center)
                    }
                    .layoutWeight(1)
                    .margin({ left: 10 })
                    .alignItems(HorizontalAlign.Start)
                  }
                  .width('100%')
                  .height(96)
                  .backgroundColor(C.white)
                  .borderRadius(16)
                  .padding(10)
                  .alignItems(VerticalAlign.Center)
                }, (dish: Dish) => dish.id)
              }
              .width('100%')
              .margin({ top: 12 })
            } else {
              Column() {
                Text(Icons.search)
                  .fontFamily('remixicon')
                  .fontSize(40)
                  .fontColor(C.chevron)
                Text('没有找到相关菜品')
                  .fontSize(13)
                  .fontColor(C.textMuted)
                  .lineHeight(18)
                  .margin({ top: 10 })
              }
              .width('100%')
              .padding({ top: 70 })
              .alignItems(HorizontalAlign.Center)
            }
          }
          .width('100%')
          .padding({ top: 16, bottom: 16 })
        }
        .layoutWeight(1)
        .height('100%')
        .margin({ left: 12 })
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
      }
      .layoutWeight(1)
      .width('100%')
      .padding({ left: 16, right: 16 })
      .alignItems(VerticalAlign.Top)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(C.bg)
  }
}
