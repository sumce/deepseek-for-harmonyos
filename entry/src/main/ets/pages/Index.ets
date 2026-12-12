import { WEB_FEATURES, WebFeature } from '../services/WebFeatures';
// Native UI preview only. Live service availability must be established before
// exposing account credentials or enabling any network-dependent action.
@Entry
@Component
struct Index {
  @State screen: string = 'welcome';
  @State draft: string = '';
  @State thinking: boolean = false;
  @State search: boolean = false;
  @State showInfo: boolean = false;

  @Builder
  Wordmark() {
    Row({ space: 8 }) {
      Text('deepseek')
        .fontSize(28).fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.ds_accent'))
      Text('for HarmonyOS')
        .fontSize(13).fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.ds_secondary'))
    }.alignItems(VerticalAlign.Center)
  }

  @Builder
  WelcomePage() {
    Scroll() {
      Column({ space: 0 }) {
        this.Wordmark()
        Blank().height(92)
        Image($r('app.media.ds_spark')).width(56).height(56)
          .margin({ bottom: 24 })
        Text('思考。\n探索。\n创造。')
          .fontSize(42).fontWeight(FontWeight.Bold).lineHeight(54)
          .fontColor($r('app.color.ds_text')).width('100%')
        Text('你的 AI 助手，原生鸿蒙体验。')
          .fontSize(16).lineHeight(26).fontColor($r('app.color.ds_secondary'))
          .width('100%').margin({ top: 18, bottom: 44 })
        Column({ space: 8 }) {
          Text('DeepSeek 账户')
            .fontSize(15).fontWeight(FontWeight.Medium).fontColor($r('app.color.ds_text'))
            .width('100%')
          Text('真实账户接入尚未完成，此版本不能登录或联网聊天。')
            .fontSize(13).lineHeight(21).fontColor($r('app.color.ds_secondary'))
            .width('100%')
        }.width('100%').alignItems(HorizontalAlign.Start).padding(16)
          .backgroundColor($r('app.color.ds_subtle')).borderRadius(16)
        Button('查看原生界面预览', { type: ButtonType.Normal })
          .width('100%').height(52).borderRadius(26).fontSize(16)
          .backgroundColor($r('app.color.ds_accent')).fontColor(Color.White)
          .margin({ top: 20 }).onClick(() => { this.screen = 'chat'; })
        Button('查看功能接入状态', { type: ButtonType.Normal })
          .width('100%').height(46).borderRadius(23).fontSize(14)
          .fontColor($r('app.color.ds_accent')).backgroundColor($r('app.color.ds_subtle'))
          .margin({ top: 12 }).onClick(() => { this.screen = 'features'; })
        Text('非官方客户端 · 开发预览')
          .fontSize(12).fontColor($r('app.color.ds_secondary'))
          .margin({ top: 28 })
      }.width('100%').constraintSize({ maxWidth: 460 })
        .alignItems(HorizontalAlign.Center)
        .padding({ left: 28, right: 28, top: 46, bottom: 36 })
    }.width('100%').height('100%')
  }

  @Builder
  IconButton(icon: Resource, action: () => void, description: string) {
    Button({ type: ButtonType.Circle }) {
      Image(icon).width(23).height(23).fillColor($r('app.color.ds_text'))
    }.width(44).height(44).backgroundColor(Color.Transparent)
      .accessibilityText(description).onClick(action)
  }

  @Builder
  ChatHeader() {
    Row() {
      this.IconButton($r('app.media.ds_menu'), () => { this.screen = 'history'; }, '历史对话')
      Column({ space: 3 }) {
        Text('DeepSeek').fontSize(19).fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.ds_text'))
        Text('界面预览').fontSize(11).fontColor($r('app.color.ds_secondary'))
      }.layoutWeight(1).alignItems(HorizontalAlign.Center)
      this.IconButton($r('app.media.ds_edit'), () => {
        this.draft = '';
        this.thinking = false;
        this.search = false;
      }, '清空草稿')
    }.width('100%').height(60).padding({ left: 8, right: 8 })
  }

  @Builder
  Composer() {
    Column({ space: 8 }) {
      TextArea({ placeholder: '发送消息给 DeepSeek', text: this.draft })
        .height(76).fontSize(16).fontColor($r('app.color.ds_text'))
        .backgroundColor(Color.Transparent)
        .padding({ top: 10, bottom: 6, left: 7, right: 7 })
        .onChange((value: string) => { this.draft = value; })
      Row({ space: 7 }) {
        Button('深度思考', { type: ButtonType.Normal })
          .height(34).padding({ left: 11, right: 11 }).fontSize(12).borderRadius(17)
          .backgroundColor(this.thinking ? $r('app.color.ds_selected') : $r('app.color.ds_subtle'))
          .fontColor(this.thinking ? $r('app.color.ds_accent') : $r('app.color.ds_secondary'))
          .onClick(() => { this.thinking = !this.thinking; })
        Button('联网搜索', { type: ButtonType.Normal })
          .height(34).padding({ left: 11, right: 11 }).fontSize(12).borderRadius(17)
          .backgroundColor(this.search ? $r('app.color.ds_selected') : $r('app.color.ds_subtle'))
          .fontColor(this.search ? $r('app.color.ds_accent') : $r('app.color.ds_secondary'))
          .onClick(() => { this.search = !this.search; })
        Blank()
        Button({ type: ButtonType.Circle }) {
          Image($r('app.media.ds_arrow')).width(20).height(20)
            .fillColor($r('app.color.ds_secondary'))
        }.width(37).height(37).backgroundColor($r('app.color.ds_subtle'))
          .accessibilityText('发送功能尚未接通').enabled(false)
      }.width('100%')
    }.width('100%').padding(12).borderRadius(24)
      .border({ width: 1, color: $r('app.color.ds_line') })
      .backgroundColor($r('app.color.ds_surface'))
  }

