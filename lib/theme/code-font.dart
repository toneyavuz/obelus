import 'package:flutter/widgets.dart';

import 'look-scope.dart';
import 'type.dart';

@immutable
final class CodeFont {
  const CodeFont({
    this.family = defaultFamily,
    this.size = 15,
    this.lineHeight = 1.6,
    this.hasLigatures = false,
  });

  static const defaultFamily = Type.codeFont;
  static const bundled = [defaultFamily, 'JetBrains Mono', 'Fira Code'];

  static const _withoutLigatures = [FontFeature.disable('liga'), FontFeature.disable('calt')];

  final String family;
  final double size;
  final double lineHeight;
  final bool hasLigatures;

  double get rowHeight => _rowHeightAt(size);

  double get speechSize => (size * 1.3).roundToDouble();

  double get textSize => (size * 1.1).roundToDouble();

  TextStyle get style => at(size);

  TextStyle at(double size) => TextStyle(
    fontFamily: family,
    fontFamilyFallback: const [defaultFamily],
    fontSize: size,
    height: _rowHeightAt(size) / size,
    fontWeight: Type.regular,
    fontFeatures: hasLigatures ? null : _withoutLigatures,
    leadingDistribution: TextLeadingDistribution.even,
    decoration: TextDecoration.none,
  );

  double _rowHeightAt(double size) => (size * lineHeight).roundToDouble();

  static CodeFont of(BuildContext context) => LookScope.of(context).codeFont;

  @override
  bool operator ==(Object other) =>
      other is CodeFont &&
      other.family == family &&
      other.size == size &&
      other.lineHeight == lineHeight &&
      other.hasLigatures == hasLigatures;

  @override
  int get hashCode => Object.hash(family, size, lineHeight, hasLigatures);
}
