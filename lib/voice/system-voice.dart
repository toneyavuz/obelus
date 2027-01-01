import 'dart:io';

import 'package:flutter_tts/flutter_tts.dart';

import 'sound-shape.dart';
import 'speaking-voice.dart';

SpeakingVoice openSystemVoice() => Platform.isLinux ? _SpeechDispatcher() : _SystemVoice();

final class _SystemVoice implements SpeakingVoice {
  static const _qualities = ['premium', 'enhanced'];

  final _speech = FlutterTts();
  final Map<String, Map<String, String>?> _chosen = {};
  final _clock = Stopwatch();

  @override
  Duration get position => _clock.elapsed;

  @override
  Future<SoundShape> prepare(String text, String locale) async => SoundShape.ofWords(text);

  @override
  Future<void> say(String text, String locale) async {
    await _speech.awaitSpeakCompletion(true);
    await _speech.setLanguage(locale);
    final voice = _chosen.containsKey(locale)
        ? _chosen[locale]
        : _chosen[locale] = await _bestVoice(locale);
    if (voice != null) await _speech.setVoice(voice);
    _clock
      ..reset()
      ..start();
    await _speech.speak(text);
    _clock.stop();
  }

  @override
  void hold() {}

  @override
  void goOn() {}

  @override
  Future<void> cut() => stop();

  @override
  Future<void> stop() async {
    if (_clock.isRunning) await _speech.stop();
    _clock.stop();
  }

  @override
  void close() {}

  Future<Map<String, String>?> _bestVoice(String locale) async {
    final voices = [
      for (final voice in await _speech.getVoices as List<Object?>)
        if (voice is Map<Object?, Object?> && voice['locale'] == locale)
          voice.map((key, value) => MapEntry('$key', '$value')),
    ];
    for (final quality in _qualities) {
      for (final voice in voices) {
        if (voice['quality'] == quality) return voice;
      }
    }
    return null;
  }
}

final class _SpeechDispatcher implements SpeakingVoice {
  final _clock = Stopwatch();

  @override
  Duration get position => _clock.elapsed;

  @override
  Future<SoundShape> prepare(String text, String locale) async => SoundShape.ofWords(text);

  @override
  Future<void> say(String text, String locale) async {
    final process = await Process.start('spd-say', ['-w', '-l', locale.split('-').first, text]);
    _clock
      ..reset()
      ..start();
    await process.exitCode;
    _clock.stop();
  }

  @override
  void hold() {}

  @override
  void goOn() {}

  @override
  Future<void> cut() => stop();

  @override
  Future<void> stop() async {
    if (_clock.isRunning) await Process.run('spd-say', ['-S']);
    _clock.stop();
  }

  @override
  void close() {}
}
