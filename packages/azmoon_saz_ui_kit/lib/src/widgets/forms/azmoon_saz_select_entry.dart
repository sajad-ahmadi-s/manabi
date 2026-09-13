import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';
import '../icons/azmoon_saz_icon.dart';
import '../icons/azmoon_saz_icon_kind.dart';
import 'azmoon_saz_form_field_frame.dart';

final class AzmoonSazSelectEntry extends StatelessWidget {
  const AzmoonSazSelectEntry({
    required this.value,
    super.key,
    this.label,
    this.hint,
    this.error,
    this.onPressed,
    this.enabled = true,
  });

  final String? label;
  final String value;
  final String? hint;
  final String? error;
  final VoidCallback? onPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final isInteractive = enabled && onPressed != null;

    return AzmoonSazFormFieldFrame(
      label: label,
      hint: hint,
      error: error,
      child: Semantics(
        button: true,
        enabled: isInteractive,
        child: FocusableActionDetector(
          enabled: isInteractive,
          mouseCursor: isInteractive
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: isInteractive ? onPressed : null,
            child: _AzmoonSazSelectEntryTrigger(
              value: value,
              hasError: error != null,
            ),
          ),
        ),
      ),
    );
  }
}

final class _AzmoonSazSelectEntryTrigger extends StatelessWidget {
  const _AzmoonSazSelectEntryTrigger({
    required this.value,
    required this.hasError,
  });

  final String value;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final border = azmoonSazFormInputBorder(
      theme: theme,
      color: hasError ? theme.colors.terracotta : theme.colors.cream2,
    );

    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.cream1,
          borderRadius: BorderRadius.circular(theme.radius.sm),
          border: Border.fromBorderSide(border.borderSide),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 11, 14, 11),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: theme.colors.ink1, fontSize: 14),
                ),
              ),
              const SizedBox(width: 8),
              AzmoonSazIcon(
                kind: AzmoonSazIconKind.down,
                size: 16,
                color: theme.colors.ink3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
