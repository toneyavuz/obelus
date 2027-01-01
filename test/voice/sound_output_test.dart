import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/voice/sound-output.dart';

Map<String, Object?> mac(String transport, String source, {bool hasMicrophone = false}) => {
  'transport': transport,
  'source': source,
  'hasMicrophone': hasMicrophone,
};

const sinks = '''
[
  {"name": "speakers", "active_port": "analog-output-speaker", "properties": {}},
  {"name": "jack", "active_port": "analog-output-headphones", "properties": {}},
  {"name": "buds", "active_port": null, "properties": {"device.form_factor": "headset"}},
  {"name": "monitor", "properties": {"device.form_factor": "monitor"}}
]
''';

void main() {
  test('knows a headset from a loudspeaker on a Mac', () {
    expect(readMacOutput(mac('bltn', 'ispk'))?.isHeadset, isFalse);
    expect(readMacOutput(mac('bltn', 'hdpn'))?.isHeadset, isTrue);
    expect(readMacOutput(mac('blue', '', hasMicrophone: true))?.isHeadset, isTrue);
    expect(readMacOutput(mac('blue', ''))?.isHeadset, isFalse);
    expect(readMacOutput(mac('hdmi', '', hasMicrophone: true))?.isHeadset, isFalse);
    expect(readMacOutput(null), isNull);
  });

  test('knows a headset from a loudspeaker on Linux', () {
    bool? isHeadset(String name) => readPulseOutput(name, jsonDecode(sinks))?.isHeadset;
    expect(isHeadset('speakers'), isFalse);
    expect(isHeadset('jack'), isTrue);
    expect(isHeadset('buds'), isTrue);
    expect(isHeadset('monitor'), isFalse);
    expect(isHeadset('gone'), isNull);
  });
}
