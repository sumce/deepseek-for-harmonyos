# DeepSeek for HarmonyOS

非官方、纯原生 ArkTS + ArkUI 客户端，目标是 DeepSeek Web 账户及 Web 产品功能。不使用 ArkWeb、WebView 或开放平台 API Key。

## 当前版本

- 原生账户入口、聊天、历史页面；离线会话创建、切换、搜索和删除。
- 消息 Fragment 数据模型、命名 SSE 事件解析、部分 APPEND / SET / BATCH 更新、合成演示数据。
- 独立账户授权接口（尚未实现真实登录）。
- SSE 与增量 reducer 单元测试源码。

当前只能离线演示，不会发起真实模型请求，不能登录 Web 账户或同步云端历史。尚未完成 DevEco Studio 编译、Hypium 测试及实机验证。不会要求复制浏览器 Cookie / Token，不收集密码或验证码。

打开 DevEco Studio，使用仓库现有 SDK 配置、签名和依赖，运行 entry。查看 [路线图](docs/ROADMAP.md) 与 [抓包分析](docs/WEB_PROTOCOL.md)。
