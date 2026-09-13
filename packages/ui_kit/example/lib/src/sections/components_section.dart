import 'package:ui_kit/ui_kit.dart';
import 'package:flutter/material.dart';

import '../reference_primitives/reference_demo_tile.dart';
import '../reference_primitives/reference_grid.dart';
import '../reference_primitives/reference_section.dart';
import '../reference_primitives/reference_subsection.dart';

final class ComponentsSection extends StatefulWidget {
  const ComponentsSection({super.key});

  @override
  State<ComponentsSection> createState() {
    return _ComponentsSectionState();
  }
}

final class _ComponentsSectionState extends State<ComponentsSection> {
  static const List<String> _providerOptions = <String>[
    'Dr. Alvarez',
    'Dr. Chen',
    'Dr. Okafor',
    'Dr. Patel',
  ];

  String _segmentValue = 'day';
  bool _checkboxValue = true;
  String _radioValue = 'insured';
  bool _toggleValue = true;
  int _stepperValue = 2;
  int _currentPage = 2;
  int _providerIndex = 0;
  int _modalRevealVersion = 0;
  String _feedbackTabValue = 'overview';
  String? _expandedAccordionItem = 'theming';
  late final TextEditingController _searchController;
  late final TextEditingController _noteController;
  late final ValueNotifier<double> _sliderProgress;

