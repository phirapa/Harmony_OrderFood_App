# 校园美食 · HarmonyOS 点餐 App

一个基于 **HarmonyOS（ArkTS）** 的校园外卖点餐应用，配套 **Spring Boot + Spring AI** 后端。  
应用包含登录 / 注册、菜品浏览、购物车结算、个人中心，以及接入 **DeepSeek 大模型** 的流式 AI 助手（支持 **RAG 知识库检索**、**Function Calling 工具调用** 和 **MCP Server**）。

- 前端：HarmonyOS ArkTS 应用（`frontend/`）
- 后端：Spring Boot 3 + MyBatis-Plus + Spring AI（`backend/`）
- 许可证：[MIT](./LICENSE)

---

## 功能特性

### 鸿蒙端（frontend）

- **登录 / 注册**：手机号 + 密码登录与注册，登录态通过 `Preferences` 持久化，支持自动登录与退出清理
- **主页**：定位、搜索入口、美食分类、今日推荐菜品
- **分类页**：左侧分类导航 + 右侧专区横幅与菜品列表
- **购物车**：按店铺分组展示、勾选商品、数量增减、删除；自动计算「满 30 减 5」校园优惠、配送费（¥2）与预计送达时间（约 25 分钟），附带凑单推荐
- **我的**：个人信息头部、账户数据、订单 / 会员 / 功能菜单、退出登录
- **AI 助手**：SSE 流式对话，支持推荐问题、工具调用状态提示、RAG 知识库来源展示、流式打字效果与中途停止

### 后端（backend）

- **用户模块**：手机号注册、登录查询（MyBatis-Plus + MySQL）
- **AI 对话**：接入 Spring AI 1.1.8，使用 DeepSeek 作为对话模型，提供普通响应与 SSE 流式响应
- **RAG 知识库**：使用阿里云百炼（千问）Embedding 模型将 `campus-food-kb.md` 向量化，存入内存向量库 `SimpleVectorStore`，并持久化缓存到本地 JSON 文件
- **Function Calling / MCP**：将菜品查询、推荐、店铺信息、优惠规则等业务方法注册为 AI 工具，同时通过 MCP Server（Streamable HTTP，默认端点 `/mcp`）对外暴露
- **统一响应格式**：`Result<T>`，`code = 2000` 表示成功，`code = 4000` 表示失败

---

## 技术栈

| 模块 | 技术 |
| --- | --- |
| 鸿蒙前端 | HarmonyOS ArkTS / ArkUI（Stage 模型），`@ComponentV2` 状态管理，`http` 网络请求 + SSE 流式解析 |
| 后端框架 | Java 17、Spring Boot 3.5.7、Spring Web |
| 数据库 | MySQL 8 + MyBatis-Plus 3.5.7、Lombok |
| AI 能力 | Spring AI 1.1.8、DeepSeek（Chat）、阿里云百炼千问（Embedding）、`SimpleVectorStore`（RAG）、Spring AI MCP Server |
| 开发工具 | DevEco Studio、IntelliJ IDEA、Maven |

前端 SDK 配置（见 `frontend/build-profile.json5`）：

- `compatibleSdkVersion`: `6.1.1(24)`
- `targetSdkVersion`: `26.0.1`
- `modelVersion`: `26.0.1`
- 应用包名：`com.example.dev_1`

---

## 项目结构

```text
.
├── frontend/                              # HarmonyOS 鸿蒙端（ArkTS）
│   ├── AppScope/                          # 应用级配置与资源
│   ├── entry/
│   │   └── src/main/
│   │       ├── ets/
│   │       │   ├── common/                # 全局配置、主题、图标、HTTP/SSE 客户端
│   │       │   ├── components/            # 底部导航、自定义状态栏
│   │       │   ├── model/                 # 数据模型、购物车状态、登录会话持久化
│   │       │   ├── pages/                 # 登录、注册、主页容器、AI 对话页
│   │       │   ├── service/               # 用户接口、AI 接口封装
│   │       │   └── views/                 # 主页、分类、购物车、我的
│   │       └── resources/
│   │           └── base/profile/network_config.json  # 明文 HTTP 域名白名单
│   ├── build-profile.json5
│   └── oh-package.json5
├── backend/                               # Spring Boot 后端
│   ├── src/main/java/com/seecen/backend_server/
│   │   ├── ai/                            # AI 工具定义（FoodTools、工具调用通知包装）
│   │   ├── config/                        # ToolCallbackProvider 注册
│   │   ├── controller/                    # 用户接口、AI 接口
│   │   ├── dto/ entity/ mapper/ result/ service/
│   │   └── BackendServerApplication.java
│   ├── src/main/resources/
│   │   ├── application.yml                # 端口、数据库、AI、RAG 配置
│   │   └── rag/campus-food-kb.md          # RAG 校园美食知识库
│   ├── pom.xml
│   └── mvnw / mvnw.cmd                    # Maven Wrapper
├── LICENSE
└── README.md
```

