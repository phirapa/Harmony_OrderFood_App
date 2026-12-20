// 数据模型定义
export class Dish {
  id: string;
  name: string;
  price: number;
  image: Resource;
  desc: string;
  sales: string;
  shortDesc: string;
  monthSales: string;
  hot: boolean;

  constructor(id: string, name: string, price: number, image: Resource, desc: string, sales: string,
    shortDesc: string, monthSales: string, hot: boolean = false) {
    this.id = id;
    this.name = name;
    this.price = price;
    this.image = image;
    this.desc = desc;
    this.sales = sales;
    this.shortDesc = shortDesc;
    this.monthSales = monthSales;
    this.hot = hot;
  }
}

export class CategoryDef {
  key: string;
  name: string;
  bannerSub: string;
  dishes: Dish[];

  constructor(key: string, name: string, bannerSub: string, dishes: Dish[]) {
    this.key = key;
    this.name = name;
    this.bannerSub = bannerSub;
    this.dishes = dishes;
  }
}

export class HomeCategory {
  name: string;
  icon: string;
  color: string;
  bg: string;
  targetIndex: number;

  constructor(name: string, icon: string, color: string, bg: string, targetIndex: number) {
    this.name = name;
    this.icon = icon;
    this.color = color;
    this.bg = bg;
    this.targetIndex = targetIndex;
  }
}

export class StoreInfo {
  id: string;
  name: string;
  icon: string;
  iconColor: string;
  iconBg: string;
  tag: string;

  constructor(id: string, name: string, icon: string, iconColor: string, iconBg: string, tag: string) {
    this.id = id;
    this.name = name;
    this.icon = icon;
    this.iconColor = iconColor;
    this.iconBg = iconBg;
    this.tag = tag;
  }
}

export class Addon {
  id: string;
  name: string;
  price: number;

  constructor(id: string, name: string, price: number) {
    this.id = id;
    this.name = name;
    this.price = price;
  }
}

export class OrderTab {
  label: string;
  icon: string;
  color: string;
  badge: number;
  message: string;

  constructor(label: string, icon: string, color: string, badge: number, message: string) {
    this.label = label;
    this.icon = icon;
    this.color = color;
    this.badge = badge;
    this.message = message;
  }
}

export class MenuItem {
  label: string;
  icon: string;
  extra: string;
  extraColor: string;
  message: string;

  constructor(label: string, icon: string, extra: string, extraColor: string, message: string) {
    this.label = label;
    this.icon = icon;
    this.extra = extra;
    this.extraColor = extraColor;
    this.message = message;
  }
}
