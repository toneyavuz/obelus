import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/language/language.dart';
import 'package:obelus/app/app-frame.dart';
import 'package:obelus/project/project-provider.dart';
import 'package:obelus/setting/setting-store.dart';
import 'package:obelus/theme/looks.dart';
import 'package:obelus/stage/lit-code.dart';
import 'package:obelus/theme/look.dart';
import 'package:obelus/walk/walk.dart';
import 'package:obelus_core/obelus_core.dart';

void main() {
  testWidgets('takes the veil off the code while the person reads alone', (tester) async {
    final text = [for (var line = 1; line <= 200; line++) 'line$line();'].join('\n');
    final container = ProviderContainer(
      overrides: [
        settingsProvider.overrideWith(() => SettingStore(JsonFile('unused'), const Settings())),
        currentProjectProvider.overrideWithBuild((_, _) => null),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: AppFrame(
          looks: Looks.own,
          settings: const Settings(theme: 'obelus-dark'),
          language: Language.english,
          home: LitCode(
            content: FileContent(path: 'a.ts', hash: '1', text: text),
          ),
        ),
      ),
    );

    bool isVeiled(int line) {
      final row = find.ancestor(of: find.text('$line'), matching: find.byType(Row)).first;
      final code = tester.widget<AnimatedContainer>(
        find.descendant(of: row, matching: find.byType(AnimatedContainer)),
      );
      return (code.foregroundDecoration! as BoxDecoration).color == Look.night.veil;
    }

    Future<void> shineOn(LineRange lines) async {
      container.read(companionLightProvider.notifier).shineOn(lines);
      await tester.pumpAndSettle();
    }

    await shineOn(const LineRange(2, 3));
    expect((isVeiled(2), isVeiled(8)), (false, true));

    final mouse = TestPointer(1, PointerDeviceKind.mouse)
      ..hover(tester.getCenter(find.byType(LitCode)));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, 60)));
    await tester.pumpAndSettle();
    expect(isVeiled(8), isFalse);

    await shineOn(const LineRange(2, 3));
    expect(isVeiled(8), isTrue);
  });
}
