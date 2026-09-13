import 'package:ui_kit/ui_kit.dart';
import 'package:flutter/widgets.dart';

final class ReferenceFooter extends StatelessWidget {
  const ReferenceFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 46),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: theme.colors.cream2)),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 22),
          child: Text(
            'Elva Apple Era Design Kit - Flutter reference skeleton',
            textAlign: TextAlign.center,
            style: TextStyle(color: theme.colors.ink3, fontSize: 13),
          ),
        ),
      ),
    );
  }
}
