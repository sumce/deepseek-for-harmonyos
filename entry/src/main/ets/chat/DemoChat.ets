import { SseParser, SseEvent } from './SseParser';
import { WebDeltaReducer } from './WebDeltaReducer';
import { WebMessage, Fragment } from './WebModels';

interface DemoReady {
  request_message_id: number;
  response_message_id: number;
}

interface DemoSnapshot {
  response: WebMessage;
}

interface DemoSnapshotEvent {
  v: DemoSnapshot;
}

// Synthetic, offline fixture. No captured conversations or service requests.
export class DemoChat {
  static generate(thinking: boolean, search: boolean, id: number): WebMessage {
    const fragments: Fragment[] = [];
    if (thinking) {
      fragments.push({ id: 1, type: 'THINK', content: '演示思考片段：这里将显示服务返回的思考摘要。' });
    }
    if (search) {
      fragments.push({ id: 2, type: 'TOOL_SEARCH', content: '演示搜索组件（未联网）', results: [] });
    }
    fragments.push({ id: 3, type: 'RESPONSE', content: '' });
    const message: WebMessage = {
      message_id: id, parent_id: id - 1, role: 'ASSISTANT', status: 'WIP', fragments: fragments
    };
    const parser: SseParser = new SseParser();
    const reducer: WebDeltaReducer = new WebDeltaReducer();
    const onEvent = (event: SseEvent): void => { reducer.accept(event); };
    const ready: DemoReady = {
      request_message_id: id - 1, response_message_id: id
    };
    const snapshot: DemoSnapshot = { response: message };
    const snapshotEvent: DemoSnapshotEvent = { v: snapshot };
    parser.feedEvents('event: ready\ndata: ' + JSON.stringify(ready) + '\n\n', onEvent);
    parser.feedEvents('data: ' + JSON.stringify(snapshotEvent) + '\n\n', onEvent);
    parser.feedEvents('data: {"p":"response/fragments/-1/content","o":"APPEND","v":"你好！这是纯原生 HarmonyOS 界面。"}\n\n', onEvent);
    parser.feedEvents('data: {"v":" 当前为离线演示，没有请求 DeepSeek，也不会生成真实 AI 回答。"}\n\n', onEvent);
    parser.feedEvents('data: {"p":"response/status","o":"SET","v":"FINISHED"}\n\nevent: close\ndata: {}\n\n', onEvent);
    return reducer.response ?? message;
  }
}
