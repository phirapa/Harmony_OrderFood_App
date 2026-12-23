package com.seecen.backend_server.controller;

import com.seecen.backend_server.dto.ChatRequest;
import com.seecen.backend_server.result.Result;
import com.seecen.backend_server.service.AiChatService;
import com.seecen.backend_server.service.RagService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.web.servlet.mvc.method.annotation.SseEmitter;
import reactor.core.Disposable;

import java.io.IOException;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicReference;

@RestController
@CrossOrigin
@RequestMapping("/ai")
public class AiController {

    private static final Logger log = LoggerFactory.getLogger(AiController.class);

    // 流式响应最长持续时间：2 分钟
    private static final long STREAM_TIMEOUT_MS = 120_000L;

    @Autowired
    private AiChatService aiChatService;

    @Autowired
    private RagService ragService;

    /**
     * 非流式对话接口：请求体 {"message":"你好","sessionId":"可选"}，一次性返回完整回答
     */
    @PostMapping("/chat")
    public Result<String> chat(@RequestBody ChatRequest request) {
        String message = request.getMessage() == null ? "" : request.getMessage().trim();
        if (message.isEmpty()) {
            return Result.error("请输入问题");
        }
        try {
            String answer = aiChatService.chat(request.getSessionId(), message);
            return Result.success("回答成功", answer);
        } catch (Exception e) {
            log.error("调用对话模型失败", e);
            return Result.error("AI 服务调用失败：" + e.getMessage());
        }
    }

    /**
     * 流式对话接口（SSE）：
     * event: sources  -> data 为命中的知识库章节名，多个用 | 分隔
     * event: tool     -> data 为 工具名|工具中文名
     * event: message  -> data 为模型增量文本
     * event: done     -> data 为 [DONE]，表示流结束
     * event: error    -> data 为错误提示
     */
    @PostMapping(value = "/chat/stream", produces = MediaType.TEXT_EVENT_STREAM_VALUE)
    public SseEmitter chatStream(@RequestBody ChatRequest request) {
        String message = request.getMessage() == null ? "" : request.getMessage().trim();
        if (message.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "请输入问题");
        }

        SseEmitter emitter = new SseEmitter(STREAM_TIMEOUT_MS);
        AtomicReference<Disposable> subscriptionRef = new AtomicReference<>();

        // 客户端断开、超时或出错时取消上游 DeepSeek 流，避免继续消耗资源
        emitter.onCompletion(() -> disposeSubscription(subscriptionRef));
        emitter.onTimeout(() -> {
            disposeSubscription(subscriptionRef);
            emitter.complete();
        });
        emitter.onError(error -> disposeSubscription(subscriptionRef));

        AiChatService.PreparedChat prepared = aiChatService.prepare(message);

        // 先推送本次命中的知识库来源章节
        Set<String> sourceSections = new LinkedHashSet<>();
        for (RagService.RagHit hit : prepared.sources()) {
            if (hit.section() != null && !hit.section().isBlank()) {
                sourceSections.add(hit.section());
            }
        }
        if (!sourceSections.isEmpty()) {
            sendEvent(emitter, subscriptionRef, "sources", String.join("|", sourceSections));
        }

        // 同一次对话中同一个工具只提示一次
        Set<String> notifiedTools = ConcurrentHashMap.newKeySet();
        Disposable subscription = aiChatService.stream(prepared, request.getSessionId(), message, toolName -> {
            if (notifiedTools.add(toolName)) {
                sendEvent(emitter, subscriptionRef, "tool",
                        toolName + "|" + AiChatService.toolLabel(toolName));
            }
        }).subscribe(
                chunk -> {
                    if (!sendEvent(emitter, subscriptionRef, "message", chunk)) {
                        emitter.complete();
                    }
                },
                error -> {
                    log.error("流式调用失败", error);
                    sendEvent(emitter, subscriptionRef, "error", "AI 服务调用失败：" + error.getMessage());
                    emitter.complete();
                },
                () -> {
                    sendEvent(emitter, subscriptionRef, "done", "[DONE]");
                    emitter.complete();
                }
        );
        subscriptionRef.set(subscription);
        return emitter;
    }

    /**
     * RAG 检索测试接口：查看与查询最相关的知识片段
     */
    @GetMapping("/rag/search")
    public Result<List<RagService.RagHit>> ragSearch(@RequestParam String query) {
        if (query == null || query.trim().isEmpty()) {
            return Result.error("请输入查询内容");
        }
        try {
            return Result.success("检索成功", ragService.search(query.trim()));
        } catch (Exception e) {
            log.error("RAG 检索失败", e);
            return Result.error("RAG 检索失败：" + e.getMessage());
        }
    }

    /**
     * RAG 重新索引接口：重建知识库向量并写入本地缓存
     */
    @PostMapping("/rag/reindex")
    public Result<Integer> ragReindex() {
        try {
            int count = ragService.reindex();
            return Result.success("重建索引成功", count);
        } catch (Exception e) {
            log.error("RAG 重建索引失败", e);
            return Result.error("RAG 重建索引失败：" + e.getMessage());
        }
    }

    private boolean sendEvent(SseEmitter emitter, AtomicReference<Disposable> subscriptionRef,
                              String eventName, String data) {
        try {
            emitter.send(SseEmitter.event()
                    .name(eventName)
                    .data(data, MediaType.TEXT_PLAIN));
            return true;
        } catch (IOException | IllegalStateException e) {
            // 客户端已断开或 emitter 已结束
            disposeSubscription(subscriptionRef);
            return false;
        }
    }

    private void disposeSubscription(AtomicReference<Disposable> subscriptionRef) {
        Disposable subscription = subscriptionRef.get();
        if (subscription != null && !subscription.isDisposed()) {
            subscription.dispose();
        }
    }
}
