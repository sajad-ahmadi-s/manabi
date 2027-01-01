import 'package:manabi/app/widgets/app_toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/features/settings/view/settings_button.dart';
import 'package:manabi/app/widgets/app_color_scheme_preview.dart';
import 'package:manabi/app/widgets/app_modal.dart';
import 'package:manabi/features/settings/cubit/settings_cubit.dart';
import 'package:manabi/features/settings/models/app_color_scheme.dart';
import 'package:manabi/features/settings/models/app_locale.dart';
import 'package:manabi/features/settings/models/app_theme_mode.dart';

const _settingsWidth = 600.0;

final class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: UiTheme.of(context).colors.cream0,
      appBar: AppBar(
        backgroundColor: UiTheme.of(context).colors.cream0,
        surfaceTintColor: const Color(0x00000000),
        automaticallyImplyLeading: false,
        actions: [
          SettingsButton(
            close: true,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: 8),
        ],
        title: Text(text.settings),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _settingsWidth),
            child: BlocConsumer<SettingsCubit, SettingsState>(
              listenWhen: (before, after) =>
                  before.status == SettingsStatus.saving &&
                  after.status == SettingsStatus.success,
              listener: (context, state) {
                showAppToast(
                  context,
                  lookupAppLocalizations(Locale(state.locale.name))
                      .settingsSaved,
                );
              },
              builder: (context, state) {
                if (state.errorMessage == 'load') {
                  return Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          UiText.body(text.settingsReadError),
                          const SizedBox(height: 16),
                          UiAction.primary(
                            label: text.retry,
                            onPressed: context.read<SettingsCubit>().load,
                          ),
                        ],
                      ),
                    ),
                  );
                }
                if (state.status == SettingsStatus.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                return _Preferences(state: state);
              },
            ),
          ),
        ),
      ),
    );
  }
}

final class _Preferences extends StatelessWidget {
  const _Preferences({required this.state});
  final SettingsState state;
  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (state.status == SettingsStatus.error) ...[
          Semantics(
            liveRegion: true,
            child: UiInlineMessage(
              title: text.settingsError,
              tone: UiFeedbackTone.danger,
            ),
          ),
          const SizedBox(height: 16),
        ],
        AbsorbPointer(
          absorbing: state.status == SettingsStatus.saving,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              UiSurface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    UiText.h3(text.appearance),
                    const SizedBox(height: 16),
                    UiText.small(
                      text.theme,
                      color: UiTheme.of(context).colors.ink2,
                    ),
                    const SizedBox(height: UiSpacing.sp2),
                    _ThemeModeSelector(state.themeMode),
                    const SizedBox(height: 16),
                    _ColorSchemeSelector(state.colorScheme),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              UiSurface(child: _LocaleSelector(state.locale)),
            ],
          ),
        ),
        const SizedBox(height: 24),
        UiText.h3(text.appearancePreview),
        const SizedBox(height: 12),
        UiSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                runSpacing: 8,
                children: [
                  UiText.h3(text.demoExamName),
                  UiPill(label: text.examActive, tone: UiPillTone.success),
                ],
              ),
              const SizedBox(height: 8),
              UiText.body(
                text.multipleChoice,
                color: UiTheme.of(context).colors.ai4,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

final class _BottomSheetSelect extends StatelessWidget {
  const _BottomSheetSelect({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<UiSelectOption> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final selected = options.firstWhere(
      (option) => option.value == value,
      orElse: () => UiSelectOption(value: value, label: value),
    );

    return UiSelectEntry(
      label: label,
      value: selected.label,
      onPressed: () async {
        final selectedValue = await showAppBottomSheet<String>(
          context: context,
          builder: (sheetContext) => UiBottomSheet(
            maxWidth: _settingsWidth,
            maxHeightFactor: .94,
            title: label,
            onClose: () => Navigator.of(sheetContext).pop(),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: options.map((option) {
                  final isSelected = option.value == value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Semantics(
                      selected: isSelected,
                      child: UiPressable(
                        onTap: () =>
                            Navigator.of(sheetContext).pop(option.value),
                        semanticLabel: option.label,
                        child: UiListItem(
                          title: option.label,
                          leading: option.leading,
                          trailing: isSelected
                              ? UiIcon(
                                  kind: UiIconKind.check,
                                  size: 18,
                                  color: UiTheme.of(context).colors.primary,
                                )
                              : null,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        );
        if (context.mounted &&
            selectedValue != null &&
            selectedValue != value) {
          onChanged(selectedValue);
        }
      },
    );
  }
}

final class _ColorSchemeSelector extends StatelessWidget {
  const _ColorSchemeSelector(this.selected);
  final AppColorScheme selected;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return _BottomSheetSelect(
      label: text.colorScheme,
      value: selected.name,
      options: [
        for (final scheme in AppColorScheme.values)
          UiSelectOption(
            value: scheme.name,
            leading: AppColorSchemePreview(colorScheme: scheme),
            label: switch (scheme) {
              AppColorScheme.paper => text.paperScheme,
              AppColorScheme.sand => text.sandScheme,
              AppColorScheme.mist => text.mistScheme,
              AppColorScheme.sage => text.sageScheme,
              AppColorScheme.lavender => text.lavenderScheme,
              AppColorScheme.rose => text.roseScheme,
              AppColorScheme.porcelain => text.porcelainScheme,
              AppColorScheme.midnight => text.midnightScheme,
              AppColorScheme.charcoal => text.charcoalScheme,
              AppColorScheme.obsidian => text.obsidianScheme,
            },
          ),
      ],
      onChanged: (value) => context.read<SettingsCubit>().selectColorScheme(
        AppColorScheme.values.byName(value),
      ),
    );
  }
}

final class _ThemeModeSelector extends StatelessWidget {
  const _ThemeModeSelector(this.selected);
  final AppThemeMode selected;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return UiSegmentedChoice(
      value: selected.name,
      options: [
        UiSegmentedChoiceOption(
          value: AppThemeMode.system.name,
          label: text.systemTheme,
        ),
        UiSegmentedChoiceOption(
          value: AppThemeMode.light.name,
          label: text.lightTheme,
        ),
        UiSegmentedChoiceOption(
          value: AppThemeMode.dark.name,
          label: text.darkTheme,
        ),
      ],
      onChanged: (value) => context.read<SettingsCubit>().selectThemeMode(
        AppThemeMode.values.byName(value),
      ),
    );
  }
}

final class _LocaleSelector extends StatelessWidget {
  const _LocaleSelector(this.selected);
  final AppLocale selected;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return _BottomSheetSelect(
      label: text.language,
      value: selected.name,
      options: [
        UiSelectOption(value: AppLocale.fa.name, label: text.persian),
        UiSelectOption(value: AppLocale.en.name, label: text.english),
      ],
      onChanged: (value) => context.read<SettingsCubit>().selectLocale(
        AppLocale.values.byName(value),
      ),
    );
  }
}
