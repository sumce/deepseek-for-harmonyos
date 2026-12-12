import { describe, it, expect } from '@ohos/hypium';
import { SseParser, SseEvent } from '../main/ets/chat/SseParser';
import { WebDeltaReducer } from '../main/ets/chat/WebDeltaReducer';
import { DemoChat } from '../main/ets/chat/DemoChat';

export default function webDeltaReducerTest() {
  describe('WebDeltaReducer', () => {
    it('parses named events and appends across partial chunks', 0, () => {
      const parser: SseParser = new SseParser();
      const reducer: WebDeltaReducer = new WebDeltaReducer();
      const receive = (event: SseEvent): void => { reducer.accept(event); };
      parser.feedEvents('event: ready\r\ndata: {"request_message_id":1,"response_message_id":2}\r\n\r\n', receive);
      parser.feedEvents('data: {"v":{"response":{"message_id":2,"parent_id":1,"role":"ASSISTANT","status":"WIP","fragments":[{"id":1,"type":"RESPONSE","content":""}]}}}\n\n', receive);
      parser.feedEvents('data: {"p":"response/fragments/-1/content","o":"APPEND","v":"你"}\n\ndata: {"v":"', receive);
      parser.feedEvents('好"}\n\n', receive);
      parser.feedEvents('data: {"p":"response","o":"BATCH","v":[{"p":"status","v":"FINISHED"},{"p":"accumulated_token_usage","v":3}]}\n\n', receive);
      parser.feedEvents('event: close\ndata: {}\n\n', receive);
      expect(reducer.requestMessageId).assertEqual(1);
      expect(reducer.responseMessageId).assertEqual(2);
      expect(reducer.response?.fragments[0].content).assertEqual('你好');
      expect(reducer.response?.status).assertEqual('FINISHED');
      expect(reducer.response?.accumulated_token_usage).assertEqual(3);
      expect(reducer.closed).assertTrue();
      expect(reducer.unsupported).assertEqual(0);
    });
    it('sets elapsed seconds to a number or null and rejects strings', 0, () => {
      const reducer: WebDeltaReducer = new WebDeltaReducer();
      reducer.accept({
        event: 'message',
        data: '{"v":{"response":{"message_id":2,"parent_id":1,"role":"ASSISTANT","status":"WIP","fragments":[{"id":1,"type":"THINK","content":""}]}}}'
      });
      reducer.accept({
        event: 'message',
        data: '{"p":"response/fragments/-1/elapsed_secs","o":"SET","v":1.5}'
      });
      expect(reducer.response?.fragments[0].elapsed_secs).assertEqual(1.5);
      reducer.accept({ event: 'message', data: '{"v":"invalid"}' });
      expect(reducer.response?.fragments[0].elapsed_secs).assertEqual(1.5);
      expect(reducer.unsupported).assertEqual(1);
      reducer.accept({ event: 'message', data: '{"v":null}' });
      expect(reducer.response?.fragments[0].elapsed_secs).assertEqual(null);
      expect(reducer.unsupported).assertEqual(1);
    });
    it('generates the typed offline fixture', 0, () => {
      const reply = DemoChat.generate(true, true, 2);
      expect(reply.status).assertEqual('FINISHED');
      expect(reply.fragments.length).assertEqual(3);
      expect(reply.fragments[2].content).assertContain('离线演示');
    });
  });
}
