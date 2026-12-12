import localUnitTest from './LocalUnit.test';
import sseParserTest from './SseParser.test';

export default function testsuite() {
  localUnitTest();
  sseParserTest();
}
