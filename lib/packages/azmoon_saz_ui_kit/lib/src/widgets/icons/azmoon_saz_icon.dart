import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'azmoon_saz_icon_kind.dart';

final class AzmoonSazIcon extends StatelessWidget {
  const AzmoonSazIcon({
    required this.kind,
    super.key,
    this.size = 18,
    this.stroke = 1.6,
    this.color,
  });

  final AzmoonSazIconKind kind;
  final double size;
  final double stroke;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final iconColor =
        color ?? IconTheme.of(context).color ?? const Color(0xFF000000);

    return SizedBox.square(
      dimension: size,
      child: SvgPicture.asset(
        'assets/icons/${kind._assetName}.svg',
        package: 'azmoon_saz_ui',
        width: size,
        height: size,
        fit: BoxFit.contain,
        theme: SvgTheme(currentColor: iconColor),
      ),
    );
  }
}

extension on AzmoonSazIconKind {
  String get _assetName {
    return switch (this) {
      AzmoonSazIconKind.checkCircle => 'check-circ',
      _ => name.replaceAllMapped(
        _upperCaseLetterPattern,
        _upperCaseLetterToKebab,
      ),
    };
  }
}

final _upperCaseLetterPattern = RegExp('[A-Z]');

String _upperCaseLetterToKebab(Match match) {
  return '-${match.group(0)!.toLowerCase()}';
}
