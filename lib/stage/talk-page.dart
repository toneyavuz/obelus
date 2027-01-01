import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart' show TalkLine;

import '../companion/companion.dart';
import '../language/generated/copy.dart';
import '../shared/button.dart';
import '../shared/icon.dart';
import '../theme/code-font.dart';
import '../theme/type.dart';
import '../theme/look.dart';
import 'place-link.dart';
import 'remark-text.dart';
import 'stage-layout.dart';

const _listenWidth = 36.0;

final class TalkPage extends ConsumerWidget {
  const TalkPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = Look.of(context);
    final lines = ref.watch(companionProvider.select((talk) => talk.lines));
    if (lines.isEmpty) {
      return Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(StageLayout.margin, 12, 48, 0),
        child: Text(
          Copy.of(context).talkNone,
          style: Type.body.copyWith(color: look.inkSoft, fontSize: 17, height: 26 / 17),
        ),
      );
    }
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsetsDirectional.fromSTEB(StageLayout.margin - _listenWidth, 24, 48, 24),
      itemCount: lines.length,
      itemBuilder: (context, index) => _Spoken(lines[lines.length - 1 - index]),
    );
  }
}

final class _Spoken extends ConsumerWidget {
  const _Spoken(this.line);

  final TalkLine line;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = Look.of(context);
    final TalkLine(:text, :place, :isReviewer) = line;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: _listenWidth,
            child: isReviewer
                ? null
                : IconAction(
                    glyph: Glyph.play,
                    tooltip: Copy.of(context).talkListen,
                    size: 28,
                    onPressed: () => ref.read(companionProvider.notifier).sayAgain(line),
                  ),
          ),
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RemarkText(
                    [(text: text, place: place)],
                    style: Type.body.copyWith(
                      color: isReviewer ? look.person : look.companion,
                      fontSize: CodeFont.of(context).textSize,
                      height: 1.6,
                    ),
                  ),
                  if (place != null) PlaceLink(place),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
