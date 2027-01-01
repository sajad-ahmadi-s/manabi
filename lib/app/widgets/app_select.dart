import 'package:manabi/app/widgets/app_action.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/app/theme/tokens/app_typography_tokens.dart';
import 'package:manabi/app/widgets/app_pressable.dart';

final class AppSelectOption<T> {
  const AppSelectOption({
    required this.value,
    required this.label,
    this.leading,
  });
  final T value;
  final String label;
  final Widget? leading;
}

final class AppSelect<T> extends StatelessWidget {
  const AppSelect({
    required this.label,
    required this.value,
    required this.options,
    super.key,
    this.onChanged,
  });
  final String label;
  final T value;
  final List<AppSelectOption<T>> options;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final selected = options.firstWhere((option) => option.value == value);
    return AppPressable(
      onTap: onChanged == null ? null : () => _open(context),
      semanticLabel: label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 12, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      selected.label,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.unfold_more_rounded, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context) async {
    final sheetColor = Theme.of(context).colorScheme.surfaceContainerLow;
    final selected = await showCupertinoSheet<T>(
      context: context,
      showDragHandle: true,
      scrollableBuilder: (context, controller) => DefaultTextStyle(
        style: const TextStyle(fontFamily: AppTypographyTokens.fontFamily),
        child: CupertinoPageScaffold(
          backgroundColor: sheetColor,
          navigationBar: CupertinoNavigationBar(
            backgroundColor: sheetColor,
            border: null,
            automaticBackgroundVisibility: false,
            enableBackgroundFilterBlur: false,
            middle: Text(label),
            trailing: AppAction(
              variant: AppActionVariant.quiet,
              onPressed: () => Navigator.pop(context),
              label: AppLocalizations.of(context)?.cancel ?? 'Cancel',
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              controller: controller,
              child: CupertinoListSection.insetGrouped(
                backgroundColor: sheetColor,
                hasLeading: false,
                children: options
                    .map(
                      (option) => CupertinoListTile(
                        title: Text(option.label),
                        leading: option.leading,
                        trailing: option.value == value
                            ? const Icon(Icons.check_rounded)
                            : null,
                        onTap: () => Navigator.pop(context, option.value),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        ),
      ),
    );
    if (selected != null && selected != value) onChanged?.call(selected);
  }
}
