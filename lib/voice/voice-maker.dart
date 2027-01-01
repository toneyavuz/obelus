import 'dart:async';
import 'dart:isolate';

import 'package:sherpa_onnx/sherpa_onnx.dart';

import 'spoken-sound.dart';

typedef VoiceFiles = ({
  String durationPredictor,
  String textEncoder,
  String vectorEstimator,
  String vocoder,
  String settings,
  String letters,
  String speakers,
});

typedef VoiceOrder = ({String text, String language, int speaker});

final class VoiceFailure implements Exception {
  const VoiceFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

final class OrderDropped implements Exception {
  const OrderDropped();
}

abstract interface class VoiceMaker {
  Future<SpokenSound> make(VoiceOrder order);

  void dropOrders();

  void close();
}

final class IsolateVoiceMaker implements VoiceMaker {
  IsolateVoiceMaker._(this._orders, this._answers);

  final SendPort _orders;
  final StreamIterator<Object?> _answers;
  Future<void> _lastOrder = Future.value();
  bool _isGone = false;
  int _round = 0;

  static Future<VoiceMaker> start(VoiceFiles files) async {
    final port = ReceivePort();
    await Isolate.spawn(
      _work,
      (files: files, answers: port.sendPort),
      onError: port.sendPort,
      onExit: port.sendPort,
      debugName: 'voice',
    );
    final answers = StreamIterator<Object?>(port);
    await answers.moveNext();
    return switch (answers.current) {
      final SendPort orders => IsolateVoiceMaker._(orders, answers),
      final other => throw VoiceFailure('the voice did not start: $other'),
    };
  }

  @override
  Future<SpokenSound> make(VoiceOrder order) {
    final round = _round;
    final making = _lastOrder.then(
      (_) => round == _round ? _order(order) : throw const OrderDropped(),
    );
    _lastOrder = making.then<void>((_) {}, onError: (Object _) {});
    return making;
  }

  @override
  void dropOrders() => _round++;

  @override
  void close() {
    _isGone = true;
    _orders.send(null);
    unawaited(_answers.cancel());
  }

  Future<SpokenSound> _order(VoiceOrder order) async {
    if (_isGone) throw const VoiceFailure('the voice is gone');
    _orders.send(order);
    final answer = await _answers.moveNext() ? _answers.current : null;
    if (answer case (final TransferableTypedData samples, final int sampleRate)) {
      return (samples: samples.materialize().asFloat32List(), sampleRate: sampleRate);
    }
    _isGone = true;
    throw VoiceFailure('the voice stopped: $answer');
  }
}

const _threads = 2;
const _steps = 8;
const _speed = 1.1;

void _work(({VoiceFiles files, SendPort answers}) start) {
  initBindings();
  final files = start.files;
  final speech = OfflineTts(
    OfflineTtsConfig(
      model: OfflineTtsModelConfig(
        numThreads: _threads,
        supertonic: OfflineTtsSupertonicModelConfig(
          durationPredictor: files.durationPredictor,
          textEncoder: files.textEncoder,
          vectorEstimator: files.vectorEstimator,
          vocoder: files.vocoder,
          ttsJson: files.settings,
          unicodeIndexer: files.letters,
          voiceStyle: files.speakers,
        ),
      ),
    ),
  );
  final orders = ReceivePort();
  orders.listen((order) {
    if (order is! VoiceOrder) {
      speech.free();
      return orders.close();
    }
    final made = speech.generateWithConfig(
      text: order.text,
      config: OfflineTtsGenerationConfig(
        sid: order.speaker,
        speed: _speed,
        numSteps: _steps,
        extra: {'lang': order.language},
      ),
    );
    final (:samples, :sampleRate) = tighten((samples: made.samples, sampleRate: made.sampleRate));
    start.answers.send((TransferableTypedData.fromList([samples]), sampleRate));
  });
  start.answers.send(orders.sendPort);
}
