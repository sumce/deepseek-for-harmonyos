import { SseEvent } from './SseParser';
import { Fragment, SearchResult, WebMessage } from './WebModels';

interface Snapshot {
  response?: WebMessage;
}

interface Ready {
  request_message_id: number;
  response_message_id: number;
}

interface TitleEvent {
  content?: string;
  title?: string;
}

type PatchValue = string | number | boolean | null | Object | Object[];

interface Patch {
  p?: string;
  o?: string;
  v: PatchValue;
}

// Deliberately typed, allowlisted subset: no arbitrary object-path writes.
// Unknown fields are counted instead of being treated as successful updates.
export class WebDeltaReducer {
  response?: WebMessage;
  requestMessageId: number = -1;
  responseMessageId: number = -1;
  title: string = '';
  closed: boolean = false;
  unsupported: number = 0;
  private previousPath: string = '';
  private previousOp: string = 'SET';

  accept(frame: SseEvent): void {
    if (frame.event === 'close') {
      this.closed = true;
      return;
    }
    if (frame.event === 'ready') {
      const ready: Ready = JSON.parse(frame.data) as Ready;
      this.requestMessageId = ready.request_message_id;
      this.responseMessageId = ready.response_message_id;
      return;
    }
    if (frame.event === 'title') {
      const title: TitleEvent = JSON.parse(frame.data) as TitleEvent;
      this.title = title.content ?? title.title ?? '';
      return;
    }
    if (frame.event !== 'message') {
      return;
    }
    const patch: Patch = JSON.parse(frame.data) as Patch;
    if (!this.response && patch.p === undefined) {
      const snapshot: Snapshot = patch.v as Snapshot;
      if (snapshot && snapshot.response && Array.isArray(snapshot.response.fragments)) {
        this.response = snapshot.response;
        this.previousPath = '';
        this.previousOp = 'SET';
        return;
      }
    }
    const path: string = patch.p ?? this.previousPath;
    const op: string = patch.o ?? this.previousOp;
    this.previousPath = path;
    this.previousOp = op;
    this.apply(path, op, patch.v);
  }

  private apply(path: string, op: string, value: PatchValue): void {
    const message: WebMessage | undefined = this.response;
    if (!message) {
      this.unsupported++;
      return;
    }
    if (op === 'BATCH') {
      if (!Array.isArray(value)) {
        this.unsupported++;
        return;
      }
      const children: Patch[] = value as Patch[];
      children.forEach((child: Patch) => {
        const childPath: string = child.p ?? '';
        this.apply(path.length > 0 ? path + '/' + childPath : childPath, child.o ?? 'SET', child.v);
      });
      return;
    }
    if (path === 'response/fragments' && Array.isArray(value)) {
      if (op === 'APPEND') {
        message.fragments = message.fragments.concat(value as Fragment[]);
      } else if (op === 'SET') {
        message.fragments = value as Fragment[];
      } else {
        this.unsupported++;
      }
      return;
    }
    if (path === 'response/status' && op === 'SET' && typeof value === 'string') {
      message.status = value;
      return;
    }
    if (path === 'response/accumulated_token_usage' && op === 'SET' && typeof value === 'number') {
      message.accumulated_token_usage = value;
      return;
    }
    if (path === 'response/has_pending_fragment' && op === 'SET' && typeof value === 'boolean') {
      message.has_pending_fragment = value;
      return;
    }
    if (path === 'response/conversation_mode' && op === 'SET' && typeof value === 'string') {
      message.conversation_mode = value;
      return;
    }
    const match: RegExpMatchArray | null = path.match(/^response\/fragments\/(-?\d+)\/(content|elapsed_secs|status|results|result|references)$/);
    if (!match) {
      this.unsupported++;
      return;
    }
    const offset: number = Number(match[1]);
    const index: number = offset < 0 ? message.fragments.length + offset : offset;
    const fragment: Fragment | undefined = message.fragments[index];
    if (!fragment) {
      this.unsupported++;
      return;
    }
    switch (match[2]) {
      case 'content':
        if (typeof value === 'string' && (op === 'APPEND' || op === 'SET')) {
          fragment.content = op === 'APPEND' ? (fragment.content ?? '') + value : value;
          return;
        }
        break;
      case 'elapsed_secs':
        if (op === 'SET' && typeof value === 'number') {
          fragment.elapsed_secs = value;
          return;
        }
        if (op === 'SET' && value === null) {
          fragment.elapsed_secs = null;
          return;
        }
        break;
      case 'status':
        if (op === 'SET' && typeof value === 'string') {
          fragment.status = value;
          return;
        }
        break;
      case 'results':
        if (op === 'SET' && Array.isArray(value)) {
          fragment.results = value as SearchResult[];
          return;
        }
        break;
      case 'result':
        if (op === 'SET' && value !== null && typeof value === 'object') {
          fragment.result = value as SearchResult;
          return;
        }
        break;
      case 'references':
        if (Array.isArray(value) && (op === 'SET' || op === 'APPEND')) {
          fragment.references = op === 'APPEND' ? (fragment.references ?? []).concat(value as Object[]) :
            value as Object[];
          return;
        }
        break;
    }
    this.unsupported++;
  }
}
