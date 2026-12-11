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

/// Screen 17: Reconnection
class ReconnectionScreen extends ConsumerWidget {
  const ReconnectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<BluetoothControllerState>(bluetoothStateProvider, (prev, next) {
      if (!context.mounted) return;
      if (next.isConnected) {
        context.go('/remote');
      } else if (next.connectionState == BtConnectionState.failed) {
        context.go('/connection-failure');
      }
    });

    final bt = ref.watch(bluetoothStateProvider);
    final settings = ref.watch(appSettingsProvider);
    final targetName =
        bt.selectedDevice?.name ?? settings.lastDeviceName ?? 'Last Paired STB';
    final targetAddress =
        bt.selectedDevice?.address ?? settings.lastDeviceAddress;

    return Scaffold(
      appBar: AppBar(title: const Text('RECONNECTING')),
      body: AnimatedGradientBackdrop(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                RadarPulseRings(
                  size: 190,
                  color: AppColors.vibrantOrange,
                  active: bt.connectionState == BtConnectionState.reconnecting,
                  centerChild: const Icon(
                    Icons.sync_rounded,
                    size: 46,
                    color: AppColors.vibrantOrange,
                  ),
                ),
                const SizedBox(height: 24),
                GlassSurface(
                  glowColor: AppColors.vibrantOrange,
                  borderColor: AppColors.vibrantOrange.withValues(alpha: 0.45),
                  child: Column(
                    children: [
                      Text(
                        targetName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        targetAddress == null
                            ? 'No previously paired JMSD200A device saved yet.'
                            : 'Saved Address: $targetAddress\nAttempt #${bt.reconnectAttempt}',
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
                  onPressed: targetAddress == null
                      ? () => context.go('/discovery')
                      : () => ref
                            .read(bluetoothStateProvider.notifier)
                            .reconnect(fallbackAddress: targetAddress),
                  child: Text(
                    targetAddress == null
                        ? 'SCAN FOR DEVICES'
                        : 'RECONNECT NOW',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.3,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => context.go('/discovery'),
                  child: const Text(
                    'Choose Another Device',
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
