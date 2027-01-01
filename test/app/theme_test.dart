import 'package:flutter_test/flutter_test.dart';
import 'package:manabi/app/theme/app_theme.dart';
import 'package:manabi/features/settings/models/app_color_scheme.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  test('Material typography follows the shared kit in both brightnesses', () {
    const typography = UiThemeTypography.paper();
    for (final theme in [
      AppTheme.light(AppColorScheme.paper),
      AppTheme.dark(AppColorScheme.paper),
    ]) {
      expect(theme.appBarTheme.titleTextStyle?.fontSize, typography.h3);
      expect(theme.textTheme.headlineMedium?.fontSize, typography.h2);
      expect(theme.textTheme.headlineSmall?.fontSize, typography.h3);
      expect(theme.textTheme.bodyMedium?.fontSize, typography.body);
      expect(theme.textTheme.bodySmall?.fontSize, typography.sm);
    }
  });
}
