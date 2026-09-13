import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';
import '../icons/azmoon_saz_icon.dart';
import '../icons/azmoon_saz_icon_kind.dart';

final class AzmoonSazStepper extends StatelessWidget {
  const AzmoonSazStepper({
    required this.value,
    super.key,
    this.onChanged,
    this.min = 0,
    this.max = 9999,
    this.enabled = true,
  }) : assert(max >= min, 'max must be greater than or equal to min.');

  final int value;
  final ValueChanged<int>? onChanged;
  final int min;
  final int max;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final clampedValue = value.clamp(min, max).toInt();
    final canDecrement = enabled && onChanged != null && clampedValue > min;
    final canIncrement = enabled && onChanged != null && clampedValue < max;

    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.cream1,
          borderRadius: BorderRadius.circular(theme.radius.sm),
          border: Border.all(color: theme.colors.cream2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _AzmoonSazStepperButton(
              icon: AzmoonSazIconKind.minus,
              enabled: canDecrement,
              semanticLabel: 'Decrease value',
              onPressed: () => onChanged!(clampedValue - 1),
            ),
            SizedBox(
              width: 44,
              height: 40,
              child: Center(
                child: Text(
                  '$clampedValue',
                  style: TextStyle(color: theme.colors.ink0, fontSize: 14),
                ),
              ),
            ),
            _AzmoonSazStepperButton(
              icon: AzmoonSazIconKind.plus,
              enabled: canIncrement,
              semanticLabel: 'Increase value',
              onPressed: () => onChanged!(clampedValue + 1),
            ),
          ],
        ),
      ),
    );
  }
}

final class _AzmoonSazStepperButton extends StatelessWidget {
  const _AzmoonSazStepperButton({
    required this.icon,
    required this.enabled,
    required this.semanticLabel,
    required this.onPressed,
  });

  final AzmoonSazIconKind icon;
  final bool enabled;
  final String semanticLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? onPressed : null,
          child: SizedBox.square(
            dimension: 38,
            child: Center(
              child: AzmoonSazIcon(
                kind: icon,
                size: 15,
                stroke: 2.2,
                color: theme.colors.ink2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
