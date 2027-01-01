import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/app/obelus-app.dart';
import 'package:obelus/companion/assistant-provider.dart';
import 'package:obelus/companion/companion.dart';
import 'package:obelus/companion/review-tools.dart';
import 'package:obelus/project/project-provider.dart';
import 'package:obelus/setting/setting-store.dart';
import 'package:obelus/theme/looks-provider.dart';
import 'package:obelus/theme/looks.dart';
import 'package:obelus/voice/hearing.dart';
import 'package:obelus/voice/sound-shape.dart';
import 'package:obelus/voice/speaker.dart';
import 'package:obelus/voice/speaking-voice.dart';
import 'package:obelus/walk/walk.dart';
import 'package:obelus_core/obelus_core.dart';
import 'package:path/path.dart' as p;

import '../../packages/obelus_core/test/support/project_fixture.dart'
    show commitAll, initRepository;
import '../../test/support/app_fixture.dart' show FakeHearing;
import '../../test/support/fake_conversation.dart';

final class _PausedVoice implements SpeakingVoice {
  @override
  Duration get position => const Duration(milliseconds: 1900);

  @override
  Future<SoundShape> prepare(String text, String locale) async => SoundShape.ofWords(text);

  @override
  Future<void> say(String text, String locale) => Completer<void>().future;

  @override
  void hold() {}

  @override
  void goOn() {}

  @override
  Future<void> cut() async {}

  @override
  Future<void> stop() async {}

  @override
  void close() {}
}

const _window = Size(1320, 800);
const _target = 'docs/picture';

const _files = {
  'src/main.ts': r'''
import { DayService } from './day/day.service';
import { openStore } from './store';

async function main(): Promise<void> {
  const store = await openStore('shop.db');
  const total = await new DayService(store).close('2026-12-25');
  console.log(`closed with ${total}`);
}

void main();
''',
  'src/day/day.service.ts': '''
import type { Sale, Store } from '../store';

export class DayService {
  constructor(private readonly store: Store) {}

  async close(day: string): Promise<number> {
    const sales = await this.store.salesOf(day);
    const total = sales.reduce((sum, sale) => sum + sale.amount, 0);
    await this.markClosed(day);
    return total;
  }

  private async markClosed(day: string): Promise<void> {
    await this.store.salesOf(day);
  }
}
''',
  'src/refund/refund.service.ts': '''
import type { Store } from '../store';

export class RefundService {
  constructor(private readonly store: Store) {}

  async refund(sale: string, amount: number): Promise<void> {
    await this.store.write({ sale, amount: -amount });
  }
}
''',
  'src/store.ts': '''
export interface Sale {
  readonly sale: string;
  readonly amount: number;
}

export interface Store {
  salesOf(day: string): Promise<readonly Sale[]>;
  write(sale: Sale): Promise<void>;
}
''',
  'src/receipt/receipt.printer.ts': 'export const print = (lines: readonly string[]) => lines;\n',
  'src/price/price.ts': 'export const price = (amount: number) => amount.toFixed(2);\n',
  'test/day.service.test.ts': 'void 0;\n',
  'README.md': '# Coffee shop\n',
};

const _closing = Story(
  title: 'A day is closed',
  example: 'Alice buys two coffees on December 25, for 45.10 and 45.20',
  stops: [
    Stop(path: 'src/main.ts', title: 'It begins', lines: LineRange(4, 7)),
    Stop(path: 'src/day/day.service.ts', title: 'Sales add up', lines: LineRange(7, 8)),
    Stop(path: 'src/store.ts', title: 'Stored'),
    Stop(path: 'src/price/price.ts', title: 'Shown'),
  ],
);

const _refund = Story(
  title: 'A coffee is refunded',
  example: 'Alice brings one coffee back',
  stops: [
    Stop(path: 'src/main.ts', title: 'It begins'),
    Stop(path: 'src/refund/refund.service.ts', title: 'Amount turns'),
    Stop(path: 'src/store.ts', title: 'Stored'),
    Stop(path: 'src/receipt/receipt.printer.ts', title: 'Printed'),
  ],
);

