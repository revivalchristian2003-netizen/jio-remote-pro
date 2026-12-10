import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

class CircularDpad extends StatefulWidget {
  final VoidCallback onUp;
  final VoidCallback onDown;
  final VoidCallback onLeft;
  final VoidCallback onRight;
  final VoidCallback onOk;
  final double size;

  const CircularDpad({
    super.key,
    required this.onUp,
    required this.onDown,
    required this.onLeft,
    required this.onRight,
    required this.onOk,
    this.size = 246,
  });

  @override
  State<CircularDpad> createState() => _CircularDpadState();
}

class _CircularDpadState extends State<CircularDpad> {
  String? _activeDir;
  bool _okPressed = false;

  void _triggerDir(String dir, VoidCallback cb) {
    setState(() => _activeDir = dir);
    cb();
    Future.delayed(const Duration(milliseconds: 140), () {
      if (mounted && _activeDir == dir) {
        setState(() => _activeDir = null);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return SizedBox(
      width: s,
      height: s,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer neon prism ring
          Container(
            width: s,
            height: s,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: SweepGradient(
                colors: [
                  AppColors.electricCyan.withValues(alpha: 0.75),
                  AppColors.ultraviolet.withValues(alpha: 0.85),
                  AppColors.neonMagenta.withValues(alpha: 0.75),
                  AppColors.royalBlue.withValues(alpha: 0.75),
                  AppColors.electricCyan.withValues(alpha: 0.75),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.electricCyan.withValues(alpha: 0.25),
                  blurRadius: 28,
                  spreadRadius: -2,
                ),
                BoxShadow(
                  color: AppColors.ultraviolet.withValues(alpha: 0.25),
                  blurRadius: 34,
                  spreadRadius: -4,
                ),
              ],
            ),
          ),
          // Inner recessed dark metallic disc
          Container(
            width: s - 4,
            height: s - 4,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                colors: [
                  Color(0xFF1A2552),
                  Color(0xFF0C1230),
                  Color(0xFF060919),
                ],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.08),
                width: 1,
              ),
            ),
          ),
          // Directional quadrants
          Positioned(
            top: 14,
            child: _DirPadButton(
              icon: Icons.keyboard_arrow_up_rounded,
              active: _activeDir == 'up',
              color: AppColors.electricCyan,
              onTap: () => _triggerDir('up', widget.onUp),
            ),
          ),
          Positioned(
            bottom: 14,
            child: _DirPadButton(
              icon: Icons.keyboard_arrow_down_rounded,
              active: _activeDir == 'down',
              color: AppColors.neonMagenta,
              onTap: () => _triggerDir('down', widget.onDown),
            ),
          ),
          Positioned(
            left: 14,
            child: _DirPadButton(
              icon: Icons.keyboard_arrow_left_rounded,
              active: _activeDir == 'left',
              color: AppColors.ultraviolet,
              onTap: () => _triggerDir('left', widget.onLeft),
            ),
          ),
          Positioned(
            right: 14,
            child: _DirPadButton(
              icon: Icons.keyboard_arrow_right_rounded,
              active: _activeDir == 'right',
              color: AppColors.emerald,
              onTap: () => _triggerDir('right', widget.onRight),
            ),
          ),
          // Central OK Medallion
          GestureDetector(
            onTapDown: (_) => setState(() => _okPressed = true),
            onTapUp: (_) {
              setState(() => _okPressed = false);
              widget.onOk();
            },
            onTapCancel: () => setState(() => _okPressed = false),
            child: AnimatedScale(
              scale: _okPressed ? 0.91 : 1.0,
              duration: const Duration(milliseconds: 100),
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: _okPressed
                      ? AppColors.magentaOrangeGradient
                      : AppColors.primaryPrismGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.electricCyan
                          .withValues(alpha: _okPressed ? 0.7 : 0.4),
                      blurRadius: _okPressed ? 26 : 18,
                    ),
                  ],
                ),
                child: Container(
                  margin: const EdgeInsets.all(2.5),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.deepNavy,
                  ),
                  child: const Center(
                    child: Text(
                      'OK',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.6,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DirPadButton extends StatelessWidget {
  final IconData icon;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  const _DirPadButton({
    required this.icon,
    required this.active,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active ? color.withValues(alpha: 0.25) : Colors.transparent,
          boxShadow: active
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.6),
                    blurRadius: 18,
                  ),
                ]
              : null,
        ),
        child: Icon(
          icon,
          size: 36,
          color: active ? color : AppColors.textPrimary.withValues(alpha: 0.88),
        ),
      ),
    );
  }
}
