import { DemoChat } from '../chat/DemoChat';
import { WebMessage, Fragment, SearchResult } from '../chat/WebModels';
import { AccountGateway, PendingAccountGateway } from '../services/AccountGateway';

class LocalConversation {
  id: number;
  title: string;
  messages: WebMessage[];
  constructor(id: number, title: string, messages: WebMessage[]) {
    this.id = id;
    this.title = title;
    this.messages = messages;
  }
}

@Entry
@Component
struct Index {
  @State screen: string = 'login';
  @State draft: string = '';
  @State filter: string = '';
  @State thinking: boolean = false;
  @State search: boolean = false;
  @State conversations: LocalConversation[] = [];
  @State activeId: number = 0;
  @State messages: WebMessage[] = [];
  @State loginNotice: string = '';
  private nextId: number = 1;
  private gateway: AccountGateway = new PendingAccountGateway();

  private newChat(): void {
    const id: number = this.nextId++;
    this.activeId = id;
    this.messages = [];
    this.draft = '';
    this.conversations = [new LocalConversation(id, '新对话', [])].concat(this.conversations);
    this.screen = 'chat';
  }

  private send(): void {
    const input: string = this.draft.trim();
    if (input.length === 0) {
      return;
    }
    if (this.activeId === 0) {
      this.newChat();
    }
    const id: number = this.messages.length + 1;
    const user: WebMessage = {
      message_id: id, parent_id: id > 1 ? id - 1 : null, role: 'USER', status: 'FINISHED',
      fragments: [{ id: 1, type: 'REQUEST', content: input }]
    };
    const reply: WebMessage = DemoChat.generate(this.thinking, this.search, id + 1);
    this.messages = this.messages.concat([user, reply]);
    this.draft = '';
    const activeId: number = this.activeId;
    const messages: WebMessage[] = this.messages;
    this.conversations = this.conversations.map((item: LocalConversation): LocalConversation => {
      if (item.id !== activeId) {
        return item;
      }
      return new LocalConversation(item.id, item.title === '新对话' ? input.substring(0, 24) : item.title, messages);
    });
  }

  @Builder
  LoginPage() {
    Column({ space: 16 }) {
      Blank()
      Text('DeepSeek').fontSize(36).fontWeight(FontWeight.Bold).fontColor('#4D6BFE')
      Text('HarmonyOS').fontSize(19).fontWeight(FontWeight.Medium)
      Text('使用你的 DeepSeek Web 账户').fontSize(17)
      Text('第三方纯原生客户端 · 不使用网页嵌入或 API Key')
        .fontSize(13).fontColor('#808080').textAlign(TextAlign.Center)
      Blank().height(20)
      Button('DeepSeek 账户登录').width('100%').height(52).backgroundColor('#4D6BFE')
        .onClick(() => {
          if (!this.gateway.isAvailable()) {
            this.loginNotice = '账户认证尚未联调。本版本不会收集账号密码或验证码。';
          }
        })
      Button('体验离线演示').width('100%').height(50)
        .backgroundColor('#E9EFFF').fontColor('#365CC4')
        .onClick(() => { this.newChat(); })
      if (this.loginNotice.length > 0) {
        Text(this.loginNotice).fontSize(13).fontColor('#B45309').textAlign(TextAlign.Center)
      }
      Blank()
      Text('非 DeepSeek 官方应用').fontSize(12).fontColor('#808080')
    }.width('100%').height('100%').padding(28)
  }

  @Builder
  FragmentView(fragment: Fragment) {
    if (fragment.type === 'THINK') {
      Column({ space: 6 }) {
        Text('深度思考').fontSize(13).fontColor('#4D6BFE').fontWeight(FontWeight.Medium)
        Text(fragment.content ?? '').fontSize(14).fontColor('#808080').width('100%')
      }.width('100%').alignItems(HorizontalAlign.Start)
        .padding(10).border({ width: 1, color: '#40808080' }).borderRadius(12)
    } else if (fragment.type === 'TOOL_SEARCH' || fragment.type === 'TOOL_OPEN') {
      Column({ space: 6 }) {
        Text(fragment.type === 'TOOL_SEARCH' ? '联网搜索' : '网页阅读').fontSize(13).fontColor('#4D6BFE')
        Text(fragment.content ?? '').fontSize(14).fontColor('#808080')
        ForEach(fragment.results ?? [], (result: SearchResult) => {
          Text(result.title).fontSize(14).fontWeight(FontWeight.Medium)
        })
      }.width('100%').alignItems(HorizontalAlign.Start).padding(10)
        .border({ width: 1, color: '#40808080' }).borderRadius(12)
    } else {
      Text(fragment.content ?? '').fontSize(16).width('100%').copyOption(CopyOptions.LocalDevice)
    }
  }

