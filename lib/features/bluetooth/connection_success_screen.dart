import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/app_colors.dart';
import '../../services/bluetooth/bluetooth_state_notifier.dart';
import '../../widgets/animated_gradient_backdrop.dart';
import '../../widgets/glass_surface.dart';
import '../../widgets/glowing_button.dart';

/// Screen 07: Connection Success
class ConnectionSuccessScreen extends ConsumerWidget {
  const ConnectionSuccessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bt = ref.watch(bluetoothStateProvider);
    final deviceName = bt.connectedDevice?.name ?? 'JMSD200A STB';

    return Scaffold(
      body: AnimatedGradientBackdrop(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.emeraldCyanGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.emerald.withValues(alpha: 0.45),
                        blurRadius: 34,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 56,
                    color: AppColors.midnightBlack,
                  ),
                ),
                const SizedBox(height: 28),
                GlassSurface(
                  glowColor: AppColors.emerald,
                  borderColor: AppColors.emerald.withValues(alpha: 0.55),
                  child: Column(
                    children: [
                      const Text(
                        'BLUETOOTH HID LINKED',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.6,
                          color: AppColors.emerald,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        deviceName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        bt.isIosPlatform
                            ? 'GATT link active. Inspect services in Device Info.'
                            : 'Hardware HID channel is active. Direct offline remote commands are ready.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                GlowingButton(
                  glowColor: AppColors.emerald,
                  height: 58,
                  onPressed: () => context.go('/remote'),
                  child: const Text(
                    'LAUNCH REMOTE DASHBOARD',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
