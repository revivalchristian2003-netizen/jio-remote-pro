import 'package:material_ui/material_ui.dart';
import '../app/theme/app_colors.dart';

class GlowingButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final Color glowColor;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final double? width;
  final double? height;
  final bool isCircular;

  const GlowingButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.glowColor = AppColors.electricCyan,
    this.borderRadius = 20,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
    this.width,
    this.height,
    this.isCircular = false,
  });

  @override
  State<GlowingButton> createState() => _GlowingButtonState();
}

class _GlowingButtonState extends State<GlowingButton>
    with SingleTickerProviderStateMixin {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (_isPressed == value) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final radius = widget.isCircular
        ? BorderRadius.circular(999)
        : BorderRadius.circular(widget.borderRadius);

    return GestureDetector(
      onTapDown: enabled ? (_) => _setPressed(true) : null,
      onTapUp: enabled
          ? (_) {
              _setPressed(false);
              widget.onPressed?.call();
            }
          : null,
      onTapCancel: () => _setPressed(false),
      child: AnimatedScale(
        scale: _isPressed ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: widget.width,
          height: widget.height,
          padding: widget.padding,
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: _isPressed
                  ? [
                      widget.glowColor.withValues(alpha: 0.42),
                      AppColors.surfaceElevated.withValues(alpha: 0.92),
                    ]
                  : [
                      AppColors.surfaceElevated.withValues(alpha: 0.84),
                      AppColors.surfaceGlass.withValues(alpha: 0.72),
                    ],
            ),
            border: Border.all(
              color: _isPressed
                  ? widget.glowColor
                  : widget.glowColor.withValues(alpha: enabled ? 0.48 : 0.18),
              width: _isPressed ? 1.8 : 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.glowColor
                    .withValues(alpha: _isPressed ? 0.55 : (enabled ? 0.22 : 0.05)),
                blurRadius: _isPressed ? 24 : 14,
                spreadRadius: _isPressed ? 1 : -2,
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.55),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Center(child: widget.child),
        ),
      ),
    );
  }
}