  String get _selectedProvider => _providerOptions[_providerIndex];

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: 'Priya');
    _noteController = TextEditingController();
    _sliderProgress = ValueNotifier<double>(0.6);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _noteController.dispose();
    _sliderProgress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return ReferenceSection(
      number: '04',
      title: isRtl ? 'مؤلفه‌ها' : 'Components',
      lead: isRtl
          ? 'کتابخانه کامل مؤلفه‌ها؛ هر بخش با تم فعال هماهنگ می‌شود.'
          : 'The full library. Every element re-tints with the active theme — try a dark one.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _ActionsComponents(
            segmentValue: _segmentValue,
            onSegmentChanged: _setSegmentValue,
          ),
          SizedBox(height: theme.spacing.sp8),
          const _StatusComponents(),
          SizedBox(height: theme.spacing.sp8),
          _FormComponents(
            checkboxValue: _checkboxValue,
            onCheckboxChanged: _setCheckboxValue,
            radioValue: _radioValue,
            onRadioChanged: _setRadioValue,
            toggleValue: _toggleValue,
            onToggleChanged: _setToggleValue,
            stepperValue: _stepperValue,
            onStepperChanged: _setStepperValue,
            selectValue: _selectedProvider,
            onSelectChanged: _setProvider,
            providerOptions: _providerOptions,
            searchController: _searchController,
            noteController: _noteController,
            sliderProgress: _sliderProgress,
          ),
          SizedBox(height: theme.spacing.sp8),
          _DataDisplayComponents(
            currentPage: _currentPage,
            onPageChanged: _setCurrentPage,
            sliderProgress: _sliderProgress,
          ),
          SizedBox(height: theme.spacing.sp8),
          _FeedbackNavigationComponents(
            selectedTabValue: _feedbackTabValue,
            onTabChanged: _setFeedbackTabValue,
            expandedAccordionItem: _expandedAccordionItem,
            onAccordionChanged: _setExpandedAccordionItem,
            onOpenModal: _openModalPreview,
          ),
        ],
      ),
    );
  }

  void _setSegmentValue(String value) {
    setState(() {
      _segmentValue = value;
    });
  }

  void _setCheckboxValue(bool value) {
    setState(() {
      _checkboxValue = value;
    });
  }

  void _setRadioValue(String value) {
    setState(() {
      _radioValue = value;
    });
  }

  void _setToggleValue(bool value) {
    setState(() {
      _toggleValue = value;
    });
  }

  void _setStepperValue(int value) {
    setState(() {
      _stepperValue = value;
    });
  }

  void _setFeedbackTabValue(String value) {
    setState(() {
      _feedbackTabValue = value;
    });
  }

  void _setExpandedAccordionItem(String? value) {
    setState(() {
      _expandedAccordionItem = value;
    });
  }

  void _setCurrentPage(int value) {
    if (value < 1 || value > 4) {
      return;
    }
    setState(() {
      _currentPage = value;
    });
  }

  void _setProvider(String provider) {
    final index = _providerOptions.indexOf(provider);
    if (index == -1) {
      return;
    }
    setState(() {
      _providerIndex = index;
    });
  }

  Future<void> _openModalPreview() async {
    final themeData = ElvaTheme.of(context);
    _modalRevealVersion += 1;

    await showDialog<void>(
      context: context,
      barrierColor: Colors.transparent,
      builder: (dialogContext) {
        return ElvaTheme(
          data: themeData,
          child: ElvaRevealMotion(
            key: ValueKey<int>(_modalRevealVersion),
            child: ElvaDialogShell(
              title: 'Schedule preview',
              message: 'Review patient readiness before opening the day.',
              onClose: () => Navigator.of(dialogContext).pop(),
              content: const Text(
                'This preview uses package dialog shell visuals while keeping modal open/close behavior in the example app.',
              ),
              actions: <Widget>[
                ElvaAction.secondary(
                  label: 'Close',
                  onPressed: () => Navigator.of(dialogContext).pop(),
                ),
                ElvaAction.primary(
                  label: 'Continue',
                  onPressed: () => Navigator.of(dialogContext).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

final class _ActionsComponents extends StatelessWidget {
  const _ActionsComponents({
    required this.segmentValue,
    required this.onSegmentChanged,
  });

  final String segmentValue;
  final ValueChanged<String> onSegmentChanged;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return ReferenceSubsection(
      label: isRtl ? 'کنش‌ها' : 'Actions',
      child: ReferenceGrid(
        minItemWidth: 340,
        equalHeightsPerRow: true,
        children: <Widget>[
          ReferenceDemoTile(
            label: 'Button — variants',
            child: _ReferenceWrap(
              children: <Widget>[
                ElvaAction.primary(label: 'Primary', onPressed: () {}),
                ElvaAction.secondary(label: 'Secondary', onPressed: () {}),
                ElvaAction.quiet(label: 'Ghost', onPressed: () {}),
              ],
            ),
          ),
          ReferenceDemoTile(
            label: 'Button — gold / danger / loading',
            child: _ReferenceWrap(
              children: <Widget>[
                ElvaAction.gold(label: 'In progress', onPressed: () {}),
                ElvaAction.danger(
                  label: 'Delete',
                  leadingIcon: ElvaIconKind.trash,
                  onPressed: () {},
                ),
                ElvaAction.primary(
                  label: 'Saving',
                  isLoading: true,
                  onPressed: () {},
                ),
              ],
            ),
          ),
          ReferenceDemoTile(
            label: 'Button — sizes & icons',
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _ReferenceWrap(
                  children: <Widget>[
                    ElvaAction.primary(
                      label: 'Small',
                      size: ElvaActionSize.small,
                      leadingIcon: ElvaIconKind.plus,
                      onPressed: () {},
                    ),
                    ElvaAction.primary(
                      label: 'Medium',
                      trailingIcon: ElvaIconKind.right,
                      onPressed: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ElvaAction.primary(
                  label: 'Large',
                  size: ElvaActionSize.large,
                  isLoading: true,
                  onPressed: () {},
                ),
              ],
            ),
          ),
          ReferenceDemoTile(
            label: 'IconButton',
            child: _ReferenceWrap(
              children: <Widget>[
                ElvaIconButton(icon: ElvaIconKind.bell, onPressed: _noop),
                ElvaIconButton(icon: ElvaIconKind.search, onPressed: _noop),
                ElvaIconButton(
                  icon: ElvaIconKind.cog,
                  active: true,
                  onPressed: _noop,
                ),
              ],
            ),
          ),
          ReferenceDemoTile(
            label: 'Press interaction',
            child: _ReferenceWrap(
              children: <Widget>[
                const _PressableControlDemo(),
                const _PressableSurfaceDemo(),
                ElvaAction.secondary(label: 'Action', onPressed: _noop),
                ElvaIconButton(
                  icon: ElvaIconKind.search,
                  tooltip: 'Search',
                  onPressed: _noop,
                ),
              ],
            ),
          ),
          ReferenceDemoTile(
            label: isRtl ? 'انتخاب چندبخشی' : 'Segmented',
            child: ElvaSegmentedChoice(
              value: segmentValue,
              options: <ElvaSegmentedChoiceOption>[
                ElvaSegmentedChoiceOption(
                  value: 'day',
                  label: isRtl ? 'روز' : 'Day',
                ),
                ElvaSegmentedChoiceOption(
                  value: 'week',
                  label: isRtl ? 'هفته' : 'Week',
                ),
                ElvaSegmentedChoiceOption(
                  value: 'month',
                  label: isRtl ? 'ماه' : 'Month',
                ),
              ],
              onChanged: onSegmentChanged,
            ),
          ),
        ],
      ),
    );
  }
}

final class _PressableControlDemo extends StatelessWidget {
  const _PressableControlDemo();

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);

    return ElvaPressable(
      onTap: _noop,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.sage0,
          borderRadius: BorderRadius.circular(theme.radius.pill),
          boxShadow: theme.elevation.button,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 18),
          child: ElvaText.small('Control', color: const Color(0xFFFFFFFF)),
        ),
      ),
    );
  }
}

final class _PressableSurfaceDemo extends StatelessWidget {
  const _PressableSurfaceDemo();

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);

    return ElvaPressable(
      variant: ElvaPressableVariant.surface,
      onTap: _noop,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.cream1,
          borderRadius: BorderRadius.circular(theme.radius.md),
          border: Border.all(color: theme.colors.cream2),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ElvaIcon(
                kind: ElvaIconKind.grid,
                size: 15,
                color: theme.colors.ai3,
              ),
              const SizedBox(width: 8),
              ElvaText.small('Surface', color: theme.colors.ink1),
            ],
          ),
        ),
      ),
    );
  }
}

