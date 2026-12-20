// 金额格式化：整数不带小数，小数最多保留两位并去掉末尾 0
export function formatPrice(value: number): string {
  const rounded: number = Math.round(value * 100) / 100;
  if (Number.isInteger(rounded)) {
    return rounded.toString();
  }
  const text: string = rounded.toFixed(2);
  if (text.endsWith('0')) {
    return text.substring(0, text.length - 1);
  }
  return text;
}
