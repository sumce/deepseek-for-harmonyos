import { FeatureMode, WebFeature, findWebFeature } from './WebFeatures';
import { SseParser, SseEvent } from '../chat/SseParser';
import { WebDeltaReducer } from '../chat/WebDeltaReducer';
import { WebMessage } from '../chat/WebModels';

// Implement only with a verified, authorized service integration.
// No credentials or transport implementation are supplied by this module.
export interface AuthorizedFeatureTransport {
  supports(id: string): boolean;
  request(id: string, payload: Object | null): Promise<Object | null>;
  stream(id: string, payload: Object | null, onChunk: (chunk: string) => void): Promise<void>;
}

export enum StreamState {
  COMPLETE = 'complete',
  INCOMPLETE = 'incomplete',
  FAILED = 'failed'
}

export interface FeatureStreamResult {
  state: StreamState;
  message?: WebMessage;
  title: string;
  malformed: number;
  unsupported: number;
  autoResume: boolean;
}

export class WebFeatureGateway {
  private transport?: AuthorizedFeatureTransport;

  constructor(transport?: AuthorizedFeatureTransport) {
    this.transport = transport;
  }

  isAvailable(id: string): boolean {
    const feature: WebFeature | undefined = findWebFeature(id);
    const transport: AuthorizedFeatureTransport | undefined = this.transport;
    if (!feature || !transport) {
      return false;
    }
    if (feature.mode !== FeatureMode.REQUEST && feature.mode !== FeatureMode.STREAM) {
      return false;
    }
    return transport.supports(id);
  }

  async request(id: string, payload: Object | null = null): Promise<Object | null> {
    const feature: WebFeature | undefined = findWebFeature(id);
    const transport: AuthorizedFeatureTransport | undefined = this.transport;
    if (!feature || feature.mode !== FeatureMode.REQUEST || !transport || !this.isAvailable(id)) {
      throw new Error('当前功能未接通');
    }
    return await transport.request(id, payload);
  }

  async stream(id: string, payload: Object | null,
    onUpdate: (result: FeatureStreamResult) => void): Promise<FeatureStreamResult> {
    const feature: WebFeature | undefined = findWebFeature(id);
    const transport: AuthorizedFeatureTransport | undefined = this.transport;
    if (!feature || feature.mode !== FeatureMode.STREAM || !transport || !this.isAvailable(id)) {
      throw new Error('当前流式功能未接通');
    }
    const parser: SseParser = new SseParser();
    const reducer: WebDeltaReducer = new WebDeltaReducer();
    let accepting: boolean = true;
    let failed: boolean = false;
    try {
      await transport.stream(id, payload, (chunk: string): void => {
        if (!accepting) {
          return;
        }
        parser.feedEvents(chunk, (event: SseEvent): void => {
          if (reducer.closed) {
            return;
          }
          reducer.accept(event);
          onUpdate(this.result(reducer, StreamState.INCOMPLETE));
        });
      });
    } catch (_) {
      failed = true;
    } finally {
      accepting = false;
    }
    let state: StreamState = StreamState.INCOMPLETE;
    if (failed) {
      state = StreamState.FAILED;
    } else if (reducer.closed && reducer.response && !reducer.autoResume &&
      reducer.malformed === 0 && reducer.unsupported === 0 &&
      !reducer.response.has_pending_fragment) {
      state = StreamState.COMPLETE;
    }
    return this.result(reducer, state);
  }

  private result(reducer: WebDeltaReducer, state: StreamState): FeatureStreamResult {
    const result: FeatureStreamResult = {
      state: state,
      title: reducer.title,
      malformed: reducer.malformed,
      unsupported: reducer.unsupported,
      autoResume: reducer.autoResume
    };
    if (reducer.response) {
      // Each callback owns a snapshot; later reducer updates must not mutate it.
      result.message = JSON.parse(JSON.stringify(reducer.response)) as WebMessage;
    }
    return result;
  }
}
