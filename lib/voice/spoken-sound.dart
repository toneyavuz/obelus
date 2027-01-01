import 'dart:math';
import 'dart:typed_data';

typedef SpokenSound = ({Float32List samples, int sampleRate});

const _silence = 0.012;
const _lead = 0.03;
const _pause = 0.2;
const _gain = 2.0;

SpokenSound tighten(SpokenSound sound) {
  final (:samples, :sampleRate) = sound;
  final first = samples.indexWhere((sample) => sample.abs() > _silence);
  if (first == -1) return (samples: Float32List(0), sampleRate: sampleRate);
  final last = samples.lastIndexWhere((sample) => sample.abs() > _silence);
  final start = max(0, first - (_lead * sampleRate).round());
  final end = min(samples.length, last + (_pause * sampleRate).round());
  final kept = Float32List(end - start);
  for (var index = 0; index < kept.length; index++) {
    kept[index] = (samples[start + index] * _gain).clamp(-1.0, 1.0);
  }
  return (samples: kept, sampleRate: sampleRate);
}
