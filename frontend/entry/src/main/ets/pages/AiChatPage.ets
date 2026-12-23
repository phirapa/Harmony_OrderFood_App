import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { StatusBar } from '../components/StatusBar';
import { Icons } from '../common/Icons';
import { C } from '../common/Theme';
import { StreamTask } from '../common/HttpClient';
import { AiApi } from '../service/AiApi';
import { ChatSessionStore } from '../model/ChatSessionStore';
import { sessionStore } from '../model/SessionStore';

@ObservedV2
class ChatMessage {
  id: number;
  @Trace role: string;
  @Trace content: string;
  @Trace streaming: boolean;
  @Trace isError: boolean;
  @Trace sources: string[] = [];
  @Trace tools: string[] = [];

  constructor(id: number, role: string, content: string, streaming: boolean, isError: boolean) {
    this.id = id;
    this.role = role;
    this.content = content;
    this.streaming = streaming;
    this.isError = isError;
  }
}

const SUGGESTIONS: string[] = [
  '今天吃什么？',
  '有哪些满减优惠？',
  '推荐一份 20 元以内的午餐'
];

// 打字机输出节奏：每 25ms 输出 1 个字符，接近 DeepSeek / 豆包的平滑书写效果
const TYPE_TICK_MS: number = 25;
const TYPE_CHARS_PER_TICK: number = 1;

@Entry
@ComponentV2
struct AiChatPage {
  @Local messages: ChatMessage[] = [
    new ChatMessage(1, 'assistant', '你好，我是校园美食 AI 助手。不知道吃什么、想了解满减优惠或配送规则，都可以问我。', false, false)
  ];
  @Local inputText: string = '';
  @Local streaming: boolean = false;
  private nextId: number = 2;
  private scroller: Scroller = new Scroller();
  private streamTask: StreamTask | null = null;
  private activeAssistant: ChatMessage | null = null;
  private sessionId: string = '';
  private sessionPromise: Promise<string> | null = null;
  // 流式文本缓冲与打字机定时器
  private pendingText: string = '';
  private pendingError: string = '';
  private streamEnded: boolean = false;
  private pumpTimer: number = -1;

  aboutToAppear(): void {
    Icons.registerFont(this.getUIContext());
    this.ensureSessionId();
  }

  // 读取本地保存的会话 ID，没有则生成并写入 Preferences
  private ensureSessionId(): Promise<string> {
    if (this.sessionId.length > 0) {
      return Promise.resolve(this.sessionId);
    }
    if (this.sessionPromise === null) {
      this.sessionPromise = this.loadSessionId();
    }
    return this.sessionPromise;
  }

  private async loadSessionId(): Promise<string> {
    const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
    const owner: string = sessionStore.user !== null ? sessionStore.user.phone : '';
    const id: string = await ChatSessionStore.loadOrCreate(context, owner);
    this.sessionId = id;
    return id;
  }

  aboutToDisappear(): void {
    if (this.streamTask !== null) {
      this.streamTask.cancel();
      this.streamTask = null;
    }
    this.stopPump();
  }

  // 启动打字机定时器，把缓冲文本逐字输出
  private startPump(): void {
    if (this.pumpTimer !== -1) {
      return;
    }
    this.pumpTimer = setInterval(() => {
      this.pumpTick();
    }, TYPE_TICK_MS);
  }

  private stopPump(): void {
    if (this.pumpTimer !== -1) {
      clearInterval(this.pumpTimer);
      this.pumpTimer = -1;
    }
  }

  private pumpTick(): void {
    const msg: ChatMessage | null = this.activeAssistant;
    if (msg === null) {
      this.stopPump();
      return;
    }
    if (this.pendingText.length > 0) {
      const cut: number = Math.min(TYPE_CHARS_PER_TICK, this.pendingText.length);
      msg.content += this.pendingText.substring(0, cut);
      this.pendingText = this.pendingText.substring(cut);
      this.scrollToBottom();
    }
    // 流已结束且缓冲全部输出完毕后，统一收尾
    if (this.pendingText.length === 0 && this.streamEnded) {
      this.stopPump();
      this.finalizeActive();
    }
  }

  // 完成当前回复：补上错误提示、结束光标状态并复位
  private finalizeActive(): void {
    const msg: ChatMessage | null = this.activeAssistant;
    if (msg === null) {
      return;
    }
    if (this.pendingError.length > 0) {
      if (msg.content.length > 0) {
        msg.content += '\n\n' + this.pendingError;
      } else {
        msg.content = this.pendingError;
      }
      msg.isError = true;
    }
    msg.streaming = false;
    if (msg.content.length === 0 && !msg.isError) {
      msg.content = '未收到回复，请稍后重试';
    }
    this.activeAssistant = null;
    this.streamTask = null;
    this.streaming = false;
    this.pendingText = '';
    this.pendingError = '';
    this.streamEnded = false;
    this.scrollToBottom();
  }

