package com.seecen.backend_server.config;

import org.springframework.ai.chat.memory.ChatMemory;
import org.springframework.ai.chat.memory.InMemoryChatMemoryRepository;
import org.springframework.ai.chat.memory.MessageWindowChatMemory;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/**
 * AI 对话记忆配置：
 * 使用内存仓库按 sessionId 保存最近 20 条消息，实现短期多轮上下文记忆。
 */
@Configuration
public class AiMemoryConfig {

    private static final int MAX_HISTORY_MESSAGES = 20;

    @Bean
    public ChatMemory chatMemory() {
        return MessageWindowChatMemory.builder()
                .chatMemoryRepository(new InMemoryChatMemoryRepository())
                .maxMessages(MAX_HISTORY_MESSAGES)
                .build();
    }
}
