import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/app_colors.dart';
import '../../models/connection_state.dart';
import '../../services/bluetooth/bluetooth_state_notifier.dart';
import '../../widgets/animated_gradient_backdrop.dart';
import '../../widgets/glass_surface.dart';
import '../../widgets/glowing_button.dart';
import '../../widgets/radar_pulse_rings.dart';

/// Screen 06: Connection Progress
class ConnectionProgressScreen extends ConsumerWidget {
  const ConnectionProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<BluetoothControllerState>(bluetoothStateProvider, (prev, next) {
      if (!context.mounted) return;
      if (next.isConnected) {
        context.go('/connected');
      } else if (next.connectionState == BtConnectionState.failed) {
        context.go('/connection-failure');
      }
    });

    final bt = ref.watch(bluetoothStateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('ESTABLISHING LINK')),
      body: AnimatedGradientBackdrop(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                RadarPulseRings(
                  size: 210,
                  color: AppColors.electricCyan,
                  centerChild: Container(
                    width: 86,
                    height: 86,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.cyanVioletGradient,
                    ),
                    child: const Icon(
                      Icons.bluetooth_audio_rounded,
                      size: 40,
                      color: AppColors.midnightBlack,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                GlassSurface(
                  glowColor: AppColors.electricCyan,
                  child: Column(
                    children: [
                      Text(
                        bt.connectionState.displayLabel,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                          color: AppColors.electricCyan,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Target: ${bt.selectedDevice?.name ?? "Bluetooth Device"}\nWaiting for real OS Bluetooth HID handshake confirmation...',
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
                  glowColor: AppColors.crimsonError,
                  height: 50,
                  onPressed: () {
                    ref.read(bluetoothStateProvider.notifier).disconnect();
                    context.go('/discovery');
                  },
                  child: const Text(
                    'CANCEL',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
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
