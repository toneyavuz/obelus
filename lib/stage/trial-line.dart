import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../companion/trial-keeper.dart';
import '../language/generated/copy.dart';
import '../shared/icon.dart';
import '../theme/look.dart';
import '../theme/type.dart';
import 'waiting-bar.dart';

final class TrialLine extends ConsumerWidget {
  const TrialLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trial = ref.watch(trialProvider);
    if (trial == null) return const SizedBox.shrink();
    final look = Look.of(context);
    final copy = Copy.of(context);
    final (name, color) = switch (trial.stage) {
      TrialStage.running => (copy.trialRunning, look.inkSoft),
      TrialStage.passed => (copy.trialPassed, look.reviewed),
      TrialStage.failed => (copy.trialFailed, look.danger),
    };
    return Semantics(
      liveRegion: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          if (trial.stage != TrialStage.running)
            ObelusIcon(
              trial.stage == TrialStage.passed ? Glyph.check : Glyph.close,
              size: 18,
              color: color,
            ),
          Text(
            name,
            style: Type.body.copyWith(color: color, fontSize: 15, fontWeight: Type.semibold),
          ),
          Flexible(
            child: Text(
              trial.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Type.body.copyWith(color: look.ink, fontSize: 15),
            ),
          ),
          if (trial.stage == TrialStage.running) const WaitingBar(),
        ],
      ),
    );
  }
}
