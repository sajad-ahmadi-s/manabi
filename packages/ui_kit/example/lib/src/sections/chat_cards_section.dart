import 'package:elva_chat/elva_chat_ui.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:flutter/widgets.dart';

import '../reference_primitives/reference_demo_tile.dart';
import '../reference_primitives/reference_grid.dart';
import '../reference_primitives/reference_section.dart';
import '../reference_primitives/reference_subsection.dart';

/// Visual-only coverage map for the HTML showcase `card_type` examples.
///
/// Consuming apps own backend parsing and convert payloads into these shared
/// display widgets before passing labels, rows, and callbacks to `ui_kit`.
const chatCardShowcaseHtmlCardTypeCoverage = <String, String>{
  'communication': 'ElvaCommunicationCard',
  'sms': 'ElvaCommunicationCard',
  'email': 'ElvaCommunicationCard',
  'appointment': 'ElvaAppointmentActionCard.book',
  'appointment_cancel': 'ElvaAppointmentActionCard.cancel',
  'appointment_reschedule': 'ElvaAppointmentActionCard.reschedule',
  'appointment_note': 'ElvaNoteCard.appointment',
  'chart_note': 'ElvaNoteCard.chart',
  'contact_update': 'ElvaContactUpdateCard',
  'send_forms': 'ElvaSendFormsCard',
  'disambiguation': 'ElvaDisambiguationCard',
  'blocked': 'ElvaBlockedCard',
  'insurance_benefits_card': 'ElvaInsuranceCard',
  'patient_balance_card': 'ElvaPatientBalanceCard',
  'patient_health_summary_card': 'ElvaPatientReadCard',
  'dental_history_card': 'ElvaPatientReadCard',
  'treatment_plan_card': 'ElvaPatientReadCard',
  'patient_appointments_card': 'ElvaListCard',
  'claims_preauth_card': 'ElvaClaimsWorkQueueCard',
  'patient_communications_card': 'ElvaListCard',
  'forms_documents_card': 'ElvaListCard',
  'recall_hygiene_card': 'ElvaListCard',
  'family_guarantor_card': 'ElvaPatientReadCard',
  'patient_opportunities_card': 'ElvaPatientReadCard',
  'claims_work_queue': 'ElvaClaimsWorkQueueCard',
  'denials_rfi': 'ElvaDenialsRfiCard',
  'ar_aging': 'ElvaArAgingCard',
  'today_schedule_overview_card': 'ElvaTodayScheduleOverviewCard',
  'provider_schedule_card': 'ElvaProviderScheduleCard',
  'openings_gaps_card': 'ElvaOpeningsGapsCard',
  'today_performance_card': 'ElvaTodaySoFarCard',
  'today_appointments_list_card': 'ElvaListCard',
  'today_unconfirmed_list_card': 'ElvaListCard',
  'today_waiting_list_card': 'ElvaListCard',
  'patients_list_card': 'ElvaListCard',
  'claims_list_card': 'ElvaListCard',
  'balances_list_card': 'ElvaListCard',
  'recalls_list_card': 'ElvaListCard',
  'filter_clarification_card': 'ElvaFilterClarificationCard',
  'analytics_result_card': 'ElvaAnalyticsResultCard',
  'read_data': 'ElvaListCard',
};

final class ChatCardsSection extends StatefulWidget {
  const ChatCardsSection({super.key});

  @override
  State<ChatCardsSection> createState() {
    return _ChatCardsSectionState();
  }
}

