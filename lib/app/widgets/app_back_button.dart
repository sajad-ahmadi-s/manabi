import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// The shared back affordance used by every pushed app page.
final class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return UiIconButton(
      icon: isRtl ? UiIconKind.arrowR : UiIconKind.arrowL,
      size: 30,
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: () => Navigator.of(context).maybePop(),
    );
  }
}
