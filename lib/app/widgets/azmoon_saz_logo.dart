import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

final class AzmoonSazLogo extends StatelessWidget {
  const AzmoonSazLogo({super.key, this.size = 112});

  final double size;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/icons/manabi.svg',
    width: size,
    height: size,
    excludeFromSemantics: true,
  );
}
