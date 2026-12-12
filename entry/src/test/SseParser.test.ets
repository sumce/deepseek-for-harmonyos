import { describe, it, expect } from '@ohos/hypium';
import { SseParser } from '../main/ets/chat/SseParser';

export default function sseParserTest() {
  describe('SseParser', () => {
    it('accepts split CRLF and multiple events', 0, () => {
      const events: string[] = [];
      const parser: SseParser = new SseParser();
      const collect = (value: string): void => { events.push(value); };
      parser.feed('data: 你\r', collect);
      parser.feed('\n\r\ndata: 好\n\ndata: [DONE]\n\n', collect);
      expect(events.length).assertEqual(3);
      expect(events[0]).assertEqual('你');
      expect(events[1]).assertEqual('好');
      expect(events[2]).assertEqual('[DONE]');
    });
    it('joins data lines and ignores comments', 0, () => {
      const events: string[] = [];
      const parser: SseParser = new SseParser();
      parser.feed(': heartbeat\nevent: message\ndata: a\ndata: b\n\n', (value: string) => {
        events.push(value);
      });
      expect(events.length).assertEqual(1);
      expect(events[0]).assertEqual('a\nb');
    });
    it('does not dispatch unfinished events', 0, () => {
      const parser: SseParser = new SseParser();
      const events: string[] = [];
      parser.feed('data: incomplete\n', (value: string) => { events.push(value); });
      expect(events.length).assertEqual(0);
    });
  });
}