---

## 快速开始

### 1. 环境要求

- **JDK 17**、**Maven 3.9+**（或直接使用项目自带的 `mvnw`）
- **MySQL 8.0+**
- **DevEco Studio**（支持上面 `build-profile.json5` 中的 HarmonyOS SDK 版本）
- 可用的 API Key：
  - DeepSeek：用于 AI 对话（`DEEPSEEK_API_KEY`）
  - 阿里云百炼 DashScope：用于 RAG 向量化（`DASHSCOPE_API_KEY`），不需要 RAG 时可关闭

### 2. 初始化数据库

默认连接 `jdbc:mysql://localhost:3306/harmonyai`。参考建表 SQL（根据 `User` 实体推断，可按实际表结构微调）：

```sql
CREATE DATABASE IF NOT EXISTS `harmonyai`
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `harmonyai`;

CREATE TABLE IF NOT EXISTS `user` (
  `id`          INT          NOT NULL AUTO_INCREMENT COMMENT '主键',
  `phone`       VARCHAR(20)  NOT NULL COMMENT '手机号',
  `username`    VARCHAR(50)  DEFAULT NULL COMMENT '用户名',
  `password`    VARCHAR(100) DEFAULT NULL COMMENT '密码',
  `card_number` VARCHAR(50)  DEFAULT NULL COMMENT '校园卡号',
  `avatar`      VARCHAR(255) DEFAULT NULL COMMENT '头像',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_phone` (`phone`)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4;
```

### 3. 配置并启动后端

后端所有敏感配置均从环境变量读取，**不要把密钥写进代码或配置文件**。

| 环境变量 | 说明 | 默认值 |
| --- | --- | --- |
| `DB_URL` | MySQL JDBC 地址 | `jdbc:mysql://localhost:3306/harmonyai` |
| `DB_USERNAME` | 数据库用户名 | `root` |
| `DB_PASSWORD` | 数据库密码 | 空 |
| `DEEPSEEK_API_KEY` | DeepSeek API Key（对话必填） | 空 |
| `DEEPSEEK_BASE_URL` | DeepSeek 接口地址 | `https://api.deepseek.com` |
| `DEEPSEEK_MODEL` | DeepSeek 模型 | `deepseek-chat` |
| `DASHSCOPE_API_KEY` | 阿里云百炼 API Key（RAG Embedding 使用） | 空 |
| `QWEN_BASE_URL` | 千问兼容接口地址 | `https://dashscope.aliyuncs.com/compatible-mode` |
| `QWEN_EMBEDDING_MODEL` | Embedding 模型 | `text-embedding-v4` |
| `QWEN_EMBEDDING_DIMENSIONS` | 向量维度 | `1024` |
| `RAG_ENABLED` | 是否启用 RAG | `true` |
| `RAG_TOP_K` | 检索返回的片段数 | `4` |
| `RAG_SIMILARITY_THRESHOLD` | 相似度阈值 | `0.2` |
| `RAG_STORE_PATH` | 向量缓存文件路径 | `./data/rag-vector-store.json` |

PowerShell 启动示例：

```powershell
cd backend

$env:DB_USERNAME = "root"
$env:DB_PASSWORD = "你的数据库密码"
$env:DEEPSEEK_API_KEY = "sk-你的DeepSeek密钥"
$env:DASHSCOPE_API_KEY = "sk-你的百炼密钥"   # 不用 RAG 可设 $env:RAG_ENABLED = "false"

.\mvnw.cmd spring-boot:run
```

也可以直接用 IntelliJ IDEA 打开 `backend/`，在运行配置（Run/Debug Configurations → Environment variables）中填写上述环境变量后运行 `BackendServerApplication`。

启动成功后可访问后端地址 `http://localhost:8088`。

> **RAG 说明**：首次进行 RAG 检索时会加载 `src/main/resources/rag/campus-food-kb.md`，调用千问 Embedding 生成向量并缓存到 `data/rag-vector-store.json`（`data/` 已加入 `.gitignore`，不会提交）。修改知识库后可调用 `/ai/rag/reindex` 重建索引。未配置 `DASHSCOPE_API_KEY` 时建议设置 `RAG_ENABLED=false`，否则每次检索都会尝试调用 Embedding 并降级为空上下文。

### 4. 运行鸿蒙前端

1. 用 **DevEco Studio** 打开 `frontend/` 目录（注意是子目录，不是仓库根目录）。
2. 等待 `oh-package` 同步完成；如提示签名，按向导配置自动签名或选择自己的签名配置（签名目录 `.sign/` 已被忽略）。
3. 启动 **模拟器**，选择 `entry` 模块运行。

前端默认请求后端地址为 `http://10.0.2.2:8088`（HarmonyOS 模拟器访问电脑本机的固定网关地址），配置位置：

- `frontend/entry/src/main/ets/common/Config.ets` 中的 `AppConfig.BASE_URL`
- `frontend/entry/src/main/resources/base/profile/network_config.json` 中的明文 HTTP 白名单（默认只放行 `10.0.2.2`）

