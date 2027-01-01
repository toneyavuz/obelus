import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart' show Assistant, Standing, TalkLine;

import '../companion/assistant-provider.dart';
import '../companion/companion-state.dart';
import '../companion/companion.dart';
import '../language/generated/copy.dart';
import '../project/project-provider.dart';
import '../reading/reading-provider.dart';
import '../shared/format.dart';
import '../theme/code-font.dart';
import '../theme/type.dart';
import '../voice/hearing-state.dart';
import '../voice/hearing.dart';
import '../walk/performer.dart';
import '../walk/walk.dart';
import '../theme/look.dart';
import 'next-step.dart';
import 'remark-text.dart';
import 'replies.dart';
import 'telling-player.dart';
import 'waiting-bar.dart';

const _width = 860.0;
const _playerWidth = 1120.0;
const _mostLines = 5;
const _mostLinesOnMap = 9;
const _lineHeight = 1.45;

TextStyle _speechOf(BuildContext context, Color color) => Type.body.copyWith(
  color: color,
  fontSize: CodeFont.of(context).speechSize,
  height: _lineHeight,
  fontWeight: Type.medium,
);

final class Subtitle extends ConsumerWidget {
  const Subtitle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = Look.of(context);
    final copy = Copy.of(context);
    final talk = ref.watch(companionProvider);
    final partial = ref.watch(hearingProvider.select((hearing) => hearing.partial));
    final performance = ref.watch(performerProvider);
    final openPath = ref.watch(openPathProvider);
    final waiting = ref.watch(
      standingsProvider.select(
        (standings) => standings.values.where((other) => other == Standing.changed).length,
      ),
    );
    final scene = ref.watch(roomProvider.select((state) => state.scene));
    final isLeftBehind = !talk.isThinking && !performance.isRunning && performance.scene != scene;
    final lineHeight = CodeFont.of(context).speechSize * _lineHeight;
    final last = talk.lines.lastOrNull;
    final question = talk.lines.where((line) => line.isReviewer).lastOrNull;
    final problem = switch ((
      ref.watch(hearingProvider.select((hearing) => hearing.problem)),
      talk.problem,
    )) {
      (final hearing?, _) => _explainHearing(copy, hearing),
      (_, final companion?) => _explain(
        context,
        copy,
        companion,
        talk,
        ref.watch(assistantProvider),
      ),
      _ => null,
    };
    return Semantics(
      liveRegion: true,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: _playerWidth,
            minHeight: lineHeight * 2,
            maxHeight: lineHeight * (scene.room == Room.map ? _mostLinesOnMap : _mostLines) + 30,
          ),
          child: switch (null) {
            _ when partial.isNotEmpty => _Line(partial, color: look.person),
            _ when problem != null => _Line(problem, color: look.ink),
            _ when last == null && !talk.isThinking => _Line(
              waiting == 0 ? copy.stageInvitation : copy.stageInvitationChanged(waiting),
              color: look.inkSoft,
            ),
            _ when isLeftBehind => const SizedBox.shrink(),
            _ when performance.remarks.isEmpty || !performance.isSilent => _Asked(
              text: question?.text == openPath || performance.telling.isEarlier
                  ? null
                  : question?.text,
              hasAnswer: performance.remarks.isNotEmpty,
              isThinking: talk.isThinking && performance.remarks.isEmpty,
            ),
            _ => _Answer(
              question: question,
              remarks: performance.remarks,
              isThinking: talk.isThinking,
              next: performance.next,
            ),
          },
        ),
      ),
    );
  }

  static String _explainHearing(Copy copy, HearingProblem problem) => switch (problem) {
    HearingProblem.blocked => copy.voiceProblemBlocked,
    HearingProblem.noMicrophone => copy.voiceProblemNoMicrophone,
    HearingProblem.interrupted => copy.voiceProblemInterrupted,
    HearingProblem.modelFailed => copy.voiceProblemModel,
  };

  static String _explain(
    BuildContext context,
    Copy copy,
    CompanionProblem problem,
    CompanionState talk,
    Assistant assistant,
  ) => switch (problem) {
    CompanionProblem.notInstalled => copy.companionNotInstalled(
      assistant.programName,
      assistant.homepage,
    ),
    CompanionProblem.notSignedIn => copy.companionNotSignedIn(assistant.programName),
    CompanionProblem.paidLogin => copy.companionPaidLogin(assistant.programName),
    CompanionProblem.limitReached => copy.companionLimitReached(
      assistant.label,
      formatRenewal(context, talk.until!),
    ),
    CompanionProblem.stopped => copy.companionStopped(assistant.label, talk.message ?? ''),
  };
}

final class _Line extends StatelessWidget {
  const _Line(this.text, {required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: _width),
    child: Text(
      text,
      maxLines: _mostLines,
      overflow: TextOverflow.ellipsis,
      style: _speechOf(context, color),
    ),
  );
}

final class _Asked extends StatelessWidget {
  const _Asked({required this.text, required this.hasAnswer, required this.isThinking});

  final String? text;
  final bool hasAnswer;
  final bool isThinking;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: 8,
    children: [
      if (text case final text?) Flexible(child: _Line(text, color: Look.of(context).person)),
      if (isThinking) const _Thinking(),
      if (hasAnswer) const TellingPlayer(),
      if (hasAnswer) const Padding(padding: EdgeInsets.only(top: 4), child: Replies()),
    ],
  );
}

final class _Answer extends StatelessWidget {
  const _Answer({
    required this.question,
    required this.remarks,
    required this.isThinking,
    required this.next,
  });

  final TalkLine? question;
  final List<Remark> remarks;
  final bool isThinking;
  final NextStep? next;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final question = this.question;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (question != null && question.isReviewer)
          Text(
            question.text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Type.body.copyWith(color: look.person, fontSize: 15, height: 26 / 15),
          ),
        Flexible(
          child: SizedBox(
            width: _width,
            child: SingleChildScrollView(
              reverse: true,
              child: RemarkText(remarks, style: _speechOf(context, look.companion)),
            ),
          ),
        ),
        if (next case final next?)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: NextStepBar(next, key: ValueKey((remarks.length, next))),
          )
        else if (isThinking)
          const Padding(padding: EdgeInsets.only(top: 8), child: _Thinking())
        else
          const Padding(padding: EdgeInsets.only(top: 8), child: Replies()),
      ],
    );
  }
}

final class _Thinking extends ConsumerWidget {
  const _Thinking();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      const WaitingBar(),
      Text(
        Copy.of(context).companionThinking(ref.watch(assistantProvider).label),
        style: Type.body.copyWith(color: Look.of(context).inkSoft),
      ),
    ],
  );
}
