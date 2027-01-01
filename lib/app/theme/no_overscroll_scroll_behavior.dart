import 'package:material_ui/material_ui.dart';

/// Keeps platform scrolling physics while removing Android's stretch/glow
/// affordance at the edge of every scrollable.
final class NoOverscrollScrollBehavior extends MaterialScrollBehavior {
  const NoOverscrollScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