final class _StatusComponents extends StatelessWidget {
  const _StatusComponents();

  @override
  Widget build(BuildContext context) {
    return ReferenceSubsection(
      label: 'Status & badges',
      child: ReferenceGrid(
        minItemWidth: 340,
        equalHeightsPerRow: true,
        children: <Widget>[
          const ReferenceDemoTile(
            label: 'Pill — tones',
            child: _ReferenceWrap(
              children: <Widget>[
                ElvaPill(
                  label: 'Confirmed',
                  tone: ElvaPillTone.success,
                  dot: true,
                ),
                ElvaPill(label: 'Pending', tone: ElvaPillTone.gold, dot: true),
                ElvaPill(
                  label: 'No show',
                  tone: ElvaPillTone.warning,
                  dot: true,
                ),
              ],
            ),
          ),
          const ReferenceDemoTile(
            label: 'Pill — info / ai / neutral',
            child: _ReferenceWrap(
              children: <Widget>[
                ElvaPill(label: 'Info', tone: ElvaPillTone.info),
                ElvaPill(
                  label: 'In treatment',
                  tone: ElvaPillTone.ai,
                  dot: true,
                ),
                ElvaPill(label: 'Neutral', tone: ElvaPillTone.neutral),
              ],
            ),
          ),
          const ReferenceDemoTile(
            label: 'CountBadge',
            child: _ReferenceWrap(
              children: <Widget>[
                ElvaCountBadge(label: '8', tone: ElvaCountBadgeTone.ai),
                ElvaCountBadge(label: '3', tone: ElvaCountBadgeTone.danger),
                ElvaCountBadge(label: '12'),
              ],
            ),
          ),
          ReferenceDemoTile(
            label: 'Tag (removable)',
            child: _ReferenceWrap(
              children: <Widget>[
                ElvaTag(label: 'Implants', onRemove: _noop),
                ElvaTag(label: 'New patient', onRemove: _noop),
              ],
            ),
          ),
          const ReferenceDemoTile(
            label: 'Avatar / group',
            child: _AvatarGroupPreview(),
          ),
        ],
      ),
    );
  }
}

final class _FormComponents extends StatelessWidget {
  const _FormComponents({
    required this.checkboxValue,
    required this.onCheckboxChanged,
    required this.radioValue,
    required this.onRadioChanged,
    required this.toggleValue,
    required this.onToggleChanged,
    required this.stepperValue,
    required this.onStepperChanged,
    required this.selectValue,
    required this.onSelectChanged,
    required this.providerOptions,
    required this.searchController,
    required this.noteController,
    required this.sliderProgress,
  });

