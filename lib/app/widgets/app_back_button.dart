import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// The shared back affordance used by every pushed app page.
final class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final tooltip = MaterialLocalizations.of(context).backButtonTooltip;
    return Semantics(
      button: true,
      label: tooltip,
      child: UiPressable(
        semanticLabel: tooltip,
        onTap: () => Navigator.of(context).maybePop(),
        child: SizedBox.square(
          dimension: 40,
          child: Center(
            child: UiIcon(
              kind: isRtl ? UiIconKind.arrowR : UiIconKind.arrowL,
              size: 20,
              stroke: 2,
            ),
          ),
        ),
      ),
    );
  }
}
