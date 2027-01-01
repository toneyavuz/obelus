import 'dart:async';

import 'package:flutter_soloud/flutter_soloud.dart';

import 'spoken-sound.dart';

abstract interface class SoundPlayer {
  Duration get position;

  Future<void> open();

  Future<void> play(SpokenSound sound);

  void hold();

  void goOn();

  Future<void> stop();

  void close();
}

final class EngineSoundPlayer implements SoundPlayer {
  static const _fade = Duration(milliseconds: 40);

  final _engine = SoLoud.instance;
  Future<void>? _opening;
  final _clock = Stopwatch();
  AudioSource? _playing;
  SoundHandle? _handle;

  @override
  Duration get position => _clock.elapsed;

  @override
  Future<void> open() async {
    try {
      await (_opening ??= _start());
    } on Exception {
      _opening = null;
      rethrow;
    }
  }

  @override
  Future<void> play(SpokenSound sound) async {
    final (:samples, :sampleRate) = sound;
    if (samples.isEmpty) return;
    final source = _playing = _engine.setBufferStream(
      maxBufferSizeBytes: samples.lengthInBytes,
      bufferingType: BufferingType.released,
      bufferingTimeNeeds: 0,
      sampleRate: sampleRate,
      format: BufferType.f32le,
    );
    _engine
      ..addAudioDataStream(source, samples.buffer.asUint8List(samples.offsetInBytes))
      ..setDataIsEnded(source);
    final isOver = source.allInstancesFinished.first;
    _handle = _engine.play(source);
    _clock
      ..reset()
      ..start();
    await isOver;
    if (_playing == source) await _drop(Duration.zero);
  }

  @override
  void hold() => _pause(isPaused: true);

  @override
  void goOn() => _pause(isPaused: false);

  @override
  Future<void> stop() => _drop(_fade);

  @override
  void close() {
    _playing = null;
    if (_opening != null) unawaited(_engine.deinitAsync());
    _opening = null;
  }

  // Bluetooth headphones swallow the first word when the loudspeaker was off, so it stays on between
  // the sentences.
  Future<void> _start() {
    _engine.setAudioDeviceIdleTimeout(null);
    return _engine.init(channels: Channels.mono);
  }

  void _pause({required bool isPaused}) {
    final handle = _handle;
    if (handle == null || _playing == null) return;
    _engine.setPause(handle, isPaused);
    isPaused ? _clock.stop() : _clock.start();
  }

  Future<void> _drop(Duration fade) async {
    final source = _playing;
    _playing = null;
    _clock
      ..stop()
      ..reset();
    if (source != null) await _engine.disposeSource(source, fadeOut: fade);
  }
}
