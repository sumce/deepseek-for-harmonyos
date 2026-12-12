export interface SseEvent {
  event: string;
  data: string;
}

// Accepts already decoded UTF-8 chunks; preserves partial lines and event names.
export class SseParser {
  private pending: string = '';
  private data: string[] = [];
  private eventName: string = 'message';

  feed(chunk: string, onData: (value: string) => void): void {
    this.feedEvents(chunk, (event: SseEvent) => { onData(event.data); });
  }

  feedEvents(chunk: string, onEvent: (event: SseEvent) => void): void {
    this.pending += chunk;
    let newline: number = this.pending.indexOf('\n');
    while (newline >= 0) {
      let line: string = this.pending.substring(0, newline);
      this.pending = this.pending.substring(newline + 1);
      if (line.endsWith('\r')) {
        line = line.substring(0, line.length - 1);
      }
      if (line.length === 0) {
        if (this.data.length > 0) {
          const frame: SseEvent = { event: this.eventName, data: this.data.join('\n') };
          this.data = [];
          this.eventName = 'message';
          onEvent(frame);
        } else {
          this.eventName = 'message';
        }
      } else if (line === 'data' || line.startsWith('data:')) {
        let value: string = line === 'data' ? '' : line.substring(5);
        if (value.startsWith(' ')) {
          value = value.substring(1);
        }
        this.data.push(value);
      } else if (line.startsWith('event:')) {
        this.eventName = line.substring(6).trim() || 'message';
      }
      newline = this.pending.indexOf('\n');
    }
  }
}
