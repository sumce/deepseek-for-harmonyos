# Web 账户接入：脱敏抓包分析

来源：维护者提供的 Burp XML，离线按 item 拆分、Base64 解码和 HTTP body 分类。本文不包含原始流量、个人信息、账号凭据、授权码、设备 ID 或加密密钥。

## 已观察到的协议

| 方法 | 路径 | 次数 / 观察 |
| --- | --- | --- |
| POST | /api/v0/users/login | 1；HTTP 200；无 Authorization、有 Cookie；Content-Type 声明 application/json，但 body 为 224 字节非 UTF-8 二进制，存在 X-Request-Encryption-Key |
| GET | /api/v0/users/current | 3；Bearer 与 Cookie；返回用户结构 |
| POST | /api/v0/users/auth_token/check_device | 4；Bearer 与 Cookie；包含设备字段 |
| GET | /api/v0/users/settings | 4；返回 training_allowed |
| POST | /api/v0/users/update_settings | 2；更新 training_allowed |
| GET | /api/v0/users/get_birthday | 2 |
| GET | /api/v0/chat_session/fetch_page | 4；返回 chat_sessions 和 has_more |

登录响应具有 code、data.biz_code、data.biz_data.code、data.biz_data.user 层级；user 包含 id、token、email、mobile_number、id_profile、id_profiles、chat 等字段。当前用户接口的 user 数据直接位于 data.biz_data。设备检查样本中 rotate 为 null，无法判断轮换流程。

微信授权页面及二维码轮询来自 open.weixin.qq.com 与 lp.open.weixin.qq.com。实际凭据和授权参数不记录。不能据此断言所有登录方式、授权回调、Cookie 作用或 Token 过期策略。

## 未知与接入方案

抓包没有主 JS Bundle 的实际响应体，无法确认登录请求编码/加密算法、密钥协商、验证挑战或完整认证状态机。不得把二进制 body 当成普通 JSON 发送，不应重放捕获的凭据，也不能把接口存在等同于已公开支持第三方接入。

现已移除 ArkWeb 过渡方案。项目采用纯 ArkUI，当前账户入口仅提供离线演示，真实认证尚未实现。不读取浏览器凭据、不关闭证书校验、不模拟设备指纹、不绕过 PoW、验证码或服务访问限制。后续需要确认可用的原生账户授权方式、登录生命周期及服务接入条件。第二版抓包的新增证据见 [WEB_PROTOCOL.md](WEB_PROTOCOL.md)。

## 设备验证清单

- 原生账户入口与经过验证的账户授权流程是否正常；
- 微信授权是否支持第三方原生客户端及跨应用回调；
- 重启后会话是否通过受支持的凭据生命周期及原生安全存储恢复；
- 退出登录与切换账户是否按官方流程完成；
- 账户资料、历史同步和聊天是否正常；
- 原生文件选择、下载、链接、语音与权限行为；
- 异常网络、证书失败、外部导航、无障碍及敏感数据安全。
