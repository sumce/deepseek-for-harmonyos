# DeepSeek for HarmonyOS

非官方 HarmonyOS 原生 DeepSeek 客户端。目标是尽可能对齐 DeepSeek Web 的产品功能，而非宣称官方授权或完全兼容。

## 当前阶段：原生聊天基础（开发中）

- ArkUI 原生聊天页面与多轮内存会话
- 官方 DeepSeek API、SSE 流式响应、思考内容展示、停止请求
- 用户自行填写 API Key，仅在当前页面内存使用；调用可能产生费用
- 基础模型安全检查、网络失败提示、SSE 解析单元测试源码

以上为本分支的实现范围，尚未通过 DevEco Studio 构建或实机验证。联网搜索、附件、历史持久化、Web 账户同步、语音等仍在路线图中。

## 开发

使用 DevEco Studio 打开仓库根目录。现有工程配置为 target SDK 26.0.1、compatible SDK 6.1.1(24)，保留原有 bundleName。配置本机 SDK、签名、依赖，运行 entry 模块并执行 LocalUnit 测试。在真实设备上填写自己的 DeepSeek API Key 后，测试普通对话和思考模式。

请勿在仓库、日志、截图中提交任何 API Key、Cookie、抓包原始文件或签名私钥。不要使用绕过服务安全机制的实现。

## 路线图

详见 [功能对齐与技术架构](docs/ROADMAP.md)。

官方参考：[DeepSeek Chatbot 指南](https://api-docs.deepseek.com/zh-cn/guides/build_a_chatbot/)、[官方演示客户端](https://github.com/deepseek-ai/chat-demo)。
