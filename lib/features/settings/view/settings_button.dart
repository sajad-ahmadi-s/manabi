import 'package:manabi/app/widgets/app_icon_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:manabi/app/l10n/app_localizations.dart';

/// The same toolbar position and shared flight work in both reading directions.
final class SettingsButton extends StatelessWidget {
  const SettingsButton({
    required this.onPressed,
    this.close = false,
    super.key,
  });
  final VoidCallback onPressed;
  final bool close;

  @override
  Widget build(BuildContext context) {
    final button = AppIconButton(
      icon: close ? UiIconKind.x : UiIconKind.cog,
      tooltip: close
          ? MaterialLocalizations.of(context).closeButtonTooltip
          : AppLocalizations.of(context)!.settings,
      iconSize: 22,
      size: 48,
      onPressed: onPressed,
    );
    if (MediaQuery.disableAnimationsOf(context)) return button;
    return Hero(
      tag: SettingsButton,
      transitionOnUserGestures: true,
      flightShuttleBuilder: (context, animation, direction, from, to) {
        final color = UiTheme.of(context).colors.ink1;
        final progress = animation.drive(CurveTween(curve: Curves.easeInOut));
        return RotationTransition(
          turns: Tween<double>(begin: 0, end: .25).animate(progress),
          child: Stack(
            alignment: Alignment.center,
            children: [
              FadeTransition(
                opacity: ReverseAnimation(progress),
                child: UiIcon(
                  stroke: 2,
                  color: color,
                  kind: UiIconKind.cog,
                  size: 22,
                ),
              ),
              FadeTransition(
                opacity: progress,
                child: UiIcon(
                  stroke: 2,
                  color: color,
                  kind: UiIconKind.x,
                  size: 22,
                ),
              ),
            ],
          ),
        );
      },
      child: button,
    );
  }
}
