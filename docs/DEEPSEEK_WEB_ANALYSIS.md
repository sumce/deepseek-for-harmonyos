# DeepSeek Web 客户端网络与功能分析报告

> 研究对象：chat.deepseek.com，Web 版本标识 2.10.2。证据来自维护者提供的两版 Burp XML（2026-12-13），并非 DeepSeek 官方 API 文档。本文为脱敏、只读的功能与接口清单，不提供认证重放、风控规避、可运行的私有 API 客户端或未经验证的接入保证。

## 1. 样本、方法及证据等级

| 指标 | 第一版 burp.xml | 第二版 burp(1).xml |
| --- | ---: | ---: |
| 文件字节数 | 11,163,922 | 39,222,082 |
| HTTP 记录 | 453 | 677 |
| 主机数 | 14 | 18 |
| chat.deepseek.com 记录 | 162 | 217 |
| 主站 /api/v0/ 请求 | 158 | 209 |
| GET / POST 请求数（主站 API） | 58 / 100 | 89 / 120 |
| Script MIME 记录 | 3 | 69 |
| SSE 响应 | 11 | 11 |

使用 Python XML 解析器按 item 拆分、按 base64 属性解码 HTTP 消息、分离头与响应体、去除 URL 查询参数进行路径归类，对静态资源按文件名及 SHA-256 去重，并扫描 JS 字面路径与显式 HTTP 方法。两版抓包包含重叠流量，不把次数简单相加。以下主要使用第二版 XML 的 1-based item 序号作为证据索引。

- **A（流量）**：实际捕获的方法、路径和响应。共 27 个不同方法/路径组合，第二版 209 次请求均记录 HTTP 200；HTTP 200 不等同业务成功。
- **B（代码）**：主 JS 中发现路径与明确方法调用，尚无实际请求样本。
- **C（待确认）**：仅发现路径、相对路由或间接调用；方法或用途尚不能确定。
- **N（未覆盖）**：现有资料不能确认网络行为。

主 JS 及静态资源扫描获得 49 个不同的 /api/v0/ 字面路径，其中 24 个与实际抓包路径重合，25 个未直接捕获（含 4 个路径前缀）；另有 3 个实际请求路径未以完整字面字符串出现。由此建立 **48 个具体路径的联合清单（27 个 A + 21 个 B/C）**，另列相对注销路由候选。不能据此声称覆盖服务端全部 API。

## 2. 实际流量接口全集（A）

以下路径均相对于 chat.deepseek.com，统一前缀为 /api/v0。次数为第二版，不包含第三方主机。响应列为 data.biz_data 的观察字段或响应类型，字段列表不代表完整 schema。序号为首次观察到的 item。

### 2.1 账户与偏好

| 功能 | 方法 | 路径 | 次数 | item | 响应结构 |
| --- | --- | --- | ---: | ---: | --- |
| 登录 | POST | /users/login | 1 | 623 | code, msg, user |
| 当前账户资料 | GET | /users/current | 3 | 266 | id, id_profile, id_profiles, chat 等；含敏感账户字段 |
| 设备状态检查 | POST | /users/auth_token/check_device | 4 | 255 | rotate |
| 获取隐私/训练设置 | GET | /users/settings | 4 | 506 | training_allowed |
| 修改隐私/训练设置 | POST | /users/update_settings | 2 | 513 | null |
| 获取生日 | GET | /users/get_birthday | 2 | 517 | birthday |

登录样本请求体不是可直接解析的 JSON 文本；请求和响应涉及敏感认证材料，本文仅记录观察到的接口与响应类别。登录、注销、额外认证、会话恢复、过期轮换及设备策略的完整状态机尚未验证，不应从单次成功样本推出通用登录方案。

### 2.2 会话与消息

| 功能 | 方法 | 路径 | 次数 | item | 响应结构 |
| --- | --- | --- | ---: | ---: | --- |
| 新建会话 | POST | /chat_session/create | 8 | 219 | chat_session, ttl_seconds |
| 会话列表 | GET | /chat_session/fetch_page | 4 | 264 | chat_sessions, has_more |
| 会话改名 | POST | /chat_session/update_title | 1 | 472 | chat_session_updated_at, title |
| 删除指定会话 | POST | /chat_session/delete | 2 | 535 | null |
| 删除全部会话 | POST | /chat_session/delete_all | 1 | 526 | null |
| 历史消息 | GET | /chat/history_messages | 3 | 259 | chat_session, chat_messages, cache_control |
| 生成回复 | POST | /chat/completion | 7 | 189 | SSE |
| 编辑消息 | POST | /chat/edit_message | 2 | 146 | SSE |
| 继续生成 | POST | /chat/continue | 2 | 235 | SSE |
| 停止生成 | POST | /chat/stop_stream | 5 | 290 | null |
| 聊天服务状态 | GET | /chat/status | 10 | 27 | generated_at, mute, quotas |
| 工作量证明挑战 | POST | /chat/create_pow_challenge | 15 | 160 | challenge（安全控制元数据，不展开） |

