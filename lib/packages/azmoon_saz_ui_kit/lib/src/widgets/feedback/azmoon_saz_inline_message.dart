import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';
import '../../theme/azmoon_saz_theme_data.dart';
import '../icons/azmoon_saz_icon.dart';
import '../icons/azmoon_saz_icon_kind.dart';
import 'azmoon_saz_feedback_tone.dart';

final class AzmoonSazInlineMessage extends StatelessWidget {
  const AzmoonSazInlineMessage({
    required this.title,
    super.key,
    this.message,
    this.child,
    this.tone = AzmoonSazFeedbackTone.info,
    this.onClose,
  });

  final String title;
  final String? message;
  final Widget? child;
  final AzmoonSazFeedbackTone tone;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final style = _AzmoonSazInlineMessageStyle.from(theme, tone);
    final body = child ?? (message == null ? null : Text(message!));

    return DecoratedBox(
      decoration: BoxDecoration(
        color: style.backgroundColor,
        borderRadius: BorderRadius.circular(theme.radius.md),
        border: Border.all(
          color: style.foregroundColor.withValues(alpha: 0.14),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: AzmoonSazIcon(
                kind: style.icon,
                size: 18,
                stroke: 1.9,
                color: style.foregroundColor,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: TextStyle(
                      color: theme.colors.ink0,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (body != null) const SizedBox(height: 2),
                  if (body != null)
                    DefaultTextStyle(
                      style: TextStyle(
                        color: theme.colors.ink1,
                        fontSize: 13,
                        height: 1.5,
                      ),
                      child: body,
                    ),
                ],
              ),
            ),
            if (onClose != null) const SizedBox(width: 12),
            if (onClose != null)
              _AzmoonSazInlineMessageCloseButton(onPressed: onClose!),
          ],
        ),
      ),
    );
  }
}

final class _AzmoonSazInlineMessageCloseButton extends StatelessWidget {
  const _AzmoonSazInlineMessageCloseButton({required this.onPressed});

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
            size: 16,
            stroke: 2,
            color: theme.colors.ink3,
          ),
        ),
      ),
    );
  }
}

final class _AzmoonSazInlineMessageStyle {
  const _AzmoonSazInlineMessageStyle({
    required this.backgroundColor,
    required this.foregroundColor,
    required this.icon,
  });

  factory _AzmoonSazInlineMessageStyle.from(
    AzmoonSazThemeData theme,
    AzmoonSazFeedbackTone tone,
  ) {
    final colors = theme.colors;

    return switch (tone) {
      AzmoonSazFeedbackTone.info => _AzmoonSazInlineMessageStyle(
        backgroundColor: colors.infoTint,
        foregroundColor: colors.info,
        icon: AzmoonSazIconKind.info,
      ),
      AzmoonSazFeedbackTone.success => _AzmoonSazInlineMessageStyle(
        backgroundColor: colors.successTint,
        foregroundColor: colors.success,
        icon: AzmoonSazIconKind.checkCircle,
      ),
      AzmoonSazFeedbackTone.warning => _AzmoonSazInlineMessageStyle(
        backgroundColor: colors.terracottaTint,
        foregroundColor: colors.terracotta,
        icon: AzmoonSazIconKind.alert,
      ),
      AzmoonSazFeedbackTone.danger => _AzmoonSazInlineMessageStyle(
        backgroundColor: colors.terracottaTint,
        foregroundColor: colors.terracotta,
        icon: AzmoonSazIconKind.alert,
      ),
      AzmoonSazFeedbackTone.ai => _AzmoonSazInlineMessageStyle(
        backgroundColor: colors.aiTint,
        foregroundColor: colors.ai3,
        icon: AzmoonSazIconKind.sparkle,
      ),
    };
  }

  final Color backgroundColor;
  final Color foregroundColor;
  final AzmoonSazIconKind icon;
}
