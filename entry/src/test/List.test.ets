import localUnitTest from './LocalUnit.test';
import sseParserTest from './SseParser.test';
import webDeltaReducerTest from './WebDeltaReducer.test';

import webFeatureGatewayTest from './WebFeatureGateway.test';

export default function testsuite() {
  localUnitTest();
  sseParserTest();
  webDeltaReducerTest();
  webFeatureGatewayTest();
}