  final bool checkboxValue;
  final ValueChanged<bool> onCheckboxChanged;
  final String radioValue;
  final ValueChanged<String> onRadioChanged;
  final bool toggleValue;
  final ValueChanged<bool> onToggleChanged;
  final int stepperValue;
  final ValueChanged<int> onStepperChanged;
  final String selectValue;
  final ValueChanged<String> onSelectChanged;
  final List<String> providerOptions;
  final TextEditingController searchController;
  final TextEditingController noteController;
  final ValueNotifier<double> sliderProgress;

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);

    return ReferenceSubsection(
      label: 'Forms',
      child: ReferenceGrid(
        minItemWidth: 340,
        equalHeightsPerRow: true,
        children: <Widget>[
          const ReferenceDemoTile(
            label: 'SearchField',
            minPreviewHeight: 78,
            child: ElvaSearchField(),
          ),
          ReferenceDemoTile(
            label: 'SearchField — clear',
            minPreviewHeight: 78,
            child: ElvaSearchField(
              controller: searchController,
              onClear: _noop,
            ),
          ),
          const ReferenceDemoTile(
            label: 'SearchField — disabled',
            minPreviewHeight: 78,
            child: ElvaSearchField(
              enabled: false,
              placeholder: 'Search unavailable',
            ),
          ),
          const ReferenceDemoTile(
            label: 'Input',
            minPreviewHeight: 86,
            child: ElvaTextEntry(
              label: 'Patient',
              placeholder: 'Search patients',
              initialValue: 'Search patients',
              leadingIcon: ElvaIconKind.search,
            ),
          ),
          const ReferenceDemoTile(
            label: 'Secure input',
            minPreviewHeight: 86,
            child: ElvaTextEntry(
              label: 'Password',
              placeholder: 'Password',
              initialValue: 'secure-password',
              leadingIcon: ElvaIconKind.lock,
              obscureText: true,
              suffix: ElvaIcon(kind: ElvaIconKind.eye, size: 16),
            ),
          ),
          ReferenceDemoTile(
            label: 'Select',
            minPreviewHeight: 86,
            child: ElvaSelect(
              label: 'Provider',
              value: selectValue,
              options: <ElvaSelectOption>[
                for (final option in providerOptions)
                  ElvaSelectOption(value: option, label: option),
              ],
              onChanged: onSelectChanged,
            ),
          ),
          ReferenceDemoTile(
            label: 'Textarea',
            minPreviewHeight: 110,
            child: ElvaTextArea(
              label: 'Note',
              placeholder: 'Add a note...',
              controller: noteController,
              minLines: 3,
              maxLines: 3,
            ),
          ),
          ReferenceDemoTile(
            label: 'Toggle / Checkbox / Radio',
            minPreviewHeight: 108,
            child: Wrap(
              spacing: theme.spacing.sp4,
              runSpacing: theme.spacing.sp3,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                ElvaToggle(
                  value: toggleValue,
                  label: 'Live',
                  onChanged: onToggleChanged,
                ),
                ElvaCheckbox(
                  checked: checkboxValue,
                  label: 'Confirmed',
                  onChanged: onCheckboxChanged,
                ),
                ElvaRadio(
                  selected: radioValue == 'insured',
                  label: 'Insured',
                  onPressed: () => onRadioChanged('insured'),
                ),
                ElvaRadio(
                  selected: radioValue == 'self-pay',
                  label: 'Self-pay',
                  onPressed: () => onRadioChanged('self-pay'),
                ),
              ],
            ),
          ),
          ReferenceDemoTile(
            label: 'Slider',
            minPreviewHeight: 78,
            child: _SliderPreview(progress: sliderProgress),
          ),
          ReferenceDemoTile(
            label: 'Stepper',
            minPreviewHeight: 78,
            child: ElvaStepper(
              value: stepperValue,
              min: 0,
              max: 8,
              onChanged: onStepperChanged,
            ),
          ),
        ],
      ),
    );
  }
}

final class _SliderPreview extends StatelessWidget {
  const _SliderPreview({required this.progress});

  final ValueNotifier<double> progress;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: progress,
      builder: (context, value, _) {
        return ElvaSlider(
          value: value,
          onChanged: (nextValue) {
            progress.value = nextValue;
          },
        );
      },
    );
  }
}

final class _DataDisplayComponents extends StatelessWidget {
  const _DataDisplayComponents({
    required this.currentPage,
    required this.onPageChanged,
    required this.sliderProgress,
  });

