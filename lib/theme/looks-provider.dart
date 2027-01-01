import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'looks.dart';

final looksProvider = Provider<Looks>(
  (ref) => throw UnimplementedError('the themes are read before the app starts'),
);
