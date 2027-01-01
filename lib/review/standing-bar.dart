import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' show Tooltip;
import 'package:obelus_core/obelus_core.dart';

import '../language/generated/copy.dart';
import '../project/project-provider.dart';
import '../shared/pressable.dart';
import '../theme/look.dart';
import '../theme/type.dart';
import 'review-provider.dart';
import 'standing-look.dart';

const _radius = 6.0;
const _mostGoneNames = 20;

final class StandingBar extends ConsumerWidget {
  const StandingBar({required this.paths, super.key});

  final Set<String> paths;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = Look.of(context);
    final copy = Copy.of(context);
    final standings = ref.watch(standingsProvider);
    final shown = ref.watch(shownStandingProvider);
    final gone = ref.watch(goneFilesProvider);
    final quiet = Type.body.copyWith(color: look.inkSoft);
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final standing in Standing.values)
          _Count(
            standing: standing,
            count: paths.where((path) => standings[path] == standing).length,
            isShown: shown == standing,
            onPressed: () => ref.read(shownStandingProvider.notifier).toggle(standing),
          ),
        if (gone.isNotEmpty)
          Tooltip(
            message: gone.take(_mostGoneNames).join('\n'),
            child: Text(copy.standingGone(gone.length), style: quiet),
          ),
      ],
    );
  }
}

final class _Count extends StatelessWidget {
  const _Count({
    required this.standing,
    required this.count,
    required this.isShown,
    required this.onPressed,
  });

  final Standing standing;
  final int count;
  final bool isShown;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final name = nameOfStanding(Copy.of(context), standing);
    final number = NumberFormat.decimalPattern(Localizations.localeOf(context).toString())
        .format(count);
    return Pressable(
      onPressed: count == 0 && !isShown ? null : onPressed,
      label: '$number $name',
      isSelected: isShown,
      radius: _radius,
      builder: (context, {required isHovered}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: isShown
              ? look.chip
              : isHovered
              ? look.hover
              : null,
          borderRadius: BorderRadius.circular(_radius),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 7,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: colorOfStanding(look, standing),
                shape: BoxShape.circle,
              ),
            ),
            Text(
              number,
              style: Type.body.copyWith(
                color: look.ink,
                fontWeight: Type.semibold,
                fontFeatures: Type.numbers,
              ),
            ),
            Text(name, style: Type.body.copyWith(color: isShown ? look.ink : look.inkSoft)),
          ],
        ),
      ),
    );
  }
}
