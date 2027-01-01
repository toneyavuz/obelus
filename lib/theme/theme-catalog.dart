import 'dart:ui';

final class ThemeEntry {
  const ThemeEntry(this.id, this.name, {this.gold});

  final String id;
  final String name;
  final Color? gold;
}

const obelusDark = ThemeEntry('obelus-dark', 'Obelus Dark');
const obelusLight = ThemeEntry('obelus-light', 'Obelus Light');

const darkThemes = [
  ThemeEntry('dark-2026', 'Dark 2026'),
  ThemeEntry('dark-modern', 'Dark Modern'),
  ThemeEntry('dark-plus', 'Dark+'),
  ThemeEntry('github-dark', 'GitHub Dark'),
  ThemeEntry('github-dark-dimmed', 'GitHub Dark Dimmed'),
  ThemeEntry('one-dark-pro', 'One Dark Pro', gold: Color(0xFFE5C07B)),
  ThemeEntry('dracula', 'Dracula'),
  ThemeEntry('monokai', 'Monokai', gold: Color(0xFFE6DB74)),
  ThemeEntry('ayu-dark', 'Ayu Dark'),
  ThemeEntry('ayu-mirage', 'Ayu Mirage'),
  ThemeEntry('night-owl', 'Night Owl', gold: Color(0xFFECC48D)),
  ThemeEntry('tokyo-night', 'Tokyo Night'),
  ThemeEntry('synthwave-84', 'SynthWave ’84', gold: Color(0xFFFEDE5D)),
  ThemeEntry('andromeda', 'Andromeda'),
  ThemeEntry('catppuccin-mocha', 'Catppuccin Mocha'),
  ThemeEntry('nord', 'Nord'),
  ThemeEntry('gruvbox-dark', 'Gruvbox Dark'),
  ThemeEntry('solarized-dark', 'Solarized Dark'),
  ThemeEntry('abyss', 'Abyss'),
  ThemeEntry('kimbie-dark', 'Kimbie Dark'),
  ThemeEntry('monokai-dimmed', 'Monokai Dimmed'),
  ThemeEntry('red', 'Red'),
  ThemeEntry('tomorrow-night-blue', 'Tomorrow Night Blue'),
  ThemeEntry('visual-studio-dark', 'Dark (Visual Studio)'),
  ThemeEntry('high-contrast-dark', 'Dark High Contrast'),
  obelusDark,
];

const lightThemes = [
  ThemeEntry('light-2026', 'Light 2026', gold: Color(0xFFBF8803)),
  ThemeEntry('light-modern', 'Light Modern'),
  ThemeEntry('light-plus', 'Light+'),
  ThemeEntry('github-light', 'GitHub Light', gold: Color(0xFFBF8700)),
  ThemeEntry('one-light', 'Atom One Light', gold: Color(0xFFC18401)),
  ThemeEntry('ayu-light', 'Ayu Light'),
  ThemeEntry('night-owl-light', 'Night Owl Light'),
  ThemeEntry('catppuccin-latte', 'Catppuccin Latte'),
  ThemeEntry('gruvbox-light', 'Gruvbox Light'),
  ThemeEntry('solarized-light', 'Solarized Light'),
  ThemeEntry('quiet-light', 'Quiet Light'),
  ThemeEntry('visual-studio-light', 'Light (Visual Studio)'),
  ThemeEntry('high-contrast-light', 'Light High Contrast'),
  obelusLight,
];
