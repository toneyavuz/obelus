import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/command.dart';
import '../language/generated/copy.dart';
import '../shared/button.dart';
import '../shared/icon.dart';
import '../theme/look.dart';
import 'journey.dart';

final class JourneyButtons extends ConsumerWidget {
  const JourneyButtons({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final copy = Copy.of(context);
    final ink = Look.of(context).ink;
    final commands = ref.read(commandsProvider);
    final (:canGoBack, :canGoForward) = ref.watch(journeyProvider);
    final (back, forward) = Directionality.of(context) == TextDirection.ltr
        ? ((Glyph.arrowLeft, '←'), (Glyph.arrowRight, '→'))
        : ((Glyph.arrowRight, '→'), (Glyph.arrowLeft, '←'));
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconAction(
          glyph: back.$1,
          tooltip: '${copy.goBack} (${back.$2})',
          color: ink,
          onPressed: canGoBack ? commands.goBack : null,
        ),
        IconAction(
          glyph: forward.$1,
          tooltip: '${copy.goForward} (${forward.$2})',
          color: ink,
          onPressed: canGoForward ? commands.goForward : null,
        ),
      ],
    );
  }
}
