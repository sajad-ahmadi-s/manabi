import 'package:flutter_test/flutter_test.dart';
import 'package:manabi/app/widgets/app_toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  testWidgets('kit toasts replace old feedback and invoke retry only once', (
    tester,
  ) async {
    await tester.pumpWidget(
      const UiTheme(
        data: UiThemeData.paper(),
        child: MaterialApp(home: Scaffold(body: Text('Exam'))),
      ),
    );
    final context = tester.element(find.text('Exam'));
    var retries = 0;
    showAppToast(context, 'Saved');
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
    showAppToast(
      context,
      'Offline',
      tone: UiFeedbackTone.warning,
      actionLabel: 'Retry',
      onAction: () => retries++,
    );
    await tester.pumpAndSettle();
    expect(find.byType(UiToastShell), findsOneWidget);
    expect(find.text('Saved'), findsNothing);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.byType(UiToastShell), findsNothing);
    expect(retries, 1);
  });
}