  final int currentPage;
  final ValueChanged<int> onPageChanged;
  final ValueNotifier<double> sliderProgress;

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);

    return ReferenceSubsection(
      label: 'Data display',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ReferenceGrid(
            minItemWidth: 340,
            equalHeightsPerRow: true,
            children: <Widget>[
              const ReferenceDemoTile(
                label: 'StatCard',
                minPreviewHeight: 150,
                child: ElvaStatCard(
                  label: 'CAPTURED TODAY',
                  value: '\$8,500',
                  delta: '12% vs last week',
                  deltaUp: true,
                  icon: ElvaIconKind.dollar,
                ),
              ),
              ReferenceDemoTile(
                label: 'Ring / ProgressBar',
                minPreviewHeight: 150,
                child: _RingProgressTile(progress: sliderProgress),
              ),
              const ReferenceDemoTile(
                label: 'ListItem',
                child: ElvaListItem(
                  icon: ElvaIconKind.team,
                  title: 'Marcus Bell',
                  subtitle: '9:00 AM · Dr. Chen',
                  trailing: ElvaPill(
                    label: 'Confirmed',
                    tone: ElvaPillTone.success,
                    dot: true,
                  ),
                ),
              ),
              const ReferenceDemoTile(
                label: 'SectionHeader — title',
                child: ElvaSectionHeader(title: 'Upcoming'),
              ),
              const ReferenceDemoTile(
                label: 'SectionHeader — subtitle',
                child: ElvaSectionHeader(
                  title: 'Needs attention',
                  subtitle: 'Compact section copy for list group context.',
                ),
              ),
              ReferenceDemoTile(
                label: 'SectionHeader — action',
                child: ElvaSectionHeader(
                  title: 'Patients',
                  trailing: ElvaAction.quiet(
                    label: 'View all',
                    trailingIcon: ElvaIconKind.right,
                    onPressed: _noop,
                  ),
                ),
              ),
              const ReferenceDemoTile(
                label: 'KeyValue',
                child: _KeyValuePreview(),
              ),
              ReferenceDemoTile(
                label: 'Pagination',
                child: ElvaPagination(
                  currentPage: currentPage,
                  totalPages: 4,
                  onPageChanged: onPageChanged,
                ),
              ),
              const ReferenceDemoTile(
                label: 'Spinner / Skeleton',
                child: _SpinnerSkeletonPreview(),
              ),
            ],
          ),
          SizedBox(height: theme.spacing.sp4),
          ReferenceDemoTile(
            label: 'Table',
            minPreviewHeight: 0,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final maxWidth = constraints.maxWidth.isFinite
                    ? constraints.maxWidth
                    : 700.0;
                final tableWidth = maxWidth < 700 ? 700.0 : maxWidth;

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: tableWidth,
                    child: const ElvaTable(
                      columnLabels: <String>[
                        'PATIENT',
                        'TIME',
                        'PROVIDER',
                        'STATUS',
                      ],
                      columnFlexes: <int>[2, 1, 1, 1],
                      columnAlignments: <AlignmentGeometry>[
                        Alignment.centerLeft,
                        Alignment.centerLeft,
                        Alignment.centerLeft,
                        Alignment.centerRight,
                      ],
                      rows: <List<Widget>>[
                        <Widget>[
                          Text('Marcus Bell'),
                          Text('9:00 AM'),
                          Text('Dr. Chen'),
                          ElvaStatusLabel(
                            label: 'Confirmed',
                            tone: ElvaStatusLabelTone.success,
                            showDot: true,
                          ),
                        ],
                        <Widget>[
                          Text('Priya Nadar'),
                          Text('9:30 AM'),
                          Text('Dr. Alvarez'),
                          ElvaStatusLabel(
                            label: 'Pending',
                            tone: ElvaStatusLabelTone.gold,
                            showDot: true,
                          ),
                        ],
                        <Widget>[
                          Text('Tom Reeves'),
                          Text('10:15 AM'),
                          Text('Dr. Okafor'),
                          ElvaStatusLabel(
                            label: 'No show',
                            tone: ElvaStatusLabelTone.warning,
                            showDot: true,
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

final class _FeedbackNavigationComponents extends StatelessWidget {
  const _FeedbackNavigationComponents({
    required this.selectedTabValue,
    required this.onTabChanged,
    required this.expandedAccordionItem,
    required this.onAccordionChanged,
    required this.onOpenModal,
  });

  final String selectedTabValue;
  final ValueChanged<String> onTabChanged;
  final String? expandedAccordionItem;
  final ValueChanged<String?> onAccordionChanged;
  final VoidCallback onOpenModal;

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);

    return ReferenceSubsection(
      label: 'Feedback & navigation',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ReferenceGrid(
            minItemWidth: 340,
            equalHeightsPerRow: true,
            children: <Widget>[
              const ReferenceDemoTile(
                label: 'Banner — ai / warning',
                minPreviewHeight: 170,
                child: _BannerPreviewStack(),
              ),
              ReferenceDemoTile(
                label: 'Toast',
                child: FittedBox(
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.scaleDown,
                  child: ElvaToastShell(
                    title: 'Patient checked out',
                    subtitle: 'Terence Love · \$981',
                    onClose: () {},
                  ),
                ),
              ),
              ReferenceDemoTile(
                label: 'Tooltip / EmptyState',
                minPreviewHeight: 188,
                child: const _TooltipEmptyStatePreview(),
              ),
              ReferenceDemoTile(
                label: 'Open a Modal',
                child: ElvaAction.primary(
                  label: 'Open modal',
                  onPressed: onOpenModal,
                ),
              ),
              const ReferenceDemoTile(
                label: 'BottomSheet — default shell',
                minPreviewHeight: 420,
                child: _BottomSheetDefaultPreview(),
              ),
              const ReferenceDemoTile(
                label: 'BottomSheet — content only',
                minPreviewHeight: 210,
                child: _BottomSheetCompactPreview(),
              ),
            ],
          ),
          SizedBox(height: theme.spacing.sp4),
          ReferenceDemoTile(
            label: 'Tabs',
            minPreviewHeight: 72,
            child: ElvaTabs(
              value: selectedTabValue,
              tabs: const <ElvaTabItem>[
                ElvaTabItem(value: 'overview', label: 'Overview'),
                ElvaTabItem(value: 'today', label: 'Today', count: '22'),
                ElvaTabItem(value: 'flagged', label: 'Flagged', count: '2'),
              ],
              onChanged: onTabChanged,
            ),
          ),
          SizedBox(height: theme.spacing.sp4),
          ReferenceDemoTile(
            label: 'Accordion',
            minPreviewHeight: 170,
            child: _AccordionPreview(
              expandedItem: expandedAccordionItem,
              onChanged: onAccordionChanged,
            ),
          ),
        ],
      ),
    );
  }
}

final class _BottomSheetDefaultPreview extends StatelessWidget {
  const _BottomSheetDefaultPreview();

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);

    return SizedBox(
      height: 380,
      width: double.infinity,
      child: ElvaBottomSheet(
        title: 'Sheet title',
        subtitle: 'Visual shell only; the host owns presentation.',
        leading: ElvaIcon(
          kind: ElvaIconKind.calendar,
          size: 18,
          color: theme.colors.ai3,
        ),
        maxHeightFactor: 1,
        footer: Align(
          alignment: Alignment.centerRight,
          child: ElvaAction.primary(label: 'Done', onPressed: _noop),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const ElvaListItem(
                title: 'Review content',
                subtitle: 'Any app-owned child can render here.',
                icon: ElvaIconKind.doc,
              ),
              SizedBox(height: theme.spacing.sp3),
              const ElvaListItem(
                title: 'Footer slot',
                subtitle: 'Actions stay caller-defined.',
                icon: ElvaIconKind.checkCircle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _BottomSheetCompactPreview extends StatelessWidget {
  const _BottomSheetCompactPreview();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 170,
      width: double.infinity,
      child: ElvaBottomSheet(
        showHandle: false,
        maxHeightFactor: 1,
        child: Text('Content-only sheet shell for compact compositions.'),
      ),
    );
  }
}

final class _ReferenceWrap extends StatelessWidget {
  const _ReferenceWrap({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);

    return Wrap(
      spacing: theme.spacing.sp3,
      runSpacing: theme.spacing.sp3,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );
  }
}

void _noop() {}

final class _AvatarGroupPreview extends StatelessWidget {
  const _AvatarGroupPreview();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const ElvaAvatar(
          name: 'Sam Carter',
          size: 32,
          color: Color(0xFF35373C),
        ),
        const SizedBox(width: 16),
        const ElvaAvatar(name: 'Dana Noor', size: 32, color: Color(0xFF8B82A8)),
        const SizedBox(width: 16),
        ElvaAvatarGroup(
          people: const <ElvaAvatarPerson>[
            ElvaAvatarPerson(name: 'Avery Brooks', color: Color(0xFF5F8E88)),
            ElvaAvatarPerson(name: 'Chris Diaz', color: Color(0xFF8A6556)),
            ElvaAvatarPerson(name: 'Evan Ford', color: Color(0xFF4D6988)),
            ElvaAvatarPerson(name: 'Gia Hall', color: Color(0xFF7C7751)),
            ElvaAvatarPerson(name: 'Iris Jones', color: Color(0xFF8A7C65)),
          ],
          size: 32,
          max: 4,
        ),
      ],
    );
  }
}

final class _RingProgressTile extends StatelessWidget {
  const _RingProgressTile({required this.progress});

  final ValueNotifier<double> progress;

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);

    return ValueListenableBuilder<double>(
      valueListenable: progress,
      builder: (context, value, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            ElvaProgressRing(value: value),
            SizedBox(width: theme.spacing.sp4),
            ElvaProgressBar(value: value, width: 170, gradient: true),
          ],
        );
      },
    );
  }
}