  @Builder
  ChatPage() {
    Column({ space: 0 }) {
      this.ChatHeader()
      Column({ space: 14 }) {
        Blank()
        Image($r('app.media.ds_spark')).width(52).height(52)
        Text('今天想聊些什么？')
          .fontSize(27).fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.ds_text')).textAlign(TextAlign.Center)
        Text('无论是学习、工作，还是一个新的想法。')
          .fontSize(14).lineHeight(22).textAlign(TextAlign.Center)
          .fontColor($r('app.color.ds_secondary'))
        Blank()
      }.width('100%').layoutWeight(1).padding(24)
      Column({ space: 10 }) {
        this.Composer()
        Text('开发预览 · 草稿仅保留在本次运行，无法发送消息')
          .fontSize(11).fontColor($r('app.color.ds_secondary'))
          .textAlign(TextAlign.Center).width('100%')
      }.width('100%').constraintSize({ maxWidth: 680 })
        .padding({ left: 16, right: 16, bottom: 14 })
    }.width('100%').height('100%')
  }

  @Builder
  HistoryPage() {
    Column({ space: 0 }) {
      Row() {
        this.IconButton($r('app.media.ds_back'), () => { this.screen = 'chat'; }, '返回')
        Text('历史对话').fontSize(20).fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.ds_text')).layoutWeight(1)
      }.height(60).width('100%')
      Column({ space: 14 }) {
        Blank()
        Image($r('app.media.ds_chat')).width(40).height(40)
          .fillColor($r('app.color.ds_secondary'))
        Text('尚未同步对话')
          .fontSize(21).fontWeight(FontWeight.Medium).fontColor($r('app.color.ds_text'))
        Text('真实账户接入后，这里才能显示你的云端历史。')
          .fontSize(14).lineHeight(23).fontColor($r('app.color.ds_secondary'))
          .textAlign(TextAlign.Center)
        Blank()
      }.width('100%').layoutWeight(1).padding(24)
      Divider().color($r('app.color.ds_line'))
      Row({ space: 12 }) {
        Text('未登录').fontSize(15).fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.ds_text')).layoutWeight(1)
        Button('账户入口', { type: ButtonType.Normal }).fontSize(14)
          .fontColor($r('app.color.ds_accent')).backgroundColor(Color.Transparent)
          .onClick(() => { this.screen = 'welcome'; })
      }.width('100%').height(60)
    }.width('100%').height('100%').padding({ left: 20, right: 20, bottom: 12 })
  }

  @Builder
  FeaturePage() {
    Column() {
      Row() {
        this.IconButton($r('app.media.ds_back'), () => { this.screen = 'welcome'; }, '返回')
        Text('功能接入状态').fontSize(20).fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.ds_text')).layoutWeight(1)
      }.width('100%').height(60).padding({ left: 8, right: 16 })
      Text('以下为产品能力清单，不代表已实现或已接通。A：实际流量；B：静态方法；C：待确认；N：未覆盖。')
        .fontSize(13).lineHeight(20).fontColor($r('app.color.ds_secondary'))
        .width('100%').padding({ left: 20, right: 20, bottom: 12 })
      List() {
        ForEach(WEB_FEATURES, (feature: WebFeature) => {
          ListItem() {
            Row({ space: 12 }) {
              Column({ space: 4 }) {
                Text(feature.title).fontSize(16).fontColor($r('app.color.ds_text'))
                Text(feature.group + ' · 证据 ' + feature.evidence).fontSize(12)
                  .fontColor($r('app.color.ds_secondary'))
              }.alignItems(HorizontalAlign.Start).layoutWeight(1)
              Text('待验证').fontSize(12).fontColor($r('app.color.ds_secondary'))
            }.width('100%').padding({ top: 12, bottom: 12, left: 20, right: 20 })
          }
        }, (feature: WebFeature): string => feature.id)
      }.width('100%').layoutWeight(1).divider({ strokeWidth: 1, color: $r('app.color.ds_line') })
    }.width('100%').height('100%')
  }

  build() {
    Column() {
      if (this.screen === 'welcome') {
        this.WelcomePage()
      } else if (this.screen === 'features') {
        this.FeaturePage()
      } else if (this.screen === 'history') {
        this.HistoryPage()
      } else {
        this.ChatPage()
      }
    }.width('100%').height('100%').backgroundColor($r('app.color.ds_surface'))
  }

  onBackPress(): boolean {
    if (this.screen === 'features') {
      this.screen = 'welcome';
      return true;
    }
    if (this.screen === 'history') {
      this.screen = 'chat';
      return true;
    }
    if (this.screen === 'chat') {
      this.screen = 'welcome';
      return true;
    }
    return false;
  }
}
