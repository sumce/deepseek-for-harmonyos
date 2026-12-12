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
    it('applies nested batches and preserves tool references and usage', 0, () => {
      const reducer: WebDeltaReducer = new WebDeltaReducer();
      reducer.accept({ event: 'message', data: '{"v":{"response":{"message_id":2,"parent_id":1,"role":"ASSISTANT","status":"WIP","fragments":[{"id":1,"type":"TOOL_OPEN","content":""}]}}}' });
      reducer.accept({ event: 'message', data: '{"p":"response/fragments/-1","o":"BATCH","v":[{"p":"status","v":"FINISHED"},{"p":"reference","v":{"id":1,"type":"web","urls":[]}}]}' });
      reducer.accept({ event: 'message', data: '{"p":"response","v":[{"p":"quasi_status","v":"FINISHED"},{"p":"usage_breakdown","v":{"sections":[]}}]}' });
      expect(reducer.response?.fragments[0].status).assertEqual('FINISHED');
      expect(reducer.response?.fragments[0].reference !== undefined).assertTrue();
      expect(reducer.response?.quasi_status).assertEqual('FINISHED');
      expect(reducer.response?.usage_breakdown !== undefined).assertTrue();
      expect(reducer.unsupported).assertEqual(0);
    });
    it('retains named stream metadata and reports malformed frames', 0, () => {
      const reducer: WebDeltaReducer = new WebDeltaReducer();
      reducer.accept({ event: 'ready', data: '{"request_message_id":1,"response_message_id":2,"model_type":"default"}' });
      reducer.accept({ event: 'update_session', data: '{"updated_at":123}' });
      reducer.accept({ event: 'update_chat_status', data: '{"generated_at":123,"mute":null,"quotas":[]}' });
      reducer.accept({ event: 'update_file', data: '{"id":"fixture","status":"PENDING","file_name":"sample.txt","is_image":false}' });
      reducer.accept({ event: 'update_file', data: '{"id":"fixture","status":"SUCCESS","file_name":"sample.txt","is_image":false}' });
      reducer.accept({ event: 'message', data: '{bad json' });
      reducer.accept({ event: 'close', data: '{"auto_resume":false,"click_behavior":"none"}' });
      expect(reducer.modelType).assertEqual('default');
      expect(reducer.sessionUpdatedAt).assertEqual(123);
      expect(reducer.files.length).assertEqual(1);
      expect(reducer.files[0].status).assertEqual('SUCCESS');
      expect(reducer.malformed).assertEqual(1);
      expect(reducer.closed).assertTrue();
    });
    it('generates the typed offline fixture', 0, () => {
      const reply = DemoChat.generate(true, true, 2);
      expect(reply.status).assertEqual('FINISHED');
      expect(reply.fragments.length).assertEqual(3);
      expect(reply.fragments[2].content).assertContain('离线演示');
    });
  });
}