如果使用**真机**调试：

1. 将 `BASE_URL` 改为 `http://<电脑局域网 IP>:8088`
2. 在 `network_config.json` 的 `domain-config` 中加入该 IP
3. 确保电脑防火墙放行 8088 端口，且手机与电脑在同一局域网

---

## 接口说明

默认端口：`8088`。普通接口统一返回：

```json
{
  "code": 2000,
  "message": "成功信息",
  "data": {}
}
```

`code` 为 `2000` 表示成功，`4000` 表示失败。

### 用户接口

| 方法 | 路径 | 请求体 / 参数 | 说明 |
| --- | --- | --- | --- |
| `POST` | `/user/login` | `{"phone":"138...","password":"******"}` | 登录；手机号不存在时返回「用户不存在，请先注册」；密码非空时校验密码 |
| `POST` | `/user/register` | `{"phone":"138...","password":"******"}` | 注册；校验手机号格式（`1` 开头的 11 位）与密码长度（6–20 位） |
| `GET` | `/user/{phone}` | 路径参数 `phone` | 按手机号查询用户 |
| `ANY` | `/user/hello` | 无 | 返回假数据，仅用于联调测试 |

### AI 接口

| 方法 | 路径 | 请求体 / 参数 | 说明 |
| --- | --- | --- | --- |
| `POST` | `/ai/chat` | `{"message":"今天吃什么？"}` | 非流式对话，一次性返回完整回答 |
| `POST` | `/ai/chat/stream` | `{"message":"今天吃什么？"}` | SSE 流式对话，接口最长 2 分钟 |
| `GET` | `/ai/rag/search?query=优惠` | 查询参数 `query` | RAG 检索测试，返回命中的知识片段及相似度 |
| `POST` | `/ai/rag/reindex` | 无 | 重新加载知识库并重建向量索引，返回片段数量 |

#### SSE 流式对话事件

`POST /ai/chat/stream` 返回 `text/event-stream`，事件类型如下：

| `event` | `data` 内容 | 说明 |
| --- | --- | --- |
| `sources` | 命中的知识库章节名，多个用 `\|` 分隔 | 在回答开始前推送，前端用于显示参考来源 |
| `tool` | `工具名\|中文名`，如 `search_dishes\|查询菜品` | 模型调用工具时推送；同一次对话同一工具只推送一次 |
| `message` | 模型增量文本 | 回答的流式内容 |
| `done` | `[DONE]` | 流结束 |
| `error` | 错误提示文本 | 调用失败时推送 |

示例（curl）：

```bash
curl -N -X POST http://localhost:8088/ai/chat/stream \
  -H "Content-Type: application/json" \
  -d '{"message":"有哪些满减优惠？"}'
```

### AI 工具与 MCP Server

`backend/.../ai/FoodTools.java` 中定义了以下业务工具，既用于 ChatClient 的 Function Calling，也通过 MCP Server 对外暴露：

| 工具名 | 说明 |
| --- | --- |
| `search_dishes` | 按关键词 / 分类查询在售菜品（名称、价格、店铺、简介） |
| `recommend_dishes` | 按预算 / 分类推荐菜品，最多返回 5 个 |
| `get_store_info` | 查询店铺位置、配送费、预计送达时间与在售菜品 |
| `get_discount_rules` | 查询满减优惠、配送费与凑单推荐规则 |

MCP Server 采用 **Streamable HTTP** 协议，默认端点为 `http://localhost:8088/mcp`。

---

## 常见问题

- **后端启动报数据库连接失败**：确认 MySQL 已启动、已创建 `harmonyai` 数据库，且 `DB_USERNAME` / `DB_PASSWORD` 正确。
- **AI 对话报「AI 服务调用失败」**：检查 `DEEPSEEK_API_KEY` 是否已配置且账户有可用额度。
- **RAG 检索失败但没有影响对话**：`RagService` 在检索异常时会降级为空上下文；请检查 `DASHSCOPE_API_KEY` 是否正确，或设置 `RAG_ENABLED=false` 关闭 RAG。
- **模拟器请求后端超时**：确认后端运行在 8088 端口；模拟器内使用 `10.0.2.2` 而非 `localhost`。
- **真机无法连接后端**：检查 `Config.ets` 与 `network_config.json` 是否都改成了电脑的局域网 IP，以及防火墙是否放行 8088 端口。
- **不要把敏感信息提交到仓库**：`.env`、`application-local.yml`、`local.properties`、`data/`、`.idea/`、构建产物等均已忽略；请继续通过环境变量注入密钥。

---

## 安全与免责声明

本项目为学习与演示用途。当前用户密码按明文存储和校验，AI 接口也未做鉴权与限流，请勿直接用于生产环境；如需上线，请自行补充密码加密（如 BCrypt）、登录令牌鉴权、接口限流与 HTTPS。

## License

本项目基于 [MIT License](./LICENSE) 开源。
