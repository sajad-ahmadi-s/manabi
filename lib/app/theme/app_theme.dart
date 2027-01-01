import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart' show UiColors, UiThemeTypography;
import 'package:manabi/features/settings/models/app_color_scheme.dart';
import 'package:manabi/app/theme/tokens/app_color_tokens.dart';
import 'package:manabi/app/theme/tokens/app_radius_tokens.dart';
import 'package:manabi/app/theme/tokens/app_typography_tokens.dart';

abstract final class AppTheme {
  static ThemeData light(AppColorScheme colorScheme) =>
      _theme(colorScheme, Brightness.light);
  static ThemeData dark(AppColorScheme colorScheme) =>
      _theme(colorScheme, Brightness.dark);

  static ThemeData _theme(AppColorScheme colorScheme, Brightness brightness) {
    final colors = AppColorTokens.theme(colorScheme, brightness).colors;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColorTokens.resolve(colorScheme).seed,
          brightness: brightness,
        ).copyWith(
          primary: colors.primary,
          onPrimary: UiColors.onSolid(colors.primary),
          surface: colors.cream1,
          onSurface: colors.ink0,
        );
    const typography = UiThemeTypography.paper();
    final baseTextTheme = ThemeData(brightness: brightness).textTheme.apply(
      fontFamily: AppTypographyTokens.fontFamily,
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
    final textTheme = baseTextTheme.copyWith(
      headlineLarge: baseTextTheme.headlineLarge?.copyWith(
        fontSize: typography.h1,
        fontWeight: FontWeight.w600,
      ),
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(
        fontSize: typography.h2,
        fontWeight: FontWeight.w600,
      ),
      headlineSmall: baseTextTheme.headlineSmall?.copyWith(
        fontSize: typography.h3,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(fontSize: typography.lead),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(fontSize: typography.body),
      bodySmall: baseTextTheme.bodySmall?.copyWith(fontSize: typography.sm),
      labelLarge: baseTextTheme.labelLarge?.copyWith(fontSize: typography.body),
      labelMedium: baseTextTheme.labelMedium?.copyWith(fontSize: typography.sm),
      labelSmall: baseTextTheme.labelSmall?.copyWith(fontSize: typography.xs),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.cream0,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.cream0,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontFamily: AppTypographyTokens.fontFamily,
          fontSize: typography.h3,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
      ),
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final platform in TargetPlatform.values)
            platform: const _PageMotion(),
        },
      ),
      textTheme: textTheme,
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

/// Keep the platform back gesture while the new page softly replaces the old.
final class _PageMotion extends PageTransitionsBuilder {
  const _PageMotion();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final platform = Theme.of(context).platform;
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (platform == TargetPlatform.android && !reduce) {
      return const PredictiveBackPageTransitionsBuilder().buildTransitions(
        route,
        context,
        animation,
        secondaryAnimation,
        child,
      );
    }
    final progress = reduce
        ? kAlwaysCompleteAnimation
        : animation.drive(CurveTween(curve: Curves.easeInOutCubic));
    final page = FadeTransition(
      opacity: progress,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, .014),
          end: Offset.zero,
        ).animate(progress),
        child: child,
      ),
    );
    if (platform == TargetPlatform.iOS || platform == TargetPlatform.macOS) {
      // Use the Cupertino gesture detector without the full-width slide.
      return const CupertinoPageTransitionsBuilder().buildTransitions(
        route,
        context,
        kAlwaysCompleteAnimation,
        kAlwaysDismissedAnimation,
        page,
      );
    }
    return page;
  }
}
