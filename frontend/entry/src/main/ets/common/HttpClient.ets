import { http } from '@kit.NetworkKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { util } from '@kit.ArkTS';
import { AppConfig } from './Config';
import { SseParser, SseEvent } from './SseParser';

// 后端统一响应结构
export interface ApiResult<T> {
  code: number;
  message: string;
  data: T | null;
}

// 业务或网络错误
export class ApiError extends Error {
  code: number;

  constructor(code: number, message: string) {
    super(message);
    this.name = 'ApiError';
    this.code = code;
  }
}

// 流式对话回调
export interface SseHandlers {
  // 收到模型增量文本
  onMessage: (chunk: string) => void;
  // 收到错误提示（后端 error 事件、HTTP 异常或网络失败）
  onError: (message: string) => void;
  // 流结束（正常结束或发生错误后都会回调一次）
  onComplete: () => void;
  // 收到本次命中的 RAG 知识库章节（可选）
  onSources?: (sources: string[]) => void;
  // 收到模型调用的工具名称与中文名（可选）
  onTool?: (toolName: string, toolLabel: string) => void;
}

// 流式请求任务，可用于主动停止生成
export class StreamTask {
  private cancelled: boolean = false;
  private cancelHandler: (() => void) | null = null;

  setCancelHandler(handler: () => void): void {
    this.cancelHandler = handler;
  }

  isCancelled(): boolean {
    return this.cancelled;
  }

  cancel(): void {
    if (this.cancelled) {
      return;
    }
    this.cancelled = true;
    if (this.cancelHandler !== null) {
      this.cancelHandler();
    }
  }
}

// 通用 HTTP 请求封装：统一拼接地址、序列化参数、解析 Result 并抛出错误
export class HttpClient {
  static get<T>(path: string, params?: Record<string, string>): Promise<T> {
    return HttpClient.request<T>(http.RequestMethod.GET, path, params, undefined);
  }

  static post<T>(path: string, body?: Object, params?: Record<string, string>): Promise<T> {
    return HttpClient.request<T>(http.RequestMethod.POST, path, params, body);
  }

  static put<T>(path: string, body?: Object, params?: Record<string, string>): Promise<T> {
    return HttpClient.request<T>(http.RequestMethod.PUT, path, params, body);
  }

  static del<T>(path: string, params?: Record<string, string>): Promise<T> {
    return HttpClient.request<T>(http.RequestMethod.DELETE, path, params, undefined);
  }

  private static buildUrl(path: string, params?: Record<string, string>): string {
    let url: string = path;
    if (!path.startsWith('http://') && !path.startsWith('https://')) {
      const suffix: string = path.startsWith('/') ? path : '/' + path;
      url = AppConfig.BASE_URL + suffix;
    }
    if (params !== undefined) {
      const keys: string[] = Object.keys(params);
      if (keys.length > 0) {
        const query: string = keys
          .map((key: string) => encodeURIComponent(key) + '=' + encodeURIComponent(params[key]))
          .join('&');
        url += (url.includes('?') ? '&' : '?') + query;
      }
    }
    return url;
  }

  private static async request<T>(method: http.RequestMethod, path: string,
    params?: Record<string, string>, body?: Object): Promise<T> {
    const url: string = HttpClient.buildUrl(path, params);
    const request: http.HttpRequest = http.createHttp();
    try {
      const options: http.HttpRequestOptions = {
        method: method,
        header: {
          'Content-Type': 'application/json'
        },
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: AppConfig.CONNECT_TIMEOUT,
        readTimeout: AppConfig.READ_TIMEOUT
      };
      if (body !== undefined) {
        options.extraData = JSON.stringify(body);
      }

      const response: http.HttpResponse = await request.request(url, options);
      if (response.responseCode < 200 || response.responseCode >= 300) {
        throw new ApiError(response.responseCode, '请求失败（HTTP ' + response.responseCode + '）');
      }

      const raw: string = response.result as string;
      let result: ApiResult<T>;
      try {
        result = JSON.parse(raw) as ApiResult<T>;
      } catch (parseErr) {
        throw new ApiError(-1, '响应数据格式错误');
      }

      if (result.code !== AppConfig.SUCCESS_CODE) {
        const message: string = result.message !== undefined && result.message !== null ? result.message : '';
        throw new ApiError(result.code, message.length > 0 ? message : '请求失败');
      }
      return result.data as T;
    } catch (err) {
      if (err instanceof ApiError) {
        throw err;
      }
      const be: BusinessError = err as BusinessError;
      const detail: string = be.message !== undefined ? be.message : '';
      throw new ApiError(-1, '网络连接失败，请检查后端服务是否已启动' + (detail.length > 0 ? '：' + detail : ''));
    } finally {
      request.destroy();
    }
  }

