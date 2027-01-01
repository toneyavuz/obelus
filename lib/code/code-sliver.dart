import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'code-metrics.dart';

final class SliverCodeLines extends SliverMultiBoxAdaptorWidget {
  const SliverCodeLines({required super.delegate, required this.layout, super.key});

  final CodeLayout layout;

  @override
  RenderSliverCodeLines createRenderObject(BuildContext context) =>
      RenderSliverCodeLines(childManager: context as SliverMultiBoxAdaptorElement, layout: layout);

  @override
  void updateRenderObject(BuildContext context, RenderSliverCodeLines renderObject) {
    renderObject.codeLayout = layout;
  }
}

final class RenderSliverCodeLines extends RenderSliverFixedExtentBoxAdaptor {
  RenderSliverCodeLines({required super.childManager, required this._layout});

  CodeLayout _layout;

  set codeLayout(CodeLayout codeLayout) {
    if (identical(codeLayout, _layout)) return;
    _layout = codeLayout;
    markNeedsLayout();
  }

  @override
  double? get itemExtent => null;

  @override
  ItemExtentBuilder get itemExtentBuilder =>
      (index, _) => index < _layout.lines.length ? _layout.heightAt(index) : null;

  @override
  double indexToLayoutOffset(double itemExtent, int index) => _layout.topAt(index);

  @override
  double childScrollOffset(covariant RenderBox child) => _layout.topAt(indexOf(child));

  @override
  int getMinChildIndexForScrollOffset(double scrollOffset, double itemExtent) =>
      _layout.indexAt(scrollOffset);

  @override
  int getMaxChildIndexForScrollOffset(double scrollOffset, double itemExtent) =>
      _layout.indexAt(scrollOffset);

  @override
  double computeMaxScrollOffset(SliverConstraints constraints, double itemExtent) => _layout.height;

  @override
  double estimateMaxScrollOffset(
    SliverConstraints constraints, {
    int? firstIndex,
    int? lastIndex,
    double? leadingScrollOffset,
    double? trailingScrollOffset,
  }) => _layout.height;
}
