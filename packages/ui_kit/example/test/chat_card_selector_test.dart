import 'package:ui_kit/ui_kit.dart';
import 'package:ui_kit_example/src/sections/chat_cards_section.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _theme = ElvaThemeData.paper();

void main() {
  testWidgets('selector initially renders provider schedule preview', (
    tester,
  ) async {
    await _pumpSelector(tester);

    expect(find.text('Provider schedule'), findsWidgets);
    expect(find.text('Main Office'), findsOneWidget);
    expect(find.text('Dr. Chen'), findsOneWidget);
  });

  testWidgets('selector updates selected preview when another card is tapped', (
    tester,
  ) async {
    await _pumpSelector(tester);

    await tester.tap(find.text('analytics_result_card'));
    await tester.pump();

    expect(find.text('Unconfirmed appointments'), findsOneWidget);
    expect(find.text('12'), findsWidgets);
  });

  testWidgets('selector can switch between blocked and provider schedule', (
    tester,
  ) async {
    await _pumpSelector(tester);

    await tester.tap(find.text('blocked'));
    await tester.pump();

    expect(find.text('Action blocked'), findsOneWidget);
    expect(find.text('Mike has opted out of SMS.'), findsOneWidget);

    await tester.tap(find.text('provider_schedule_card').first);
    await tester.pump();

    expect(find.text('Dr. Chen'), findsOneWidget);
  });

  testWidgets('selector can select new coverage cards', (tester) async {
    await _pumpSelector(tester);

    await tester.tap(find.text('denials_rfi').first);
    await tester.pump();
    expect(find.text('CLM-10482'), findsOneWidget);
    expect(find.text('Sarah Mitchell'), findsOneWidget);

    await tester.tap(find.text('openings_gaps_card').first);
    await tester.pump();
    expect(find.text('Dr. Lee'), findsOneWidget);
    expect(find.text('180 min'), findsOneWidget);

    await tester.tap(find.text('filter_clarification_card').first);
    await tester.pump();
    expect(find.text('Which schedule view should I use?'), findsOneWidget);
    expect(find.text('Unconfirmed'), findsOneWidget);
  });

  testWidgets('selector email preview shows HTML parity actions', (
    tester,
  ) async {
    await _pumpSelector(tester);

    await tester.tap(find.text('Email preview (legacy communication)').first);
    await tester.pump();

    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Send'), findsOneWidget);
    expect(find.text('Send email'), findsNothing);
  });

  testWidgets('selector appointment book shows HTML parity actions', (
    tester,
  ) async {
    await _pumpSelector(tester);

    await tester.tap(find.text('appointment').first);
    await tester.pump();

    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Confirm'), findsOneWidget);
  });

  testWidgets('selector appointment reschedule shows HTML parity actions', (
    tester,
  ) async {
    await _pumpSelector(tester);

    await tester.tap(find.text('appointment_reschedule').first);
    await tester.pump();

    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Confirm'), findsOneWidget);
  });

  testWidgets('selector appointment cancel shows HTML parity actions', (
    tester,
  ) async {
    await _pumpSelector(tester);

    await tester.tap(find.text('appointment_cancel').first);
    await tester.pump();

    expect(find.text('Keep it'), findsOneWidget);
    expect(find.text('Cancel appointment'), findsOneWidget);
  });

  testWidgets('selector appointment note shows HTML parity actions', (
    tester,
  ) async {
    await _pumpSelector(tester);

    await tester.tap(find.text('appointment_note').first);
    await tester.pump();

    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Save note'), findsOneWidget);
  });

  testWidgets('selector chart note shows HTML parity actions', (tester) async {
    await _pumpSelector(tester);

    await tester.tap(find.text('chart_note').first);
    await tester.pump();

    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Save note'), findsOneWidget);
  });

  testWidgets('selector contact update shows HTML parity actions', (
    tester,
  ) async {
    await _pumpSelector(tester);

    await tester.tap(find.text('contact_update').first);
    await tester.pump();

    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('selector send forms shows single HTML parity action', (
    tester,
  ) async {
    await _pumpSelector(tester);

    await tester.tap(find.text('send_forms').first);
    await tester.pump();

    expect(find.text('Send'), findsOneWidget);
    expect(find.text('Cancel'), findsNothing);
  });

  testWidgets('selector backend sms shows shared communication action', (
    tester,
  ) async {
    await _pumpSelector(tester);

    await tester.tap(find.text('sms (backend W-01)').first);
    await tester.pump();

    expect(find.text('Send'), findsOneWidget);
  });

  testWidgets('selector backend email shows shared communication action', (
    tester,
  ) async {
    await _pumpSelector(tester);

    await tester.tap(find.text('email (backend W-02)').first);
    await tester.pump();

    expect(find.text('Send'), findsOneWidget);
  });

  testWidgets('selector filter clarification shows app-provided action row', (
    tester,
  ) async {
    await _pumpSelector(tester);

    await tester.tap(find.text('filter_clarification_card').first);
    await tester.pump();

    expect(find.text('Apply filters'), findsOneWidget);
  });

  testWidgets('selector read_data shows read-data rows', (tester) async {
    await _pumpSelector(tester);

    await tester.tap(find.text('read_data').first);
    await tester.pump();

    expect(find.text('Read data'), findsOneWidget);
    expect(find.text('Patient balance'), findsOneWidget);
    expect(find.text('Forms pending'), findsOneWidget);
    expect(find.text('AR follow-up'), findsOneWidget);
    expect(find.text('Practice note'), findsNothing);
    expect(
      find.text(
        'Short-form context cards can carry a useful fact, cultural note, or assistant explanation.',
      ),
      findsNothing,
    );
  });

  testWidgets('selector renders in narrow and wide layouts', (tester) async {
    await _pumpSelector(tester, width: 390);
    expect(tester.takeException(), isNull);

    await _pumpSelector(tester, width: 900);
    expect(tester.takeException(), isNull);
  });

  test('HTML card type coverage map covers expected showcase types', () {
    const expectedCardTypes = <String>{
      'communication',
      'sms',
      'email',
      'appointment',
      'appointment_cancel',
      'appointment_reschedule',
      'appointment_note',
      'chart_note',
      'contact_update',
      'send_forms',
      'disambiguation',
      'blocked',
      'insurance_benefits_card',
      'patient_balance_card',
      'patient_health_summary_card',
      'dental_history_card',
      'treatment_plan_card',
      'patient_appointments_card',
      'claims_preauth_card',
      'patient_communications_card',
      'forms_documents_card',
      'recall_hygiene_card',
      'family_guarantor_card',
      'patient_opportunities_card',
      'claims_work_queue',
      'denials_rfi',
      'ar_aging',
      'today_schedule_overview_card',
      'provider_schedule_card',
      'openings_gaps_card',
      'today_performance_card',
      'today_appointments_list_card',
      'today_unconfirmed_list_card',
      'today_waiting_list_card',
      'patients_list_card',
      'claims_list_card',
      'balances_list_card',
      'recalls_list_card',
      'filter_clarification_card',
      'analytics_result_card',
      'read_data',
    };

    expect(
      chatCardShowcaseHtmlCardTypeCoverage.keys.toSet(),
      expectedCardTypes,
    );
    expect(
      chatCardShowcaseHtmlCardTypeCoverage['sms'],
      'ElvaCommunicationCard',
    );
    expect(
      chatCardShowcaseHtmlCardTypeCoverage['email'],
      'ElvaCommunicationCard',
    );
    expect(
      chatCardShowcaseHtmlCardTypeCoverage['today_unconfirmed_list_card'],
      'ElvaListCard',
    );
    expect(chatCardShowcaseHtmlCardTypeCoverage['read_data'], 'ElvaListCard');
    expect(
      chatCardShowcaseHtmlCardTypeCoverage.values.every(
        (widgetName) => widgetName.isNotEmpty,
      ),
      isTrue,
    );
  });
}

Future<void> _pumpSelector(WidgetTester tester, {double width = 900}) async {
  final height = width < 760 ? 1600.0 : 1000.0;

  await tester.binding.setSurfaceSize(Size(width, height));
  addTearDown(() async {
    await tester.binding.setSurfaceSize(null);
  });

  await tester.pumpWidget(
    ElvaTheme(
      data: _theme,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(size: Size(width, height)),
          child: const Center(child: ChatCardSelectorShowcase()),
        ),
      ),
    ),
  );
  await tester.pump();
}
