import 'package:ui_kit/ui_kit.dart';
import 'package:flutter/widgets.dart';

import '../reference_primitives/reference_metric.dart';
import '../reference_theme_controller.dart';

final class ReferenceHero extends StatelessWidget {
  const ReferenceHero({required this.mode, super.key});

  final ReferenceThemeMode mode;

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Padding(
      padding: const EdgeInsets.only(top: 54, bottom: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const ReferenceHeroTitle(),
          SizedBox(height: theme.spacing.sp4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: Text(
              isRtl
                  ? 'همه توکن‌ها، مؤلفه‌ها، آیکون‌ها و تم‌هایی که این کیت رابط کاربری را می‌سازند. تم را تغییر دهید و رنگ‌بندی زنده را در تمام صفحه ببینید.'
                  : 'Every token, component, icon and theme that builds the FrontDesk product. Switch any theme above and watch the whole sheet re-tint; that is the live theming engine your build inherits.',
              style: TextStyle(
                color: theme.colors.ink2,
                fontSize: 17,
                height: 1.5,
              ),
            ),
          ),
          SizedBox(height: theme.spacing.sp8),
          Wrap(
            spacing: 30,
            runSpacing: theme.spacing.sp5,
            children: <Widget>[
              ReferenceMetric(label: 'Surface', value: mode.surfaceLabel),
              const ReferenceMetric(
                label: 'Accent',
                value: 'Spectrum (AI only)',
              ),
              const ReferenceMetric(label: 'Display', value: 'Inter Tight'),
              const ReferenceMetric(label: 'Mono', value: 'JetBrains Mono'),
              const ReferenceMetric(
                label: 'Themes',
                value: '10 · 7 light / 3 dark',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

final class ReferenceHeroTitle extends StatelessWidget {
  const ReferenceHeroTitle({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return LayoutBuilder(
      builder: (context, constraints) {
        final fontSize = _referenceHeroTitleFontSize(
          maxWidth: constraints.maxWidth,
          displaySize: theme.typography.display,
        );
        final style = TextStyle(
          color: theme.colors.ink0,
          fontFamily: isRtl
              ? ElvaTypography.rtlFontFamily
              : ElvaTypography.interTightFontFamily,
          package: ElvaTypography.fontPackage,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          height: 0.96,
          letterSpacing: fontSize * theme.typography.trackingTightEm,
        );

        return Text.rich(
          TextSpan(
            style: style,
            children: <InlineSpan>[
              TextSpan(text: isRtl ? 'کیت رابط کاربری ' : 'The '),
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: ElvaSpectrumText(isRtl ? 'اپل' : 'Apple', style: style),
              ),
              TextSpan(text: isRtl ? ' عصر اپل' : ' Era UI Kit.'),
            ],
          ),
          textScaler: MediaQuery.textScalerOf(context),
          semanticsLabel: isRtl
              ? 'کیت رابط کاربری عصر اپل'
              : 'The Apple Era UI Kit.',
        );
      },
    );
  }
}

double _referenceHeroTitleFontSize({
  required double maxWidth,
  required double displaySize,
}) {
  if (!maxWidth.isFinite) {
    return displaySize;
  }

  return (maxWidth / 12).clamp(48.0, displaySize).toDouble();
}
