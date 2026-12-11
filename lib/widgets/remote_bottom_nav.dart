import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../app/theme/app_colors.dart';

class RemoteBottomDock extends StatelessWidget {
  final String currentRoute;

  const RemoteBottomDock({super.key, required this.currentRoute});

  @override
  Widget build(BuildContext context) {
    final items = [
      (route: '/remote', icon: Icons.settings_remote_rounded, label: 'Remote'),
      (route: '/touchpad', icon: Icons.touch_app_rounded, label: 'Touch'),
      (route: '/voice', icon: Icons.graphic_eq_rounded, label: 'Voice'),
      (route: '/keypad', icon: Icons.dialpad_rounded, label: '123'),
      (route: '/media', icon: Icons.play_circle_outline_rounded, label: 'Media'),
      (route: '/shortcuts', icon: Icons.apps_rounded, label: 'Apps'),
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: AppColors.surfaceGlass.withValues(alpha: 0.88),
        border: Border.all(
          color: AppColors.electricCyan.withValues(alpha: 0.28),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: items.map((item) {
          final active = currentRoute == item.route;
          return Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                if (!active) {
                  context.go(item.route);
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: active ? AppColors.cyanVioletGradient : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      item.icon,
                      size: 20,
                      color: active
                          ? AppColors.midnightBlack
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                        color: active
                            ? AppColors.midnightBlack
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
