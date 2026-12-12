import { webview } from '@kit.ArkWeb';

const WEB_HOME: string = 'https://chat.deepseek.com/';

@Entry
@Component
struct Index {
  private controller: webview.WebviewController = new webview.WebviewController();
  @State attached: boolean = false;
  @State loading: boolean = true;
  @State error: string = '';
  @State site: string = 'chat.deepseek.com';

  private reloadHome(): void {
    if (!this.attached) {
      return;
    }
    this.error = '';
    this.loading = true;
    this.controller.loadUrl(WEB_HOME);
  }

  private isAllowedPage(address: string): boolean {
    // Exact HTTPS host boundary: no userinfo or arbitrary suffix.
    return /^https:\/\/(chat\.deepseek\.com|(?:open|lp\.open|support)\.weixin\.qq\.com)(?=\/|\?|#|$)/i.test(address);
  }

  build() {
    Column() {
      Row({ space: 8 }) {
        Column({ space: 2 }) {
          Text('DeepSeek').fontSize(20).fontWeight(FontWeight.Medium)
          Text(this.site + ' · 非官方客户端').fontSize(11).fontColor('#808080')
        }.alignItems(HorizontalAlign.Start).layoutWeight(1)
        Button('首页', { type: ButtonType.Normal })
          .fontSize(13).borderRadius(12).enabled(this.attached)
          .onClick(() => { this.reloadHome(); })
        Button('刷新', { type: ButtonType.Normal })
          .fontSize(13).borderRadius(12).enabled(this.attached)
          .onClick(() => {
            this.error = '';
            this.loading = true;
            this.controller.refresh();
          })
      }.width('100%').padding({ left: 16, right: 12, top: 8, bottom: 8 })

      if (this.loading) {
        LoadingProgress().width(24).height(24).margin({ bottom: 4 })
      }
      if (this.error.length > 0) {
        Text(this.error).fontSize(12).fontColor('#B45309').width('100%')
          .padding({ left: 16, right: 16, top: 6, bottom: 6 })
      }

      Web({ src: WEB_HOME, controller: this.controller })
        .javaScriptAccess(true)
        .domStorageAccess(true)
        .fileAccess(false)
        .onControllerAttached(() => {
          this.attached = true;
        })
        .onOverrideUrlLoading((request: WebResourceRequest) => {
          if (!request.isMainFrame()) {
            return false;
          }
          const address: string = request.getRequestUrl();
          if (!this.isAllowedPage(address)) {
            this.error = '此链接不在当前账户页面允许的范围内，请使用系统浏览器访问外部网站。';
            return true;
          }
          this.error = '';
          return false;
        })
        .onPageBegin((event) => {
          this.loading = true;
          this.site = event?.url.startsWith('https://chat.deepseek.com/') ?
            'chat.deepseek.com' : '账户授权页面';
        })
        .onPageEnd(() => {
          this.loading = false;
        })
        .onErrorReceive((event) => {
          if (event && event.request.isMainFrame()) {
            this.loading = false;
            this.error = '网页加载失败，请检查网络后刷新。';
          }
        })
        .layoutWeight(1)
        .width('100%')
    }
    .width('100%')
    .height('100%')
  }

  onBackPress(): boolean {
    if (this.attached && this.controller.accessBackward()) {
      this.controller.backward();
      return true;
    }
    return false;
  }
}
