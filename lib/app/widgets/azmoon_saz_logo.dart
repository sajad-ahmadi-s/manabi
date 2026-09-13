import 'package:flutter/material.dart';

/// Paired ribbons form an S, drawing from the central tips outward.
final class AzmoonSazLogo extends StatefulWidget {
  const AzmoonSazLogo({super.key, this.size = 112});

  final double size;

  @override
  State<AzmoonSazLogo> createState() => _AzmoonSazLogoState();
}

final class _AzmoonSazLogoState extends State<AzmoonSazLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final progress = reduceMotion
        ? const AlwaysStoppedAnimation<double>(1)
        : _controller;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primary,
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(
        dimension: widget.size,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _AzmoonSazLogoPainter(
              progress: progress,
            color: colors.onPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

final class _AzmoonSazLogoPainter extends CustomPainter {
  _AzmoonSazLogoPainter({required this.progress, required this.color})
    : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  // Geometry uses a 200-unit view box. Each half has an outer and inner
  // ribbon with separate central tips; no path crosses the central gap.
  static final _paths = [
    Path()
      ..moveTo(83, 112)
      ..cubicTo(16, 112, 14, 28, 74, 28)
      ..lineTo(180, 28),
    Path()
      ..moveTo(83, 87)
      ..cubicTo(49, 87, 52, 53, 75, 53)
      ..lineTo(153, 53),
    Path()
      ..moveTo(117, 88)
      ..cubicTo(184, 88, 186, 172, 126, 172)
      ..lineTo(20, 172),
    Path()
      ..moveTo(117, 113)
      ..cubicTo(151, 113, 148, 147, 125, 147)
      ..lineTo(47, 147),
  ];
  static final _metrics = [
    for (final path in _paths) path.computeMetrics().single,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final eased = Curves.easeOutCubic.transform(progress.value.clamp(0, 1));
    canvas
      ..save()
      ..translate(size.width / 12, size.height / 12)
      ..scale(size.width / 240, size.height / 240);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.butt
      ..strokeJoin = StrokeJoin.round;
    for (var index = 0; index < _metrics.length; index++) {
      final metric = _metrics[index];
      final upper = index < 2;
      // Fade the central tips into the circle; the terminal stays solid.
      paint.shader = LinearGradient(
        begin: upper ? Alignment.bottomCenter : Alignment.topCenter,
        end: upper ? Alignment.topCenter : Alignment.bottomCenter,
        colors: [color.withValues(alpha: 0), color, color],
        stops: const [0, 0.42, 1],
      ).createShader(_paths[index].getBounds());
      final visible = metric.extractPath(0, metric.length * eased);
      canvas.drawPath(visible, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_AzmoonSazLogoPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
