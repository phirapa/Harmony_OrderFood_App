// 解析后的单个 SSE 事件
export interface SseEvent {
  event: string;
  data: string;
}

// SSE 流式解析器：处理跨分片拆行、多行 data、event 及注释行
export class SseParser {
  private buffer: string = '';
  private eventName: string = '';
  private dataLines: string[] = [];
  private listener: (event: SseEvent) => void;

  constructor(listener: (event: SseEvent) => void) {
    this.listener = listener;
  }

  // 输入一段已解码的文本，可能包含不完整的行，会自动缓存
  feed(chunk: string): void {
    this.buffer += chunk;
    let newlineIndex: number = this.buffer.indexOf('\n');
    while (newlineIndex !== -1) {
      let line: string = this.buffer.substring(0, newlineIndex);
      if (line.endsWith('\r')) {
        line = line.substring(0, line.length - 1);
      }
      this.buffer = this.buffer.substring(newlineIndex + 1);
      this.processLine(line);
      newlineIndex = this.buffer.indexOf('\n');
    }
  }

  // 流结束时调用：处理残余行并派发最后一个未以空行结束的事件
  flush(): void {
    if (this.buffer.length > 0) {
      let line: string = this.buffer;
      if (line.endsWith('\r')) {
        line = line.substring(0, line.length - 1);
      }
      this.buffer = '';
      this.processLine(line);
    }
    this.processLine('');
  }

  private processLine(line: string): void {
    // 空行表示一个事件结束
    if (line.length === 0) {
      this.dispatch();
      return;
    }
    // 以冒号开头的是注释行
    if (line.startsWith(':')) {
      return;
    }

    const colonIndex: number = line.indexOf(':');
    let field: string = line;
    let value: string = '';
    if (colonIndex !== -1) {
      field = line.substring(0, colonIndex);
      value = line.substring(colonIndex + 1);
      // 按 SSE 规范，冒号后最多去掉一个空格
      if (value.startsWith(' ')) {
        value = value.substring(1);
      }
    }

    if (field === 'event') {
      this.eventName = value;
    } else if (field === 'data') {
      this.dataLines.push(value);
    }
  }

  private dispatch(): void {
    if (this.dataLines.length > 0) {
      const event: string = this.eventName.length > 0 ? this.eventName : 'message';
      const data: string = this.dataLines.join('\n');
      this.listener({ event: event, data: data });
    }
    this.eventName = '';
    this.dataLines = [];
  }
}
