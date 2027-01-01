import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manabi/app/theme/app_theme.dart';
import 'package:manabi/app/theme/tokens/app_color_tokens.dart';
import 'package:manabi/app/widgets/app_action.dart';
import 'package:manabi/features/settings/models/app_color_scheme.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  for (final (direction, label, font) in [
    (TextDirection.ltr, 'New exam', 'packages/ui_kit/Inter Tight'),
    (TextDirection.rtl, 'آزمون جدید', 'packages/ui_kit/Vazirmatn'),
  ]) {
    testWidgets('Manabi action supports $direction', (tester) async {
      var activated = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(AppColorScheme.paper),
          home: UiTheme(
            data: AppColorTokens.theme(AppColorScheme.paper, Brightness.light),
            child: Directionality(
              textDirection: direction,
              child: Center(
                child: AppAction(
                  label: label,
                  icon: UiIconKind.plus,
                  onPressed: () => activated = true,
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.widget<Text>(find.text(label)).style!.fontFamily, font);
      expect(
        tester.getCenter(find.text(label)).dy,
        closeTo(tester.getCenter(find.byType(UiIcon)).dy, .01),
      );
      await tester.tap(find.text(label));
      await tester.pump();
      expect(activated, isTrue);
    });
  }
}
