import { Icons } from '../common/Icons';
import { C } from '../common/Theme';

// 原型顶部状态栏（9:41 + 信号 / Wi-Fi / 电量）
@ComponentV2
export struct StatusBar {
  @Param light: boolean = false;

  build() {
    Row() {
      Text('9:41')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.light ? C.white : C.textDark)
        .lineHeight(20)
      Blank()
      Row({ space: 5 }) {
        Text(Icons.signal)
          .fontFamily('remixicon')
          .fontSize(14)
          .fontColor(this.light ? C.white : C.textDark)
        Text(Icons.wifi)
          .fontFamily('remixicon')
          .fontSize(15)
          .fontColor(this.light ? C.white : C.textDark)
        Text(Icons.battery)
          .fontFamily('remixicon')
          .fontSize(15)
          .fontColor(this.light ? C.white : C.textDark)
      }
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .height(39)
    .padding({ left: 20, right: 20 })
    .alignItems(VerticalAlign.Center)
  }
}
