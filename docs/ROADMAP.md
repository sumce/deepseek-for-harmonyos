# Web 功能对齐路线图

目标：仅面向 DeepSeek Web 账户，逐步实现完整产品体验。独立开放平台 API Key 模式已移除。

## 第一阶段：官方 Web 账户

ArkWeb 直接加载官方页面，由网页自己负责身份验证、Cookie、站点存储、工作量证明和会话。ArkUI 提供应用导航。此为混合接入基础，不是已经完成的原生登录协议。当前未构建或真机测试。

| 功能 | 状态 |
| --- | --- |
| Web 账户入口 | 已编写 ArkWeb 页面，待验证 |
| 官方登录、微信登录、退出及登录恢复 | 待验证 |
| 云端历史、标题、搜索及删除 | 待验证 |
| 普通对话、深度思考、联网搜索、网页阅读 | 待验证 |
| 流式生成、停止、继续、编辑、重新生成 | 待验证 |
| Markdown、数学、代码、引用 | 待验证 |
| 文件、图片、上传状态及附件预览 | 待接入系统文件选择并验证 |
| 语音输入、朗读、语音选择 | 待评估权限与音频支持 |
| 数据导出、分享、隐私设置 | 待适配下载与分享并验证 |
| 外部链接及跨应用授权 | 待适配；当前主框架使用有限 HTTPS allowlist |
| 深色模式、平板、折叠屏、多窗口、无障碍 | 待开发 |

## 第二阶段：原生体验

在身份边界明确且有可靠的服务授权方式前，不自行复制登录加密或提取官方网页的会话凭据。先完善 ArkWeb 与系统文件、分享、导航、安全权限的集成，明确每项功能的实机验收标准。后续原生渲染可参考抓包里的结构化消息、SSE 增量操作和会话树模型；保留通用 SSE 分帧解析器作为独立研究代码，不用于开放平台请求。

## 参考

- [脱敏账户抓包分析](WEB_ACCOUNT.md)
- https://developer.huawei.com/consumer/cn/doc/harmonyos-references/arkts-basic-components-web/
- https://developer.huawei.com/consumer/cn/doc/harmonyos-references/arkts-basic-components-web-events/
