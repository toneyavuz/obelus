import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';

import 'hearing-state.dart';

const _sampleRate = 16000;

final class MicrophoneFailure implements Exception {
  const MicrophoneFailure(this.problem);

  final HearingProblem problem;
}

abstract interface class Microphone {
  Stream<HearingProblem> get losses;

  Future<Stream<Uint8List>> open();

  Future<void> close();
}

final microphoneProvider = Provider<Microphone>((ref) => _RecorderMicrophone());

final class _RecorderMicrophone implements Microphone {
  late final _recorder = AudioRecorder();

  @override
  Stream<HearingProblem> get losses => _recorder.onStateChanged().expand(
    (state) => switch (state) {
      RecordState.record => const [],
      RecordState.pause => const [HearingProblem.noMicrophone],
      RecordState.stop => const [HearingProblem.interrupted],
    },
  );

  @override
  Future<Stream<Uint8List>> open() async {
    try {
      if (!await _recorder.hasPermission()) throw const MicrophoneFailure(HearingProblem.blocked);
      if ((await _recorder.listInputDevices()).isEmpty) {
        throw const MicrophoneFailure(HearingProblem.noMicrophone);
      }
      return await _recorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: _sampleRate,
          numChannels: 1,
          audioRouteChange: AudioRouteChangeMode.follow,
        ),
      );
    } on PlatformException {
      throw const MicrophoneFailure(HearingProblem.noMicrophone);
    }
  }

  @override
  Future<void> close() => _recorder.stop();
}