  @Builder
  MessageView(message: WebMessage) {
    Column({ space: 10 }) {
      Text(message.role === 'USER' ? '你' : 'DeepSeek').fontSize(12).fontColor('#808080')
      ForEach(message.fragments, (fragment: Fragment) => {
        this.FragmentView(fragment)
      }, (fragment: Fragment) => fragment.id.toString())
    }.width('100%').alignItems(HorizontalAlign.Start).padding(14)
      .borderRadius(15).border({ width: 1, color: '#30808080' })
  }

  @Builder
  ChatPage() {
    Column({ space: 12 }) {
      Row({ space: 8 }) {
        Button('历史').fontSize(13).backgroundColor('#E9EFFF').fontColor('#365CC4')
          .onClick(() => { this.screen = 'history'; })
        Text('DeepSeek').fontSize(20).fontWeight(FontWeight.Bold).layoutWeight(1).textAlign(TextAlign.Center)
        Button('新建').fontSize(13).backgroundColor('#E9EFFF').fontColor('#365CC4')
          .onClick(() => { this.newChat(); })
      }.width('100%')
      Text('离线演示 · 未登录 · 不会联网').fontSize(12).fontColor('#808080').width('100%').textAlign(TextAlign.Center)
      Scroll() {
        Column({ space: 12 }) {
          if (this.messages.length === 0) {
            Column({ space: 10 }) {
              Text('有什么可以帮助你？').fontSize(24).fontWeight(FontWeight.Medium)
              Text('体验原生聊天和结构化消息界面').fontSize(13).fontColor('#808080')
            }.width('100%').padding({ top: 64, bottom: 64 })
          }
          ForEach(this.messages, (message: WebMessage) => {
            this.MessageView(message)
          }, (message: WebMessage) => message.message_id.toString())
        }.width('100%')
      }.width('100%').layoutWeight(1)
      Column({ space: 10 }) {
        TextArea({ text: this.draft, placeholder: '发送消息（离线演示）' })
          .height(90).onChange((value: string) => { this.draft = value; })
        Row({ space: 6 }) {
          Button('深度思考').fontSize(12)
            .backgroundColor(this.thinking ? '#4D6BFE' : '#E9EFFF')
            .fontColor(this.thinking ? Color.White : '#365CC4')
            .onClick(() => { this.thinking = !this.thinking; })
          Button('联网搜索').fontSize(12)
            .backgroundColor(this.search ? '#4D6BFE' : '#E9EFFF')
            .fontColor(this.search ? Color.White : '#365CC4')
            .onClick(() => { this.search = !this.search; })
          Blank()
          Button('发送').backgroundColor('#4D6BFE').enabled(this.draft.trim().length > 0)
            .onClick(() => { this.send(); })
        }.width('100%')
      }.width('100%').padding(12).borderRadius(18).border({ width: 1, color: '#40808080' })
    }.width('100%').height('100%').padding(16)
  }

  @Builder
  HistoryPage() {
    Column({ space: 12 }) {
      Row({ space: 8 }) {
        Button('返回').onClick(() => { this.screen = 'chat'; })
        Text('历史对话').fontSize(22).fontWeight(FontWeight.Medium).layoutWeight(1)
        Button('新建').onClick(() => { this.newChat(); })
      }.width('100%')
      Text('仅本次运行的离线会话').fontSize(12).fontColor('#808080').width('100%')
      TextInput({ placeholder: '搜索对话', text: this.filter })
        .onChange((value: string) => { this.filter = value; })
      Scroll() {
        Column({ space: 8 }) {
          ForEach(this.conversations.filter((item: LocalConversation): boolean =>
            item.title.toLowerCase().includes(this.filter.toLowerCase())), (item: LocalConversation) => {
            Row({ space: 8 }) {
              Text(item.title).fontSize(16).maxLines(2).layoutWeight(1)
                .onClick(() => {
                  this.activeId = item.id;
                  this.messages = item.messages;
                  this.draft = '';
                  this.screen = 'chat';
                })
              Button('删除').fontSize(12).onClick(() => {
                this.conversations = this.conversations.filter((candidate: LocalConversation): boolean =>
                  candidate.id !== item.id);
                if (this.activeId === item.id) {
                  this.activeId = 0;
                  this.messages = [];
                  this.draft = '';
                }
              })
            }.width('100%').padding(12).borderRadius(12).border({ width: 1, color: '#30808080' })
          }, (item: LocalConversation) => item.id.toString())
        }.width('100%')
      }.layoutWeight(1).width('100%')
      Button('返回账户入口').width('100%').onClick(() => { this.screen = 'login'; })
    }.width('100%').height('100%').padding(16)
  }

  build() {
    Column() {
      if (this.screen === 'login') {
        this.LoginPage()
      } else if (this.screen === 'history') {
        this.HistoryPage()
      } else {
        this.ChatPage()
      }
    }.width('100%').height('100%')
  }

  onBackPress(): boolean {
    if (this.screen === 'history') {
      this.screen = 'chat';
      return true;
    }
    if (this.screen === 'chat') {
      this.screen = 'login';
      return true;
    }
    return false;
  }
}
