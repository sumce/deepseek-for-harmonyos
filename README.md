# DeepSeek for HarmonyOS

非官方纯原生 ArkTS + ArkUI 项目。目标为 Web 账户及 Web 产品功能，不使用 WebView 或 API Key。

## 当前状态

当前版本仅为原生界面预览与离线协议研究。真实账户登录、历史同步和聊天生成均未接通。界面不收集密码、不会产生模拟 AI 回复，发送功能禁用。提供浅色、深色主题资源及原生导航。

详见 [UI 设计](docs/UI_DESIGN.md)、[协议分析](docs/WEB_PROTOCOL.md) 和 [路线图](docs/ROADMAP.md)。尚未完成 DevEco Studio 编译或真机验收。

新增 [原生业务功能网关](docs/NATIVE_FEATURE_GATEWAY.md) 与功能接入状态页面：统一登记产品能力、分派请求及流式生命周期处理。目前未安装真实授权传输适配器，不能进行联网聊天。