### 2.3 文件、语音、分享与数据导出

| 功能 | 方法 | 路径 | 次数 | item | 响应结构 |
| --- | --- | --- | ---: | ---: | --- |
| 上传附件 | POST | /file/upload_file | 2 | 153 | 文件元数据及处理状态 |
| 查询附件 | GET | /file/fetch_files | 2 | 149 | files |
| 获取语音列表 | GET | /chat/tts/voices | 3 | 497 | voices, default_voice_id, current_voice_id |
| 分享列表 | GET | /share/list | 1 | 510 | shares, has_more |
| 发起历史导出 | GET | /export_all | 1 | 505 | null |
| 导出任务状态/下载信息 | GET | /download_export_history | 5 | 502 | status, history_download_url, legacy_history_download_url, exported_at, expires_at |

导出接口在本样本中使用 GET，不应按常见 REST 习惯改写为 POST。下载地址可能携带敏感授权参数，本文不保存样本值。

### 2.4 配置及遥测

| 功能 | 方法 | 路径 | 次数 | item | 响应结构 |
| --- | --- | --- | ---: | ---: | --- |
| 客户端配置 | GET | /client/settings | 51 | 10 | version, settings |
| 配置上报 | POST | /client/settings/report | 5 | 238 | 字符串 |
| 遥测上报 | POST | /telemetry | 63 | 3 | accepted_events |

上述各表计数合计 209。遥测与设置上报不是普通用户功能所必需的同义词，也不应假设第三方客户端必须复制官方埋点。

## 3. 主 JS 发现但未实际调用的具体路径（B/C）

证据来源：main.7fa3602dac.js 的路径字面量与调用点。以下不提供敏感认证或安全控制请求构造、签名、验证码流程、凭据获取方式。所有接口仍需官方文档或授权环境验证。

| 功能 | 方法（静态证据） | /api/v0 下的路径 | 等级 |
| --- | --- | --- | --- |
| 消息反馈 | POST | /chat/message_feedback | B |
| 重新生成 | POST | /chat/regenerate | B，流式请求共用分派器 |
| 恢复流 | POST | /chat/resume_stream | B，流式请求共用分派器 |
| 修改语音 | POST | /chat/tts/voice | B |
| 批量置顶/取消置顶 | POST | /chat_session/batch_update_pinned | B |
| 附件任务转存 | POST | /file/fork_file_task | B |
| 搜索索引准备 | GET | /index/prepare | B |
| 索引查询 | POST | /index/query | B，间接 URL 常量引用 |
| 获取分享内容 | GET | /share/content | B |
| 创建分享 | POST | /share/create | B |
| 删除分享 | POST | /share/delete | B |
| 转存分享会话 | POST | /share/fork | B |
| 客户端行为上报 | POST | /client/span | B |
| 微信 JS SDK 签名配置 | GET | /client/wechat_js_sdk_signature | B |
| 授权票据相关 | POST | /auth/ticket | B |
| 邮箱验证码 | 未确认 | /users/create_email_verification_code | C |
| 短信验证码 | 未确认 | /users/create_sms_verification_code | C |
| 访客挑战 | 未确认 | /users/create_guest_challenge | C |
| 退出所有会话 | POST | /users/logout_all_sessions | B |
| 设置生日 | POST | /users/set_birthday | B |
| 未成年人模式手机号相关 | POST | /users/set_minor_mode_mobile | B |

另有 4 个非具体接口的字面路径：/api/v0/users、/api/v0/users/、/api/v0/chat/tts/、/api/v0/telemetry/。不能独立认定这些前缀都是可调用 API。主 JS 还存在相对 logout 路由候选，未在实际抓包中确认完整路径和方法，因此不纳入 48 个具体路径计数。

## 4. 通用响应与业务数据模型

大多数非流式 API 的顶层字段为 code、msg、data（部分有 toast），data 下包含 biz_code、biz_msg、biz_data。不同接口的 biz_data 可为对象、字符串或 null。HTTP 状态和业务状态需分别理解。