  private goBack(): void {
    router.back();
  }

  private scrollToBottom(): void {
    setTimeout(() => {
      this.scroller.scrollEdge(Edge.Bottom);
    }, 60);
  }

  private sendSuggestion(text: string): void {
    if (this.streaming) {
      return;
    }
    this.inputText = text;
    this.sendMessage();
  }

  private stopStreaming(): void {
    if (this.streamTask !== null) {
      this.streamTask.cancel();
      this.streamTask = null;
    }
    this.stopPump();
    if (this.activeAssistant !== null) {
      this.activeAssistant.streaming = false;
      if (this.activeAssistant.content.length === 0) {
        this.activeAssistant.content = '已停止生成';
      }
      this.activeAssistant = null;
    }
    this.pendingText = '';
    this.pendingError = '';
    this.streamEnded = false;
    this.streaming = false;
    this.scrollToBottom();
  }

  private async sendMessage(): Promise<void> {
    const text: string = this.inputText.trim();
    if (text.length === 0 || this.streaming) {
      return;
    }

    const sessionId: string = await this.ensureSessionId();
    if (this.streaming) {
      return;
    }

    this.inputText = '';
    const userMsg: ChatMessage = new ChatMessage(this.nextId++, 'user', text, false, false);
    const assistantMsg: ChatMessage = new ChatMessage(this.nextId++, 'assistant', '', true, false);
    this.messages.push(userMsg);
    this.messages.push(assistantMsg);
    this.streaming = true;
    this.activeAssistant = assistantMsg;
    this.scrollToBottom();

    this.streamTask = AiApi.streamChat(sessionId, text, {
      onSources: (sources: string[]) => {
        for (let i = 0; i < sources.length; i++) {
          const section: string = sources[i];
          if (section.length > 0 && assistantMsg.sources.indexOf(section) === -1) {
            assistantMsg.sources.push(section);
          }
        }
        this.scrollToBottom();
      },
      onTool: (toolName: string, toolLabel: string) => {
        if (toolName.length > 0 && assistantMsg.tools.indexOf(toolLabel) === -1) {
          assistantMsg.tools.push(toolLabel);
        }
        this.scrollToBottom();
      },
      onMessage: (chunk: string) => {
        // 收到增量文本先放入缓冲，由打字机定时器平滑输出
        this.pendingText += chunk;
        this.startPump();
      },
      onError: (message: string) => {
        // 错误提示同样等缓冲文本输出完后再追加到结尾
        this.pendingError = message;
        this.startPump();
      },
      onComplete: () => {
        // 流结束标记置位，待缓冲文本逐字输出完毕后统一收尾
        this.streamEnded = true;
        this.startPump();
      }
    });
  }