final class _ChatCardsSectionState extends State<ChatCardsSection> {
  ElvaChatCardTreatment _treatment = ElvaChatCardTreatment.both;

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);

    return ReferenceSection(
      number: '05',
      title: 'Chat cards',
      lead: 'Shared visual cards for Elva Mobile and Chairside chat surfaces.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ElvaSegmentedChoice(
            value: _treatment.name,
            options: const <ElvaSegmentedChoiceOption>[
              ElvaSegmentedChoiceOption(value: 'plain', label: 'Plain'),
              ElvaSegmentedChoiceOption(value: 'wash', label: 'Wash'),
              ElvaSegmentedChoiceOption(value: 'accent', label: 'Accent'),
              ElvaSegmentedChoiceOption(value: 'both', label: 'Both'),
            ],
            onChanged: _setTreatment,
          ),
          SizedBox(height: theme.spacing.sp6),
          const _ChatIconsSubsection(),
          SizedBox(height: theme.spacing.sp8),
          ReferenceSubsection(
            label: 'Chat Card Selector',
            child: ChatCardSelectorShowcase(treatment: _treatment),
          ),
          SizedBox(height: theme.spacing.sp8),
          ReferenceSubsection(
            label: 'Write and system cards',
            child: ReferenceGrid(
              minItemWidth: 340,
              children: <Widget>[
                ReferenceDemoTile(
                  label: 'SMS preview (legacy communication)',
                  child: ElvaCommunicationCard(
                    treatment: _treatment,
                    channel: ElvaCommunicationChannel.sms,
                    patientName: 'Sarah Johnson',
                    destination: '(555) 123-4567',
                    senderLine: 'Smith Dental - (555) 555-0140',
                    body:
                        'Hi Sarah, reminder: appointment tomorrow at 2:30pm with Dr. Chen.',
                    actions: _smsPreviewActions,
                  ),
                ),
                ReferenceDemoTile(
                  label: 'Email preview (legacy communication)',
                  child: ElvaCommunicationCard(
                    treatment: _treatment,
                    channel: ElvaCommunicationChannel.email,
                    patientName: 'John Anderson',
                    destination: 'john@example.com',
                    senderEmail: 'hello@smithdental.com',
                    subject: 'Your treatment estimate',
                    body: 'Hi John,\n\nAttached is the treatment estimate.',
                    actions: _emailPreviewActions,
                  ),
                ),
                ReferenceDemoTile(
                  label: 'sms (backend W-01)',
                  child: ElvaCommunicationCard(
                    treatment: _treatment,
                    channel: ElvaCommunicationChannel.sms,
                    patientName: 'Sarah Johnson',
                    destination: '(555) 123-4567',
                    senderLine: 'Smith Dental - (555) 555-0140',
                    body:
                        'Hi Sarah, reminder: appointment tomorrow at 2:30pm with Dr. Chen.',
                    actions: _smsPreviewActions,
                  ),
                ),
                ReferenceDemoTile(
                  label: 'email (backend W-02)',
                  child: ElvaCommunicationCard(
                    treatment: _treatment,
                    channel: ElvaCommunicationChannel.email,
                    patientName: 'John Anderson',
                    destination: 'john@example.com',
                    senderEmail: 'hello@smithdental.com',
                    subject: 'Your treatment estimate',
                    body: 'Hi John,\n\nAttached is the treatment estimate.',
                    actions: _emailPreviewActions,
                  ),
                ),
                ReferenceDemoTile(
                  label: 'appointment',
                  child: ElvaAppointmentActionCard(
                    treatment: _treatment,
                    actionType: ElvaAppointmentActionType.book,
                    patientName: 'John Anderson',
                    to: _appointmentSlot,
                    actions: _appointmentBookActions,
                  ),
                ),
                ReferenceDemoTile(
                  label: 'appointment_cancel',
                  child: ElvaAppointmentActionCard(
                    treatment: _treatment,
                    actionType: ElvaAppointmentActionType.cancel,
                    patientName: 'Sarah Johnson',
                    from: _appointmentSlot,
                    actions: _appointmentCancelActions,
                  ),
                ),
                ReferenceDemoTile(
                  label: 'appointment_reschedule',
                  child: ElvaAppointmentActionCard(
                    treatment: _treatment,
                    actionType: ElvaAppointmentActionType.reschedule,
                    patientName: 'David Lee',
                    to: _appointmentSlot,
                    actions: _appointmentRescheduleActions,
                  ),
                ),
                ReferenceDemoTile(
                  label: 'appointment_note',
                  child: ElvaNoteCard(
                    treatment: _treatment,
                    kind: ElvaNoteCardKind.appointment,
                    patientName: 'Sarah Johnson',
                    note: 'Patient asked to discuss whitening options.',
                    actions: _appointmentNoteActions,
                  ),
                ),
                ReferenceDemoTile(
                  label: 'chart_note',
                  child: ElvaNoteCard(
                    treatment: _treatment,
                    kind: ElvaNoteCardKind.chart,
                    patientName: 'Sarah Johnson',
                    note: 'Left voicemail about outstanding estimate.',
                    actions: _chartNoteActions,
                  ),
                ),
                ReferenceDemoTile(
                  label: 'contact_update',
                  child: ElvaContactUpdateCard(
                    treatment: _treatment,
                    patientName: 'Sarah Johnson',
                    fieldLabel: 'Mobile Phone',
                    oldValue: '(555) 111-2222',
                    newValue: '(555) 987-6543',
                    actions: _contactUpdateActions,
                  ),
                ),
                ReferenceDemoTile(
                  label: 'send_forms',
                  child: ElvaSendFormsCard(
                    treatment: _treatment,
                    patientName: 'Lisa Park',
                    forms: const <ElvaSendFormsCardItem>[
                      ElvaSendFormsCardItem(
                        name: 'Health History Update',
                        statusLabel: 'Never sent',
                      ),
                      ElvaSendFormsCardItem(
                        name: 'HIPAA Consent',
                        statusLabel: '13mo old',
                      ),
                    ],
                    actions: _sendFormsActions,
                  ),
                ),
                ReferenceDemoTile(
                  label: 'blocked',
                  child: ElvaBlockedCard(
                    treatment: _treatment,
                    attemptedAction: 'Send SMS to Mike Chen',
                    reason: 'Mike has opted out of SMS.',
                    detail: 'Last preference update March 15.',
                    hint: 'Email is still available.',
                    actions: _blockedActions,
                  ),
                ),
                ReferenceDemoTile(
                  label: 'disambiguation',
                  child: ElvaDisambiguationCard(
                    treatment: _treatment,
                    query: 'Sarah',
                    matchCount: 3,
                    candidates: const <ElvaDisambiguationCandidate>[
                      ElvaDisambiguationCandidate(
                        name: 'Sarah Johnson',
                        dobLabel: '5/14/85',
                        lastVisitLabel: 'Apr 3',
                        providerName: 'Dr. Chen',
                      ),
                      ElvaDisambiguationCandidate(
                        name: 'Sarah Martinez',
                        dobLabel: '3/22/91',
                        lastVisitLabel: '2 weeks ago',
                        providerName: 'Dr. Patel',
                      ),
                    ],
                  ),
                ),
                ReferenceDemoTile(
                  label: 'filter_clarification_card',
                  child: ElvaFilterClarificationCard(
                    treatment: _treatment,
                    intentLabel: 'L-01',
                    prompt: 'Which schedule view should I use?',
                    appliedFilters: const <String>['Main Office', 'Today'],
                    choices: _filterChoices,
                    actions: _filterActions,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: theme.spacing.sp8),
          ReferenceSubsection(
            label: 'Read and office cards',
            child: ReferenceGrid(
              minItemWidth: 340,
              children: <Widget>[
                ReferenceDemoTile(
                  label: 'insurance_benefits_card',
                  child: ElvaInsuranceCard(
                    treatment: _treatment,
                    patient: _patient,
                    tiers: const <ElvaInsuranceTier>[
                      ElvaInsuranceTier(
                        carrierName: 'Delta Dental',
                        tierLabel: 'primary',
                        memberId: 'DDI123',
                        planType: 'PPO',
                        annualMaxLabel: r'$2,000',
                        annualRemainingLabel: r'$1,640',
                      ),
                    ],
                    actions: _insuranceActions,
                  ),
                ),
                ReferenceDemoTile(
                  label: 'patient_balance_card',
                  child: ElvaPatientBalanceCard(
                    treatment: _treatment,
                    patientName: _patient.name,
                    totalBalanceLabel: r'$420',
                    lineItems: const <ElvaPatientBalanceLineItem>[
                      ElvaPatientBalanceLineItem(
                        label: 'Current due',
                        amountLabel: r'$120',
                      ),
                      ElvaPatientBalanceLineItem(
                        label: 'Insurance pending',
                        amountLabel: r'$80',
                      ),
                    ],
                    actions: _patientReadActions,
                  ),
                ),
                ReferenceDemoTile(
                  label: 'provider_schedule_card',
                  child: ElvaProviderScheduleCard(
                    treatment: _treatment,
                    locationName: 'Main Office',
                    providers: const <ElvaProviderScheduleCardProvider>[
                      ElvaProviderScheduleCardProvider(
                        name: 'Dr. Chen',
                        appointmentCountBadge: '14 appts',
                        expectedProductionLabel: r'$9,850',
                      ),
                    ],
                  ),
                ),
                ReferenceDemoTile(
                  label: 'today_schedule_overview_card',
                  child: ElvaTodayScheduleOverviewCard(
                    treatment: _treatment,
                    dateLabel: '2026-05-12',
                    locationName: 'Main Office',
                    metrics: _scheduleMetrics,
                    items: _appointmentItems,
                    followups: _scheduleFollowups,
                  ),
                ),
                ReferenceDemoTile(
                  label: 'claims_work_queue',
                  child: ElvaClaimsWorkQueueCard(
                    treatment: _treatment,
                    metrics: _claimsMetrics,
                    priorityRows: const <ElvaClaimsWorkQueueItem>[
                      ElvaClaimsWorkQueueItem(
                        patientName: 'Sarah Mitchell',
                        issueSummary: 'Missing X-ray',
                      ),
                    ],
                  ),
                ),
                ReferenceDemoTile(
                  label: 'denials_rfi',
                  child: ElvaDenialsRfiCard(
                    treatment: _treatment,
                    subtitle: 'Main Office - as of 9:00 AM',
                    openDenialRfiCount: 5,
                    totalAmountLabel: r'$1,200',
                    deniedClaimCount: 2,
                    rfiCount: 3,
                    appealDeadlineSoonCount: 1,
                    priorityRows: _denialsRows,
                  ),
                ),
                ReferenceDemoTile(
                  label: 'ar_aging',
                  child: ElvaArAgingCard(
                    treatment: _treatment,
                    locationName: 'Main Office',
                    metrics: _arMetrics,
                  ),
                ),
                ReferenceDemoTile(
                  label: 'openings_gaps_card',
                  child: ElvaOpeningsGapsCard(
                    treatment: _treatment,
                    subtitle: 'Main Office - today',
                    todayGapCount: 3,
                    todayGapMinutesLabel: '180 min',
                    rangeGapCount: 9,
                    estimatedFillValueLabel: r'$4,500',
                    gapRows: _openingGaps,
                    candidateRows: _candidateRows,
                    providerOpeningRows: _providerOpenings,
                  ),
                ),
                ReferenceDemoTile(
                  label: 'today_appointments_list_card',
                  child: ElvaListCard(
                    treatment: _treatment,
                    title: '3 unconfirmed today',
                    meta: 'Main Office - 1 of 3',
                    items: _appointmentItems,
                    followups: _listFollowups,
                  ),
                ),
                ReferenceDemoTile(
                  label: 'analytics_result_card',
                  child: ElvaAnalyticsResultCard(
                    treatment: _treatment,
                    metric: 'Unconfirmed appointments',
                    operation: 'count',
                    headlineValue: '12',
                    anomalyMessage:
                        'Count is unusually high vs. the last 4 weeks.',
                    comparison: const <ElvaChatMetricGridItem>[
                      ElvaChatMetricGridItem(label: 'Last week', value: '9'),
                      ElvaChatMetricGridItem(label: 'This week', value: '12'),
                    ],
                  ),
                ),
                ReferenceDemoTile(
                  label: 'patient_health_summary_card',
                  child: ElvaPatientReadCard(
                    treatment: _treatment,
                    patient: _patient,
                    title: 'Health summary',
                    icon: ElvaIconKind.heart,
                    meta: 'Required',
                    actions: _patientReadActions,
                    children: const <Widget>[
                      ElvaChatPill(
                        label: 'Diabetes',
                        tone: ElvaChatPillTone.warning,
                      ),
                    ],
                  ),
                ),
                ReferenceDemoTile(
                  label: 'today_performance_card',
                  child: ElvaTodaySoFarCard(
                    treatment: _treatment,
                    locationName: 'Main Office',
                    metrics: const <ElvaChatMetricGridItem>[
                      ElvaChatMetricGridItem(label: 'Seen', value: '6/8'),
                      ElvaChatMetricGridItem(
                        label: 'Production',
                        value: r'$4,200',
                      ),
                    ],
                  ),
                ),
                ReferenceDemoTile(
                  label: 'read_data',
                  child: ElvaListCard(
                    treatment: _treatment,
                    title: 'Read data',
                    meta: 'Practice snapshot',
                    items: _readDataItems,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _setTreatment(String value) {
    setState(() {
      _treatment = ElvaChatCardTreatment.values.firstWhere(
        (treatment) => treatment.name == value,
      );
    });
  }
}

final class ChatCardSelectorShowcase extends StatefulWidget {
  const ChatCardSelectorShowcase({
    super.key,
    this.treatment = ElvaChatCardTreatment.both,
  });

  final ElvaChatCardTreatment treatment;

  @override
  State<ChatCardSelectorShowcase> createState() {
    return _ChatCardSelectorShowcaseState();
  }
}

final class _ChatCardSelectorShowcaseState
    extends State<ChatCardSelectorShowcase> {
  _ChatCardSample _selected = _ChatCardSample.providerSchedule;

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 760;
        final list = _ChatCardSelectorList(
          selected: _selected,
          onSelected: _setSelected,
        );
        final preview = _ChatCardSelectorPreview(
          sample: _selected,
          treatment: widget.treatment,
        );

        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(width: 300, child: list),
              SizedBox(width: theme.spacing.sp5),
              Expanded(child: preview),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            list,
            SizedBox(height: theme.spacing.sp5),
            preview,
          ],
        );
      },
    );
  }

  void _setSelected(_ChatCardSample sample) {
    setState(() {
      _selected = sample;
    });
  }
}

final class _ChatCardSelectorList extends StatelessWidget {
  const _ChatCardSelectorList({
    required this.selected,
    required this.onSelected,
  });

  final _ChatCardSample selected;
  final ValueChanged<_ChatCardSample> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.cream1,
        border: Border.all(color: theme.colors.cream2),
        borderRadius: BorderRadius.circular(theme.radius.lg),
        boxShadow: theme.elevation.shadow1,
      ),
      child: Padding(
        padding: EdgeInsets.all(theme.spacing.sp4),
        child: Wrap(
          spacing: theme.spacing.sp2,
          runSpacing: theme.spacing.sp2,
          children: <Widget>[
            for (final sample in _ChatCardSample.values)
              _ChatCardSelectorButton(
                sample: sample,
                selected: sample == selected,
                onPressed: () => onSelected(sample),
              ),
          ],
        ),
      ),
    );
  }
}

