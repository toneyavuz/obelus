import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../companion/companion.dart';
import '../language/generated/copy.dart';
import '../shared/format.dart';
import '../shared/icon.dart';
import '../shared/pressable.dart';
import '../theme/look.dart';
import '../theme/type.dart';
import '../voice/speaker.dart';
import '../walk/performer.dart';
import '../walk/telling.dart';
import 'tape-layout.dart';
import 'telling-tape.dart';

const _factsWidth = 132.0;

final class TellingPlayer extends ConsumerStatefulWidget {
  const TellingPlayer({super.key});

  @override
  ConsumerState<TellingPlayer> createState() => _TellingPlayerState();
}

final class _TellingPlayerState extends ConsumerState<TellingPlayer>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker((_) => _follow());
  final _position = ValueNotifier(Duration.zero);

  @override
  void initState() {
    super.initState();
    _follow();
    if (ref.read(speakerProvider)) _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _position.dispose();
    super.dispose();
  }

  void _follow() => _position.value = ref.read(speakerProvider.notifier).position;

  void _setFollowing({required bool isSpeaking}) {
    if (isSpeaking == _ticker.isActive) return;
    isSpeaking ? _ticker.start() : _ticker.stop();
    if (!isSpeaking) _position.value = Duration.zero;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(speakerProvider, (_, isSpeaking) => _setFollowing(isSpeaking: isSpeaking));
    final look = Look.of(context);
    final copy = Copy.of(context);
    final performer = ref.read(performerProvider.notifier);
    final (telling, isRunning) = ref.watch(
      performerProvider.select((performance) => (performance.telling, performance.isRunning)),
    );
    final isGrowing = ref.watch(companionProvider.select((talk) => talk.isThinking));
    final (label, glyph, act) = switch (null) {
      _ when isRunning => (copy.tellingPause, Glyph.pause, performer.pause),
      _ when telling.isOver => (copy.replyRepeat, Glyph.repeat, performer.repeat),
      _ => (copy.tellingGoOn, Glyph.play, performer.resume),
    };
    final (back, forward) = Directionality.of(context) == TextDirection.ltr
        ? (Glyph.back, Glyph.forward)
        : (Glyph.forward, Glyph.back);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _Control(
          glyph: back,
          tooltip: '${copy.tellingBack} (J)',
          onPressed: performer.tellSentenceBefore,
        ),
        _Control(glyph: glyph, tooltip: '$label (K)', onPressed: act, color: look.gold),
        _Control(
          glyph: forward,
          tooltip: '${copy.tellingForward} (L)',
          onPressed: telling.isOver ? null : performer.tellSentenceAfter,
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: _factsWidth,
          height: TapeLayout.waveHeight,
          child: _Facts(telling: telling, position: _position, isGrowing: isGrowing),
        ),
        Flexible(
          child: TellingTape(telling: telling, position: _position, isGrowing: isGrowing),
        ),
      ],
    );
  }
}

final class _Facts extends StatelessWidget {
  const _Facts({required this.telling, required this.position, required this.isGrowing});

  final Telling telling;
  final ValueListenable<Duration> position;
  final bool isGrowing;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final copy = Copy.of(context);
    final steps = telling.steps;
    final step = steps.indexWhere((step) => telling.nearest < step.end) + 1;
    String write(Duration position) {
      if (telling.isOver && !isGrowing) return formatClock(telling.length);
      final left = telling.length - telling.lengthBefore - position;
      final time = formatClock(left.isNegative ? Duration.zero : left);
      return isGrowing ? copy.tellingLeftAtLeast(time) : copy.tellingLeft(time);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (steps.length > 1)
          Text(
            copy.tellingStep(step, steps.length),
            maxLines: 1,
            style: Type.body.copyWith(
              color: look.ink,
              height: 17 / 14,
              fontWeight: Type.medium,
              fontFeatures: Type.numbers,
            ),
          ),
        ValueListenableBuilder(
          valueListenable: position,
          builder: (context, position, _) => Text(
            write(position),
            maxLines: 1,
            style: Type.small.copyWith(
              color: look.inkSoft,
              height: 17 / 13,
              fontFeatures: Type.numbers,
            ),
          ),
        ),
      ],
    );
  }
}

final class _Control extends StatelessWidget {
  const _Control({required this.glyph, required this.tooltip, required this.onPressed, this.color});

  final Glyph glyph;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Pressable(
      onPressed: onPressed,
      tooltip: tooltip,
      builder: (context, {required isHovered}) => Container(
        width: 36,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isHovered ? look.hover : null,
          borderRadius: BorderRadius.circular(8),
        ),
        child: ObelusIcon(
          glyph,
          size: 18,
          color: onPressed == null ? look.edge : color ?? look.ink,
        ),
      ),
    );
  }
}