final class _KeyValuePreview extends StatelessWidget {
  const _KeyValuePreview();

  @override
  Widget build(BuildContext context) {
    return const ElvaKeyValueList(
      rows: <ElvaKeyValueRow>[
        ElvaKeyValueRow(label: 'Procedure', value: 'Crown · D2740'),
        ElvaKeyValueRow(label: 'Production', value: '\$975'),
      ],
    );
  }
}

final class _SpinnerSkeletonPreview extends StatelessWidget {
  const _SpinnerSkeletonPreview();

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const ElvaLoadingIndicator(size: 18),
        SizedBox(height: theme.spacing.sp3),
        ElvaSkeletonGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const ElvaSkeleton(width: 180, height: 12),
              SizedBox(height: theme.spacing.sp2),
              const ElvaSkeleton(width: 130, height: 12),
            ],
          ),
        ),
      ],
    );
  }
}

final class _BannerPreviewStack extends StatelessWidget {
  const _BannerPreviewStack();

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const ElvaInlineMessage(
          title: 'UI Kit prepared 6 charts',
          message: 'Review before the 9:00 block.',
          tone: ElvaFeedbackTone.ai,
        ),
        SizedBox(height: theme.spacing.sp2 + 2),
        const ElvaInlineMessage(
          title: '2 appointments need attention.',
          tone: ElvaFeedbackTone.warning,
        ),
      ],
    );
  }
}

