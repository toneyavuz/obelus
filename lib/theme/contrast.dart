import 'dart:math';
import 'dart:ui';

const _step = 0.04;

double contrastOf(Color one, Color other) {
  final (first, second) = (one.computeLuminance(), other.computeLuminance());
  return (max(first, second) + 0.05) / (min(first, second) + 0.05);
}

Color mix(Color ground, Color paint, double share) => Color.lerp(ground, paint, share)!;

extension Readable on Color {
  Color standingOutFrom(Color ground, double contrast, {required Color towards}) {
    var color = this;
    for (var share = 0.0; share < 1 && contrastOf(color, ground) < contrast; share += _step) {
      color = mix(this, towards, share + _step);
    }
    return color;
  }
}