| 对象 | 观察到的字段/子对象 |
| --- | --- |
| 账户资料 | id, id_profile, id_profiles, chat, status；另含邮箱、手机号等隐私字段 |
| 用户设置 | training_allowed |
| 会话分页 | chat_sessions, has_more |
| 会话历史 | chat_session, chat_messages, cache_control |
| 消息 | message_id, parent_id, role, status, fragments, thinking_enabled, search_enabled 等 |
| 消息片段 | id, type, content；不同类型可能带耗时、状态、搜索结果、引用 |
| 文件 | id, status, file_name, file_size, model_kind, token_usage, error_code, inserted_at, updated_at, is_image, audit_result, from_share |
| 服务状态 | generated_at, mute, quotas |
| 语音列表 | voices, default_voice_id, current_voice_id |
| 分享分页 | shares, has_more |
| 导出任务 | status, exported_at, expires_at；另有敏感下载链接 |

### 普通业务字段观察

以下仅为字段名级的数据模型研究，不给出实际账户、会话、消息或文件标识的值。

| 功能 | 非敏感结构字段 |
| --- | --- |
| 对话生成 | prompt, parent_message_id, model_type, ref_file_ids, thinking_enabled, search_enabled, action, preempt |
| 编辑消息 | message_id, prompt, ref_file_ids, thinking_enabled, search_enabled, action |
| 继续生成 | message_id, fallback_to_resume |
| 历史缓存 | cache_version, cache_reset_at |
| 列表分页 | lte_cursor.pinned（实测）；静态代码另见 gte/lte 游标及 updated_at/count |
| 会话改名 | title |
| 隐私设置 | training_allowed |
| 分享列表 | count（实测） |

## 5. SSE 流式消息与增量协议

第二版 11 条 SSE：7 条生成、2 条编辑、2 条继续生成。按完整 data frame 计数：

| 事件 | 次数 | 功能 |
| --- | ---: | --- |
| message（默认） | 3960 | 快照及增量消息 |
| update_session | 20 | 会话状态或时间更新 |
| ready | 11 | 流初始化元数据 |
| update_chat_status | 9 | 服务状态 |
| close | 9 | 流关闭元数据 |
| title | 4 | 标题更新 |
| update_file | 3 | 附件状态更新 |
| 合计 | 4016 | |

默认消息中观察到 v.response 初始快照，以及 p/o/v 增量对象。显式操作（含批量子操作）为 APPEND 31、SET 24、BATCH 20；大部分默认消息省略重复字段。APPEND 表示追加，SET 表示替换，BATCH 包含多项更新。不是所有流都带有 close：11 条中有 2 条未观察到 close，不能以收到部分文本或传输 EOF 判定完整生成。

片段类型在快照与显式片段数组更新中观察到 THINK、RESPONSE、TOOL_OPEN、TOOL_SEARCH。用途分别为思考内容、回答、网页阅读和搜索结果。历史中的用户请求与流式助手片段需分别建模。以上为公开报告中的数据格式级描述，不包括捕获的实际对话文本。

## 6. 静态资源与技术实现线索

第二版首次补齐主站核心脚本。下表为去除 HTTP 头后的响应体字节数；同名资源重复样本的长度与 SHA-256 一致。

| 文件 | 字节数 | 观察用途 |
| --- | ---: | --- |
| main.7fa3602dac.js | 1,687,741 | 业务逻辑与构建运行时 |
| default-vendors.9cd979ea86.js | 1,039,951 | 第三方依赖 |
| main.96f7a8fa3d.css | 372,115 | 主样式 |
| 8138.63461459c3.js | 43,740 | 动态模块，完整用途待查 |
| 37627.ebf6d8f55d.js | 37,982 | 动态模块，完整用途待查 |
| 87321.87453ce690.js | 290 | 动态模块 |
| web-tts.bc23f69120.js | 42,042 | 语音播放相关 |
| opus-decoder-wasm.ca0584d323.js | 158,252 | Opus 解码相关 |
| opus-decoder.mvp.2dc7300ee4.wasm | 94,401 | 音频解码 WASM |
| sha3_wasm_bg.7b9ca65ddd.wasm | 26,612 | 哈希计算 WASM |
| katex.ce28a6cb67.js | 297,326 | 数学公式渲染 |
| katex.effce08cb3.css | 25,819 | 公式样式 |

主 JS 字符串/调用标识包含 React、Rspack、IndexedDB、LocalStorage、KaTeX、Mermaid 及 Web Crypto 相关算法名称。标识存在不等于所有功能已在运行时触发。未在主 JS 中确认的精确依赖版本不作为结论。报告不提交第三方 JS、WASM、字体或 CSS 原件，不公开安全协议实现与公钥材料。

