import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';
import 'package:path/path.dart' as p;
import 'package:window_manager/window_manager.dart';

import 'app/obelus-app.dart';
import 'companion/companion.dart';
import 'companion/review-tools.dart';
import 'project/project-provider.dart';
import 'setting/setting-store.dart';
import 'setting/setting-window-app.dart';
import 'theme/looks-provider.dart';
import 'theme/looks.dart';

const _smallestWindow = Size(900, 560);
const _foldersFromFinder = EventChannel('obelus/folder');

@pragma('vm:entry-point')
Future<void> showSettings() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(SettingWindowApp(looks: await Looks.load(rootBundle)));
}

Future<void> main(List<String> arguments) async {
  WidgetsFlutterBinding.ensureInitialized();
  final dataFolder = dataFolderOf(Platform.environment);
  final named = arguments.where((argument) => Directory(argument).existsSync()).firstOrNull;
  final folder = named == null ? null : p.absolute(named);
  try {
    await _start(await ProjectShelf.open(dataFolder), folder);
  } on ObelusFailure catch (failure) {
    if (failure.code != FailureCode.dataFolderHeld) rethrow;
    await (await ObelusClient.waitForRunning(dataFolder))?.show(folder);
    exit(0);
  }
}

Future<void> _start(ProjectShelf shelf, String? folder) async {
  await windowManager.ensureInitialized();
  await windowManager.setMinimumSize(_smallestWindow);
  final settings = await SettingStore.open(JsonFile(p.join(shelf.dataFolder, 'settings.json')));
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      settingsProvider.overrideWith(() => settings),
      shelfProvider.overrideWithValue(shelf),
      looksProvider.overrideWithValue(await Looks.load(rootBundle)),
    ],
  );
  Future<void> open(String folder) => container.read(projectOpenerProvider.notifier).open(folder);
  final server = await startToolServer(
    shelf.dataFolder,
    tools: container.read(reviewToolsProvider).desk,
    onShow: (folder) async {
      await windowManager.show();
      await windowManager.focus();
      if (folder != null) await open(folder);
    },
  );
  container.read(toolAccessProvider.notifier).keep(server.toolAccess);
  AppLifecycleListener(
    onExitRequested: () async {
      container.invalidate(companionProvider);
      await settings.finish();
      await shelf.close();
      return AppExitResponse.exit;
    },
  );
  runApp(UncontrolledProviderScope(container: container, child: const ObelusApp()));
  if (Platform.isMacOS) _foldersFromFinder.receiveBroadcastStream().cast<String>().listen(open);
  if (folder != null) await open(folder);
}
