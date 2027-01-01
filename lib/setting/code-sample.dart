import 'package:flutter/widgets.dart';

import '../code/code-color.dart';
import '../code/code-paint.dart';
import '../shared/field-size.dart';
import '../theme/code-font.dart';
import '../theme/look.dart';

const _sample = '''
export class DayService {
  // money never comes from thin air
  async close(sales: Sale[]) {
    if (sales.length === 0) return 0;
    return round(sum(sales), 2);
  }
}''';
const _litLine = 3;
const _edge = 3.0;
const _around = 12.0;

final class CodeSample extends StatelessWidget {
  const CodeSample({super.key});

  static final _lines = _sample.split('\n');
  static final _colors = colorize(_sample, 'typescript');

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final font = CodeFont.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: _around),
      clipBehavior: Clip.antiAlias,
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: look.edge),
        borderRadius: BorderRadius.circular(fieldRadius),
      ),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(fieldRadius)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, line) in _lines.indexed)
            Container(
              height: font.rowHeight,
              padding: const EdgeInsets.only(left: _around),
              decoration: BoxDecoration(
                color: index == _litLine ? look.band : null,
                border: Border(
                  left: BorderSide(
                    color: index == _litLine ? look.gold : const Color(0x00000000),
                    width: _edge,
                  ),
                ),
              ),
              child: Text.rich(
                textDirection: TextDirection.ltr,
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${index + 1}  ',
                      style: font.style.copyWith(color: look.inkFaint),
                    ),
                    paintCode(line, _colors[index], style: font.style, look: look),
                  ],
                ),
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.clip,
              ),
            ),
        ],
      ),
    );
  }
}
