import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../companion/companion.dart';
import '../navigation/journey.dart';
import '../reading/reading-provider.dart';
import '../reading/reading.dart';
import '../review/review-provider.dart';
import '../setting/setting-store.dart';
import '../stage/ask-line.dart';
import '../walk/performer.dart';
import '../walk/walk.dart';

final class AppCommands {
  const AppCommands(this._ref);

  final Ref _ref;

  Reading get _reading => _ref.read(readingProvider);

  Performer get _performer => _ref.read(performerProvider.notifier);

  SettingStore get _settings => _ref.read(settingsProvider.notifier);

  void enter(Room room) {
    if (room == Room.map) _ref.read(companionProvider.notifier).interrupt();
    _ref.read(roomProvider.notifier).enter(room);
  }

  void openMapAt(List<String> trail) {
    _ref.read(companionProvider.notifier).interrupt();
    _ref.read(roomProvider.notifier).showFolder(trail);
  }

  void ask() => _ref.read(askFocusProvider).requestFocus();

  void stopTalk() {
    if (_ref.read(placeProvider).selection != null) return _reading.point(null);
    _ref.read(companionProvider.notifier).interrupt();
  }

  void hearSentenceBefore() => _performer.tellSentenceBefore();

  void hearSentenceAfter() => _performer.tellSentenceAfter();

  void pauseOrResume() => _performer.pauseOrResume();

  void goBack() => _travel((journey) => journey.goBack());

  void approve() {
    if (_ref.read(roomProvider).room == Room.code) {
      unawaited(_ref.read(reviewerProvider).approveOpenFile());
    }
  }

  void goForward() => _travel((journey) => journey.goForward());

  void _travel(void Function(Journey journey) go) {
    _ref.read(companionProvider.notifier).interrupt();
    go(_ref.read(journeyProvider.notifier));
  }

  void scroll(ScrollStep step) => _reading.scroll(step);

  void resizeFont(int step) =>
      _settings.change((settings) => settings.copyWith(fontSize: settings.fontSize + step));

  void resetFontSize() =>
      _settings.change((settings) => settings.copyWith(fontSize: Settings.defaultFontSize));
}

final commandsProvider = Provider<AppCommands>(AppCommands.new);
