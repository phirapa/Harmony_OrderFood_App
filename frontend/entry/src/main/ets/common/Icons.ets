import { UIContext } from '@kit.ArkUI';

// RemixIcon 图标字形（与 Calicat 原型保持一致）
export class Icons {
  // 注册图标字体（Previewer 不会执行 EntryAbility，需在页面侧调用）
  static registerFont(uiContext: UIContext): void {
    try {
      uiContext.getFont().registerFont({
        familyName: 'remixicon',
        familySrc: $rawfile('remixicon.ttf')
      });
    } catch (err) {
      // 已注册或当前环境不支持时忽略
    }
  }

  static readonly add: string = '\uea13';
  static readonly arrowDown: string = '\uea4e';
  static readonly arrowLeft: string = '\uea64';
  static readonly arrowRight: string = '\uea6e';
  static readonly battery: string = '\ueaae';
  static readonly building: string = '\ueb09';
  static readonly cake: string = '\ueb1b';
  static readonly chatSmile: string = '\ueb6f';
  static readonly check: string = '\ueb7b';
  static readonly checkboxCircle: string = '\ueb81';
  static readonly close: string = '\ueb99';
  static readonly coupon: string = '\uebe8';
  static readonly cup: string = '\uec06';
  static readonly customerService: string = '\uec0c';
  static readonly ebike: string = '\uec76';
  static readonly edit: string = '\uec86';
  static readonly eye: string = '\uecb5';
  static readonly eyeOff: string = '\uecb7';
  static readonly fireFill: string = '\ued32';
  static readonly fireLine: string = '\ued33';
  static readonly homeFill: string = '\uee1e';
  static readonly homeLine: string = '\uee1f';
  static readonly gridFill: string = '\uee8f';
  static readonly gridLine: string = '\uee90';
  static readonly leaf: string = '\ueea3';
  static readonly lock: string = '\ueece';
  static readonly mapPinFill: string = '\uef09';
  static readonly mapPinLine: string = '\uef0a';
  static readonly notification: string = '\uef94';
  static readonly restaurant2Fill: string = '\uf081';
  static readonly restaurant2Line: string = '\uf082';
  static readonly restaurantLine: string = '\uf084';
  static readonly search: string = '\uf0d1';
  static readonly settings: string = '\uf0e6';
  static readonly shieldCheck: string = '\uf100';
  static readonly cartFill: string = '\uf11d';
  static readonly cartLine: string = '\uf11e';
  static readonly signal: string = '\uf12a';
  static readonly smartphone: string = '\uf15a';
  static readonly store: string = '\uf1a9';
  static readonly subtract: string = '\uf1af';
  static readonly time: string = '\uf20f';
  static readonly truck: string = '\uf231';
  static readonly userFill: string = '\uf255';
  static readonly userLine: string = '\uf256';
  static readonly vipCrown: string = '\uf28d';
  static readonly wallet: string = '\uf2ac';
  static readonly wechat: string = '\uf2b6';
  static readonly wifi: string = '\uf2c0';
}
