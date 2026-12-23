package com.seecen.backend_server.service;

import com.seecen.backend_server.ai.NotifyingToolCallback;
import org.springframework.ai.chat.client.ChatClient;
import org.springframework.ai.chat.client.advisor.MessageChatMemoryAdvisor;
import org.springframework.ai.chat.memory.ChatMemory;
import org.springframework.ai.tool.ToolCallbackProvider;
import org.springframework.stereotype.Service;
import reactor.core.publisher.Flux;

import java.util.List;
import java.util.Map;
import java.util.function.Consumer;

/**
 * AI 对话服务：通过 Spring AI 的 ChatClient 调用 DeepSeek，
 * 并结合千问 Embedding 的 RAG 知识库上下文、Function Calling 工具与按会话保存的短期记忆。
 */
@Service
public class AiChatService {

    public static final String DEFAULT_SESSION_ID = "default";

    private static final String BASE_SYSTEM_PROMPT = """
            你是校园美食外卖 App 的智能助手，请用简洁、友好的中文回答用户问题。
            当用户询问菜品、价格、店铺、满减优惠、配送时间等信息时，可以调用提供的工具查询真实数据；
            如果工具和知识库中没有相关信息，请如实说明，不要编造菜品或价格。
            """;

    private static final Map<String, String> TOOL_LABELS = Map.of(
            "search_dishes", "查询菜品",
            "recommend_dishes", "菜品推荐",
            "get_store_info", "查询店铺信息",
            "get_discount_rules", "查询优惠规则"
    );

    private final ChatClient chatClient;
    private final RagService ragService;

    public AiChatService(ChatClient.Builder builder, RagService ragService,
                         ToolCallbackProvider foodToolCallbacks, ChatMemory chatMemory) {
        this.ragService = ragService;
        this.chatClient = builder
                .defaultSystem(BASE_SYSTEM_PROMPT)
                .defaultToolCallbacks(foodToolCallbacks)
                .defaultAdvisors(MessageChatMemoryAdvisor.builder(chatMemory).build())
                .build();
    }

    /**
     * 预处理用户问题：检索 RAG 知识并构造系统提示词
     */
    public PreparedChat prepare(String message) {
        List<RagService.RagHit> hits = ragService.retrieveHits(message);
        String context = ragService.formatContext(hits);
        return new PreparedChat(buildSystemPrompt(context), hits);
    }

    public static String toolLabel(String toolName) {
        return TOOL_LABELS.getOrDefault(toolName, toolName);
    }

    /**
     * 非流式对话：等待模型完整回复后一次性返回
     */
    public String chat(String sessionId, String message) {
        PreparedChat prepared = prepare(message);
        String content = chatClient.prompt()
                .system(prepared.systemPrompt())
                .user(message)
                .advisors(advisor -> advisor.param(ChatMemory.CONVERSATION_ID, normalizeSessionId(sessionId)))
                .call()
                .content();
        return content == null ? "" : content;
    }

    /**
     * 流式对话：模型每生成一段内容就通过 Flux 推送一次
     */
    public Flux<String> stream(String sessionId, String message) {
        return stream(prepare(message), sessionId, message, null);
    }

    /**
     * 流式对话：当模型调用工具时，通过 toolNotifier 实时通知调用方
     */
    public Flux<String> stream(PreparedChat prepared, String sessionId, String message,
                               Consumer<String> toolNotifier) {
        ChatClient.ChatClientRequestSpec spec = chatClient.prompt()
                .system(prepared.systemPrompt())
                .user(message)
                .advisors(advisor -> advisor.param(ChatMemory.CONVERSATION_ID, normalizeSessionId(sessionId)));
        if (toolNotifier != null) {
            spec = spec.toolContext(Map.of(NotifyingToolCallback.TOOL_EVENT_SINK_KEY, toolNotifier));
        }
        return spec.stream().content();
    }

    private String normalizeSessionId(String sessionId) {
        if (sessionId == null || sessionId.isBlank()) {
            return DEFAULT_SESSION_ID;
        }
        return sessionId.trim();
    }

    private String buildSystemPrompt(String context) {
        if (context == null || context.isBlank()) {
            return BASE_SYSTEM_PROMPT;
        }
        return BASE_SYSTEM_PROMPT + """

                以下是从校园美食知识库中检索到的参考资料，请优先据此回答，并在回答中保持信息准确：
                --------------------
                """ + context;
    }

    public record PreparedChat(String systemPrompt, List<RagService.RagHit> sources) {
    }
}
