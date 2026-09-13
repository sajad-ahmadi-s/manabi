import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';
import '../icons/azmoon_saz_icon.dart';
import '../icons/azmoon_saz_icon_kind.dart';
import '../text/azmoon_saz_text.dart';

final class AzmoonSazCheckbox extends StatelessWidget {
  const AzmoonSazCheckbox({
    required this.checked,
    super.key,
    this.onChanged,
    this.label,
    this.enabled = true,
  });

  final bool checked;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final isInteractive = enabled && onChanged != null;

    return Semantics(
      checked: checked,
      enabled: isInteractive,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: FocusableActionDetector(
          enabled: isInteractive,
          mouseCursor: isInteractive
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: isInteractive ? () => onChanged!(!checked) : null,
            child: _AzmoonSazCheckboxContent(checked: checked, label: label),
          ),
        ),
      ),
    );
  }
}

final class _AzmoonSazCheckboxContent extends StatelessWidget {
  const _AzmoonSazCheckboxContent({required this.checked, required this.label});

  final bool checked;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AnimatedContainer(
          duration: theme.motion.fast,
          curve: theme.motion.easeOut,
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: checked ? theme.colors.sage0 : theme.colors.cream1,
            borderRadius: BorderRadius.circular(theme.radius.sm),
            border: Border.all(
              color: checked ? theme.colors.sage0 : theme.colors.creamShadow,
              width: 1.5,
            ),
          ),
          child: checked
              ? const Center(
                  child: AzmoonSazIcon(
                    kind: AzmoonSazIconKind.check,
                    size: 13,
                    stroke: 3,
                    color: Color(0xFFFFFFFF),
                  ),
                )
              : null,
        ),
        if (label != null) SizedBox(width: theme.spacing.sp2 + 2),
        if (label != null) AzmoonSazText.body(label!, color: theme.colors.ink1),
      ],
    );
  }
}
