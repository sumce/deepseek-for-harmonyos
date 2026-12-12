import { ChatMessage, ChatService } from '../chat/ChatService';

@Entry
@Component
struct Index {
  @State apiKey: string = '';
  @State draft: string = '';
  @State messages: ChatMessage[] = [];
  @State answer: string = '';
  @State reasoning: string = '';
  @State thinking: boolean = false;
  @State busy: boolean = false;
  @State error: string = '';
  private service: ChatService = new ChatService();
  private generation: number = 0;

  aboutToDisappear(): void {
    this.generation++;
    this.service.stop();
    this.apiKey = '';
  }

  private async send(): Promise<void> {
    const prompt: string = this.draft.trim();
    const key: string = this.apiKey.trim();
    if (this.busy || prompt.length === 0 || key.length === 0) {
      return;
    }
    const generation: number = ++this.generation;
    const user: ChatMessage = { role: 'user', content: prompt };
    const next: ChatMessage[] = this.messages.concat([user]);
    this.messages = next;
    this.draft = '';
    this.answer = '';
    this.reasoning = '';
    this.error = '';
    this.busy = true;
    try {
      await this.service.stream(key, next, this.thinking, (answer: string, reasoning: string) => {
        if (generation === this.generation) {
          this.answer += answer;
          this.reasoning += reasoning;
        }
      });
      if (generation === this.generation) {
        if (this.answer.length === 0) {
          throw new Error('响应没有正文');
        }
        const assistant: ChatMessage = {
          role: 'assistant', content: this.answer, reasoning: this.reasoning
        };
        this.messages = next.concat([assistant]);
        this.answer = '';
        this.reasoning = '';
      }
    } catch (error) {
      if (generation === this.generation) {
        // Keep only completed turns in the API history; restore the user's draft.
        this.messages = next.slice(0, next.length - 1);
        this.draft = prompt;
        this.answer = '';
        this.reasoning = '';
        this.error = error instanceof Error ? error.message : '请求失败';
      }
    } finally {
      if (generation === this.generation) {
        this.busy = false;
      }
    }
  }

  @Builder
  MessageBubble(message: ChatMessage) {
    Column({ space: 8 }) {
      Text(message.role === 'user' ? '你' : 'DeepSeek')
        .fontSize(12)
        .fontColor('#697386')
      if (message.reasoning && message.reasoning.length > 0) {
        Text('思考过程')
          .fontSize(12)
          .fontColor('#5671A8')
        Text(message.reasoning)
          .fontSize(13)
          .fontColor('#697386')
          .copyOption(CopyOptions.LocalDevice)
      }
      Text(message.content)
        .fontSize(16)
        .copyOption(CopyOptions.LocalDevice)
        .width('100%')
    }
    .padding(14)
    .borderRadius(16)
    .border({ width: 1, color: '#40808080' })
    .alignItems(HorizontalAlign.Start)
    .width('100%')
  }

  build() {
    Column({ space: 12 }) {
      Row() {
        Column({ space: 4 }) {
          Text('DeepSeek').fontSize(23).fontWeight(FontWeight.Bold)
          Text('HarmonyOS · 非官方客户端').fontSize(11).fontColor('#697386')
        }.alignItems(HorizontalAlign.Start)
        Blank()
        Button('新对话', { type: ButtonType.Normal })
          .borderRadius(12)
          .backgroundColor('#E8EFFF')
          .fontColor('#365CC4')
          .enabled(!this.busy)
          .onClick(() => {
            this.messages = [];
            this.draft = '';
            this.error = '';
          })
      }.width('100%')

      Column({ space: 5 }) {
        TextInput({ placeholder: 'DeepSeek API Key', text: this.apiKey })
          .type(InputType.Password)
          .enabled(!this.busy)
          .onChange((value: string) => { this.apiKey = value; })
        Text('仅本次页面内存保存。调用官方开放 API 可能产生费用，不等同于网页免费额度。')
          .fontSize(11).fontColor('#697386').width('100%')
      }.width('100%')

      Scroll() {
        Column({ space: 12 }) {
          if (this.messages.length === 0 && !this.busy) {
            Column({ space: 10 }) {
              Text('有什么可以帮助你？').fontSize(24).fontWeight(FontWeight.Medium)
              Text('输入 API Key 后开始原生对话').fontSize(13).fontColor('#697386')
            }.width('100%').padding({ top: 80, bottom: 40 })
          }
          ForEach(this.messages, (message: ChatMessage) => {
            this.MessageBubble(message)
          }, (_message: ChatMessage, index: number) => index.toString())
          if (this.busy) {
            Column({ space: 8 }) {
              Text('DeepSeek · 正在生成').fontSize(12).fontColor('#5671A8')
              if (this.reasoning.length > 0) {
                Text(this.reasoning).fontSize(13).fontColor('#697386')
              }
              Text(this.answer).fontSize(16).width('100%')
            }.width('100%').alignItems(HorizontalAlign.Start).padding(14)
          }
        }.width('100%').alignItems(HorizontalAlign.Start)
      }.layoutWeight(1).width('100%')

      if (this.error.length > 0) {
        Text(this.error).fontSize(12).fontColor('#B45309').width('100%')
      }
      Column({ space: 8 }) {
        TextArea({ placeholder: '发送消息', text: this.draft })
          .height(88)
          .enabled(!this.busy)
          .onChange((value: string) => { this.draft = value; })
        Row({ space: 8 }) {
          Button(this.thinking ? '深度思考 · 开' : '深度思考 · 关')
            .backgroundColor(this.thinking ? '#365CC4' : '#E8EFFF')
            .fontColor(this.thinking ? Color.White : '#365CC4')
            .enabled(!this.busy)
            .onClick(() => { this.thinking = !this.thinking; })
          Blank()
          if (this.busy) {
            Button('停止').backgroundColor('#365CC4').onClick(() => { this.service.stop(); })
          } else {
            Button('发送').backgroundColor('#365CC4')
              .enabled(this.apiKey.trim().length > 0 && this.draft.trim().length > 0)
              .onClick(() => { this.send(); })
          }
        }.width('100%')
      }.width('100%').padding(10).borderRadius(18).border({ width: 1, color: '#40808080' })
    }
    .padding(16)
    .height('100%')
    .width('100%')
  }
}
