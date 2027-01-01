import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

/// Keep one accessible tooltip while toggling between two icon states.
final class AppIconButton extends StatelessWidget {
  const AppIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.iconSize = 22,
    this.size = 48,
    super.key,
  });
  final UiIconKind icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double iconSize;
  final double size;
  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      switchInCurve: Curves.easeOut,
      child: UiIconButton.plain(
        key: ValueKey(icon),
        icon: icon,
        size: size,
        iconSize: iconSize,
        onPressed: onPressed,
      ),
    ),
  );
}
