import 'package:flutter_test/flutter_test.dart';

Future<void> settleUntil(WidgetTester tester, bool Function() condition) async {
  for (var round = 0; round < 400 && !condition(); round++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await tester.pump();
  }
  expect(condition(), isTrue);
  await tester.pump();
}
