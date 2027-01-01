import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:manabi/features/settings/models/app_color_scheme.dart';

final class AppColorTokens {
  const AppColorTokens._(this.seed);

  final Color seed;

  factory AppColorTokens.resolve(AppColorScheme palette) => switch (palette) {
    AppColorScheme.paper => const AppColorTokens._(Color(0xFF4441BA)),
    AppColorScheme.sand => const AppColorTokens._(Color(0xFFB57E2E)),
    AppColorScheme.mist => const AppColorTokens._(Color(0xFF3F6FD6)),
    AppColorScheme.sage => const AppColorTokens._(Color(0xFF3FA77B)),
    AppColorScheme.lavender => const AppColorTokens._(Color(0xFF7A4FD6)),
    AppColorScheme.rose => const AppColorTokens._(Color(0xFFE0557F)),
    AppColorScheme.porcelain => const AppColorTokens._(Color(0xFF5B7FB0)),
    AppColorScheme.midnight => const AppColorTokens._(Color(0xFF7C6CFF)),
    AppColorScheme.charcoal => const AppColorTokens._(Color(0xFF6E6E73)),
    AppColorScheme.obsidian => const AppColorTokens._(Color(0xFF4F8FE0)),
  };

  static UiThemeData theme(AppColorScheme scheme, Brightness brightness) {
    final seed = AppColorTokens.resolve(scheme).seed;
    if (brightness == Brightness.dark) {
      return switch (scheme) {
        AppColorScheme.paper => const UiThemeData.charcoal().withAccent(
          const Color(0xFFB9B8FF),
        ),
        AppColorScheme.midnight => const UiThemeData.midnight().withAccent(
          seed,
        ),
        AppColorScheme.charcoal => const UiThemeData.charcoal().withAccent(
          seed,
        ),
        AppColorScheme.obsidian => const UiThemeData.obsidian().withAccent(
          seed,
        ),
        _ => UiThemeData.darkFrom(accentColor: seed),
      };
    }

    // Dark-only presets keep their accent when light mode is requested.
    final base = switch (scheme) {
      AppColorScheme.paper || AppColorScheme.sand => const UiThemeData.sand(),
      AppColorScheme.mist => const UiThemeData.mist(),
      AppColorScheme.sage => const UiThemeData.sage(),
      AppColorScheme.lavender => const UiThemeData.lavender(),
      AppColorScheme.rose => const UiThemeData.rose(),
      AppColorScheme.porcelain => const UiThemeData.porcelain(),
      AppColorScheme.midnight ||
      AppColorScheme.charcoal ||
      AppColorScheme.obsidian => const UiThemeData.paper(),
    };
    return base.withAccent(seed);
  }
}
