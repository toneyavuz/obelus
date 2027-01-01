import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/code/code-metrics.dart';
import 'package:obelus/code/code-sliver.dart';
import 'package:obelus/theme/code-font.dart';

void main() {
  testWidgets('keeps the first line below the top edge when the lines are drawn again', (
    tester,
  ) async {
    final layout = CodeLayout(
      lines: const ['one', 'two', 'three'],
      metrics: CodeMetrics(font: const CodeFont(size: 13), width: 600, lineCount: 3),
    );
    Widget draw(String mark) => Directionality(
      textDirection: TextDirection.ltr,
      child: CustomScrollView(
        slivers: [
          SliverCodeLines(
            layout: layout,
            delegate: SliverChildBuilderDelegate(
              childCount: layout.lines.length,
              (context, index) => Text('$mark $index'),
            ),
          ),
        ],
      ),
    );

    await tester.pumpWidget(draw('light'));
    final first = tester.getTopLeft(find.text('light 0')).dy;
    expect(first, CodeMetrics.topPadding);

    await tester.pumpWidget(draw('dark'));
    expect(tester.getTopLeft(find.text('dark 0')).dy, first);
    expect(tester.getTopLeft(find.text('dark 1')).dy, first + layout.metrics.rowHeight);
  });
}
