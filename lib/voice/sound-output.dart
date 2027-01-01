import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _channel = MethodChannel('obelus/sound');
const _wired = 'bltn';
const _bluetooth = {'blue', 'blea'};
const _headphones = 'hdpn';

final _headsetPort = RegExp('headphone|headset', caseSensitive: false);

typedef SoundOutput = ({String name, bool isHeadset});

final soundOutputProvider = Provider<Future<SoundOutput?> Function()>((ref) => _describeOutput);

Future<SoundOutput?> _describeOutput() async {
  try {
    if (Platform.isMacOS) {
      return readMacOutput(await _channel.invokeMapMethod<String, Object?>('describeOutput'));
    }
    if (Platform.isLinux) {
      final [name, sinks] = await Future.wait([
        Process.run('pactl', ['get-default-sink']),
        Process.run('pactl', ['--format=json', 'list', 'sinks']),
      ]);
      return readPulseOutput((name.stdout as String).trim(), jsonDecode(sinks.stdout as String));
    }
  } on Exception {
    return null;
  }
  return null;
}

SoundOutput? readMacOutput(Map<String, Object?>? output) => switch (output) {
  {
    'transport': final String transport,
    'source': final String source,
    'hasMicrophone': final bool hasMicrophone,
  } =>
    (
      name: '$transport $source $hasMicrophone',
      isHeadset:
          (transport == _wired && source == _headphones) ||
          (_bluetooth.contains(transport) && hasMicrophone),
    ),
  _ => null,
};

SoundOutput? readPulseOutput(String name, Object? sinks) {
  if (sinks is! List<Object?>) return null;
  final sink = sinks.whereType<Map<String, Object?>>().where((sink) => sink['name'] == name);
  if (sink.isEmpty) return null;
  final port = '${sink.first['active_port']}';
  final form = switch (sink.first['properties']) {
    {'device.form_factor': final String form} => form,
    _ => '',
  };
  return (
    name: '$name $port',
    isHeadset: _headsetPort.hasMatch(port) || _headsetPort.hasMatch(form),
  );
}

final class TalkingOver extends Notifier<bool> {
  SoundOutput? _output;
  String? _echoing;

  @override
  bool build() => false;

  Future<void> look() async {
    final output = _output = await ref.read(soundOutputProvider)();
    if (!ref.mounted) return;
    state = output != null && output.isHeadset && output.name != _echoing;
  }

  void giveUp() {
    _echoing = _output?.name;
    state = false;
  }
}

final canTalkOverProvider = NotifierProvider<TalkingOver, bool>(TalkingOver.new);
