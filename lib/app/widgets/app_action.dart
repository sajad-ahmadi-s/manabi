import 'package:material_ui/material_ui.dart';

import 'package:ui_kit/ui_kit.dart';

enum AppActionVariant { primary, secondary, quiet, danger }

final class AppAction extends StatelessWidget {
  const AppAction({
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = AppActionVariant.primary,
    this.icon,
    this.isLoading = false,
    this.wrapLabel = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppActionVariant variant;
  final UiIconKind? icon;
  final bool isLoading;
  final bool wrapLabel;

  @override
  Widget build(BuildContext context) {
    final kit = UiTheme.maybeOf(context) ?? const UiThemeData.paper();
    final colors = kit.colors;
    final darkOutlined =
        Theme.of(context).brightness == Brightness.dark &&
        (variant == AppActionVariant.secondary ||
            variant == AppActionVariant.danger);
    if (!darkOutlined &&
        !wrapLabel &&
        MediaQuery.textScalerOf(context).scale(14) <= 18) {
      final action = UiAction(
        label: label,
        onPressed: onPressed,
        isLoading: isLoading,
        leadingIcon: icon,
        variant: switch (variant) {
          AppActionVariant.primary => UiActionVariant.primary,
          AppActionVariant.secondary => UiActionVariant.secondary,
          AppActionVariant.quiet => UiActionVariant.quiet,
          AppActionVariant.danger => UiActionVariant.danger,
        },
      );
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: UiTheme.maybeOf(context) == null
            ? UiTheme(data: kit, child: action)
            : action,
      );
    }
    // The kit's single-line action cannot wrap enlarged labels.
    final effectiveOnPressed = isLoading ? null : onPressed;
    final isDisabled = onPressed == null;
    final style = switch (variant) {
      AppActionVariant.primary => (
        colors.primaryFill,
        colors.onPrimary,
        colors.primaryFill,
      ),
      AppActionVariant.secondary => (
        colors.cream1,
        colors.primary,
        darkOutlined ? colors.ink2 : colors.creamShadow,
      ),
      AppActionVariant.quiet => (
        Colors.transparent,
        colors.primary,
        Colors.transparent,
      ),
      AppActionVariant.danger => (
        colors.cream1,
        colors.terracotta,
        darkOutlined ? colors.terracotta : colors.terracottaTint,
      ),
    };
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Opacity(
        opacity: isDisabled ? .4 : 1,
        child: UiPressable(
          enabled: effectiveOnPressed != null,
          onTap: effectiveOnPressed,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: style.$1,
              borderRadius: BorderRadius.circular(kit.radius.pill),
              border: Border.all(color: style.$3),
              boxShadow: variant == AppActionVariant.primary
                  ? kit.elevation.button
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isLoading)
                    SizedBox.square(
                      dimension: 14,
                      child: CircularProgressIndicator(
                        color: style.$2,
                        strokeWidth: 2,
                      ),
                    ),
                  if (isLoading && label.isNotEmpty) const SizedBox(width: 8),
                  if (!isLoading && icon != null)
                    UiIcon(kind: icon!, color: style.$2, size: 16),
                  if (!isLoading && icon != null && label.isNotEmpty)
                    const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: style.$2,
                        fontFamily:
                            Directionality.of(context) == TextDirection.ltr
                            ? 'packages/ui_kit/Inter Tight'
                            : 'packages/ui_kit/Vazirmatn',
                        fontSize: 14,
                        height: 1,
                        leadingDistribution: TextLeadingDistribution.even,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
