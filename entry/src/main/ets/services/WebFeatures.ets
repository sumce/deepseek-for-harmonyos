// Product-level capabilities, not a claim of a supported remote API.
export enum FeatureMode {
  REQUEST = 'request',
  STREAM = 'stream',
  ACCOUNT = 'account',
  LOCAL = 'local',
  UNKNOWN = 'unknown'
}

export interface WebFeature {
  id: string;
  title: string;
  group: string;
  evidence: string;
  mode: FeatureMode;
}

export const WEB_FEATURES: WebFeature[] = [
  { id: 'account.signIn', title: '账户登录', group: '账户', evidence: 'A', mode: FeatureMode.ACCOUNT },
  { id: 'account.current', title: '当前账户', group: '账户', evidence: 'A', mode: FeatureMode.ACCOUNT },
  { id: 'account.signOut', title: '退出登录', group: '账户', evidence: 'C', mode: FeatureMode.ACCOUNT },
  { id: 'account.signOutAll', title: '退出所有设备', group: '账户', evidence: 'B', mode: FeatureMode.ACCOUNT },
  { id: 'account.emailVerification', title: '邮箱验证', group: '账户', evidence: 'C', mode: FeatureMode.ACCOUNT },
  { id: 'account.mobileVerification', title: '短信验证', group: '账户', evidence: 'C', mode: FeatureMode.ACCOUNT },
  { id: 'account.wechat', title: '微信登录', group: '账户', evidence: 'C', mode: FeatureMode.ACCOUNT },
  { id: 'account.apple', title: 'Apple 登录', group: '账户', evidence: 'C', mode: FeatureMode.ACCOUNT },
  { id: 'settings.read', title: '隐私设置', group: '账户', evidence: 'A', mode: FeatureMode.REQUEST },
  { id: 'settings.update', title: '修改训练偏好', group: '账户', evidence: 'A', mode: FeatureMode.REQUEST },
  { id: 'settings.birthday', title: '读取生日', group: '账户', evidence: 'A', mode: FeatureMode.REQUEST },
  { id: 'settings.setBirthday', title: '设置生日', group: '账户', evidence: 'B', mode: FeatureMode.REQUEST },
  { id: 'settings.minorMode', title: '未成年人设置', group: '账户', evidence: 'B', mode: FeatureMode.ACCOUNT },
  { id: 'session.create', title: '新建会话', group: '会话', evidence: 'A', mode: FeatureMode.REQUEST },
  { id: 'session.list', title: '历史会话分页', group: '会话', evidence: 'A', mode: FeatureMode.REQUEST },
  { id: 'session.history', title: '历史消息', group: '会话', evidence: 'A', mode: FeatureMode.REQUEST },
  { id: 'session.rename', title: '重命名', group: '会话', evidence: 'A', mode: FeatureMode.REQUEST },
  { id: 'session.delete', title: '删除会话', group: '会话', evidence: 'A', mode: FeatureMode.REQUEST },
  { id: 'session.deleteAll', title: '删除全部会话', group: '会话', evidence: 'A', mode: FeatureMode.REQUEST },
  { id: 'session.pin', title: '会话置顶', group: '会话', evidence: 'B', mode: FeatureMode.REQUEST },
  { id: 'session.searchPrepare', title: '搜索准备', group: '会话', evidence: 'B', mode: FeatureMode.REQUEST },
  { id: 'session.search', title: '搜索会话', group: '会话', evidence: 'B', mode: FeatureMode.REQUEST },
  { id: 'chat.generate', title: '生成 / 深度思考 / 联网搜索', group: '消息', evidence: 'A', mode: FeatureMode.STREAM },
  { id: 'chat.edit', title: '编辑消息', group: '消息', evidence: 'A', mode: FeatureMode.STREAM },
  { id: 'chat.continue', title: '继续生成', group: '消息', evidence: 'A', mode: FeatureMode.STREAM },
  { id: 'chat.regenerate', title: '重新生成', group: '消息', evidence: 'B', mode: FeatureMode.STREAM },
  { id: 'chat.resume', title: '恢复流', group: '消息', evidence: 'B', mode: FeatureMode.STREAM },
  { id: 'chat.stop', title: '停止生成', group: '消息', evidence: 'A', mode: FeatureMode.REQUEST },
  { id: 'chat.status', title: '服务状态', group: '消息', evidence: 'A', mode: FeatureMode.REQUEST },
  { id: 'chat.feedback', title: '消息反馈', group: '消息', evidence: 'B', mode: FeatureMode.REQUEST },
  { id: 'chat.readUrl', title: '网页阅读', group: '消息', evidence: 'A', mode: FeatureMode.UNKNOWN },
  { id: 'file.upload', title: '附件上传', group: '文件与语音', evidence: 'A', mode: FeatureMode.REQUEST },
  { id: 'file.list', title: '附件状态', group: '文件与语音', evidence: 'A', mode: FeatureMode.REQUEST },
  { id: 'file.fork', title: '附件转存', group: '文件与语音', evidence: 'B', mode: FeatureMode.REQUEST },
  { id: 'voice.list', title: '语音列表', group: '文件与语音', evidence: 'A', mode: FeatureMode.REQUEST },
  { id: 'voice.select', title: '选择语音', group: '文件与语音', evidence: 'B', mode: FeatureMode.REQUEST },
  { id: 'voice.play', title: '朗读', group: '文件与语音', evidence: 'C', mode: FeatureMode.UNKNOWN },
  { id: 'voice.input', title: '语音输入', group: '文件与语音', evidence: 'N', mode: FeatureMode.UNKNOWN },
  { id: 'share.list', title: '分享列表', group: '分享与导出', evidence: 'A', mode: FeatureMode.REQUEST },
  { id: 'share.create', title: '创建分享', group: '分享与导出', evidence: 'B', mode: FeatureMode.REQUEST },
  { id: 'share.content', title: '查看分享', group: '分享与导出', evidence: 'B', mode: FeatureMode.REQUEST },
  { id: 'share.delete', title: '删除分享', group: '分享与导出', evidence: 'B', mode: FeatureMode.REQUEST },
  { id: 'share.fork', title: '转存分享', group: '分享与导出', evidence: 'B', mode: FeatureMode.REQUEST },
  { id: 'export.start', title: '申请历史导出', group: '分享与导出', evidence: 'A', mode: FeatureMode.REQUEST },
  { id: 'export.status', title: '导出状态', group: '分享与导出', evidence: 'A', mode: FeatureMode.REQUEST },
  { id: 'export.download', title: '下载历史', group: '分享与导出', evidence: 'A', mode: FeatureMode.UNKNOWN },
  { id: 'client.settings', title: '客户端配置', group: '配置', evidence: 'A', mode: FeatureMode.REQUEST },
  { id: 'local.markdown', title: 'Markdown 渲染', group: '本地体验', evidence: 'C', mode: FeatureMode.LOCAL },
  { id: 'local.math', title: '数学公式', group: '本地体验', evidence: 'C', mode: FeatureMode.LOCAL },
  { id: 'local.diagram', title: '图表渲染', group: '本地体验', evidence: 'C', mode: FeatureMode.LOCAL },
  { id: 'local.theme', title: '主题', group: '本地体验', evidence: 'N', mode: FeatureMode.LOCAL },
  { id: 'local.language', title: '语言', group: '本地体验', evidence: 'N', mode: FeatureMode.LOCAL },
  { id: 'local.accessibility', title: '无障碍', group: '本地体验', evidence: 'N', mode: FeatureMode.LOCAL }
];

export function findWebFeature(id: string): WebFeature | undefined {
  return WEB_FEATURES.find((feature: WebFeature): boolean => feature.id === id);
}
