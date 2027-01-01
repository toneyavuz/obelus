import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../shared/platform.dart';
import 'setting-dialog.dart';
import 'setting-window.dart';

Future<void> openSettings(BuildContext context, WidgetRef ref) =>
    isMac ? ref.read(settingWindowProvider).open() : showSettingDialog(context);
