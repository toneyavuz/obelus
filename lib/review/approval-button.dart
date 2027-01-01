import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import '../language/generated/copy.dart';
import '../reading/reading.dart';
import '../shared/button.dart';
import '../shared/format.dart';
import '../shared/icon.dart';
import '../shared/pressable.dart';
import '../shared/shortcut-label.dart';
import '../theme/look.dart';
import '../theme/type.dart';
import 'history-menu.dart';
import 'review-history.dart';
import 'review-provider.dart';

final class ApprovalButton extends ConsumerWidget {
  const ApprovalButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = Look.of(context);
    final copy = Copy.of(context);
    final standing = ref.watch(openStandingProvider);
    final reviewer = ref.read(reviewerProvider);
    if (standing == null) return const SizedBox.shrink();
    if (ref.watch(lookBackProvider) case final past?) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Text(
            copy.reviewAt(formatMoment(context, past.at)),
            style: Type.body.copyWith(color: look.inkSoft),
          ),
          HistoryMenu(standing: standing),
          ObelusButton(
            label: copy.reviewBackToNow,
            onPressed: () => ref.read(lookBackProvider.notifier).show(null),
          ),
        ],
      );
    }
    if (standing == Standing.reviewed) {
      final approved = Pressable(
        onPressed: () => unawaited(reviewer.withdrawFromOpenFile()),
        label: copy.standingReviewed,
        tooltip: copy.approvalWithdraw,
        builder: (context, {required isHovered}) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              ObelusIcon(Glyph.check, color: look.reviewed),
              Text(
                copy.standingReviewed,
                style: Type.body.copyWith(color: isHovered ? look.ink : look.inkSoft),
              ),
            ],
          ),
        ),
      );
      return Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          approved,
          HistoryMenu(standing: standing),
          if (ref.watch(nextToReviewProvider) != null)
            ObelusButton(label: copy.nextFile, onPressed: reviewer.openNext),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        if (ref.watch(openChangesProvider) case final changes?)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                copy.changeLines(countOfLines(changes)),
                style: Type.body.copyWith(color: look.changed, fontWeight: Type.medium),
              ),
              const SizedBox(width: 4),
              for (final (glyph, name, key, step) in [
                (Glyph.arrowUp, copy.previousChange, '⇧F7', ScrollStep.previousChange),
                (Glyph.arrowDown, copy.nextChange, 'F7', ScrollStep.nextChange),
              ])
                IconAction(
                  glyph: glyph,
                  size: 28,
                  tooltip: '$name ($key)',
                  onPressed: () => ref.read(readingProvider).scroll(step),
                ),
            ],
          ),
        HistoryMenu(standing: standing),
        ObelusButton(
          label: copy.approve,
          tooltip: '${copy.approveExplained} (${shortcutLabel('↩')})',
          look: ButtonLook.primary,
          onPressed: () => unawaited(reviewer.approveOpenFile()),
        ),
      ],
    );
  }
}