  build() {
    Column() {
      // 顶部状态栏 + 导航栏
      Column() {
        StatusBar({ light: false })

        Row() {
          Row() {
            Text(Icons.arrowLeft)
              .fontFamily('remixicon')
              .fontSize(20)
              .fontColor(C.textDark)
          }
          .width(36)
          .height(36)
          .borderRadius(18)
          .backgroundColor(C.white)
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.goBack();
          })

          Column() {
            Text('AI 美食助手')
              .fontSize(17)
              .fontWeight(FontWeight.Bold)
              .fontColor(C.textDark)
              .lineHeight(22)
            Text('DeepSeek · RAG · MCP · 会话记忆')
              .fontSize(10)
              .fontColor(C.textGray)
              .lineHeight(14)
              .margin({ top: 2 })
          }
          .layoutWeight(1)
          .margin({ left: 12 })
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .height(44)
        .padding({ left: 16, right: 16 })
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')
      .backgroundColor(C.white)
      .padding({ bottom: 8 })

      // 聊天消息列表
      Scroll(this.scroller) {
        Column({ space: 14 }) {
          ForEach(this.messages, (msg: ChatMessage) => {
            Row() {
              if (msg.role === 'assistant') {
                Row() {
                  Text(Icons.chatSmile)
                    .fontFamily('remixicon')
                    .fontSize(16)
                    .fontColor(C.primary)
                }
                .width(30)
                .height(30)
                .borderRadius(15)
                .backgroundColor('#FFF0E6')
                .justifyContent(FlexAlign.Center)
                .margin({ right: 8 })
              }

              Column() {
                if (msg.content.length > 0) {
                  Text(msg.content + (msg.streaming ? ' ▍' : ''))
                    .fontSize(14)
                    .lineHeight(22)
                    .fontColor(msg.role === 'user' ? C.white : (msg.isError ? C.danger : C.textDark))
                } else if (msg.streaming) {
                  Text('正在思考...')
                    .fontSize(14)
                    .lineHeight(22)
                    .fontColor(C.textGray)
                }

                // 工具调用与知识库来源展示
                if (msg.role === 'assistant' && (msg.tools.length > 0 || msg.sources.length > 0)) {
                  Column({ space: 6 }) {
                    if (msg.tools.length > 0) {
                      Row() {
                        Text('工具')
                          .fontSize(10)
                          .fontColor(C.primary)
                          .backgroundColor('#FFF0E6')
                          .borderRadius(6)
                          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                        Text(msg.tools.join(' · '))
                          .fontSize(11)
                          .fontColor(C.textGray)
                          .margin({ left: 6 })
                          .layoutWeight(1)
                      }
                      .width('100%')
                      .alignItems(VerticalAlign.Center)
                    }

                    if (msg.sources.length > 0) {
                      Column({ space: 4 }) {
                        Text('参考知识库')
                          .fontSize(10)
                          .fontColor('#3B82F6')
                          .alignSelf(ItemAlign.Start)
                        Flex({ wrap: FlexWrap.Wrap }) {
                          ForEach(msg.sources, (section: string) => {
                            Text(section)
                              .fontSize(10)
                              .fontColor('#3B82F6')
                              .backgroundColor('#EAF2FF')
                              .borderRadius(6)
                              .padding({ left: 6, right: 6, top: 3, bottom: 3 })
                              .margin({ right: 6, bottom: 4 })
                          }, (section: string) => section)
                        }
                      }
                      .width('100%')
                      .alignItems(HorizontalAlign.Start)
                    }
                  }
                  .width('100%')
                  .margin({ top: 8 })
                  .padding({ top: 8 })
                  .border({ width: { top: 0.5 }, color: C.divider })
                }
              }
              .padding({ left: 12, right: 12, top: 10, bottom: 10 })
              .backgroundColor(msg.role === 'user' ? C.primary : (msg.isError ? '#FFF3F2' : C.white))
              .borderRadius(16)
              .constraintSize({ maxWidth: '78%' })
              .alignItems(HorizontalAlign.Start)
            }
            .width('100%')
            .justifyContent(msg.role === 'user' ? FlexAlign.End : FlexAlign.Start)
            .alignItems(VerticalAlign.Top)
          }, (msg: ChatMessage) => msg.id.toString())

          // 推荐问题（仅首屏显示）
          if (this.messages.length === 1 && !this.streaming) {
            Column({ space: 8 }) {
              Text('你可以这样问')
                .fontSize(11)
                .fontColor(C.textMuted)
                .lineHeight(16)
                .alignSelf(ItemAlign.Start)

              ForEach(SUGGESTIONS, (suggestion: string) => {
                Row() {
                  Text(suggestion)
                    .fontSize(13)
                    .fontColor(C.textGray4)
                    .lineHeight(18)
                  Blank()
                  Text(Icons.arrowRight)
                    .fontFamily('remixicon')
                    .fontSize(15)
                    .fontColor(C.primary)
                }
                .width('100%')
                .height(42)
                .padding({ left: 14, right: 12 })
                .backgroundColor(C.white)
                .borderRadius(12)
                .alignItems(VerticalAlign.Center)
                .onClick(() => {
                  this.sendSuggestion(suggestion);
                })
              }, (suggestion: string) => suggestion)
            }
            .width('100%')
            .margin({ left: 38 })
            .alignItems(HorizontalAlign.Start)
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16, bottom: 20 })
        .alignItems(HorizontalAlign.Start)
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)

      // 底部输入区
      Row() {
        TextInput({ text: this.inputText, placeholder: '问问 AI 美食助手...' })
          .fontSize(14)
          .fontColor(C.textDark)
          .placeholderColor(C.textMuted)
          .placeholderFont({ size: 14 })
          .caretColor(C.primary)
          .backgroundColor(C.inputBg)
          .borderRadius(22)
          .height(44)
          .padding({ left: 16, right: 16 })
          .layoutWeight(1)
          .onChange((value: string) => {
            this.inputText = value;
          })

        Row() {
          Text(this.streaming ? '停止' : '发送')
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor(C.white)
            .lineHeight(18)
        }
        .width(60)
        .height(44)
        .borderRadius(22)
        .margin({ left: 10 })
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)
        .backgroundColor(this.streaming ? C.textDark :
          (this.inputText.trim().length > 0 ? C.primary : C.chevron))
        .onClick(() => {
          if (this.streaming) {
            this.stopStreaming();
          } else {
            this.sendMessage();
          }
        })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 10, bottom: 24 })
      .backgroundColor(C.white)
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(C.bg)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
