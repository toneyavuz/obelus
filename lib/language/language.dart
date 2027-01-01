import 'dart:ui';

enum Language {
  english('en', 'English', 'English'),
  chinese('zh', '简体中文', 'Simplified Chinese'),
  hindi('hi', 'हिन्दी', 'Hindi', isReadWithForeignDigits: true),
  spanish('es', 'Español', 'Spanish'),
  arabic('ar', 'العربية', 'Modern Standard Arabic', isReadWithForeignDigits: true),
  french('fr', 'Français', 'French'),
  bengali('bn', 'বাংলা', 'Bengali'),
  portuguese('pt', 'Português', 'Brazilian Portuguese'),
  russian('ru', 'Русский', 'Russian'),
  indonesian('id', 'Bahasa Indonesia', 'Indonesian'),
  turkish('tr', 'Türkçe', 'Turkish');

  const Language(this.code, this.name, this.englishName, {this.isReadWithForeignDigits = false});

  factory Language.of(String? code) =>
      values.firstWhere((language) => language.code == code, orElse: () => english);

  final String code;
  final String name;
  final String englishName;
  final bool isReadWithForeignDigits;

  Locale get locale => Locale(code);
}
