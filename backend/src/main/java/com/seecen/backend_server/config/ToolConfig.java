package com.seecen.backend_server.config;

import com.seecen.backend_server.ai.FoodTools;
import com.seecen.backend_server.ai.NotifyingToolCallback;
import org.springframework.ai.tool.ToolCallback;
import org.springframework.ai.tool.ToolCallbackProvider;
import org.springframework.ai.tool.method.MethodToolCallbackProvider;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.util.Arrays;

/**
 * 将 @Tool 方法注册为 ToolCallbackProvider：
 * 1. 供 ChatClient 进行 Function Calling；
 * 2. 供 Spring AI MCP Server 自动发现并对外暴露为 MCP 工具。
 * 每个回调再包一层 NotifyingToolCallback，用于向前端推送工具调用事件。
 */
@Configuration
public class ToolConfig {

    @Bean
    public ToolCallbackProvider foodToolCallbacks(FoodTools foodTools) {
        ToolCallbackProvider baseProvider = MethodToolCallbackProvider.builder()
                .toolObjects(foodTools)
                .build();
        ToolCallback[] callbacks = Arrays.stream(baseProvider.getToolCallbacks())
                .map(NotifyingToolCallback::new)
                .toArray(ToolCallback[]::new);
        return ToolCallbackProvider.from(callbacks);
    }
}
