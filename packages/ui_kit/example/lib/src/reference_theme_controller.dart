import 'package:ui_kit/ui_kit.dart';

enum ReferenceThemeMode {
  paper('paper', 'Paper', false),
  sand('sand', 'Sand', false),
  mist('mist', 'Mist', false),
  sage('sage', 'Sage', false),
  lavender('lavender', 'Lavender', false),
  rose('rose', 'Rose', false),
  porcelain('porcelain', 'Porcelain', false),
  midnight('midnight', 'Midnight', true),
  charcoal('charcoal', 'Charcoal', true),
  obsidian('obsidian', 'Obsidian', true);

  const ReferenceThemeMode(this.value, this.label, this.isDark);

  final String value;
  final String label;
  final bool isDark;

  String get surfaceLabel {
    return '$label ${isDark ? 'dark' : 'light'}';
  }

  ElvaThemeData get themeData {
    return switch (this) {
      ReferenceThemeMode.paper => const ElvaThemeData.paper(),
      ReferenceThemeMode.sand => const ElvaThemeData.sand(),
      ReferenceThemeMode.mist => const ElvaThemeData.mist(),
      ReferenceThemeMode.sage => const ElvaThemeData.sage(),
      ReferenceThemeMode.lavender => const ElvaThemeData.lavender(),
      ReferenceThemeMode.rose => const ElvaThemeData.rose(),
      ReferenceThemeMode.porcelain => const ElvaThemeData.porcelain(),
      ReferenceThemeMode.midnight => const ElvaThemeData.midnight(),
      ReferenceThemeMode.charcoal => const ElvaThemeData.charcoal(),
      ReferenceThemeMode.obsidian => const ElvaThemeData.obsidian(),
    };
  }
}