## 7. 主机与外围服务

第二版共 18 个主机，按请求次数列出：

| 主机 | 次数 | 观察用途（非完整服务定义） |
| --- | ---: | --- |
| gator.volces.com | 284 | 遥测与统计 |
| chat.deepseek.com | 217 | 主站及业务接口 |
| fe-static.deepseek.com | 104 | 前端资源 |
| hif-dliq.deepseek.com | 12 | 辅助服务，具体职责未完全确认 |
| hif-leim.deepseek.com | 12 | 辅助服务，具体职责未完全确认 |
| localhost.weixin.qq.com | 6 | 微信本地交互相关 |
| fp-it-acc.portal101.cn | 5 | 安全/设备相关辅助资源 |
| static.deepseek.com | 5 | 静态资源 |
| support.weixin.qq.com | 5 | 微信辅助页面 |
| res.wx.qq.com | 5 | 微信静态资源 |
| castatic.fengkongcloud.cn | 4 | 安全相关静态资源 |
| lf3-data.volccdn.com | 4 | 第三方 CDN |
| cdn.deepseek.com | 4 | 静态资源 |
| files.deepseeksvc.com | 3 | 文件资源 |
| lp.open.weixin.qq.com | 3 | 微信授权状态相关 |
| open.weixin.qq.com | 2 | 微信授权页面相关 |
| deepseek-chat-history-exports-prod.obs.cn-east-3.myhuaweicloud.com | 1 | 历史导出对象存储 |
| appleid.cdn-apple.com | 1 | Apple 登录相关静态资源 |

不以捕获到某个域名推断其所有业务、数据归属、签名机制或权限边界；不列出动态下载地址、二维码参数、授权码、设备信号、Cookie 等。

## 8. Web 功能覆盖矩阵

| 产品功能 | 证据等级 | 现阶段结论 |
| --- | --- | --- |
| 登录、账户资料、训练设置、生日读取 | A | 有真实流量；完整认证生命周期未确认 |
| 邮箱/短信验证、退出所有会话、设置生日、未成年人设置 | B/C | 有静态接口证据，未联调 |
| 微信登录 | A（外围主机）/C（完整流程） | 有授权页面及相关请求；回调和登录全流程未验证 |
| Apple 登录 | C | 有静态资源，不证明登录成功或可用 |
| 新建、列表、历史、改名、删除 | A | 有真实接口样本 |
| 置顶、会话搜索 | B | 静态代码接口，未观察到实际请求 |
| 普通对话、深度思考、联网搜索、网页阅读 | A | 生成请求与结构化响应支持相关判断 |
| 编辑、继续、停止 | A | 实际请求及流式样本 |
| 重新生成、恢复流、赞踩反馈 | B | 静态方法和接口 |
| 附件上传、状态查询 | A | 有样本；文件种类与限制仍未验证 |
| 附件转存 | B | 静态接口 |
| 语音列表、语音选择、语音播放 | A/B/C | 列表实测、选择静态接口、播放有资源线索；完整播放传输未验证 |
| 语音输入 | N | 不能从现有资料确定完整接口及方式 |
| 分享列表、创建/删除/阅读/转存 | A/B | 列表实测，其余静态接口 |
| 数据导出与下载 | A | 实际调用；不保存私有下载地址 |
| Markdown、公式、图表 | C | 前端渲染库线索，不必对应独立服务 API |
| 主题、语言、无障碍等本地界面设置 | N | 未确认是否有独立服务 API |
| 配置和遥测 | A/B | 实测配置及上报，另有静态接口 |

## 9. 局限、隐私与复核要求

1. 这是单一版本、有限账户与有限交互的观察报告，不是穷尽服务端所有路由、地区、账户类型和异常场景的证明。
2. 静态路径及方法不代表接口公开、可由第三方使用或返回固定 schema；未确认的内容保留未知，不补造请求。
3. 本报告只进行离线解析，没有重放请求、发起真实登录、调用私有 API 或测试安全边界。
4. 原始 XML 包含认证凭据、标识符、聊天数据与私有下载地址；严禁提交原件、Base64 请求/响应、真实值或第三方完整 JS Bundle。建议通过官方账户设置撤销可能暴露的会话凭据。
5. 若后续进行服务集成，先确认官方允许的接入方式，并在合法授权范围内测试。安全控制保留，不从本报告构造绕过方案。
6. 已观察 27 个真实接口与 21 个静态新增具体路径；其他功能及动态路径不应宣称全部覆盖。

