import { http } from '@kit.NetworkKit';
import { util } from '@kit.ArkTS';
import { SseParser } from './SseParser';

export interface ChatMessage {
  role: string;
  content: string;
  reasoning?: string;
}

interface WireMessage {
  role: string;
  content: string;
}

interface ThinkingConfig {
  type: string;
}

interface SafetyConfig {
  level: string;
}

interface ChatRequest {
  model: string;
  messages: WireMessage[];
  thinking: ThinkingConfig;
  safety_check: SafetyConfig;
  stream: boolean;
}

interface ChatDelta {
  content?: string | null;
  reasoning_content?: string | null;
  refusal?: string | null;
}

interface ChatChoice {
  delta: ChatDelta;
  finish_reason?: string | null;
}

interface ChatChunk {
  choices?: ChatChoice[];
  error?: Object;
}

export class ChatService {
  private cancelCurrent?: () => void;

  stop(): void {
    this.cancelCurrent?.();
  }

  stream(key: string, history: ChatMessage[], thinking: boolean,
    onDelta: (answer: string, reasoning: string) => void): Promise<void> {
    this.stop();
    const messages: WireMessage[] = history.map((message: ChatMessage): WireMessage => {
      return { role: message.role, content: message.content };
    });
    const body: ChatRequest = {
      model: 'deepseek-flash',
      messages: messages,
      thinking: { type: thinking ? 'enabled' : 'disabled' },
      safety_check: { level: 'high' },
      stream: true
    };
    const request = http.createHttp();
    const decoder = util.TextDecoder.create('utf-8');
    const parser = new SseParser();

    return new Promise<void>((resolve, reject) => {
      let settled: boolean = false;
      let ended: boolean = false;
      let done: boolean = false;
      let status: number = 0;

      const finish = (error?: Error): void => {
        if (settled) {
          return;
        }
        settled = true;
        this.cancelCurrent = undefined;
        request.destroy();
        if (error) {
          reject(error);
        } else {
          resolve();
        }
      };

      const check = (): void => {
        if (status !== 0 && (status < 200 || status >= 300)) {
          finish(new Error('HTTP ' + status.toString()));
        } else if (ended && status !== 0) {
          if (done) {
            finish();
          } else {
            finish(new Error('响应流提前结束'));
          }
        }
      };

      const onData = (value: string): void => {
        if (settled || done) {
          return;
        }
        if (value === '[DONE]') {
          done = true;
          return;
        }
        try {
          const chunk: ChatChunk = JSON.parse(value) as ChatChunk;
          if (chunk.error) {
            finish(new Error('服务返回错误'));
            return;
          }
          if (!chunk.choices || chunk.choices.length === 0) {
            return;
          }
          const choice: ChatChoice = chunk.choices[0];
          if (choice.finish_reason === 'content_filter' || choice.finish_reason === 'refusal' ||
            choice.delta.refusal) {
            finish(new Error('内容未通过服务安全检查'));
            return;
          }
          onDelta(choice.delta.content ?? '', choice.delta.reasoning_content ?? '');
        } catch (_) {
          finish(new Error('无法解析响应流'));
        }
      };

      this.cancelCurrent = (): void => {
        finish(new Error('已停止'));
      };

      request.on('dataReceive', (data: ArrayBuffer) => {
        if (!settled) {
          parser.feed(decoder.decodeToString(new Uint8Array(data), { stream: true }), onData);
        }
      });
      request.on('dataEnd', () => {
        if (!settled) {
          parser.feed(decoder.decodeToString(new Uint8Array(0)), onData);
          ended = true;
          check();
        }
      });

      request.requestInStream('https://api.deepseek.com/chat/completions', {
        method: http.RequestMethod.POST,
        header: {
          'Content-Type': 'application/json',
          'Accept': 'text/event-stream',
          'Authorization': 'Bearer ' + key
        },
        extraData: JSON.stringify(body),
        connectTimeout: 30000,
        readTimeout: 180000
      }).then((code: number) => {
        status = code;
        check();
      }).catch(() => {
        finish(new Error('网络请求失败，请检查网络和 API Key'));
      });
    });
  }
}
