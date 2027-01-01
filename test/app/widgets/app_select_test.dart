import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/app/widgets/app_select.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('selects an option below the fold in the Cupertino sheet', (
    tester,
  ) async {
    int? selected;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fa'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: AppSelect<int>(
            label: 'Choose',
            value: 0,
            options: [
              for (var i = 0; i < 30; i++)
                AppSelectOption(value: i, label: 'Option $i'),
            ],
            onChanged: (value) => selected = value,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose'));
    await tester.pumpAndSettle();
    final last = find.text('Option 29');
    await tester.ensureVisible(last);
    await tester.pumpAndSettle();
    await tester.tap(last);
    await tester.pumpAndSettle();
    expect(selected, 29);
    expect(last, findsNothing);
  });
}
