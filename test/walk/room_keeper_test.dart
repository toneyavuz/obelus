import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/project/project-provider.dart';
import 'package:obelus/reading/reading-provider.dart';
import 'package:obelus/walk/walk.dart';

void main() {
  late ProviderContainer container;

  RoomKeeper keeper() => container.read(roomProvider.notifier);

  String? folder() => container.read(roomProvider).folder;

  setUp(() {
    container = ProviderContainer(
      overrides: [currentProjectProvider.overrideWithBuild((_, _) => null)],
    );
    keeper()
      ..openFolder('libs')
      ..openFolder('libs/common');
  });

  tearDown(() => container.dispose());

  test('keeps the open folder while the person reads inside it', () {
    container.read(placeProvider.notifier).open('libs/common/money.ts');
    keeper()
      ..enter(Room.code)
      ..enter(Room.notes)
      ..enter(Room.map);
    expect(folder(), 'libs/common');
  });

  test('shows the whole map after a file somewhere else', () {
    container.read(placeProvider.notifier).open('apps/shop/main.ts');
    keeper()
      ..enter(Room.code)
      ..enter(Room.map);
    expect(folder(), isNull);
  });

  test('shows the whole map when the person asks for the map again', () {
    keeper().enter(Room.map);
    expect(folder(), isNull);
  });

  test('stays in the folder when Claude lights something inside it', () {
    keeper().pointAt({'libs/common/money.ts'});
    expect(folder(), 'libs/common');
    keeper().pointAt({'libs/common/money.ts', 'apps/shop/main.ts'});
    expect(folder(), isNull);
    expect(container.read(roomProvider).pointedPaths, hasLength(2));
  });

  test('goes up to a folder above', () {
    keeper().showFolder(['libs']);
    expect(folder(), 'libs');
    keeper().showFolder([]);
    expect(folder(), isNull);
  });
}
