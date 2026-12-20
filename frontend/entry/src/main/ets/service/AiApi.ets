import { HttpClient, SseHandlers, StreamTask } from '../common/HttpClient';

// 对话请求体
interface ChatPayload {
  message: string;
}

// AI 对话接口封装
export class AiApi {
  // 非流式对话
  static chat(message: string): Promise<string> {
    const payload: ChatPayload = { message: message };
    return HttpClient.post<string>('/ai/chat', payload);
  }

  // 流式对话（SSE）
  static streamChat(message: string, handlers: SseHandlers): StreamTask {
    const payload: ChatPayload = { message: message };
    return HttpClient.streamPost('/ai/chat/stream', payload, handlers);
  }
}
