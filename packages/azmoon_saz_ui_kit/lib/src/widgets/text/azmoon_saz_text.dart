import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';
import '../../tokens/azmoon_saz_typography.dart';

enum _AzmoonSazTextVariant {
  display,
  h1,
  h2,
  h3,
  body,
  small,
  caption,
  eyebrow,
  mono,
}

final class AzmoonSazText extends StatelessWidget {
  const AzmoonSazText.display(
    this.text, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  }) : _variant = _AzmoonSazTextVariant.display;

  const AzmoonSazText.h1(
    this.text, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  }) : _variant = _AzmoonSazTextVariant.h1;

  const AzmoonSazText.h2(
    this.text, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  }) : _variant = _AzmoonSazTextVariant.h2;

  const AzmoonSazText.h3(
    this.text, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  }) : _variant = _AzmoonSazTextVariant.h3;

  const AzmoonSazText.body(
    this.text, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  }) : _variant = _AzmoonSazTextVariant.body;

  const AzmoonSazText.small(
    this.text, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  }) : _variant = _AzmoonSazTextVariant.small;

  const AzmoonSazText.caption(
    this.text, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  }) : _variant = _AzmoonSazTextVariant.caption;

  const AzmoonSazText.eyebrow(
    this.text, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  }) : _variant = _AzmoonSazTextVariant.eyebrow;

  const AzmoonSazText.mono(
    this.text, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  }) : _variant = _AzmoonSazTextVariant.mono;

  final String text;
  final Color? color;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final _AzmoonSazTextVariant _variant;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final typography = theme.typography;
    final textStyle = switch (_variant) {
      _AzmoonSazTextVariant.display => TextStyle(
        color: color ?? theme.colors.ink0,
        fontFamily: AzmoonSazTypography.interTightFontFamily,
        package: AzmoonSazTypography.fontPackage,
        fontSize: typography.display,
        fontWeight: FontWeight.w600,
        letterSpacing: typography.display * typography.trackingTightEm,
      ),
      _AzmoonSazTextVariant.h1 => TextStyle(
        color: color ?? theme.colors.ink0,
        fontFamily: AzmoonSazTypography.interTightFontFamily,
        package: AzmoonSazTypography.fontPackage,
        fontSize: typography.h1,
        fontWeight: FontWeight.w600,
        letterSpacing: typography.h1 * typography.trackingTightEm,
      ),
      _AzmoonSazTextVariant.h2 => TextStyle(
        color: color ?? theme.colors.ink0,
        fontFamily: AzmoonSazTypography.interTightFontFamily,
        package: AzmoonSazTypography.fontPackage,
        fontSize: typography.h2,
        fontWeight: FontWeight.w600,
        letterSpacing: typography.h2 * typography.trackingTightEm,
      ),
      _AzmoonSazTextVariant.h3 => TextStyle(
        color: color ?? theme.colors.ink0,
        fontFamily: AzmoonSazTypography.interTightFontFamily,
        package: AzmoonSazTypography.fontPackage,
        fontSize: typography.h3,
        fontWeight: FontWeight.w600,
        letterSpacing: typography.h3 * typography.trackingTightEm,
      ),
      _AzmoonSazTextVariant.body => TextStyle(
        color: color ?? theme.colors.ink1,
        fontSize: typography.body,
        fontWeight: FontWeight.w400,
      ),
      _AzmoonSazTextVariant.small => TextStyle(
        color: color ?? theme.colors.ink2,
        fontSize: typography.sm,
        fontWeight: FontWeight.w400,
      ),
      _AzmoonSazTextVariant.caption => TextStyle(
        color: color ?? theme.colors.ink3,
        fontSize: typography.xs,
        fontWeight: FontWeight.w400,
      ),
      _AzmoonSazTextVariant.eyebrow => TextStyle(
        color: color ?? theme.colors.ink3,
        fontSize: typography.eyebrow,
        fontWeight: FontWeight.w600,
        letterSpacing: typography.eyebrow * typography.trackingEyebrowEm,
      ),
      _AzmoonSazTextVariant.mono => TextStyle(
        color: color ?? theme.colors.ink1,
        fontFamily: AzmoonSazTypography.jetBrainsMonoFontFamily,
        package: AzmoonSazTypography.fontPackage,
        fontSize: typography.mono,
        fontWeight: FontWeight.w400,
      ),
    };

    return Text(
      _variant == _AzmoonSazTextVariant.eyebrow ? text.toUpperCase() : text,
      style: textStyle,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
