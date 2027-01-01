import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import 'reading-provider.dart';

enum ScrollStep { lineUp, lineDown, pageUp, pageDown, start, end, previousChange, nextChange }

final class Reading {
  Reading(this._ref) {
    _ref.onDispose(_scrolls.close);
  }

  final Ref _ref;
  final StreamController<ScrollStep> _scrolls = StreamController.broadcast();

  Stream<ScrollStep> get scrolls => _scrolls.stream;

  void open(String path) => _ref.read(placeProvider.notifier).open(path);

  void point(LineRange? lines) => _ref.read(placeProvider.notifier).select(lines);

  void scroll(ScrollStep step) => _scrolls.add(step);
}

final readingProvider = Provider<Reading>(Reading.new);
