import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../app/theme/app_colors.dart';

class RadarPulseRings extends StatefulWidget {
  final double size;
  final Color color;
  final bool active;
  final Widget centerChild;

  const RadarPulseRings({
    super.key,
    this.size = 200,
    this.color = AppColors.electricCyan,
    this.active = true,
    required this.centerChild,
  });

  @override
  State<RadarPulseRings> createState() => _RadarPulseRingsState();
}

class _RadarPulseRingsState extends State<RadarPulseRings>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    if (widget.active) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant RadarPulseRings oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.active && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return CustomPaint(
                size: Size(widget.size, widget.size),
                painter: _RadarRingsPainter(
                  progress: _controller.value,
                  color: widget.color,
                  active: widget.active,
                ),
              );
            },
          ),
          widget.centerChild,
        ],
      ),
    );
  }
}

class _RadarRingsPainter extends CustomPainter {
  final double progress;
  final Color color;
  final bool active;

  _RadarRingsPainter({
    required this.progress,
    required this.color,
    required this.active,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.width / 2;

    for (int i = 0; i < 3; i++) {
      final t = active ? (progress + i / 3.0) % 1.0 : (0.35 + i * 0.22);
      final r = maxR * (0.28 + 0.70 * t);
      final alpha = active ? (1.0 - t) * 0.55 : 0.22;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = color.withValues(alpha: alpha);
      canvas.drawCircle(center, r, paint);
    }

    if (active) {
      final sweepPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          transform: GradientRotation(progress * 2 * math.pi),
          colors: [
            Colors.transparent,
            color.withValues(alpha: 0.2),
            AppColors.neonMagenta.withValues(alpha: 0.85),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: maxR * 0.72));
      canvas.drawCircle(center, maxR * 0.72, sweepPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RadarRingsPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.active != active;
  }
}
