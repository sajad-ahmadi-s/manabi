import 'package:flutter/material.dart';
import 'package:azmoon_saz/features/settings/models/app_color_scheme.dart';
import 'package:azmoon_saz/app/theme/tokens/app_color_tokens.dart';
import 'package:azmoon_saz/app/theme/tokens/app_radius_tokens.dart';
import 'package:azmoon_saz/app/theme/tokens/app_typography_tokens.dart';

abstract final class AppTheme {
  static ThemeData light(AppColorScheme colorScheme) =>
      _theme(colorScheme, Brightness.light);
  static ThemeData dark(AppColorScheme colorScheme) =>
      _theme(colorScheme, Brightness.dark);

  static ThemeData _theme(AppColorScheme colorScheme, Brightness brightness) {
    final colors = AppColorTokens.resolve(colorScheme);
    final scheme =
        ColorScheme.fromSeed(
          seedColor: colors.seed,
          brightness: brightness,
        ).copyWith(
          surface: brightness == Brightness.light
              ? colors.lightSurface
              : colors.darkSurface,
        );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: brightness == Brightness.light
          ? colors.lightBackground
          : colors.darkBackground,
      appBarTheme: AppBarTheme(
        backgroundColor: brightness == Brightness.light
            ? colors.lightBackground
            : colors.darkBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontFamily: AppTypographyTokens.fontFamily,
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      textTheme: ThemeData(brightness: brightness).textTheme.apply(
        fontFamily: AppTypographyTokens.fontFamily,
        bodyColor: scheme.onSurface,
        displayColor: scheme.onSurface,
      ),
      cardTheme: CardThemeData(
        elevation: 1,
        shadowColor: scheme.shadow.withValues(alpha: .08),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadiusTokens.large),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadiusTokens.small),
        ),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadiusTokens.medium),
            ),
          ),
        ),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        menuStyle: MenuStyle(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadiusTokens.medium),
            ),
          ),
        ),
      ),
    );
  }
}
