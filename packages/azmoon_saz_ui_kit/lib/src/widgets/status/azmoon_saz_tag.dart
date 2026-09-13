import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';
import '../icons/azmoon_saz_icon.dart';
import '../icons/azmoon_saz_icon_kind.dart';

final class AzmoonSazTag extends StatelessWidget {
  const AzmoonSazTag({required this.label, super.key, this.onRemove});

  final String label;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.cream1,
        borderRadius: BorderRadius.circular(theme.radius.pill),
        border: Border.all(color: theme.colors.cream2),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 5, 8, 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              label,
              style: TextStyle(
                color: theme.colors.ink1,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (onRemove != null) const SizedBox(width: 7),
            if (onRemove != null)
              Semantics(
                button: true,
                enabled: true,
                label: 'Remove $label',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onRemove,
                  child: SizedBox.square(
                    dimension: 16,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: theme.colors.cream0,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: AzmoonSazIcon(
                          kind: AzmoonSazIconKind.x,
                          size: 10,
                          stroke: 2.2,
                          color: theme.colors.ink3,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
