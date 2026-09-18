import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:azmoon_saz/app/l10n/app_localizations.dart';
import 'package:azmoon_saz/app/widgets/app_back_button.dart';
import 'package:azmoon_saz/app/widgets/app_color_scheme_preview.dart';
import 'package:azmoon_saz/app/widgets/app_modal.dart';
import 'package:azmoon_saz/features/settings/cubit/settings_cubit.dart';
import 'package:azmoon_saz/features/settings/models/app_color_scheme.dart';
import 'package:azmoon_saz/features/settings/models/app_locale.dart';
import 'package:azmoon_saz/features/settings/models/app_theme_mode.dart';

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
        leading: const AppBackButton(),
        title: Text(text.appTitle),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth > 640 ? 600 : double.infinity,
              ),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  24,
                  24,
                  24,
                  24 + MediaQuery.viewPaddingOf(context).bottom,
                ),
                children: [
                  const SizedBox(height: 4),
                  UiText.h1(text.welcomeTitle),
                  const SizedBox(height: 12),
                  UiText.body(text.welcomeDescription),
                  const SizedBox(height: 32),
                  UiText.h3(text.appearance),
                  const SizedBox(height: 12),
                  const _ThemeModeSelector(),
                  const SizedBox(height: 24),
                  const _ColorSchemeSelector(),
                  const SizedBox(height: 24),
                  const _LocaleSelector(),
                  const SizedBox(height: 16),
                  const _SettingsFeedback(),
                ],
              ),
            ),
          ),
        ),
      ),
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
            title: label,
            onClose: () => Navigator.of(sheetContext).pop(),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: options.map((option) {
                  final isSelected = option.value == value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: UiPressable(
                      onTap: () => Navigator.of(sheetContext).pop(option.value),
                      semanticLabel: option.label,
                      child: UiListItem(
                        title: option.label,
                        leading: option.leading,
                        trailing: isSelected
                            ? UiIcon(
                                kind: UiIconKind.check,
                                size: 18,
                                color: UiTheme.of(context).colors.sage0,
                              )
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        );
        if (selectedValue != null && selectedValue != value) {
          onChanged(selectedValue);
        }
      },
    );
  }
}

final class _ColorSchemeSelector extends StatelessWidget {
  const _ColorSchemeSelector();

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (previous, current) =>
          previous.colorScheme != current.colorScheme,
      builder: (context, state) => _BottomSheetSelect(
        label: text.colorScheme,
        value: state.colorScheme.name,
        options: [
          UiSelectOption(
            value: AppColorScheme.paper.name,
            label: text.paperScheme,
            leading: const AppColorSchemePreview(
              colorScheme: AppColorScheme.paper,
            ),
          ),
          UiSelectOption(
            value: AppColorScheme.sand.name,
            label: text.sandScheme,
            leading: const AppColorSchemePreview(
              colorScheme: AppColorScheme.sand,
            ),
          ),
          UiSelectOption(
            value: AppColorScheme.mist.name,
            label: text.mistScheme,
            leading: const AppColorSchemePreview(
              colorScheme: AppColorScheme.mist,
            ),
          ),
          UiSelectOption(
            value: AppColorScheme.sage.name,
            label: text.sageScheme,
            leading: const AppColorSchemePreview(
              colorScheme: AppColorScheme.sage,
            ),
          ),
          UiSelectOption(
            value: AppColorScheme.lavender.name,
            label: text.lavenderScheme,
            leading: const AppColorSchemePreview(
              colorScheme: AppColorScheme.lavender,
            ),
          ),
          UiSelectOption(
            value: AppColorScheme.rose.name,
            label: text.roseScheme,
            leading: const AppColorSchemePreview(
              colorScheme: AppColorScheme.rose,
            ),
          ),
          UiSelectOption(
            value: AppColorScheme.porcelain.name,
            label: text.porcelainScheme,
            leading: const AppColorSchemePreview(
              colorScheme: AppColorScheme.porcelain,
            ),
          ),
          UiSelectOption(
            value: AppColorScheme.midnight.name,
            label: text.midnightScheme,
            leading: const AppColorSchemePreview(
              colorScheme: AppColorScheme.midnight,
            ),
          ),
          UiSelectOption(
            value: AppColorScheme.charcoal.name,
            label: text.charcoalScheme,
            leading: const AppColorSchemePreview(
              colorScheme: AppColorScheme.charcoal,
            ),
          ),
          UiSelectOption(
            value: AppColorScheme.obsidian.name,
            label: text.obsidianScheme,
            leading: const AppColorSchemePreview(
              colorScheme: AppColorScheme.obsidian,
            ),
          ),
        ],
        onChanged: (value) => context.read<SettingsCubit>().selectColorScheme(
          AppColorScheme.values.byName(value),
        ),
      ),
    );
  }
}

final class _ThemeModeSelector extends StatelessWidget {
  const _ThemeModeSelector();

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (previous, current) => previous.themeMode != current.themeMode,
      builder: (context, state) => UiSegmentedChoice(
        value: state.themeMode.name,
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
      ),
    );
  }
}

final class _LocaleSelector extends StatelessWidget {
  const _LocaleSelector();

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (previous, current) => previous.locale != current.locale,
      builder: (context, state) => _BottomSheetSelect(
        label: text.language,
        value: state.locale.name,
        options: [
          UiSelectOption(value: AppLocale.fa.name, label: text.persian),
          UiSelectOption(value: AppLocale.en.name, label: text.english),
        ],
        onChanged: (value) => context.read<SettingsCubit>().selectLocale(
          AppLocale.values.byName(value),
        ),
      ),
    );
  }
}

final class _SettingsFeedback extends StatelessWidget {
  const _SettingsFeedback();

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (previous, current) => previous.status != current.status,
      builder: (context, state) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        reverseDuration: const Duration(milliseconds: 180),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SizeTransition(sizeFactor: animation, child: child),
        ),
        child: switch (state.status) {
          SettingsStatus.error => UiInlineMessage(
            key: const ValueKey('settings-error'),
            title: text.settingsError,
            tone: UiFeedbackTone.danger,
          ),
          SettingsStatus.success => UiInlineMessage(
            key: const ValueKey('settings-success'),
            title: text.settingsSaved,
            tone: UiFeedbackTone.success,
          ),
          _ => const SizedBox.shrink(key: ValueKey('settings-hidden')),
        },
      ),
    );
  }
}
