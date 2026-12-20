package com.seecen.backend_server.controller;

import com.seecen.backend_server.dto.ChatRequest;
import com.seecen.backend_server.result.Result;
import com.seecen.backend_server.service.AiChatService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.web.servlet.mvc.method.annotation.SseEmitter;
import reactor.core.Disposable;

import java.io.IOException;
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

    /**
     * 非流式对话接口：请求体 {"message":"你好"}，一次性返回完整回答
     */
    @PostMapping("/chat")
    public Result<String> chat(@RequestBody ChatRequest request) {
        String message = request.getMessage() == null ? "" : request.getMessage().trim();
        if (message.isEmpty()) {
            return Result.error("请输入问题");
        }
        try {
            String answer = aiChatService.chat(message);
            return Result.success("回答成功", answer);
        } catch (Exception e) {
            log.error("调用 DeepSeek 失败", e);
            return Result.error("AI 服务调用失败：" + e.getMessage());
        }
    }

    /**
     * 流式对话接口（SSE）：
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

        Disposable subscription = aiChatService.stream(message).subscribe(
                chunk -> {
                    if (!sendEvent(emitter, subscriptionRef, "message", chunk)) {
                        emitter.complete();
                    }
                },
                error -> {
                    log.error("DeepSeek 流式调用失败", error);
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
