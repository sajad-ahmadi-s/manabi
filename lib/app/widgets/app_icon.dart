import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum AppIconKind {
  activity,
  alert,
  arrival,
  arrowL,
  arrowR,
  attach,
  bars,
  bell,
  bolt,
  book,
  broadcast,
  cake,
  calendarX,
  calendar,
  chair,
  chat,
  checkCirc,
  check,
  circle,
  clock,
  cog,
  clipboard,
  copy,
  credit,
  crown,
  doc,
  dollar,
  dots,
  down,
  download,
  external,
  eyeOff,
  eye,
  filter,
  flame,
  flask,
  folder,
  globe,
  grid,
  grip,
  headphones,
  heart,
  help,
  home,
  image,
  info,
  left,
  link,
  list,
  lock,
  logout,
  mail,
  mic,
  minus,
  pause,
  pencil,
  phoneIn,
  phoneOut,
  phone,
  play,
  plus,
  pulse,
  refresh,
  right,
  rocket,
  search,
  send,
  shieldCheck,
  shieldOff,
  shield,
  sparkle,
  star,
  stopwatch,
  swap,
  team,
  translate,
  trash,
  undo,
  up,
  upload,
  user,
  wallet,
  x,
}

final class AppIcon extends StatelessWidget {
  const AppIcon({required this.kind, super.key, this.size = 20, this.color});

  final AppIconKind kind;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? Theme.of(context).colorScheme.onSurface;
    return SvgPicture.asset(
      'assets/icons/${kind._assetName}.svg',
      width: size,
      height: size,
      fit: BoxFit.contain,
      colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
      semanticsLabel: kind.name,
    );
  }
}

extension on AppIconKind {
  String get _assetName {
    if (this == AppIconKind.checkCirc) return 'check-circ';
    return name.replaceAllMapped(
      _upperCaseLetterPattern,
      (match) => '-${match.group(0)!.toLowerCase()}',
    );
  }
}

final _upperCaseLetterPattern = RegExp('[A-Z]');