final class _TooltipEmptyStatePreview extends StatelessWidget {
  const _TooltipEmptyStatePreview();

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ElvaTooltip(
          message: 'Quick status preview',
          child: ElvaAction.secondary(label: 'Hover me', onPressed: () {}),
        ),
        SizedBox(height: theme.spacing.sp3),
        const ElvaEmptyState(
          title: 'No flagged items',
          subtitle: 'The section is ready when new rows arrive.',
        ),
      ],
    );
  }
}

final class _AccordionPreview extends StatelessWidget {
  const _AccordionPreview({
    required this.expandedItem,
    required this.onChanged,
  });

  final String? expandedItem;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);
    final firstExpanded = expandedItem == _AccordionItemId.theming;
    final secondExpanded = expandedItem == _AccordionItemId.page;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.cream1,
        borderRadius: BorderRadius.circular(theme.radius.lg),
        border: Border.all(color: theme.colors.cream2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(theme.radius.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ElvaDisclosureShell(
              title: 'How does theming work?',
              expanded: firstExpanded,
              decorated: false,
              onChanged: (value) {
                onChanged(value ? _AccordionItemId.theming : null);
              },
              child: const Text(
                'applyTheme() rewrites the token block on :root; every component reads CSS vars, so the whole UI re-tints instantly.',
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: theme.colors.cream2)),
              ),
              child: ElvaDisclosureShell(
                title: 'How do I add a page?',
                expanded: secondExpanded,
                decorated: false,
                onChanged: (value) {
                  onChanged(value ? _AccordionItemId.page : null);
                },
                child: const Text(
                  'Add a section widget in example/lib/src/sections, then register it in the reference app layout.',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

abstract final class _AccordionItemId {
  static const String theming = 'theming';
  static const String page = 'page';
}
