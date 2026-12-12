# 第二版抓包：脱敏开发依据

离线解析维护者提供的 Burp XML（39,222,082 字节，677 条记录）。未提交原始 XML、真实账户标识、聊天内容、Cookie、Token 或原始 JS。

- 主站 217 条记录；静态资源域名 104 条；主 JS 响应体 1,687,741 字节。
- 11 条 SSE 流；命名事件 ready、update_session、update_chat_status、close、title、update_file；显式操作 APPEND、SET、BATCH。
- 默认消息载荷包含 v，初始快照为 v.response；后续含 p、o、v，部分省略 p/o。字段省略时的完整继承规则仍需逐项对照源码及样本。
- 观察到 response/fragments/-1/content、response/status、response/fragments、response/has_pending_fragment 等路径。BATCH 子项使用相对路径。当前 reducer 为可测试的 allowlist 子集，不是完整 Web 实现。
- 会话列表的业务返回为 data.biz_data.chat_sessions / has_more；历史为 data.biz_data.chat_session / chat_messages。
- 用户信息接口返回 data.biz_data；登录响应为 data.biz_data.user。第 623 条登录记录 HTTP 200，请求体为 224 字节非 JSON 二进制。主 JS 中存在 RSA-OAEP、AES-CBC 和登录相关路径标识；不能仅凭字符串确定完整授权流程或服务许可。

## 证据位置（XML item 顺序，1-based）

146 编辑流、189 对话流、219 会话创建、220 对话流、259 历史、264 会话列表、266 当前用户、623 登录。

## 认证边界

原生账户入口暂不收集账号、密码、验证码或浏览器凭据；未执行真实登录、设备验证或生成请求。实现可依赖的账户授权适配后，再接通真实服务。禁止把原始抓包中的会话凭据用于演示或仓库提交。
