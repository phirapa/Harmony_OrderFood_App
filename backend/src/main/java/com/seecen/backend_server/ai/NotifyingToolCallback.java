package com.seecen.backend_server.ai;

import org.springframework.ai.chat.model.ToolContext;
import org.springframework.ai.tool.ToolCallback;
import org.springframework.ai.tool.definition.ToolDefinition;
import org.springframework.ai.tool.metadata.ToolMetadata;

import java.util.function.Consumer;

/**
 * 工具回调包装器：在工具真正被模型调用时，通过 ToolContext 中的回调通知调用方，
 * 用于向前端 SSE 推送「已调用工具」事件；MCP Server 直接调用时没有该回调，原样透传。
 */
public class NotifyingToolCallback implements ToolCallback {

    public static final String TOOL_EVENT_SINK_KEY = "toolEventSink";

    private final ToolCallback delegate;

    public NotifyingToolCallback(ToolCallback delegate) {
        this.delegate = delegate;
    }

    @Override
    public ToolDefinition getToolDefinition() {
        return delegate.getToolDefinition();
    }

    @Override
    public ToolMetadata getToolMetadata() {
        return delegate.getToolMetadata();
    }

    @Override
    public String call(String toolInput) {
        return delegate.call(toolInput);
    }

    @Override
    @SuppressWarnings("unchecked")
    public String call(String toolInput, ToolContext toolContext) {
        if (toolContext != null && toolContext.getContext() != null) {
            Object sink = toolContext.getContext().get(TOOL_EVENT_SINK_KEY);
            if (sink instanceof Consumer<?>) {
                ((Consumer<String>) sink).accept(delegate.getToolDefinition().name());
            }
        }
        return delegate.call(toolInput, toolContext);
    }
}
