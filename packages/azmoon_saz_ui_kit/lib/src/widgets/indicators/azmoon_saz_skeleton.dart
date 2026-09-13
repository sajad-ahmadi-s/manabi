import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';

final class AzmoonSazSkeletonGroup extends StatefulWidget {
  const AzmoonSazSkeletonGroup({
    required this.child,
    super.key,
    this.duration = const Duration(milliseconds: 900),
  });

  final Widget child;
  final Duration duration;

  @override
  State<AzmoonSazSkeletonGroup> createState() {
    return _AzmoonSazSkeletonGroupState();
  }
}

final class _AzmoonSazSkeletonGroupState extends State<AzmoonSazSkeletonGroup>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat();
  }

  @override
  void didUpdateWidget(covariant AzmoonSazSkeletonGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _AzmoonSazSkeletonAnimationScope(
      animation: _controller,
      child: widget.child,
    );
  }
}

final class _AzmoonSazSkeletonAnimationScope extends InheritedWidget {
  const _AzmoonSazSkeletonAnimationScope({
    required this.animation,
    required super.child,
  });

  final Animation<double> animation;

  static Animation<double>? maybeOf(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_AzmoonSazSkeletonAnimationScope>();
    return scope?.animation;
  }

  @override
  bool updateShouldNotify(
    covariant _AzmoonSazSkeletonAnimationScope oldWidget,
  ) {
    return animation != oldWidget.animation;
  }
}

final class AzmoonSazSkeleton extends StatefulWidget {
  const AzmoonSazSkeleton({
    super.key,
    this.width,
    this.height = 14,
    this.radius = 6,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  State<AzmoonSazSkeleton> createState() {
    return _AzmoonSazSkeletonState();
  }
}

final class _AzmoonSazSkeletonState extends State<AzmoonSazSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final animation =
        _AzmoonSazSkeletonAnimationScope.maybeOf(context) ?? _controller;

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.radius),
        child: AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            final slidePercent = animation.value;

            return DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: <Color>[
                    theme.colors.cream2,
                    theme.colors.cream0,
                    theme.colors.cream2,
                  ],
                  stops: const <double>[0.25, 0.5, 0.75],
                  tileMode: TileMode.repeated,
                  transform: _SlidingGradientTransform(
                    slidePercent: slidePercent,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

final class _SlidingGradientTransform extends GradientTransform {
  const _SlidingGradientTransform({required this.slidePercent});

  final double slidePercent;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * slidePercent, 0, 0);
  }
}
