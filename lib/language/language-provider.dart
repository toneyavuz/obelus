import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../setting/setting-store.dart';
import 'language.dart';

final languageProvider = Provider<Language>(
  (ref) => ref.watch(settingsProvider.select((settings) => settings.language)),
);