  /**
   * POST 流式请求：使用 requestInStream 接收分片，按 SSE 协议解析后回调
   * 后端事件：sources（知识库来源）、tool（工具调用）、message（增量文本）、error（错误提示）、done（结束标记）
   */
  static streamPost(path: string, body: Object, handlers: SseHandlers): StreamTask {
    const url: string = HttpClient.buildUrl(path);
    const request: http.HttpRequest = http.createHttp();
    const task: StreamTask = new StreamTask();
    const decoder: util.TextDecoder = util.TextDecoder.create('utf-8', { ignoreBOM: true });

    let finished: boolean = false;
    let streamEnded: boolean = false;
    let statusResolved: boolean = false;
    let statusCode: number = 0;

    const finishSuccess = (): void => {
      if (finished || task.isCancelled()) {
        return;
      }
      finished = true;
      request.destroy();
      handlers.onComplete();
    };

    const finishError = (message: string): void => {
      if (finished || task.isCancelled()) {
        return;
      }
      finished = true;
      request.destroy();
      handlers.onError(message);
      handlers.onComplete();
    };

    const tryFinishSuccess = (): void => {
      if (statusResolved && streamEnded && statusCode >= 200 && statusCode < 300) {
        finishSuccess();
      }
    };

    const parser: SseParser = new SseParser((event: SseEvent) => {
      if (finished || task.isCancelled()) {
        return;
      }
      if (event.event === 'message') {
        handlers.onMessage(event.data);
      } else if (event.event === 'error') {
        handlers.onError(event.data);
      } else if (event.event === 'sources') {
        if (handlers.onSources !== undefined) {
          const items: string[] = event.data.split('|').filter((item: string) => item.length > 0);
          handlers.onSources(items);
        }
      } else if (event.event === 'tool') {
        const parts: string[] = event.data.split('|');
        const toolName: string = parts.length > 0 ? parts[0] : '';
        const toolLabel: string = parts.length > 1 ? parts[1] : toolName;
        if (handlers.onTool !== undefined && toolName.length > 0) {
          handlers.onTool(toolName, toolLabel);
        }
      }
      // done 事件不单独处理，等待底层 dataEnd 后统一完成
    });

    // 主动取消时直接销毁请求，不再触发任何回调
    task.setCancelHandler(() => {
      if (finished) {
        return;
      }
      finished = true;
      request.destroy();
    });

    request.on('dataReceive', (data: ArrayBuffer) => {
      if (finished || task.isCancelled()) {
        return;
      }
      try {
        const text: string = decoder.decodeWithStream(new Uint8Array(data), { stream: true });
        if (text.length > 0) {
          parser.feed(text);
        }
      } catch (err) {
        finishError('响应数据解析失败');
      }
    });

    request.on('dataEnd', () => {
      if (finished || task.isCancelled()) {
        return;
      }
      try {
        // 刷新解码器中可能残留的半个多字节字符
        // 注意：decodeWithStream 传入空数组时返回 undefined，需判空后再取 length
        const tail: string | undefined = decoder.decodeWithStream(new Uint8Array(0), { stream: false });
        if (tail !== undefined && tail.length > 0) {
          parser.feed(tail);
        }
        parser.flush();
      } catch (err) {
        finishError('响应数据解析失败');
        return;
      }
      streamEnded = true;
      tryFinishSuccess();
    });

    const options: http.HttpRequestOptions = {
      method: http.RequestMethod.POST,
      header: {
        'Content-Type': 'application/json',
        'Accept': 'text/event-stream'
      },
      extraData: JSON.stringify(body),
      connectTimeout: AppConfig.CONNECT_TIMEOUT,
      readTimeout: AppConfig.STREAM_READ_TIMEOUT
    };

    request.requestInStream(url, options).then((code: number) => {
      statusCode = code;
      statusResolved = true;
      if (code < 200 || code >= 300) {
        finishError('请求失败（HTTP ' + code + '）');
      } else {
        tryFinishSuccess();
      }
    }).catch((err: BusinessError) => {
      const detail: string = err.message !== undefined ? err.message : '';
      finishError('网络连接失败，请检查后端服务是否已启动' + (detail.length > 0 ? '：' + detail : ''));
    });

    return task;
  }
}
