import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/constants/device_specs.dart';
import '../../models/bluetooth_device_info.dart';
import '../../services/bluetooth/bluetooth_state_notifier.dart';
import '../../widgets/animated_gradient_backdrop.dart';
import '../../widgets/connection_status_pill.dart';
import '../../widgets/glass_surface.dart';
import '../../widgets/glowing_button.dart';
import '../../widgets/radar_pulse_rings.dart';

/// Screen 04: Bluetooth Discovery
class BluetoothDiscoveryScreen extends ConsumerWidget {
  const BluetoothDiscoveryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bt = ref.watch(bluetoothStateProvider);
    final notifier = ref.read(bluetoothStateProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('DISCOVER JMSD200A'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_remote_rounded),
            tooltip: 'Remote Console',
            onPressed: () => context.go('/remote'),
          ),
          IconButton(
            icon: const Icon(Icons.help_outline_rounded),
            onPressed: () => context.push('/help'),
          ),
        ],
      ),
      body: AnimatedGradientBackdrop(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
            child: Column(
              children: [
                ConnectionStatusBanner(
                  state: bt.connectionState,
                  deviceName: bt.connectedDevice?.name,
                ),
                const SizedBox(height: 16),
                RadarPulseRings(
                  size: 148,
                  active: bt.isScanning,
                  color: bt.isScanning
                      ? AppColors.electricCyan
                      : AppColors.ultraviolet,
                  centerChild: GlowingButton(
                    isCircular: true,
                    width: 74,
                    height: 74,
                    glowColor: bt.isScanning
                        ? AppColors.neonMagenta
                        : AppColors.electricCyan,
                    onPressed: () {
                      if (bt.isScanning) {
                        notifier.stopScan();
                      } else {
                        notifier.startScan();
                      }
                    },
                    child: Icon(
                      bt.isScanning
                          ? Icons.stop_rounded
                          : Icons.bluetooth_searching_rounded,
                      size: 32,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  bt.isScanning
                      ? 'Scanning nearby Classic & BLE Bluetooth devices...'
                      : 'Tap radar to scan for ${DeviceSpecs.targetDeviceName} (${DeviceSpecs.targetModel})',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (bt.lastErrorMessage != null) ...[
                  const SizedBox(height: 10),
                  GlassSurface(
                    borderColor: AppColors.crimsonError.withValues(alpha: 0.6),
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline_rounded,
                            color: AppColors.crimsonError, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            bt.lastErrorMessage!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Expanded(
                  child: bt.discoveredDevices.isEmpty
                      ? GlassSurface(
                          borderColor:
                              AppColors.ultraviolet.withValues(alpha: 0.3),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.tv_rounded,
                                  size: 44,
                                  color: AppColors.textSecondary
                                      .withValues(alpha: 0.7),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'No Bluetooth Devices Found Yet',
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Ensure Bluetooth is enabled on your phone and open Settings → Remotes & Accessories on your JMSD200A STB.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          itemCount: bt.discoveredDevices.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final device = bt.discoveredDevices[index];
                            return _DiscoveredDeviceCard(
                              device: device,
                              onTap: () {
                                notifier.selectDevice(device);
                                context.push('/pairing');
                              },
                            );
                          },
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

class _DiscoveredDeviceCard extends StatelessWidget {
  final BluetoothDeviceInfo device;
  final VoidCallback onTap;

  const _DiscoveredDeviceCard({
    required this.device,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent =
        device.isLikelyJioStb ? AppColors.emerald : AppColors.electricCyan;
    return GestureDetector(
      onTap: onTap,
      child: GlassSurface(
        glowColor: device.isLikelyJioStb ? AppColors.emerald : null,
        borderColor: accent.withValues(alpha: 0.48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: 0.16),
                border: Border.all(color: accent.withValues(alpha: 0.6)),
              ),
              child: Icon(
                device.isLikelyJioStb
                    ? Icons.tv_rounded
                    : Icons.bluetooth_rounded,
                color: accent,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          device.name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      if (device.isLikelyJioStb) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            color: AppColors.emerald.withValues(alpha: 0.2),
                          ),
                          child: const Text(
                            'JIO STB MATCH',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: AppColors.emerald,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${device.address} · ${device.transport} · ${device.rssi} dBm · ${device.isBonded ? "Paired" : "Not Paired"}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.electricCyan,
            ),
          ],
        ),
      ),
    );
  }
}
