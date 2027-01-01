import 'package:flutter/widgets.dart';

abstract final class Type {
  static const interfaceFont = 'Google Sans';
  static const codeFont = 'Google Sans Code';

  static const regular = FontWeight.w400;
  static const medium = FontWeight.w500;
  static const semibold = FontWeight.w600;

  static const body = TextStyle(
    fontFamily: interfaceFont,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: regular,
    leadingDistribution: TextLeadingDistribution.even,
    decoration: TextDecoration.none,
  );
  static final small = body.copyWith(fontSize: 13, height: 18 / 13);
  static final heading = body.copyWith(fontSize: 17, height: 24 / 17, fontWeight: semibold);

  static const numbers = [FontFeature.tabularFigures()];
}
