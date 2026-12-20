package com.seecen.backend_server.service;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.ai.document.Document;
import org.springframework.ai.embedding.EmbeddingModel;
import org.springframework.ai.vectorstore.SearchRequest;
import org.springframework.ai.vectorstore.SimpleVectorStore;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.Resource;
import org.springframework.core.io.ResourceLoader;
import org.springframework.stereotype.Service;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.atomic.AtomicBoolean;

/**
 * RAG 知识库服务：加载校园美食知识文档，调用千问 Embedding 模型生成向量，
 * 存入 SimpleVectorStore，并在回答前按语义检索相关片段。
 */
@Service
public class RagService {

    private static final Logger log = LoggerFactory.getLogger(RagService.class);

    private static final String KNOWLEDGE_RESOURCE = "classpath:rag/campus-food-kb.md";

    private final EmbeddingModel embeddingModel;
    private final ResourceLoader resourceLoader;
    private volatile SimpleVectorStore vectorStore;
    private final AtomicBoolean indexed = new AtomicBoolean(false);
    private final Object indexLock = new Object();

    @Value("${ai.rag.enabled:true}")
    private boolean enabled;

    @Value("${ai.rag.top-k:4}")
    private int topK;

    @Value("${ai.rag.similarity-threshold:0.2}")
    private double similarityThreshold;

    @Value("${ai.rag.store-path:./data/rag-vector-store.json}")
    private String storePath;

    public RagService(EmbeddingModel embeddingModel, ResourceLoader resourceLoader) {
        this.embeddingModel = embeddingModel;
        this.resourceLoader = resourceLoader;
        this.vectorStore = SimpleVectorStore.builder(embeddingModel).build();
    }

    public boolean isEnabled() {
        return enabled;
    }

    /**
     * 检索与问题最相关的知识片段
     */
    public List<RagHit> search(String query) {
        if (!enabled || query == null || query.isBlank()) {
            return List.of();
        }
        ensureIndexed();
        List<Document> documents = vectorStore.similaritySearch(SearchRequest.builder()
                .query(query)
                .topK(topK)
                .similarityThreshold(similarityThreshold)
                .build());
        List<RagHit> hits = new ArrayList<>();
        for (Document document : documents) {
            Map<String, Object> metadata = document.getMetadata();
            String source = String.valueOf(metadata.getOrDefault("source", "campus-food-kb.md"));
            String section = String.valueOf(metadata.getOrDefault("section", ""));
            hits.add(new RagHit(source, section, document.getText(), document.getScore()));
        }
        return hits;
    }

    /**
     * 安全检索：检索失败时降级为空列表，不影响正常对话
     */
    public List<RagHit> retrieveHits(String query) {
        try {
            return search(query);
        } catch (Exception e) {
            log.warn("RAG 检索失败，将不使用知识库上下文：{}", e.getMessage());
            return List.of();
        }
    }

    /**
     * 将检索结果拼成可放入提示词的上下文
     */
    public String formatContext(List<RagHit> hits) {
        if (hits == null || hits.isEmpty()) {
            return "";
        }
        StringBuilder sb = new StringBuilder();
        for (RagHit hit : hits) {
            sb.append("【知识片段：").append(hit.section()).append("】\n")
                    .append(hit.content()).append("\n\n");
        }
        return sb.toString().trim();
    }

    /**
     * 将检索结果拼成可放入提示词的上下文；检索失败时降级为空上下文，不影响正常对话
     */
    public String retrieveContext(String query) {
        return formatContext(retrieveHits(query));
    }

    /**
     * 重新构建向量索引并保存到本地文件
     */
    public int reindex() {
        if (!enabled) {
            throw new IllegalStateException("RAG 未启用");
        }
        synchronized (indexLock) {
            vectorStore = SimpleVectorStore.builder(embeddingModel).build();
            indexed.set(false);
            int count = ingestKnowledge();
            indexed.set(true);
            return count;
        }
    }

    /**
     * 第一次检索时懒加载索引：优先读取本地缓存 JSON，没有缓存再调用 Embedding 接口构建
     */
    private void ensureIndexed() {
        if (indexed.get()) {
            return;
        }
        synchronized (indexLock) {
            if (indexed.get()) {
                return;
            }
            File storeFile = new File(storePath);
            if (storeFile.exists() && storeFile.length() > 0) {
                try {
                    vectorStore.load(storeFile);
                    indexed.set(true);
                    log.info("RAG 索引已从本地加载：{}", storeFile.getAbsolutePath());
                    return;
                } catch (Exception e) {
                    log.warn("RAG 本地索引加载失败，将重新构建：{}", e.getMessage());
                    vectorStore = SimpleVectorStore.builder(embeddingModel).build();
                }
            }
            try {
                int count = ingestKnowledge();
                indexed.set(true);
                log.info("RAG 索引构建完成，共 {} 个知识片段", count);
            } catch (RuntimeException e) {
                // 构建中途失败时清空残留向量，下一次请求重新构建，避免重复数据
                vectorStore = SimpleVectorStore.builder(embeddingModel).build();
                indexed.set(false);
                throw e;
            }
        }
    }

    private int ingestKnowledge() {
        Resource resource = resourceLoader.getResource(KNOWLEDGE_RESOURCE);
        if (!resource.exists()) {
            throw new IllegalStateException("找不到 RAG 知识文档：" + KNOWLEDGE_RESOURCE);
        }
        String content;
        try (InputStream in = resource.getInputStream()) {
            content = new String(in.readAllBytes(), StandardCharsets.UTF_8);
        } catch (IOException e) {
            throw new UncheckedIOException("读取 RAG 知识文档失败", e);
        }
        List<Document> documents = splitSections(content);
        vectorStore.add(documents);
        saveStore();
        return documents.size();
    }

    private List<Document> splitSections(String content) {
        List<Document> documents = new ArrayList<>();
        String[] sections = content.trim().split("(?m)^##\\s+");
        for (String section : sections) {
            String trimmed = section.trim();
            if (trimmed.isEmpty()) {
                continue;
            }
            int newlineIndex = trimmed.indexOf('\n');
            String title = newlineIndex > 0 ? trimmed.substring(0, newlineIndex).trim() : trimmed;
            Map<String, Object> metadata = new HashMap<>();
            metadata.put("source", "campus-food-kb.md");
            metadata.put("section", title);
            documents.add(new Document("## " + trimmed, metadata));
        }
        return documents;
    }

    private void saveStore() {
        try {
            File storeFile = new File(storePath);
            File parent = storeFile.getParentFile();
            if (parent != null && !parent.exists() && !parent.mkdirs()) {
                throw new IOException("无法创建向量缓存目录：" + parent.getAbsolutePath());
            }
            vectorStore.save(storeFile);
        } catch (Exception e) {
            // 缓存失败不影响当前内存中的索引使用
            log.warn("保存 RAG 向量缓存失败：{}", e.getMessage());
        }
    }

    public record RagHit(String source, String section, String content, Double score) {
    }
}
