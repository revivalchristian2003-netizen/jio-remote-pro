import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/constants/device_specs.dart';
import '../../services/bluetooth/bluetooth_state_notifier.dart';
import '../../widgets/animated_gradient_backdrop.dart';
import '../../widgets/glass_surface.dart';
import '../../widgets/glowing_button.dart';

/// Screen 05: Device Pairing
class DevicePairingScreen extends ConsumerWidget {
  const DevicePairingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bt = ref.watch(bluetoothStateProvider);
    final notifier = ref.read(bluetoothStateProvider.notifier);
    final device = bt.selectedDevice;

    return Scaffold(
      appBar: AppBar(title: const Text('DEVICE PAIRING')),
      body: AnimatedGradientBackdrop(
        child: SafeArea(
          child: device == null
              ? Center(
                  child: GlowingButton(
                    width: 240,
                    height: 52,
                    onPressed: () => context.go('/discovery'),
                    child: const Text('Select a Device First'),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      GlassSurface(
                        glowColor: AppColors.ultraviolet,
                        child: Column(
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppColors.cyanVioletGradient,
                              ),
                              child: const Icon(
                                Icons.tv_rounded,
                                size: 36,
                                color: AppColors.midnightBlack,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              device.name,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${device.address} · ${device.transport}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                color:
                                    AppColors.midnightBlack.withValues(alpha: 0.45),
                              ),
                              child: Text(
                                bt.isIosPlatform
                                    ? 'iOS CoreBluetooth Mode: Connecting inspects BLE GATT services. Apple iOS blocks third-party HID remote emulation (0x1812).'
                                    : 'Android Bluetooth HID Mode: Pairs this phone as a standard Remote Control peripheral for ${DeviceSpecs.targetModel}. Accept the pairing prompt on your TV screen if shown.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (bt.gattReport != null)
                        GlassSurface(
                          borderColor: AppColors.emerald.withValues(alpha: 0.45),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'GATT INSPECTION (${bt.gattReport!.serviceCount} SERVICES)',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.3,
                                  color: AppColors.emerald,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ...bt.gattReport!.services.map(
                                (svc) => Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Text(
                                    '• ${svc.label} (${svc.uuid})',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 20),
                      GlowingButton(
                        glowColor: AppColors.electricCyan,
                        height: 56,
                        onPressed: () {
                          notifier.pairAndConnect(device);
                          context.go('/connecting');
                        },
                        child: Text(
                          device.isBonded
                              ? 'CONNECT VIA BLUETOOTH HID'
                              : 'PAIR & CONNECT',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      GlowingButton(
                        glowColor: AppColors.ultraviolet,
                        height: 48,
                        onPressed: bt.isInspectingGatt
                            ? null
                            : () => notifier.inspectGatt(device.address),
                        child: Text(
                          bt.isInspectingGatt
                              ? 'INSPECTING GATT SERVICES...'
                              : 'INSPECT BLE GATT TABLE',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                            letterSpacing: 1.1,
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
