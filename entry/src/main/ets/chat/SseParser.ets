// Incremental SSE framing. The caller must provide correctly decoded UTF-8.
export class SseParser {
  private pending: string = '';
  private data: string[] = [];

  feed(chunk: string, onData: (value: string) => void): void {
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
          const value: string = this.data.join('\n');
          this.data = [];
          onData(value);
        }
      } else if (line === 'data' || line.startsWith('data:')) {
        let value: string = line === 'data' ? '' : line.substring(5);
        if (value.startsWith(' ')) {
          value = value.substring(1);
        }
        this.data.push(value);
      }
      newline = this.pending.indexOf('\n');
    }
  }
}
