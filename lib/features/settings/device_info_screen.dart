import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme/app_colors.dart';
import '../../core/constants/device_specs.dart';
import '../../services/bluetooth/bluetooth_state_notifier.dart';
import '../../widgets/animated_gradient_backdrop.dart';
import '../../widgets/glass_surface.dart';
import '../../widgets/glowing_button.dart';

/// Screen 14: Device Information
class DeviceInfoScreen extends ConsumerWidget {
  const DeviceInfoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bt = ref.watch(bluetoothStateProvider);
    final targetAddr = bt.connectedDevice?.address ?? bt.selectedDevice?.address;

    return Scaffold(
      appBar: AppBar(title: const Text('DEVICE & PROTOCOL INFO')),
      body: AnimatedGradientBackdrop(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const GlassSurface(
                  glowColor: AppColors.electricCyan,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TARGET HARDWARE PROFILE',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                          color: AppColors.electricCyan,
                        ),
                      ),
                      SizedBox(height: 12),
                      _InfoRow('Device Name', DeviceSpecs.targetDeviceName),
                      _InfoRow('Model', DeviceSpecs.targetModel),
                      _InfoRow('Operating System', DeviceSpecs.targetOs),
                      _InfoRow('Firmware Build', DeviceSpecs.targetBuild),
                      _InfoRow('Stock Remote', DeviceSpecs.stockRemoteName),
                      _InfoRow(
                          'Remote Firmware', DeviceSpecs.stockRemoteFirmware),
                      _InfoRow('Transport', DeviceSpecs.transportMode),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GlassSurface(
                  glowColor: AppColors.ultraviolet,
                  borderColor: AppColors.ultraviolet.withValues(alpha: 0.45),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'LOCAL BLUETOOTH ENGINE',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                          color: AppColors.ultraviolet,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _InfoRow('Platform', bt.adapterStatus.platform.toUpperCase()),
                      _InfoRow('Radio Enabled',
                          bt.adapterStatus.bluetoothEnabled ? 'YES' : 'NO'),
                      _InfoRow('HID Peripheral Supported',
                          bt.adapterStatus.hidProfileSupported ? 'YES (API 28+)' : 'NO'),
                      _InfoRow('HID SDP Registered',
                          bt.hidAppRegistered ? 'REGISTERED' : 'INACTIVE'),
                      _InfoRow('Active Device',
                          bt.connectedDevice?.name ?? 'None'),
                      _InfoRow('Device Address',
                          bt.connectedDevice?.address ?? 'Not Connected'),
                    ],
                  ),
                ),
                if (bt.adapterStatus.iosLimitationReason != null) ...[
                  const SizedBox(height: 16),
                  GlassSurface(
                    borderColor: AppColors.amberWarning.withValues(alpha: 0.55),
                    child: Text(
                      bt.adapterStatus.iosLimitationReason!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textPrimary,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
                if (targetAddr != null) ...[
                  const SizedBox(height: 16),
                  GlowingButton(
                    glowColor: AppColors.emerald,
                    height: 50,
                    onPressed: bt.isInspectingGatt
                        ? null
                        : () => ref
                            .read(bluetoothStateProvider.notifier)
                            .inspectGatt(targetAddr),
                    child: Text(
                      bt.isInspectingGatt
                          ? 'INSPECTING GATT SERVICES...'
                          : 'RUN LIVE GATT TABLE INSPECTION',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 12.5, color: AppColors.textSecondary)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
