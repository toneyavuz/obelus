import 'package:flutter/widgets.dart';

import '../theme/look.dart';
import '../theme/type.dart';

final class MapHeader extends StatelessWidget {
  const MapHeader({
    required this.caption,
    required this.hovered,
    required this.describe,
    required this.standings,
    required this.view,
    super.key,
  });

  final String? caption;
  final ValueNotifier<String?> hovered;
  final String Function(String? path) describe;
  final Widget standings;
  final Widget view;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 0, 8, 26),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 24,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ValueListenableBuilder(
                  valueListenable: hovered,
                  builder: (context, path, _) => Text(
                    describe(path),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Type.body.copyWith(
                      color: look.ink,
                      fontSize: 17,
                      fontWeight: Type.medium,
                    ),
                  ),
                ),
                if (caption case final caption?)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Type.body.copyWith(color: look.inkSoft, fontSize: 15, height: 22 / 15),
                    ),
                  ),
                Transform.translate(
                  offset: Offset(Directionality.of(context) == TextDirection.ltr ? -9 : 9, 0),
                  child: Padding(padding: const EdgeInsets.only(top: 8), child: standings),
                ),
              ],
            ),
          ),
          view,
        ],
      ),
    );
  }
}
