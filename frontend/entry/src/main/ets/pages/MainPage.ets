import { BottomNav } from '../components/BottomNav';
import { HomeView } from '../views/HomeView';
import { CategoryView } from '../views/CategoryView';
import { CartView } from '../views/CartView';
import { MineView } from '../views/MineView';
import { C } from '../common/Theme';
import { Icons } from '../common/Icons';

@Entry
@ComponentV2
struct MainPage {
  @Local currentTab: number = 0;
  @Local categoryIndex: number = 2;

  aboutToAppear(): void {
    Icons.registerFont(this.getUIContext());
  }

  build() {
    Column() {
      // 当前 Tab 内容区
      Column() {
        if (this.currentTab === 0) {
          HomeView({
            onOpenCategory: (index: number) => {
              this.categoryIndex = index;
              this.currentTab = 1;
            },
            onOpenSearch: () => {
              this.currentTab = 1;
            }
          })
        } else if (this.currentTab === 1) {
          CategoryView({
            categoryIndex: this.categoryIndex,
            onCategoryIndexChange: (index: number) => {
              this.categoryIndex = index;
            }
          })
        } else if (this.currentTab === 2) {
          CartView({
            onGoHome: () => {
              this.currentTab = 0;
            }
          })
        } else {
          MineView()
        }
      }
      .width('100%')
      .layoutWeight(1)

      // 底部导航
      BottomNav({
        active: this.currentTab,
        onSwitch: (index: number) => {
          this.currentTab = index;
        }
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(C.bg)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
