import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import '../shared/file-icon.dart';
import '../shared/pressable.dart';
import '../theme/code-font.dart';
import '../theme/look.dart';
import '../walk/wayfinder.dart';

final class PlaceLink extends ConsumerWidget {
  const PlaceLink(this.place, {super.key});

  final CodePlace place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = Look.of(context);
    final (:path, :lines) = place;
    final label = lines == null ? path : '$path:$lines';
    return Pressable(
      onPressed: () => unawaited(ref.read(wayfinderProvider).lookAgain(place)),
      label: label,
      radius: 3,
      builder: (context, {required isHovered}) => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          if (filePictureOf(context, path) case final picture?) FileIcon(picture),
          Flexible(
            child: Text(
              label,
              textDirection: TextDirection.ltr,
              style: CodeFont.of(context)
                  .at(13)
                  .copyWith(
                    color: isHovered ? look.ink : look.inkSoft,
                    decoration: isHovered ? TextDecoration.underline : null,
                    decorationColor: look.ink,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
