import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart'
    show GlobalMaterialLocalizations, MaterialApp, NoSplash, ThemeData, TooltipThemeData;

import '../language/generated/copy.dart';
import '../language/language.dart';
import '../setting/settings.dart';
import '../theme/look-scope.dart';
import '../theme/look.dart';
import '../theme/looks.dart';
import '../theme/type.dart';

final class AppFrame extends StatelessWidget {
  const AppFrame({
    required this.looks,
    required this.settings,
    required this.language,
    required this.home,
    super.key,
  });

  final Looks looks;
  final Settings settings;
  final Language language;
  final Widget home;

  static final _shortcuts = Map.of(WidgetsApp.defaultShortcuts)
    ..removeWhere((_, intent) => intent is DirectionalFocusIntent || intent is ScrollIntent);

  static ThemeData _themeOf(Look look) => ThemeData(
    fontFamily: Type.interfaceFont,
    splashFactory: NoSplash.splashFactory,
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: look.raised,
        border: Border.all(color: look.edge),
        borderRadius: BorderRadius.circular(6),
        boxShadow: look.raisedShadow,
      ),
      textStyle: Type.small.copyWith(color: look.ink),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final look = looks[settings.themeOn(MediaQuery.platformBrightnessOf(context))];
    return MaterialApp(
      title: 'Obelus',
      debugShowCheckedModeBanner: false,
      shortcuts: _shortcuts,
      locale: language.locale,
      localizationsDelegates: const [
        Copy.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: Copy.supportedLocales,
      theme: _themeOf(look),
      themeAnimationDuration: Duration.zero,
      builder: (context, child) => LookScope(
        look: look,
        codeFont: settings.codeFont,
        fileIcons: looks.fileIcons[settings.iconTheme],
        child: DefaultTextStyle(
          style: Type.body.copyWith(color: look.ink),
          child: ColoredBox(color: look.room, child: child),
        ),
      ),
      home: home,
    );
  }
}
