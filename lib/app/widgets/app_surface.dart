import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

enum AppSurfaceVariant { card, row }

final class AppSurface extends StatelessWidget {
  const AppSurface({
    required this.child,
    super.key,
    this.padding,
    this.variant = AppSurfaceVariant.card,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final AppSurfaceVariant variant;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final spacing =
        (UiTheme.maybeOf(context) ?? const UiThemeData.paper()).spacing;
    final isCard = variant == AppSurfaceVariant.card;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(isCard ? 18 : 12),
        boxShadow: isCard
            ? [
                BoxShadow(
                  color: colors.shadow.withValues(alpha: .06),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                  spreadRadius: -12,
                ),
              ]
            : null,
      ),
      child: Padding(
        padding:
            padding ??
            (isCard
                ? EdgeInsets.all(spacing.sp5)
                : EdgeInsets.symmetric(
                    horizontal: spacing.sp4,
                    vertical: spacing.sp3,
                  )),
        child: child,
      ),
    );
  }
}
