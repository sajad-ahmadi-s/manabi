import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manabi/app/theme/tokens/app_color_tokens.dart';
import 'package:manabi/app/widgets/app_action.dart';
import 'package:manabi/features/settings/models/app_color_scheme.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  testWidgets(
    'dark outlined actions have visible borders and remain tappable',
    (tester) async {
      final semantics = tester.ensureSemantics();
      for (final scheme in AppColorScheme.values) {
        final kit = AppColorTokens.theme(scheme, Brightness.dark);
        for (final variant in [
          AppActionVariant.secondary,
          AppActionVariant.danger,
        ]) {
          var pressed = false;
          await tester.pumpWidget(
            MaterialApp(
              theme: ThemeData(brightness: Brightness.dark),
              home: UiTheme(
                data: kit,
                child: Center(
                  child: AppAction(
                    label: 'Action',
                    variant: variant,
                    onPressed: () => pressed = true,
                  ),
                ),
              ),
            ),
          );
          final boxes = tester.widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(AppAction),
              matching: find.byType(DecoratedBox),
            ),
          );
          final decoration = boxes
              .map((box) => box.decoration)
              .whereType<BoxDecoration>()
              .lastWhere(
                (d) => d.border != null && d.color == kit.colors.cream1,
              );
          final border = (decoration.border! as Border).top.color;
          final background = decoration.color!;
          final lighter = [
            border.computeLuminance(),
            background.computeLuminance(),
          ]..sort();
          expect(
            (lighter.last + .05) / (lighter.first + .05),
            greaterThanOrEqualTo(3),
            reason: '${scheme.name} ${variant.name}',
          );
          expect(find.bySemanticsLabel('Action'), findsOneWidget);
          await tester.tap(find.text('Action'));
          await tester.pump();
          expect(pressed, isTrue);
        }
      }
      semantics.dispose();
    },
  );
}
