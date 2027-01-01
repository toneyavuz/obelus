import 'platform.dart';

String shortcutLabel(String key) => isMac ? '⌘ $key' : 'Ctrl+$key';