final class _ChatCardSelectorButton extends StatelessWidget {
  const _ChatCardSelectorButton({
    required this.sample,
    required this.selected,
    required this.onPressed,
  });

  final _ChatCardSample sample;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);

    return Semantics(
      button: true,
      selected: selected,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPressed,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: selected ? theme.colors.aiTint : theme.colors.cream0,
              border: Border.all(
                color: selected ? theme.colors.ai4 : theme.colors.cream2,
              ),
              borderRadius: BorderRadius.circular(theme.radius.pill),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 12),
              child: Text(
                sample.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? theme.colors.ai3 : theme.colors.ink2,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _ChatCardSelectorPreview extends StatelessWidget {
  const _ChatCardSelectorPreview({
    required this.sample,
    required this.treatment,
  });

  final _ChatCardSample sample;
  final ElvaChatCardTreatment treatment;

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.surfaceMute,
        border: Border.all(color: theme.colors.cream2),
        borderRadius: BorderRadius.circular(theme.radius.lg),
      ),
      child: Padding(
        padding: EdgeInsets.all(theme.spacing.sp4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              sample.label,
              style: TextStyle(
                color: theme.colors.ink0,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: theme.spacing.sp4),
            sample.card(treatment),
          ],
        ),
      ),
    );
  }
}

