import 'dart:async';

import 'sound-player.dart';
import 'sound-shape.dart';
import 'speaking-voice.dart';
import 'spoken-sound.dart';
import 'voice-maker.dart';

const _releaseAfter = Duration(minutes: 5);
const _mostKept = 24;

final class NaturalVoice implements SpeakingVoice {
  NaturalVoice({required this._speaker, required this._openMaker, required this._player});

  final int Function() _speaker;
  final Future<VoiceMaker> Function() _openMaker;
  final SoundPlayer _player;
  final Map<VoiceOrder, Future<SpokenSound>> _sounds = {};
  final Map<VoiceOrder, SpokenSound> _made = {};
  Future<VoiceMaker>? _maker;
  Timer? _releasing;
  int _turn = 0;
  int _cuts = 0;

  @override
  Duration get position => _player.position;

  @override
  Future<SoundShape> prepare(String text, String locale) async =>
      SoundShape.ofSound(await _soundOf(_orderOf(text, locale)));

  @override
  Future<void> say(String text, String locale) async {
    final cuts = _cuts;
    final sound = await _soundOf(_orderOf(text, locale));
    await _player.open();
    if (cuts == _cuts) await _player.play(sound);
  }

  @override
  void hold() => _player.hold();

  @override
  void goOn() => _player.goOn();

  @override
  Future<void> cut() async {
    _cuts++;
    await _player.stop();
  }

  @override
  Future<void> stop() async {
    _turn++;
    _sounds.clear();
    unawaited(_maker?.then((maker) => maker.dropOrders(), onError: (Object _) {}));
    await cut();
  }

  @override
  void close() {
    _turn++;
    _cuts++;
    _sounds.clear();
    _made.clear();
    _release();
  }

  VoiceOrder _orderOf(String text, String locale) =>
      (text: text, language: locale.split('-').first, speaker: _speaker());

  Future<SpokenSound> _soundOf(VoiceOrder order) async {
    try {
      final sound = _made.remove(order) ?? await (_sounds[order] ??= _make(order));
      _made[order] = sound;
      if (_made.length > _mostKept) _made.remove(_made.keys.first);
      return sound;
    } finally {
      _sounds.remove(order)?.ignore();
    }
  }

  Future<SpokenSound> _make(VoiceOrder order) async {
    final turn = _turn;
    _releasing?.cancel();
    _releasing = Timer(_releaseAfter, _release);
    _player.open().ignore();
    try {
      final maker = await (_maker ??= _openMaker());
      if (turn != _turn) throw const OrderDropped();
      return await maker.make(order);
    } on VoiceFailure {
      _maker = null;
      rethrow;
    }
  }

  void _release() {
    _releasing?.cancel();
    final maker = _maker;
    _maker = null;
    unawaited(maker?.then((maker) => maker.close(), onError: (Object _) {}));
    _player.close();
  }
}
