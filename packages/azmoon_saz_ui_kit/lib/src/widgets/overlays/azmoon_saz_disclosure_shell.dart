import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';
import '../icons/azmoon_saz_icon.dart';
import '../icons/azmoon_saz_icon_kind.dart';

final class AzmoonSazDisclosureShell extends StatelessWidget {
  const AzmoonSazDisclosureShell({
    required this.title,
    required this.expanded,
    required this.child,
    super.key,
    this.onChanged,
    this.enabled = true,
    this.decorated = true,
    this.borderRadius,
  });

  final String title;
  final bool expanded;
  final Widget child;
  final ValueChanged<bool>? onChanged;
  final bool enabled;
  final bool decorated;
  final BorderRadiusGeometry? borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final radius = borderRadius ?? BorderRadius.circular(theme.radius.lg);
    final body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _AzmoonSazDisclosureHeader(
          title: title,
          expanded: expanded,
          onChanged: onChanged,
          enabled: enabled,
        ),
        if (expanded) _AzmoonSazDisclosureContent(child: child),
      ],
    );

    if (!decorated) {
      return body;
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.cream1,
        borderRadius: radius,
        border: Border.all(color: theme.colors.cream2),
      ),
      child: ClipRRect(borderRadius: radius, child: body),
    );
  }
}

final class _AzmoonSazDisclosureHeader extends StatelessWidget {
  const _AzmoonSazDisclosureHeader({
    required this.title,
    required this.expanded,
    required this.onChanged,
    required this.enabled,
  });

  final String title;
  final bool expanded;
  final ValueChanged<bool>? onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final isInteractive = enabled && onChanged != null;

    return Semantics(
      button: true,
      toggled: expanded,
      enabled: isInteractive,
      child: FocusableActionDetector(
        enabled: isInteractive,
        mouseCursor: isInteractive
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: isInteractive ? () => onChanged!(!expanded) : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: theme.colors.ink0,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                AzmoonSazIcon(
                  kind: expanded
                      ? AzmoonSazIconKind.up
                      : AzmoonSazIconKind.down,
                  size: 16,
                  stroke: 1.8,
                  color: theme.colors.ink3,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _AzmoonSazDisclosureContent extends StatelessWidget {
  const _AzmoonSazDisclosureContent({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
      child: DefaultTextStyle(
        style: TextStyle(color: theme.colors.ink2, fontSize: 13.5, height: 1.6),
        child: child,
      ),
    );
  }
}
