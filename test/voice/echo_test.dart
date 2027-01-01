import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/voice/echo.dart';

void main() {
  test('tells the own voice from the person, in every script', () {
    expect(isEcho('此文件已更改', '自您上次批准以来，此文件已更改。', 'zh-CN'), isTrue);
    expect(isEcho('为什么要这样做', '自您上次批准以来，此文件已更改。', 'zh-CN'), isFalse);
    expect(isEcho('यह फ़ाइल बदल गई', 'आपकी मंज़ूरी के बाद यह फ़ाइल बदल गई है।', 'hi-IN'), isTrue);
    expect(isEcho('इसे क्यों बदला', 'आपकी मंज़ूरी के बाद यह फ़ाइल बदल गई है।', 'hi-IN'), isFalse);
  });
}