final class _ChatIconsSubsection extends StatelessWidget {
  const _ChatIconsSubsection();

  @override
  Widget build(BuildContext context) {
    return ReferenceSubsection(
      label: 'Chat Icons',
      child: ReferenceGrid(
        minItemWidth: 112,
        children: const <Widget>[
          _ChatIconTile(icon: ElvaIconKind.calendarX, label: 'calendarX'),
          _ChatIconTile(icon: ElvaIconKind.user, label: 'user'),
          _ChatIconTile(icon: ElvaIconKind.wallet, label: 'wallet'),
          _ChatIconTile(icon: ElvaIconKind.sparkle, label: 'sparkle'),
          _ChatIconTile(icon: ElvaIconKind.chat, label: 'chat'),
          _ChatIconTile(icon: ElvaIconKind.mail, label: 'mail'),
          _ChatIconTile(icon: ElvaIconKind.calendar, label: 'calendar'),
          _ChatIconTile(icon: ElvaIconKind.clipboard, label: 'clipboard'),
          _ChatIconTile(icon: ElvaIconKind.shield, label: 'shield'),
          _ChatIconTile(icon: ElvaIconKind.activity, label: 'activity'),
          _ChatIconTile(icon: ElvaIconKind.alert, label: 'alert'),
          _ChatIconTile(icon: ElvaIconKind.send, label: 'send'),
          _ChatIconTile(icon: ElvaIconKind.undo, label: 'undo'),
        ],
      ),
    );
  }
}

