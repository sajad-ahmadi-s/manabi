import 'package:flutter/widgets.dart';

import 'azmoon_saz_theme_data.dart';

final class AzmoonSazTheme extends InheritedWidget {
  const AzmoonSazTheme({required this.data, required super.child, super.key});

  final AzmoonSazThemeData data;

  static AzmoonSazThemeData? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AzmoonSazTheme>()?.data;
  }

  static AzmoonSazThemeData of(BuildContext context) {
    final data = maybeOf(context);
    if (data != null) {
      return data;
    }

    throw FlutterError(
      'AzmoonSazTheme.of() called with a context that does not contain an '
      'AzmoonSazTheme. Wrap your widget tree with AzmoonSazTheme.',
    );
  }

  @override
  bool updateShouldNotify(AzmoonSazTheme oldWidget) {
    return data != oldWidget.data;
  }
}
