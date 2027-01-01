import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import '../language/generated/copy.dart';
import '../shared/button.dart';
import '../shared/dropdown.dart';
import '../shared/format.dart';
import '../shared/icon.dart';
import '../shared/menu-list.dart';
import 'review-history.dart';
import 'review-provider.dart';
import 'standing-look.dart';

const _width = 340.0;

final class HistoryMenu extends ConsumerWidget {
  const HistoryMenu({required this.standing, super.key});

  final Standing standing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final copy = Copy.of(context);
    final reviews = ref.watch(openReviewsProvider);
    final shown = ref.watch(lookBackProvider);
    final changes = ref.watch(openChangesProvider);
    if (reviews.isEmpty) return const SizedBox.shrink();
    return Dropdown(
      minWidth: _width,
      alignsEnd: true,
      anchorBuilder: (context, toggle, {required isOpen}) =>
          IconAction(glyph: Glyph.history, tooltip: copy.reviewHistory, onPressed: toggle),
      menuBuilder: (context, close) {
        MenuEntry entry(PastReview? review, {required String label, required String detail}) =>
            MenuEntry(
              label: label,
              detail: detail,
              isCurrent: review?.at == shown?.at,
              onSelected: () {
                close();
                ref.read(lookBackProvider.notifier).show(review);
              },
            );
        return MenuList(
          entries: [
            entry(
              null,
              label: copy.reviewNow,
              detail: changes == null
                  ? nameOfStanding(copy, standing)
                  : copy.changeLines(countOfLines(changes)),
            ),
            for (final (index, review) in reviews.indexed.toList().reversed)
              entry(
                review,
                label: copy.reviewAt(formatMoment(context, review.at)),
                detail: index == 0
                    ? copy.reviewFirst
                    : copy.changeLines(countOfLines(review.changes)),
              ),
          ],
        );
      },
    );
  }
}