final class _ChatIconTile extends StatelessWidget {
  const _ChatIconTile({required this.icon, required this.label});

  final ElvaIconKind icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.cream1,
        border: Border.all(color: theme.colors.cream2),
        borderRadius: BorderRadius.circular(theme.radius.md),
      ),
      child: Padding(
        padding: EdgeInsets.all(theme.spacing.sp3),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ElvaIcon(kind: icon, color: theme.colors.ink1),
            SizedBox(height: theme.spacing.sp2),
            ElvaText.mono(
              label,
              color: theme.colors.ink2,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

enum _ChatCardSample {
  providerSchedule('provider_schedule_card'),
  smsPreview('SMS preview (legacy communication)'),
  emailPreview('Email preview (legacy communication)'),
  backendSms('sms (backend W-01)'),
  backendEmail('email (backend W-02)'),
  appointmentBook('appointment'),
  appointmentCancel('appointment_cancel'),
  appointmentReschedule('appointment_reschedule'),
  appointmentNote('appointment_note'),
  chartNote('chart_note'),
  contactUpdate('contact_update'),
  sendForms('send_forms'),
  insurance('insurance_benefits_card'),
  patientBalance('patient_balance_card'),
  todayScheduleOverview('today_schedule_overview_card'),
  claimsWorkQueue('claims_work_queue'),
  denialsRfi('denials_rfi'),
  arAging('ar_aging'),
  openingsGaps('openings_gaps_card'),
  listCard('today_appointments_list_card'),
  analyticsResult('analytics_result_card'),
  disambiguation('disambiguation'),
  blocked('blocked'),
  filterClarification('filter_clarification_card'),
  todaySoFar('today_performance_card'),
  readData('read_data');

  const _ChatCardSample(this.label);

  final String label;

  Widget card(ElvaChatCardTreatment treatment) {
    return switch (this) {
      _ChatCardSample.providerSchedule => ElvaProviderScheduleCard(
        treatment: treatment,
        locationName: 'Main Office',
        providers: const <ElvaProviderScheduleCardProvider>[
          ElvaProviderScheduleCardProvider(
            name: 'Dr. Chen',
            appointmentCountBadge: '14 appts',
            expectedProductionLabel: r'$9,850',
          ),
        ],
      ),
      _ChatCardSample.smsPreview => ElvaCommunicationCard(
        treatment: treatment,
        channel: ElvaCommunicationChannel.sms,
        patientName: 'Sarah Johnson',
        destination: '(555) 123-4567',
        senderLine: 'Smith Dental - (555) 555-0140',
        body:
            'Hi Sarah, reminder: appointment tomorrow at 2:30pm with Dr. Chen.',
        actions: _smsPreviewActions,
      ),
      _ChatCardSample.emailPreview => ElvaCommunicationCard(
        treatment: treatment,
        channel: ElvaCommunicationChannel.email,
        patientName: 'John Anderson',
        destination: 'john@example.com',
        subject: 'Your treatment estimate',
        body: 'Hi John,\n\nAttached is the treatment estimate.',
        actions: _emailPreviewActions,
      ),
      _ChatCardSample.backendSms => ElvaCommunicationCard(
        treatment: treatment,
        channel: ElvaCommunicationChannel.sms,
        patientName: 'Sarah Johnson',
        destination: '(555) 123-4567',
        senderLine: 'Smith Dental - (555) 555-0140',
        body:
            'Hi Sarah, reminder: appointment tomorrow at 2:30pm with Dr. Chen.',
        actions: _smsPreviewActions,
      ),
      _ChatCardSample.backendEmail => ElvaCommunicationCard(
        treatment: treatment,
        channel: ElvaCommunicationChannel.email,
        patientName: 'John Anderson',
        destination: 'john@example.com',
        subject: 'Your treatment estimate',
        body: 'Hi John,\n\nAttached is the treatment estimate.',
        actions: _emailPreviewActions,
      ),
      _ChatCardSample.appointmentBook => ElvaAppointmentActionCard(
        treatment: treatment,
        actionType: ElvaAppointmentActionType.book,
        patientName: 'John Anderson',
        to: _appointmentSlot,
        actions: _appointmentBookActions,
      ),
      _ChatCardSample.appointmentCancel => ElvaAppointmentActionCard(
        treatment: treatment,
        actionType: ElvaAppointmentActionType.cancel,
        patientName: 'Sarah Johnson',
        from: _appointmentSlot,
        actions: _appointmentCancelActions,
      ),
      _ChatCardSample.appointmentReschedule => ElvaAppointmentActionCard(
        treatment: treatment,
        actionType: ElvaAppointmentActionType.reschedule,
        patientName: 'David Lee',
        to: _appointmentSlot,
        actions: _appointmentRescheduleActions,
      ),
      _ChatCardSample.appointmentNote => ElvaNoteCard(
        treatment: treatment,
        kind: ElvaNoteCardKind.appointment,
        patientName: 'Sarah Johnson',
        note: 'Patient asked to discuss whitening options.',
        actions: _appointmentNoteActions,
      ),
      _ChatCardSample.chartNote => ElvaNoteCard(
        treatment: treatment,
        kind: ElvaNoteCardKind.chart,
        patientName: 'Sarah Johnson',
        note: 'Left voicemail about outstanding estimate.',
        actions: _chartNoteActions,
      ),
      _ChatCardSample.contactUpdate => ElvaContactUpdateCard(
        treatment: treatment,
        patientName: 'Sarah Johnson',
        fieldLabel: 'Mobile Phone',
        oldValue: '(555) 111-2222',
        newValue: '(555) 987-6543',
        actions: _contactUpdateActions,
      ),
      _ChatCardSample.sendForms => ElvaSendFormsCard(
        treatment: treatment,
        patientName: 'Lisa Park',
        forms: const <ElvaSendFormsCardItem>[
          ElvaSendFormsCardItem(
            name: 'Health History Update',
            statusLabel: 'Never sent',
          ),
          ElvaSendFormsCardItem(name: 'HIPAA Consent', statusLabel: '13mo old'),
        ],
        actions: _sendFormsActions,
      ),
      _ChatCardSample.insurance => ElvaInsuranceCard(
        treatment: treatment,
        patient: _patient,
        tiers: const <ElvaInsuranceTier>[
          ElvaInsuranceTier(
            carrierName: 'Delta Dental',
            tierLabel: 'primary',
            memberId: 'DDI123',
            planType: 'PPO',
            annualMaxLabel: r'$2,000',
            annualRemainingLabel: r'$1,640',
          ),
        ],
        actions: _insuranceActions,
      ),
      _ChatCardSample.patientBalance => ElvaPatientBalanceCard(
        treatment: treatment,
        patientName: _patient.name,
        totalBalanceLabel: r'$420',
        lineItems: const <ElvaPatientBalanceLineItem>[
          ElvaPatientBalanceLineItem(
            label: 'Current due',
            amountLabel: r'$120',
          ),
          ElvaPatientBalanceLineItem(
            label: 'Insurance pending',
            amountLabel: r'$80',
          ),
        ],
        actions: _patientReadActions,
      ),
      _ChatCardSample.todayScheduleOverview => ElvaTodayScheduleOverviewCard(
        treatment: treatment,
        dateLabel: '2026-05-12',
        locationName: 'Main Office',
        metrics: _scheduleMetrics,
        items: _appointmentItems,
        followups: _scheduleFollowups,
      ),
      _ChatCardSample.claimsWorkQueue => ElvaClaimsWorkQueueCard(
        treatment: treatment,
        metrics: _claimsMetrics,
        priorityRows: const <ElvaClaimsWorkQueueItem>[
          ElvaClaimsWorkQueueItem(
            patientName: 'Sarah Mitchell',
            issueSummary: 'Missing X-ray',
          ),
        ],
      ),
      _ChatCardSample.denialsRfi => ElvaDenialsRfiCard(
        treatment: treatment,
        subtitle: 'Main Office - as of 9:00 AM',
        openDenialRfiCount: 5,
        totalAmountLabel: r'$1,200',
        deniedClaimCount: 2,
        rfiCount: 3,
        appealDeadlineSoonCount: 1,
        priorityRows: _denialsRows,
      ),
      _ChatCardSample.arAging => ElvaArAgingCard(
        treatment: treatment,
        locationName: 'Main Office',
        metrics: _arMetrics,
      ),
      _ChatCardSample.openingsGaps => ElvaOpeningsGapsCard(
        treatment: treatment,
        subtitle: 'Main Office - today',
        todayGapCount: 3,
        todayGapMinutesLabel: '180 min',
        rangeGapCount: 9,
        estimatedFillValueLabel: r'$4,500',
        gapRows: _openingGaps,
        candidateRows: _candidateRows,
        providerOpeningRows: _providerOpenings,
      ),
      _ChatCardSample.listCard => ElvaListCard(
        treatment: treatment,
        title: '3 unconfirmed today',
        meta: 'Main Office - 1 of 3',
        items: _appointmentItems,
        followups: _listFollowups,
      ),
      _ChatCardSample.analyticsResult => ElvaAnalyticsResultCard(
        treatment: treatment,
        metric: 'Unconfirmed appointments',
        operation: 'count',
        headlineValue: '12',
        anomalyMessage: 'Count is unusually high vs. the last 4 weeks.',
        comparison: const <ElvaChatMetricGridItem>[
          ElvaChatMetricGridItem(label: 'Last week', value: '9'),
          ElvaChatMetricGridItem(label: 'This week', value: '12'),
        ],
      ),
      _ChatCardSample.disambiguation => ElvaDisambiguationCard(
        treatment: treatment,
        query: 'Sarah',
        matchCount: 3,
        candidates: const <ElvaDisambiguationCandidate>[
          ElvaDisambiguationCandidate(
            name: 'Sarah Johnson',
            dobLabel: '5/14/85',
            lastVisitLabel: 'Apr 3',
            providerName: 'Dr. Chen',
          ),
          ElvaDisambiguationCandidate(
            name: 'Sarah Martinez',
            dobLabel: '3/22/91',
            lastVisitLabel: '2 weeks ago',
            providerName: 'Dr. Patel',
          ),
        ],
      ),
      _ChatCardSample.blocked => ElvaBlockedCard(
        treatment: treatment,
        attemptedAction: 'Send SMS to Mike Chen',
        reason: 'Mike has opted out of SMS.',
        detail: 'Last preference update March 15.',
        hint: 'Email is still available.',
        actions: _blockedActions,
      ),
      _ChatCardSample.filterClarification => ElvaFilterClarificationCard(
        treatment: treatment,
        intentLabel: 'L-01',
        prompt: 'Which schedule view should I use?',
        appliedFilters: const <String>['Main Office', 'Today'],
        choices: _filterChoices,
        actions: _filterActions,
      ),
      _ChatCardSample.todaySoFar => ElvaTodaySoFarCard(
        treatment: treatment,
        locationName: 'Main Office',
        metrics: const <ElvaChatMetricGridItem>[
          ElvaChatMetricGridItem(label: 'Seen', value: '6/8'),
          ElvaChatMetricGridItem(label: 'Production', value: r'$4,200'),
        ],
      ),
      _ChatCardSample.readData => ElvaListCard(
        treatment: treatment,
        title: 'Read data',
        meta: 'Practice snapshot',
        items: _readDataItems,
      ),
    };
  }
}

const _smsPreviewActions = <ElvaChatAction>[
  ElvaChatAction(label: 'Cancel', onPressed: null),
  ElvaChatAction(
    label: 'Send',
    onPressed: null,
    tone: ElvaChatActionTone.primary,
    icon: ElvaIconKind.send,
  ),
];

const _emailPreviewActions = <ElvaChatAction>[
  ElvaChatAction(label: 'Cancel', onPressed: null),
  ElvaChatAction(
    label: 'Send',
    onPressed: null,
    tone: ElvaChatActionTone.primary,
    icon: ElvaIconKind.mail,
  ),
];

const _appointmentBookActions = <ElvaChatAction>[
  ElvaChatAction(label: 'Cancel', onPressed: null),
  ElvaChatAction(
    label: 'Confirm',
    onPressed: null,
    tone: ElvaChatActionTone.primary,
    icon: ElvaIconKind.calendar,
  ),
];

const _appointmentCancelActions = <ElvaChatAction>[
  ElvaChatAction(label: 'Keep it', onPressed: null),
  ElvaChatAction(
    label: 'Cancel appointment',
    onPressed: null,
    tone: ElvaChatActionTone.destructive,
    icon: ElvaIconKind.calendarX,
  ),
];

const _appointmentRescheduleActions = <ElvaChatAction>[
  ElvaChatAction(label: 'Cancel', onPressed: null),
  ElvaChatAction(
    label: 'Confirm',
    onPressed: null,
    tone: ElvaChatActionTone.primary,
    icon: ElvaIconKind.swap,
  ),
];

const _appointmentNoteActions = <ElvaChatAction>[
  ElvaChatAction(label: 'Cancel', onPressed: null),
  ElvaChatAction(
    label: 'Save note',
    onPressed: null,
    tone: ElvaChatActionTone.primary,
    icon: ElvaIconKind.check,
  ),
];

const _chartNoteActions = <ElvaChatAction>[
  ElvaChatAction(label: 'Cancel', onPressed: null),
  ElvaChatAction(
    label: 'Save note',
    onPressed: null,
    tone: ElvaChatActionTone.primary,
    icon: ElvaIconKind.check,
  ),
];

const _contactUpdateActions = <ElvaChatAction>[
  ElvaChatAction(label: 'Cancel', onPressed: null),
  ElvaChatAction(
    label: 'Save',
    onPressed: null,
    tone: ElvaChatActionTone.primary,
    icon: ElvaIconKind.check,
  ),
];

const _sendFormsActions = <ElvaChatAction>[
  ElvaChatAction(
    label: 'Send',
    onPressed: null,
    tone: ElvaChatActionTone.primary,
    icon: ElvaIconKind.send,
  ),
];

const _blockedActions = <ElvaChatAction>[
  ElvaChatAction(
    label: 'Send email instead',
    onPressed: null,
    tone: ElvaChatActionTone.primary,
    icon: ElvaIconKind.mail,
  ),
];

const _insuranceActions = <ElvaChatAction>[
  ElvaChatAction(
    label: 'Open patient',
    onPressed: null,
    tone: ElvaChatActionTone.link,
    icon: ElvaIconKind.external,
  ),
  ElvaChatAction(
    label: 'Verify now',
    onPressed: null,
    tone: ElvaChatActionTone.primary,
    icon: ElvaIconKind.shieldCheck,
  ),
];

const _patientReadActions = <ElvaChatAction>[
  ElvaChatAction(
    label: 'Open patient',
    onPressed: null,
    tone: ElvaChatActionTone.link,
    icon: ElvaIconKind.external,
  ),
  ElvaChatAction(label: 'Message patient', onPressed: null),
  ElvaChatAction(
    label: 'Verify now',
    onPressed: null,
    tone: ElvaChatActionTone.primary,
    icon: ElvaIconKind.check,
  ),
];

const _scheduleFollowups = <ElvaChatAction>[
  ElvaChatAction(label: 'Show unconfirmed only', onPressed: null),
  ElvaChatAction(
    label: 'Open list',
    onPressed: null,
    tone: ElvaChatActionTone.link,
    icon: ElvaIconKind.external,
  ),
];

const _listFollowups = <ElvaChatAction>[
  ElvaChatAction(label: 'Show unconfirmed only', onPressed: null),
  ElvaChatAction(
    label: 'Open list',
    onPressed: null,
    tone: ElvaChatActionTone.primary,
    icon: ElvaIconKind.external,
  ),
];

const _patient = ElvaChatPatientHeaderData(
  name: 'Sarah Johnson',
  chartNumber: 'A1042',
  dateOfBirth: '1985-05-14',
  providerName: 'Dr. Chen',
);

const _appointmentSlot = ElvaAppointmentSlot(
  dateLabel: 'Thu 14 May 2026',
  timeLabel: '3:00 PM',
  providerName: 'Dr. Chen',
  appointmentType: 'Crown seat',
  operatory: 'Op 3',
  durationLabel: '60 min',
);

const _scheduleMetrics = <ElvaChatMetricGridItem>[
  ElvaChatMetricGridItem(label: 'Appointments', value: '38'),
  ElvaChatMetricGridItem(label: 'Unconfirmed', value: '3'),
  ElvaChatMetricGridItem(label: 'Production', value: r'$42,000'),
  ElvaChatMetricGridItem(label: 'Patients', value: '34'),
];

const _claimsMetrics = <ElvaChatMetricGridItem>[
  ElvaChatMetricGridItem(label: 'Need attention', value: '18'),
  ElvaChatMetricGridItem(label: 'Total', value: r'$24,850'),
];

const _denialsRows = <ElvaDenialsRfiPriorityRow>[
  ElvaDenialsRfiPriorityRow(
    claimNumber: 'CLM-10482',
    patientName: 'Sarah Mitchell',
    payerName: 'Delta Dental',
    amountLabel: r'$620',
    issueSummary: 'Missing X-ray attachment',
    ageLabel: '18d old',
    deadlineLabel: 'Appeal due Friday',
    statusLabel: 'RFI',
  ),
];

const _arMetrics = <ElvaChatMetricGridItem>[
  ElvaChatMetricGridItem(label: 'Total AR', value: r'$48,200'),
  ElvaChatMetricGridItem(label: '90+', value: r'$6,500'),
  ElvaChatMetricGridItem(label: 'Insurance', value: r'$31,400'),
  ElvaChatMetricGridItem(label: 'Patient', value: r'$16,800'),
];

const _appointmentItems = <ElvaChatListItem>[
  ElvaChatListItem(
    name: 'Mike Ross',
    meta: '2026-05-12 - 09:30 - Dr. Chen - Filling #30',
    status: 'unconfirmed',
    statusTone: ElvaChatPillTone.warning,
    badges: <ElvaChatPill>[
      ElvaChatPill(label: 'New patient', tone: ElvaChatPillTone.gold),
      ElvaChatPill(label: 'Missing forms', tone: ElvaChatPillTone.neutral),
    ],
  ),
];

const _readDataItems = <ElvaChatListItem>[
  ElvaChatListItem(
    name: 'Patient balance',
    meta: r'$420 total - $120 current due',
    status: 'review',
    statusTone: ElvaChatPillTone.warning,
  ),
  ElvaChatListItem(
    name: 'Forms pending',
    meta: 'Health history update and consent',
    status: '2 forms',
  ),
  ElvaChatListItem(
    name: 'AR follow-up',
    meta: r'90+ balance - $80 insurance pending',
    status: 'open',
    statusTone: ElvaChatPillTone.gold,
  ),
];

const _openingGaps = <ElvaOpeningsGapRow>[
  ElvaOpeningsGapRow(
    providerName: 'Dr. Lee',
    timeRangeLabel: '11:00 AM - 12:00 PM',
    durationLabel: '60 min',
    valueLabel: r'$450',
    operatoryLabel: 'Op 2',
  ),
  ElvaOpeningsGapRow(
    providerName: 'Dr. Chen',
    timeRangeLabel: '2:30 PM - 3:00 PM',
    durationLabel: '30 min',
    valueLabel: r'$220',
    operatoryLabel: 'Op 4',
  ),
];

const _candidateRows = <ElvaChatListItem>[
  ElvaChatListItem(
    name: 'Alex Kim',
    meta: 'Waiting list - Crown seat - 60 min',
    status: 'good fit',
    statusTone: ElvaChatPillTone.success,
  ),
];

const _providerOpenings = <ElvaProviderOpeningRow>[
  ElvaProviderOpeningRow(
    providerName: 'Dr. Chen',
    openingLabel: '3 openings',
    meta: 'Afternoon',
  ),
];

const _filterChoices = <ElvaFilterClarificationChoice>[
  ElvaFilterClarificationChoice(
    label: 'Unconfirmed',
    description: 'Needs follow-up',
    selected: true,
  ),
  ElvaFilterClarificationChoice(
    label: 'Missing forms',
    description: 'Before arrival',
  ),
  ElvaFilterClarificationChoice(
    label: 'Waiting list',
    description: 'Fill openings',
  ),
];

const _filterActions = <ElvaChatAction>[
  ElvaChatAction(
    label: 'Clear',
    onPressed: null,
    tone: ElvaChatActionTone.link,
  ),
  ElvaChatAction(
    label: 'Apply filters',
    onPressed: null,
    tone: ElvaChatActionTone.primary,
    icon: ElvaIconKind.filter,
  ),
];
