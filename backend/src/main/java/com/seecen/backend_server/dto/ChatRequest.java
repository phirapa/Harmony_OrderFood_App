package com.seecen.backend_server.dto;

import lombok.Data;

/**
 * AI 对话请求参数
 */
@Data
public class ChatRequest {

    // 用户发送的问题内容
    private String message;
}
