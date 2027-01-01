import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

final _modalBlur = ImageFilter.blur(sigmaX: 8, sigmaY: 8);
const _modalScrim = Color.fromRGBO(8, 10, 16, 0.34);

Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    transitionDuration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 260),
    pageBuilder: (routeContext, animation, secondaryAnimation) => Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          width: MediaQuery.sizeOf(routeContext).width,
          child: builder(routeContext),
        ),
      ),
    ),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curvedAnimation = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return Stack(
        children: [
          Positioned.fill(
            child: BackdropFilter(
              filter: _modalBlur,
              child: const ColoredBox(color: _modalScrim),
            ),
          ),
          SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(curvedAnimation),
            child: child,
          ),
        ],
      );
    },
  );
}

Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (routeContext, animation, secondaryAnimation) => Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: builder(routeContext),
      ),
    ),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curvedAnimation = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return Stack(
        children: [
          Positioned.fill(
            child: BackdropFilter(
              filter: _modalBlur,
              child: const ColoredBox(color: _modalScrim),
            ),
          ),
          FadeTransition(
            opacity: curvedAnimation,
            child: ScaleTransition(
              scale: Tween<double>(
                begin: 0.96,
                end: 1,
              ).animate(curvedAnimation),
              child: child,
            ),
          ),
        ],
      );
    },
  );
}
