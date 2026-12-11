import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../app/theme/app_colors.dart';

class AnimatedGradientBackdrop extends StatefulWidget {
  final Widget child;
  final bool showParticles;

  const AnimatedGradientBackdrop({
    super.key,
    required this.child,
    this.showParticles = true,
  });

  @override
  State<AnimatedGradientBackdrop> createState() =>
      _AnimatedGradientBackdropState();
}

class _AnimatedGradientBackdropState extends State<AnimatedGradientBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: const BoxDecoration(gradient: AppColors.backdropGradient),
        ),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _AmbientOrbsPainter(
                progress: _controller.value,
                showParticles: widget.showParticles,
              ),
              isComplex: true,
              willChange: true,
            );
          },
        ),
        widget.child,
      ],
    );
  }
}

class _AmbientOrbsPainter extends CustomPainter {
  final double progress;
  final bool showParticles;

  _AmbientOrbsPainter({
    required this.progress,
    required this.showParticles,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final angle = progress * 2 * math.pi;

    // Cyan bloom top-left drifting
    _drawBloom(
      canvas,
      Offset(
        size.width * (0.2 + 0.1 * math.cos(angle)),
        size.height * (0.16 + 0.06 * math.sin(angle)),
      ),
      size.width * 0.65,
      AppColors.electricCyan.withValues(alpha: 0.13),
    );

    // Ultraviolet bloom middle-right
    _drawBloom(
      canvas,
      Offset(
        size.width * (0.85 - 0.12 * math.sin(angle)),
        size.height * (0.48 + 0.08 * math.cos(angle)),
      ),
      size.width * 0.72,
      AppColors.ultraviolet.withValues(alpha: 0.16),
    );

    // Neon magenta bloom bottom-left
    _drawBloom(
      canvas,
      Offset(
        size.width * (0.25 + 0.1 * math.sin(angle * 0.7)),
        size.height * (0.84 - 0.05 * math.cos(angle)),
      ),
      size.width * 0.60,
      AppColors.neonMagenta.withValues(alpha: 0.12),
    );

    if (showParticles) {
      final paint = Paint()..style = PaintingStyle.fill;
      for (int i = 0; i < 22; i++) {
        final seed = i * 1.6180339;
        final xNorm = ((seed * 0.37) % 1.0);
        final yBase = ((seed * 0.71) % 1.0);
        final yNorm = (yBase - progress * (0.2 + (i % 3) * 0.08)) % 1.0;
        final pos = Offset(
          xNorm * size.width + math.sin(angle + seed) * 10,
          (yNorm < 0 ? yNorm + 1.0 : yNorm) * size.height,
        );
        final radius = 1.1 + (i % 3) * 0.75;
        final color = i % 3 == 0
            ? AppColors.electricCyan
            : (i % 3 == 1 ? AppColors.neonMagenta : AppColors.ultraviolet);
        final pulse = 0.22 + 0.28 * (0.5 + 0.5 * math.sin(angle * 2 + seed));
        paint.color = color.withValues(alpha: pulse);
        canvas.drawCircle(pos, radius, paint);
      }
    }
  }

  void _drawBloom(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withValues(alpha: 0.0)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _AmbientOrbsPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.showParticles != showParticles;
  }
}
