import 'package:ui_kit/ui_kit.dart';
import 'package:flutter/widgets.dart';

import '../reference_theme_controller.dart';
import 'reference_theme_picker.dart';

final class ReferenceTopBar extends StatelessWidget {
  const ReferenceTopBar({
    required this.mode,
    required this.onModeChanged,
    super.key,
  });

  final ReferenceThemeMode mode;
  final ValueChanged<ReferenceThemeMode> onModeChanged;

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.cream0.withValues(alpha: 0.94),
        border: Border(bottom: BorderSide(color: theme.colors.cream2)),
      ),
      child: _ReferenceTopBarWidth(
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 720) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const ReferenceBrandLockup(),
                  SizedBox(height: theme.spacing.sp3),
                  ReferenceThemePicker(
                    mode: mode,
                    onModeChanged: onModeChanged,
                  ),
                ],
              );
            }

            return Row(
              children: <Widget>[
                const ReferenceBrandLockup(),
                SizedBox(width: theme.spacing.sp5),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: ReferenceThemePicker(
                      mode: mode,
                      onModeChanged: onModeChanged,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

final class ReferenceBrandLockup extends StatelessWidget {
  const ReferenceBrandLockup({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox.square(
          dimension: 28,
          child: Image.asset(
            'assets/images/elva.png',
            package: ElvaTypography.fontPackage,
            fit: BoxFit.contain,
          ),
        ),
        SizedBox(width: theme.spacing.sp3),
        Text(
          'Elva',
          style: TextStyle(
            color: theme.colors.ink0,
            fontFamily: ElvaTypography.interTightFontFamily,
            package: ElvaTypography.fontPackage,
            fontSize: 17,
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
          ),
        ),
        SizedBox(width: theme.spacing.sp3),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: theme.colors.cream2),
            borderRadius: BorderRadius.circular(theme.radius.pill),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 9),
            child: Text(
              'DESIGN KIT',
              style: TextStyle(
                color: theme.colors.ink3,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.6,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

final class _ReferenceTopBarWidth extends StatelessWidget {
  const _ReferenceTopBarWidth({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width < 720 ? 20.0 : 40.0;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: 12,
          ),
          child: child,
        ),
      ),
    );
  }
}
