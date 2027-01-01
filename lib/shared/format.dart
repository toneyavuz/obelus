import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:obelus_core/obelus_core.dart';

import '../language/generated/copy.dart';

const _megabyte = 1000 * 1000;

String formatPlace(Copy copy, LineRange? range) => switch (range) {
  null => copy.placeWhole,
  LineRange(length: 1, :final startLine) => copy.placeLine(startLine),
  LineRange(:final startLine, :final endLine) => copy.placeLines(startLine, endLine),
};

String formatRenewal(BuildContext context, DateTime time) {
  final locale = Localizations.localeOf(context).toString();
  final isSoon = time.difference(DateTime.now()) < const Duration(hours: 20);
  return (isSoon ? DateFormat.Hm(locale) : DateFormat.MMMMd(locale).add_Hm()).format(time);
}

String formatClock(Duration time) {
  final seconds = (time.inMilliseconds / Duration.millisecondsPerSecond).ceil();
  return '${seconds ~/ 60}:${'${seconds % 60}'.padLeft(2, '0')}';
}

String formatMoment(BuildContext context, DateTime time) =>
    DateFormat.MMMMd(Localizations.localeOf(context).toString()).add_Hm().format(time.toLocal());

String formatMegabytes(BuildContext context, int bytes) {
  final locale = Localizations.localeOf(context).toString();
  return '${NumberFormat.decimalPattern(locale).format((bytes / _megabyte).round())}\u00a0MB';
}
