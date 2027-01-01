import 'package:flutter/widgets.dart';

import '../theme/look.dart';

final class WaitingBar extends StatefulWidget {
  const WaitingBar({super.key});

  @override
  State<WaitingBar> createState() => _WaitingBarState();
}

final class _WaitingBarState extends State<WaitingBar> with SingleTickerProviderStateMixin {
  static const _width = 72.0;

  late final _walk = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _walk.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return SizedBox(
      width: _width,
      height: 3,
      child: AnimatedBuilder(
        animation: _walk,
        builder: (context, _) => Align(
          alignment: Alignment(Curves.easeInOut.transform(_walk.value) * 2 - 1, 0),
          child: Container(
            width: _width / 3,
            decoration: BoxDecoration(color: look.gold, borderRadius: BorderRadius.circular(2)),
          ),
        ),
      ),
    );
  }
}
