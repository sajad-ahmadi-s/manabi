import 'package:manabi/app/widgets/app_icon_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

/// The shared back affordance used by every pushed app page.
final class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final tooltip = MaterialLocalizations.of(context).backButtonTooltip;
    return AppIconButton(
      icon: isRtl ? UiIconKind.right : UiIconKind.left,
      tooltip: tooltip,
      iconSize: 28,
      size: 48,
      onPressed: () => Navigator.of(context).maybePop(),
    );
  }
}
