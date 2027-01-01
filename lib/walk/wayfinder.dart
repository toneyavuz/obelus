import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import '../companion/companion.dart';
import '../project/project-provider.dart';
import '../reading/reading-provider.dart';
import 'performer.dart';
import 'walk.dart';

final _plainName = RegExp(r'^[\p{L}\p{N}_$]+$', unicode: true);

final class Wayfinder {
  Wayfinder(this._ref);

  final Ref _ref;

  Companion get _companion => _ref.read(companionProvider.notifier);

  Performer get _performer => _ref.read(performerProvider.notifier);

  Future<void> visit(CodePlace place) async {
    await _performer.visit(place);
    _companion.visit(place.path);
  }

  Future<void> lookAgain(CodePlace place) {
    if (_ref.read(performerProvider).isSilent) return _performer.lookAgain(place);
    _companion.interrupt();
    return _performer.visit(place);
  }

  void openFolder(String folder, {String? name}) {
    _ref.read(roomProvider.notifier).openFolder(folder);
    _companion.openFolder(name ?? folder);
  }

  void follow(String name, {CodePlace? from}) {
    final isInCode = from != null && _plainName.hasMatch(name);
    switch (isInCode ? null : _partNamed(name, from?.path)) {
      case (:final path, isFile: true):
        unawaited(visit((path: path, lines: null)));
      case (:final path, isFile: false):
        openFolder(path);
      case null:
        _companion.explain(name);
    }
  }

  NamedPart? _partNamed(String name, String? from) => partNamed(
    name,
    _ref.read(filesToReadProvider).map((file) => file.path),
    near: from ?? _ref.read(roomProvider).folder ?? _ref.read(openPathProvider) ?? '',
  );
}

final wayfinderProvider = Provider<Wayfinder>(Wayfinder.new);
