# DeepSeek for HarmonyOS

非官方 HarmonyOS DeepSeek Web 账户客户端。项目仅面向 chat.deepseek.com 的 Web 账户与功能，不提供独立 API Key 模式。

## 当前阶段：Web 账户接入基础（待构建验证）

- 使用 ArkUI + ArkWeb 加载官方 HTTPS 页面，由官方页面处理账户登录、认证、风控与会话。
- 开启 JavaScript 和 DOM Storage；由 Web 内核管理网站会话，不读取、注入、导出或自行保存登录 Token、Cookie 或密码。
- 原生顶部导航、首页、刷新、返回与加载错误提示；主框架仅允许抓包中已确认的 DeepSeek、微信授权 HTTPS 主机。
- 尚未验证 ArkWeb 中的登录、跨域授权、登录恢复、文件选择、下载、外链、语音或真实设备行为。不能视为完全原生或完整 Web 功能已经实现。

打开 DevEco Studio，配置本机 SDK、签名及依赖后构建 entry。使用自己的 Web 账户在官方页面登录，不需要开放平台 API Key。发布前须验证网站嵌入兼容性和服务条款。

请勿提交抓包、账户凭据、私人聊天内容或签名私钥。

## 开发资料

- [Web 账户抓包分析（脱敏）](docs/WEB_ACCOUNT.md)
- [Web 功能对齐路线图](docs/ROADMAP.md)
