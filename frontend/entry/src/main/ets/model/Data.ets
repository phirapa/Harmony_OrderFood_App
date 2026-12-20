import { Addon, CategoryDef, Dish, HomeCategory, MenuItem, OrderTab, StoreInfo } from './Models';
import { Icons } from '../common/Icons';

// 菜品数据（与原型中展示的菜品、价格、文案一一对应）
export const DISH_BEEF_NOODLE: Dish = new Dish('beef_noodle', '红烧牛肉面', 16.8,
  $r('app.media.dish_beef_noodle'), '汤浓肉厚，手工拉面现煮', '月售 312 · 好评 98%', '汤浓肉厚', '月售 312', true);
export const DISH_CHICKEN_BURGER: Dish = new Dish('chicken_burger', '香辣鸡腿堡', 13.5,
  $r('app.media.dish_chicken_burger'), '现炸鸡腿肉，配秘制酱料', '月售 268 · 好评 96%', '现炸鸡腿肉', '月售 268');
export const DISH_BRAISED_RICE: Dish = new Dish('braised_chicken_rice', '黄焖鸡米饭', 18,
  $r('app.media.dish_braised_chicken_rice'), '砂锅现焖，赠送例汤', '月售 421 · 好评 99%', '砂锅现焖', '月售 421');
export const DISH_SESAME_NOODLES: Dish = new Dish('sesame_noodles', '藤椒鸡丝凉面', 12,
  $r('app.media.dish_sesame_noodles'), '清爽微麻，夏日必点', '月售 186 · 好评 95%', '清爽微麻', '月售 186');
export const DISH_WATERMELON: Dish = new Dish('watermelon_juice', '鲜榨西瓜汁', 8.9,
  $r('app.media.dish_watermelon_juice'), '当日鲜榨，500ml 大杯', '月售 152 · 好评 97%', '当日鲜榨', '月售 152');
export const DISH_TIRAMISU: Dish = new Dish('tiramisu', '提拉米苏杯', 15,
  $r('app.media.dish_tiramisu'), '宿舍甜品站直送', '月售 98 · 好评 99%', '宿舍甜品站', '月售 98');
export const DISH_TOMATO_NOODLE: Dish = new Dish('tomato_egg_noodle', '番茄鸡蛋面', 11,
  $r('app.media.dish_tomato_egg_noodle'), '家常番茄鸡蛋卤，酸甜开胃', '月售 205 · 好评 96%', '家常味道', '月售 205');
export const DISH_OIL_NOODLES: Dish = new Dish('oil_pulled_noodles', '油泼扯面', 14,
  $r('app.media.dish_braised_chicken_rice'), '宽面现扯，油泼辣子香', '月售 143 · 好评 95%', '现扯宽面', '月售 143');
export const DISH_SOUR_BEEF_NOODLE: Dish = new Dish('sour_beef_noodle', '酸汤肥牛面', 19,
  $r('app.media.dish_sour_beef_noodle'), '酸辣金汤，肥牛嫩滑', '月售 97 · 好评 97%', '酸辣开胃', '月售 97');
export const DISH_LEMON_WATER: Dish = new Dish('lemon_water', '冰鲜柠檬水', 4,
  $r('app.media.dish_lemon_water'), '中杯鲜柠檬，清爽解腻', '月售 520 · 好评 98%', '中杯鲜柠檬', '月售 520');

// 首页「今日推荐」列表（顺序与原型一致）
export const RECOMMEND_DISHES: Dish[] = [
  DISH_BEEF_NOODLE,
  DISH_CHICKEN_BURGER,
  DISH_BRAISED_RICE,
  DISH_SESAME_NOODLES,
  DISH_WATERMELON,
  DISH_TIRAMISU
];

