import 'package:flutter/material.dart';

import '../../theme/azmoon_saz_theme.dart';

final class AzmoonSazTooltip extends StatelessWidget {
  const AzmoonSazTooltip({
    required this.message,
    required this.child,
    super.key,
    this.waitDuration,
    this.showDuration,
  });

  final String message;
  final Widget child;
  final Duration? waitDuration;
  final Duration? showDuration;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);

    return Tooltip(
      message: message,
      waitDuration: waitDuration,
      showDuration: showDuration,
      decoration: BoxDecoration(
        color: theme.colors.ink0,
        borderRadius: BorderRadius.circular(theme.radius.sm),
        boxShadow: theme.elevation.shadow2,
      ),
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      textStyle: const TextStyle(
        color: Color(0xFFFFFFFF),
        fontSize: 11.5,
        fontWeight: FontWeight.w500,
      ),
      child: child,
    );
  }
}
