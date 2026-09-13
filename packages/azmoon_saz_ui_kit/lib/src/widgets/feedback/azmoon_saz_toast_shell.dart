import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';
import '../../theme/azmoon_saz_theme_data.dart';
import '../icons/azmoon_saz_icon.dart';
import '../icons/azmoon_saz_icon_kind.dart';
import 'azmoon_saz_feedback_tone.dart';

final class AzmoonSazToastShell extends StatelessWidget {
  const AzmoonSazToastShell({
    required this.title,
    super.key,
    this.subtitle,
    this.tone = AzmoonSazFeedbackTone.success,
    this.actionLabel,
    this.onAction,
    this.onClose,
  });

  final String title;
  final String? subtitle;
  final AzmoonSazFeedbackTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final style = _AzmoonSazToastShellStyle.from(theme, tone);

    final hasAction = actionLabel != null && onAction != null;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.cream1,
          borderRadius: BorderRadius.circular(theme.radius.lg),
          border: Border.all(color: theme.colors.cream2),
          boxShadow: theme.elevation.shadow3,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 13, 18, 13),
          child: Row(
            mainAxisSize: MainAxisSize.max,
            children: <Widget>[
              _AzmoonSazToastShellIcon(style: style),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: theme.colors.ink0,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                      ),
                    ),
                    if (subtitle != null) const SizedBox(height: 1),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: theme.colors.ink3,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
              if (hasAction) const SizedBox(width: 10),
              if (hasAction)
                _AzmoonSazToastShellActionButton(
                  label: actionLabel!,
                  onPressed: onAction!,
                ),
              if (onClose != null) const SizedBox(width: 13),
              if (onClose != null)
                _AzmoonSazToastShellCloseButton(onPressed: onClose!),
            ],
          ),
        ),
      ),
    );
  }
}

final class _AzmoonSazToastShellIcon extends StatelessWidget {
  const _AzmoonSazToastShellIcon({required this.style});

  final _AzmoonSazToastShellStyle style;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);

    return SizedBox.square(
      dimension: 32,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.cream0,
          borderRadius: BorderRadius.circular(theme.radius.pill),
        ),
        child: Center(
          child: AzmoonSazIcon(
            kind: style.icon,
            size: 17,
            stroke: 2,
            color: style.foregroundColor,
          ),
        ),
      ),
    );
  }
}

final class _AzmoonSazToastShellActionButton extends StatelessWidget {
  const _AzmoonSazToastShellActionButton({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);

    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          child: Text(
            label,
            style: TextStyle(
              color: theme.colors.terracotta,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

final class _AzmoonSazToastShellCloseButton extends StatelessWidget {
  const _AzmoonSazToastShellCloseButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);

    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: AzmoonSazIcon(
            kind: AzmoonSazIconKind.x,
            size: 15,
            stroke: 2,
            color: theme.colors.ink4,
          ),
        ),
      ),
    );
  }
}

final class _AzmoonSazToastShellStyle {
  const _AzmoonSazToastShellStyle({
    required this.foregroundColor,
    required this.icon,
  });

  factory _AzmoonSazToastShellStyle.from(
    AzmoonSazThemeData theme,
    AzmoonSazFeedbackTone tone,
  ) {
    final colors = theme.colors;

    return switch (tone) {
      AzmoonSazFeedbackTone.info => _AzmoonSazToastShellStyle(
        foregroundColor: colors.info,
        icon: AzmoonSazIconKind.info,
      ),
      AzmoonSazFeedbackTone.success => _AzmoonSazToastShellStyle(
        foregroundColor: colors.success,
        icon: AzmoonSazIconKind.checkCircle,
      ),
      AzmoonSazFeedbackTone.warning => _AzmoonSazToastShellStyle(
        foregroundColor: colors.terracotta,
        icon: AzmoonSazIconKind.alert,
      ),
      AzmoonSazFeedbackTone.danger => _AzmoonSazToastShellStyle(
        foregroundColor: colors.terracotta,
        icon: AzmoonSazIconKind.alert,
      ),
      AzmoonSazFeedbackTone.ai => _AzmoonSazToastShellStyle(
        foregroundColor: colors.ai3,
        icon: AzmoonSazIconKind.sparkle,
      ),
    };
  }

  final Color foregroundColor;
  final AzmoonSazIconKind icon;
}