// 首页分类入口（点击后跳转到分类页对应侧栏）
export const HOME_CATEGORIES: HomeCategory[] = [
  new HomeCategory('主食', Icons.restaurantLine, '#FF7A3D', '#FFF0E6', 1),
  new HomeCategory('面食', Icons.restaurant2Line, '#F5A623', '#FFF7E0', 2),
  new HomeCategory('快餐', Icons.fireLine, '#F04438', '#FFECEC', 3),
  new HomeCategory('轻食', Icons.leaf, '#12B76A', '#E9F9F0', 4),
  new HomeCategory('饮品', Icons.cup, '#3B82F6', '#EAF2FF', 5),
  new HomeCategory('甜点', Icons.cake, '#EC4899', '#FDEBF7', 6)
];

// 分类页侧栏分类（默认选中「面食」，与原型一致）
export const CATEGORIES: CategoryDef[] = [
  new CategoryDef('hot', '热销', '同学都在点 · 5 款在售',
    [DISH_BEEF_NOODLE, DISH_CHICKEN_BURGER, DISH_BRAISED_RICE, DISH_SESAME_NOODLES, DISH_WATERMELON]),
  new CategoryDef('staple', '主食', '米饭管饱 · 1 款在售', [DISH_BRAISED_RICE]),
  new CategoryDef('noodle', '面食', '手工现做 · 5 款在售',
    [DISH_BEEF_NOODLE, DISH_SESAME_NOODLES, DISH_TOMATO_NOODLE, DISH_OIL_NOODLES, DISH_SOUR_BEEF_NOODLE]),
  new CategoryDef('fast', '快餐', '出餐迅速 · 2 款在售', [DISH_CHICKEN_BURGER, DISH_BRAISED_RICE]),
  new CategoryDef('light', '轻食', '清爽轻负担 · 1 款在售', [DISH_SESAME_NOODLES]),
  new CategoryDef('drink', '饮品', '现制饮品 · 2 款在售', [DISH_WATERMELON, DISH_LEMON_WATER]),
  new CategoryDef('dessert', '甜点', '甜蜜加餐 · 1 款在售', [DISH_TIRAMISU])
];

// 购物车店铺分组
export const STORES: StoreInfo[] = [
  new StoreInfo('first', '第一食堂 · 三楼档口', Icons.store, '#FF7A3D', '#FFF0E6', '自营'),
  new StoreInfo('mixue', '蜜雪冰城 · 榆中店', Icons.cup, '#3B82F6', '#EAF2FF', '')
];

// 购物车凑单推荐
export const ADDONS: Addon[] = [
  new Addon('addon_egg', '卤蛋', 2),
  new Addon('addon_soy', '冰豆浆', 3),
  new Addon('addon_cucumber', '凉拌黄瓜', 4)
];

// 我的订单状态入口
export const ORDER_TABS: OrderTab[] = [
  new OrderTab('待付款', Icons.wallet, '#FF6B2C', 1, '待付款：1 笔订单待支付'),
  new OrderTab('待取餐', Icons.time, '#6B7280', 0, '暂无待取餐订单'),
  new OrderTab('配送中', Icons.truck, '#6B7280', 0, '暂无配送中的订单'),
  new OrderTab('已完成', Icons.checkboxCircle, '#6B7280', 0, '累计已完成 12 笔订单')
];

// 我的功能菜单
export const MENU_ITEMS: MenuItem[] = [
  new MenuItem('我的地址', Icons.mapPinLine, '2 个', '#A0A6AD', '我的地址：共 2 个收货地址'),
  new MenuItem('学生认证', Icons.shieldCheck, '已认证', '#FF6B2C', '已完成学生认证'),
  new MenuItem('优惠券', Icons.coupon, '8 张可用', '#A0A6AD', '共 8 张优惠券可用'),
  new MenuItem('我的评价', Icons.chatSmile, '', '#A0A6AD', '感谢你的每一次评价'),
  new MenuItem('客服中心', Icons.customerService, '', '#A0A6AD', '客服热线：400-800-1234'),
  new MenuItem('设置', Icons.settings, '', '#A0A6AD', '设置')
];
