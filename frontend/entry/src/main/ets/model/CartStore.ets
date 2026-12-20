import { Addon, Dish } from './Models';

@ObservedV2
export class CartItem {
  readonly key: string;
  dishId: string;
  name: string;
  spec: string;
  @Trace price: number;
  @Trace qty: number;
  @Trace selected: boolean;
  image: Resource | null;
  storeId: string;

  constructor(key: string, dishId: string, name: string, spec: string, price: number, qty: number,
    selected: boolean, image: Resource | null, storeId: string) {
    this.key = key;
    this.dishId = dishId;
    this.name = name;
    this.spec = spec;
    this.price = price;
    this.qty = qty;
    this.selected = selected;
    this.image = image;
    this.storeId = storeId;
  }
}

@ObservedV2
export class CartStore {
  @Trace items: CartItem[] = [];

  constructor() {
    // 初始购物车内容与原型「购物车」页保持一致
    this.items = [
      new CartItem('beef_noodle|微辣 · 加蛋|first', 'beef_noodle', '红烧牛肉面', '微辣 · 加蛋', 18.8, 1, true,
        $r('app.media.dish_beef_noodle'), 'first'),
      new CartItem('watermelon_juice|500ml · 少冰|first', 'watermelon_juice', '鲜榨西瓜汁', '500ml · 少冰', 8.9, 1, true,
        $r('app.media.dish_watermelon_juice'), 'first'),
      new CartItem('lemon_water|中杯 · 少冰|mixue', 'lemon_water', '冰鲜柠檬水', '中杯 · 少冰', 4, 1, true,
        $r('app.media.dish_lemon_water'), 'mixue')
    ];
  }

  // 购物车内商品总件数
  get totalCount(): number {
    let count: number = 0;
    for (const item of this.items) {
      count += item.qty;
    }
    return count;
  }

  // 已选商品件数
  get selectedCount(): number {
    let count: number = 0;
    for (const item of this.items) {
      if (item.selected) {
        count += item.qty;
      }
    }
    return count;
  }

  // 已选商品小计
  get selectedSubtotal(): number {
    let total: number = 0;
    for (const item of this.items) {
      if (item.selected) {
        total += item.price * item.qty;
      }
    }
    return Math.round(total * 100) / 100;
  }

  // 满 30 减 5（校园专享）
  get discount(): number {
    return this.selectedSubtotal >= 30 ? 5 : 0;
  }

  // 应付金额
  get payable(): number {
    return Math.round((this.selectedSubtotal - this.discount) * 100) / 100;
  }

  get allSelected(): boolean {
    if (this.items.length === 0) {
      return false;
    }
    for (const item of this.items) {
      if (!item.selected) {
        return false;
      }
    }
    return true;
  }

  itemsOf(storeId: string): CartItem[] {
    return this.items.filter((item: CartItem) => item.storeId === storeId);
  }

  addDish(dish: Dish): void {
    for (const item of this.items) {
      if (item.dishId === dish.id) {
        item.qty += 1;
        item.selected = true;
        return;
      }
    }
    const storeId: string = dish.id === 'lemon_water' ? 'mixue' : 'first';
    const key: string = dish.id + '|默认|' + storeId;
    this.items.push(new CartItem(key, dish.id, dish.name, '默认', dish.price, 1, true, dish.image, storeId));
  }

  addAddon(addon: Addon): void {
    for (const item of this.items) {
      if (item.dishId === addon.id) {
        item.qty += 1;
        item.selected = true;
        return;
      }
    }
    const key: string = addon.id + '|标准|first';
    this.items.push(new CartItem(key, addon.id, addon.name, '标准', addon.price, 1, true, null, 'first'));
  }

  increase(item: CartItem): void {
    item.qty += 1;
  }

  decrease(item: CartItem): void {
    if (item.qty > 1) {
      item.qty -= 1;
    }
  }

  toggleItem(item: CartItem): void {
    item.selected = !item.selected;
  }

  toggleAll(): void {
    const target: boolean = !this.allSelected;
    for (const item of this.items) {
      item.selected = target;
    }
  }

  removeItem(key: string): void {
    this.items = this.items.filter((item: CartItem) => item.key !== key);
  }

  removeSelected(): void {
    this.items = this.items.filter((item: CartItem) => !item.selected);
  }
}

export const cartStore: CartStore = new CartStore();
