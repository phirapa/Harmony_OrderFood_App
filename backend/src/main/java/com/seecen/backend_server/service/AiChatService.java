package com.seecen.backend_server.service;

import org.springframework.ai.chat.client.ChatClient;
import org.springframework.stereotype.Service;
import reactor.core.publisher.Flux;

/**
 * AI 对话服务：统一通过 Spring AI 的 ChatClient 调用 DeepSeek
 */
@Service
public class AiChatService {

    private final ChatClient chatClient;

    public AiChatService(ChatClient.Builder builder) {
        this.chatClient = builder
                .defaultSystem("你是校园美食外卖 App 的智能助手，请用简洁、友好的中文回答用户问题。")
                .build();
    }

    /**
     * 非流式对话：等待模型完整回复后一次性返回
     */
    public String chat(String message) {
        String content = chatClient.prompt()
                .user(message)
                .call()
                .content();
        return content == null ? "" : content;
    }

    /**
     * 流式对话：模型每生成一段内容就通过 Flux 推送一次
     */
    public Flux<String> stream(String message) {
        return chatClient.prompt()
                .user(message)
                .stream()
                .content();
    }
}
