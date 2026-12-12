import { describe, it, expect } from '@ohos/hypium';
import { WEB_FEATURES } from '../main/ets/services/WebFeatures';
import { AuthorizedFeatureTransport, FeatureStreamResult, StreamState,
  WebFeatureGateway } from '../main/ets/services/WebFeatureGateway';

class FixtureTransport implements AuthorizedFeatureTransport {
  close: boolean;
  fail: boolean;

  constructor(close: boolean, fail: boolean = false) {
    this.close = close;
    this.fail = fail;
  }

  supports(id: string): boolean {
    return id === 'chat.generate' || id === 'session.list';
  }

  async request(id: string, payload: Object | null): Promise<Object | null> {
    return null;
  }

  async stream(id: string, payload: Object | null, onChunk: (chunk: string) => void): Promise<void> {
    onChunk('data: {"v":{"response":{"message_id":1,"parent_id":null,"role":"ASSISTANT","status":"FINISHED","fragments":[{"id":1,"type":"RESPONSE","content":"a"}]}}}\n\n');
    onChunk('data: {"p":"response/fragments/0/content","o":"APPEND","v":"b"}\n\n');
    if (this.close) {
      onChunk('event: close\ndata: {"auto_resume":false}\n\n');
    }
    if (this.fail) {
      throw new Error('synthetic transport failure');
    }
  }
}

export default function webFeatureGatewayTest() {
  describe('WebFeatureGateway', () => {
    it('has unique capability IDs', 0, () => {
      const ids: string[] = [];
      WEB_FEATURES.forEach((feature) => {
        expect(ids.indexOf(feature.id)).assertEqual(-1);
        ids.push(feature.id);
      });
    });
    it('fails closed when no transport is supplied', 0, async () => {
      const gateway: WebFeatureGateway = new WebFeatureGateway();
      expect(gateway.isAvailable('session.list')).assertFalse();
      let rejected: boolean = false;
      try {
        await gateway.request('session.list');
      } catch (_) {
        rejected = true;
      }
      expect(rejected).assertTrue();
    });
    it('does not expose account operations through business transport', 0, () => {
      const gateway: WebFeatureGateway = new WebFeatureGateway(new FixtureTransport(true));
      expect(gateway.isAvailable('account.signIn')).assertFalse();
      expect(gateway.isAvailable('session.list')).assertTrue();
      expect(gateway.isAvailable('unknown')).assertFalse();
    });
    it('keeps EOF without close incomplete', 0, async () => {
      const gateway: WebFeatureGateway = new WebFeatureGateway(new FixtureTransport(false));
      const result: FeatureStreamResult = await gateway.stream('chat.generate', null, () => {});
      expect(result.state).assertEqual(StreamState.INCOMPLETE);
      expect(result.message?.fragments[0].content).assertEqual('ab');
    });
    it('preserves snapshots and recognizes a clean close', 0, async () => {
      const gateway: WebFeatureGateway = new WebFeatureGateway(new FixtureTransport(true));
      const updates: FeatureStreamResult[] = [];
      const result: FeatureStreamResult = await gateway.stream('chat.generate', null,
        (update: FeatureStreamResult): void => { updates.push(update); });
      expect(result.state).assertEqual(StreamState.COMPLETE);
      expect(result.message?.fragments[0].content).assertEqual('ab');
      expect(updates[0].message?.fragments[0].content).assertEqual('a');
    });
    it('preserves partial text on transport failure', 0, async () => {
      const gateway: WebFeatureGateway = new WebFeatureGateway(new FixtureTransport(false, true));
      const result: FeatureStreamResult = await gateway.stream('chat.generate', null, () => {});
      expect(result.state).assertEqual(StreamState.FAILED);
      expect(result.message?.fragments[0].content).assertEqual('ab');
    });
  });
}
