import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'code-metrics.dart';

final class CodeLine extends LeafRenderObjectWidget {
  const CodeLine({required this.text, required this.metrics, super.key});

  final TextSpan text;
  final CodeMetrics metrics;

  @override
  RenderCodeLine createRenderObject(BuildContext context) =>
      RenderCodeLine(text: text, metrics: metrics);

  @override
  void updateRenderObject(BuildContext context, RenderCodeLine renderObject) {
    renderObject.update(text: text, metrics: metrics);
  }
}

final class RenderCodeLine extends RenderBox {
  RenderCodeLine({required this._text, required this._metrics});

  TextSpan _text;
  CodeMetrics _metrics;
  TextPainter? _painter;

  void update({required TextSpan text, required CodeMetrics metrics}) {
    if (text == _text && metrics.textWidth == _metrics.textWidth) return;
    _text = text;
    _metrics = metrics;
    _painter?.dispose();
    _painter = null;
    markNeedsLayout();
    markNeedsSemanticsUpdate();
  }

  @override
  void dispose() {
    _painter?.dispose();
    super.dispose();
  }

  @override
  void performLayout() {
    _painter ??= _metrics.painterOf(_text);
    size = constraints.biggest;
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..label = _text.toPlainText()
      ..textDirection = TextDirection.ltr;
  }

  @override
  void paint(PaintingContext context, Offset offset) => _painter!.paint(context.canvas, offset);
}