Future<void> _loadFonts() async {
  for (final (family, files) in [
    ('Google Sans', ['font/google-sans-400', 'font/google-sans-500', 'font/google-sans-600']),
    (
      'Google Sans Code',
      ['font/google-sans-code-400', 'font/google-sans-code-500', 'font/google-sans-code-600'],
    ),
    ('Codicon', ['font/codicon']),
  ]) {
    final loader = FontLoader(family);
    for (final file in files) {
      final bytes = File('assets/$file.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
}

const _otherFiles = {
  'src/menu': 14,
  'src/user': 22,
  'web/page': 46,
  'web/style': 18,
  'worker/mail': 16,
  'db/migration': 38,
  'test/menu': 24,
};

const _approvedFolders = ['web/style', 'db/migration', 'src/menu'];

final _changedSince = [
  for (var index = 1; index <= 9; index++) 'src/user/part-$index.ts',
  for (var index = 4; index <= 16; index++) 'web/page/part-$index.ts',
  'worker/mail/part-3.ts',
];

String _linesOf(int seed) =>
    [for (var line = 0; line < 6 + seed * 53 % 170; line++) 'line($line);\n'].join();

Future<String> _createProject(String folder) async {
  final root = p.join(folder, 'coffee-shop');
  final files = {
    ..._files,
    for (final MapEntry(key: area, value: count) in _otherFiles.entries)
      for (var index = 1; index <= count; index++) '$area/part-$index.ts': _linesOf(index),
  };
  for (final MapEntry(key: path, value: text) in files.entries) {
    final file = File(p.join(root, path));
    await file.create(recursive: true);
    await file.writeAsString(text);
  }
  await initRepository(root);
  await commitAll(root, 'Open the shop');
  return root;
}

void main() {
  testWidgets('draws the pictures of the README', (tester) async {
    tester.view
      ..physicalSize = _window * 2
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('window_manager'),
      (_) async => null,
    );
    final folder = Directory.systemTemp.createTempSync('obelus-picture-');
    addTearDown(() => folder.deleteSync(recursive: true));
    final claude = FakeConversation();
    final (root, shelf, looks) = (await tester.runAsync(() async {
      await _loadFonts();
      return (
        await _createProject(folder.path),
        await ProjectShelf.open(p.join(folder.path, 'data')),
        await Looks.load(rootBundle),
      );
    }))!;
    final container = ProviderContainer(
      overrides: [
        settingsProvider.overrideWith(
          () => SettingStore(JsonFile(p.join(folder.path, 'settings.json')), const Settings()),
        ),
        shelfProvider.overrideWithValue(shelf),
        looksProvider.overrideWithValue(looks),
        hearingProvider.overrideWith(FakeHearing.new),
        programsProvider.overrideWith((ref) => const {Assistant.claude: '/usr/bin/claude'}),
        loginProvider.overrideWith((ref, _) => const PlanLogin('Claude Team')),
        startConversationProvider.overrideWithValue((_, _) async => claude),
        speakingVoiceProvider.overrideWithValue(_PausedVoice()),
      ],
    );
    addTearDown(container.dispose);
    container.read(toolAccessProvider.notifier).keep((
      address: '',
      headers: const {},
      definitions: const [],
    ));
    await tester.pumpWidget(
      RepaintBoundary(
        child: UncontrolledProviderScope(container: container, child: const ObelusApp()),
      ),
    );

    Future<void> settle([int rounds = 25]) async {
      for (var round = 0; round < rounds; round++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 40));
      }
    }

    Future<void> draw(String name) async {
      await settle();
      final window = tester.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
      await tester.runAsync(() async {
        final image = await window.toImage(pixelRatio: 2);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = await File('$_target/$name.png').create(recursive: true);
        await file.writeAsBytes(png!.buffer.asUint8List());
      });
    }

    final desk = (await tester.runAsync(() async {
      await container.read(projectOpenerProvider.notifier).open(root);
      final desk = (await container.read(deskProvider.future))!;
      await desk.approve([
        for (final FileEntry(:path) in desk.files)
          if (_changedSince.contains(path) || _approvedFolders.any(path.startsWith))
            await desk.readFile(path),
      ]);
      for (final path in _changedSince) {
        await File(p.join(root, path)).writeAsString('changed();\n', mode: FileMode.append);
      }
      await desk.recheck();
      return desk;
    }))!;
    final tools = container.read(reviewToolsProvider).desk;
    void use(String name, Json input) => unawaited(
      tools.answer({
        'id': 1,
        'method': 'tools/call',
        'params': {'name': name, 'arguments': input},
      }),
    );

    for (final story in [_closing, _refund]) {
      unawaited(desk.putStory(story));
      await settle(5);
      for (final Stop(:path) in story.stops.take(3)) {
        final file = desk.files.firstWhere((file) => file.path == path);
        unawaited(desk.visit(path, file.hash));
        await settle(5);
      }
    }
    await draw('map');

    container.read(companionProvider.notifier).say('go on');
    await settle();
    container.read(walkProvider.notifier).begin(const Walk(_closing, index: 1));
    use('go_to_stop', {'stop': 2});
    await settle();
    use('show', {
      'start_line': 7,
      'end_line': 8,
      'say': 'Two coffees should come to 90.30, but these are floating point numbers.',
      'values': [
        {'line': 7, 'value': '[45.1, 45.2]'},
        {'line': 8, 'value': '90.30000000000001'},
      ],
    });
    claude
      ..say('The receipt would show it, so I would count in cents. Shall I note that down?')
      ..endTurn();
    await draw('walk');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(hours: 1));
  }, timeout: const Timeout(Duration(minutes: 2)));
}
