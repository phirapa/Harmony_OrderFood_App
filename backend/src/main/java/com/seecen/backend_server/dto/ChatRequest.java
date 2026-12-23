package com.seecen.backend_server.dto;

import lombok.Data;

/**
 * AI 对话请求参数
 */
@Data
public class ChatRequest {

    // 用户发送的问题内容
    private String message;

    // 会话 ID，用于区分不同对话上下文；不传时使用默认会话
    private String sessionId;
}
