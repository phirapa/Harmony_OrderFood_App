// 全局网络与后端配置
export class AppConfig {
  // 后端服务地址：
  // 模拟器通过固定网关地址 10.0.2.2 访问电脑本机服务，不受电脑局域网 IP 变化影响；
  // 真机联调时需改为电脑的局域网 IP，并同步修改 network_config.json 白名单
  static readonly BASE_URL: string = 'http://10.0.2.2:8088';

  // 后端 Result.code 成功码（4000 为失败）
  static readonly SUCCESS_CODE: number = 2000;

  // 请求超时时间（毫秒）
  static readonly CONNECT_TIMEOUT: number = 10000;
  static readonly READ_TIMEOUT: number = 10000;
  // 流式对话读取超时（与后端 SSE 超时保持一致：2 分钟）
  static readonly STREAM_READ_TIMEOUT: number = 120000;
}
