import 'package:flutter/widgets.dart';

import 'package:ui_kit/src/theme/ui_theme.dart';
import 'package:ui_kit/src/widgets/effects/ui_pressable.dart';
import 'package:ui_kit/src/widgets/icons/ui_icon.dart';
import 'package:ui_kit/src/widgets/icons/ui_icon_kind.dart';

final class UiIconButton extends StatelessWidget {
  const UiIconButton({
    required this.icon,
    super.key,
    this.onPressed,
    this.active = false,
    this.size = 36,
    this.tooltip,
  });

  final UiIconKind icon;
  final VoidCallback? onPressed;
  final bool active;
  final double size;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final theme = UiTheme.of(context);
    final isInteractive = onPressed != null;
    final backgroundColor = active ? theme.colors.sage0 : theme.colors.cream1;
    final iconColor = active ? const Color(0xFFFFFFFF) : theme.colors.ink2;
    final iconSize = size * 0.44;

    return Opacity(
      opacity: isInteractive ? 1 : 0.4,
      child: UiPressable(
        enabled: isInteractive,
        onTap: onPressed,
        semanticLabel: tooltip,
        child: SizedBox.square(
          dimension: size,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: backgroundColor,
              shape: BoxShape.circle,
              border: Border.all(color: theme.colors.cream2),
            ),
            child: Center(
              child: UiIcon(
                kind: icon,
                size: iconSize,
                stroke: 1.8,
                color: iconColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
