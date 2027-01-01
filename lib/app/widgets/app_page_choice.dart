import 'package:flutter/widgets.dart';
import 'package:ui_kit/ui_kit.dart';

/// An answer page or question in a locally controlled sequence.
final class AppPageChoice extends StatelessWidget {
  const AppPageChoice({
    required this.label,
    required this.selected,
    required this.onPressed,
    this.answered = false,
    super.key,
  });
  final String label;
  final bool selected;
  final bool answered;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) {
    final theme = UiTheme.of(context);
    final colors = theme.colors;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : theme.motion.fast;
    final foreground = selected ? colors.onPrimary : colors.ink0;
    return Semantics(
      selected: selected,
      child: UiPressable(
        enabled: onPressed != null,
        onTap: onPressed,
        child: AnimatedContainer(
          duration: duration,
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: selected ? colors.primaryFill : colors.cream1,
            border: Border.all(
              color: selected ? colors.primaryFill : colors.creamShadow,
            ),
            borderRadius: BorderRadius.circular(theme.radius.md),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedSwitcher(
                duration: duration,
                child: answered
                    ? Padding(
                        padding: const EdgeInsetsDirectional.only(end: 5),
                        child: UiIcon(
                          kind: UiIconKind.check,
                          color: foreground,
                          size: 15,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              UiText.body(label, color: foreground),
            ],
          ),
        ),
      ),
    );
  }
}
