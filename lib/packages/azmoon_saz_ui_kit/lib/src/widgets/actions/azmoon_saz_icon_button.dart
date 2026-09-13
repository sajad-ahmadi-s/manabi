import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';
import '../effects/azmoon_saz_pressable.dart';
import '../icons/azmoon_saz_icon.dart';
import '../icons/azmoon_saz_icon_kind.dart';

final class AzmoonSazIconButton extends StatelessWidget {
  const AzmoonSazIconButton({
    required this.icon,
    super.key,
    this.onPressed,
    this.active = false,
    this.size = 36,
    this.tooltip,
  });

  final AzmoonSazIconKind icon;
  final VoidCallback? onPressed;
  final bool active;
  final double size;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final isInteractive = onPressed != null;
    final backgroundColor = active ? theme.colors.sage0 : theme.colors.cream1;
    final iconColor = active ? const Color(0xFFFFFFFF) : theme.colors.ink2;
    final iconSize = size * 0.44;

    return Opacity(
      opacity: isInteractive ? 1 : 0.4,
      child: AzmoonSazPressable(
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
              child: AzmoonSazIcon(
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
