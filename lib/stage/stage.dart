import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../companion/assistant-provider.dart';
import '../language/generated/copy.dart';
import '../map/project-map.dart';
import '../note/note-page.dart';
import '../reading/reading-provider.dart';
import '../review/review-history.dart';
import '../theme/type.dart';
import '../voice/speech-model-offer.dart';
import '../walk/performer.dart';
import '../walk/walk.dart';
import 'ask-line.dart';
import 'lit-code.dart';
import '../theme/look.dart';
import 'stage-layout.dart';
import 'subtitle.dart';
import 'talk-page.dart';
import 'telling-player.dart';
import 'top-line.dart';
import 'trial-line.dart';

final class Stage extends ConsumerWidget {
  const Stage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = Look.of(context);
    final room = ref.watch(roomProvider.select((state) => state.room));
    return ColoredBox(
      color: look.room,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TopLine(),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              layoutBuilder: (current, previous) =>
                  Stack(fit: StackFit.expand, children: [...previous, ?current]),
              child: switch (room) {
                Room.code => const _OpenCode(),
                Room.map => const ProjectMap(),
                Room.notes => const NotePage(),
                Room.talk => const TalkPage(),
              },
            ),
          ),
          const Padding(
            padding: EdgeInsetsDirectional.only(start: StageLayout.margin, end: 48),
            child: Align(alignment: AlignmentDirectional.centerStart, child: TrialLine()),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(StageLayout.margin, 18, 48, 14),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: room == Room.talk ? const _TalkPlayer() : const Subtitle(),
            ),
          ),
          const Padding(
            padding: EdgeInsetsDirectional.only(start: StageLayout.margin),
            child: Align(alignment: AlignmentDirectional.centerStart, child: SpeechModelProgress()),
          ),
          const Padding(padding: EdgeInsets.only(bottom: 20), child: AskLine()),
        ],
      ),
    );
  }
}

final class _TalkPlayer extends ConsumerWidget {
  const _TalkPlayer();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasPlayer = ref.watch(
      performerProvider.select(
        (performance) => performance.telling.sentences.isNotEmpty && !performance.isSilent,
      ),
    );
    return hasPlayer ? const TellingPlayer() : const SizedBox.shrink();
  }
}

final class _OpenCode extends ConsumerWidget {
  const _OpenCode();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final past = ref.watch(lookBackProvider)?.content;
    final content = past ?? ref.watch(shownContentProvider);
    if (content != null) {
      return Directionality(
        textDirection: TextDirection.ltr,
        child: LitCode(content: content, isPast: past != null),
      );
    }
    if (ref.watch(openPathProvider) != null) return const SizedBox.expand();
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(StageLayout.margin, 12, 48, 0),
      child: Text(
        Copy.of(context).stageNoCode(ref.watch(assistantProvider).label),
        style: Type.body.copyWith(color: Look.of(context).inkSoft, fontSize: 17, height: 26 / 17),
      ),
    );
  }
}
