import 'package:ui_kit/ui_kit.dart';
import 'package:flutter/widgets.dart';

import '../reference_primitives/reference_grid.dart';
import '../reference_primitives/reference_section.dart';

final class IconographySection extends StatelessWidget {
  const IconographySection({super.key});

  @override
  Widget build(BuildContext context) {
    return ReferenceSection(
      number: '06',
      title: 'Iconography',
      lead:
          'This grid shows the extracted design-token icons available through ElvaIconKind.',
      child: ReferenceGrid(
        minItemWidth: 132,
        children: <Widget>[
          for (final icon in ElvaIconKind.values)
            _IconographyTile(icon: icon, label: _iconLabel(icon)),
        ],
      ),
    );
  }
}

final class _IconographyTile extends StatelessWidget {
  const _IconographyTile({required this.icon, required this.label});

  final ElvaIconKind icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.cream1,
        borderRadius: BorderRadius.circular(theme.radius.md),
        border: Border.all(color: theme.colors.cream2),
      ),
      child: Padding(
        padding: EdgeInsets.all(theme.spacing.sp4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox.square(
              dimension: 44,
              child: Center(
                child: ElvaIcon(
                  kind: icon,
                  size: 20,
                  stroke: 1.8,
                  color: theme.colors.ink1,
                ),
              ),
            ),
            SizedBox(height: theme.spacing.sp3),
            ElvaText.mono(
              label,
              color: theme.colors.ink2,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

String _iconLabel(ElvaIconKind icon) {
  return switch (icon) {
    ElvaIconKind.checkCircle => 'check-circ',
    _ => icon.name.replaceAllMapped(
      _upperCaseLetterPattern,
      _upperCaseLetterToKebab,
    ),
  };
}

final _upperCaseLetterPattern = RegExp('[A-Z]');

String _upperCaseLetterToKebab(Match match) {
  return '-${match.group(0)!.toLowerCase()}';
}
