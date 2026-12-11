import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/app_colors.dart';
import '../../services/bluetooth/bluetooth_state_notifier.dart';
import '../../widgets/animated_gradient_backdrop.dart';
import '../../widgets/glass_surface.dart';
import '../../widgets/glowing_button.dart';

/// Screen 16: Connection Failure
class ConnectionFailureScreen extends ConsumerWidget {
  const ConnectionFailureScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bt = ref.watch(bluetoothStateProvider);
    final reason = bt.lastErrorMessage ??
        'The Bluetooth HID connection did not complete. Ensure the JMSD200A STB is awake and accepts accessory pairing.';

    return Scaffold(
      appBar: AppBar(title: const Text('CONNECTION FAILED')),
      body: AnimatedGradientBackdrop(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.crimsonError.withValues(alpha: 0.18),
                    border: Border.all(color: AppColors.crimsonError, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.crimsonError.withValues(alpha: 0.35),
                        blurRadius: 28,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.bluetooth_disabled_rounded,
                    size: 46,
                    color: AppColors.crimsonError,
                  ),
                ),
                const SizedBox(height: 24),
                GlassSurface(
                  glowColor: AppColors.crimsonError,
                  borderColor: AppColors.crimsonError.withValues(alpha: 0.5),
                  child: Column(
                    children: [
                      const Text(
                        'Unable to Establish Bluetooth Link',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        reason,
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
                const SizedBox(height: 24),
                GlowingButton(
                  glowColor: AppColors.electricCyan,
                  height: 54,
                  onPressed: () {
                    final target = bt.selectedDevice;
                    if (target != null) {
                      ref
                          .read(bluetoothStateProvider.notifier)
                          .pairAndConnect(target);
                      context.go('/connecting');
                    } else {
                      context.go('/discovery');
                    }
                  },
                  child: const Text(
                    'RETRY CONNECTION',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.3,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                GlowingButton(
                  glowColor: AppColors.ultraviolet,
                  height: 50,
                  onPressed: () => context.push('/help'),
                  child: const Text(
                    'TROUBLESHOOTING GUIDE',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => context.go('/discovery'),
                  child: const Text(
                    'Back to Device Discovery',
                    style: TextStyle(color: AppColors.textSecondary),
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
