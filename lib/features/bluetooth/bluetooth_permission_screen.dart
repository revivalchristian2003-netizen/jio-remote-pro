import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/app_colors.dart';
import '../../services/bluetooth/bluetooth_state_notifier.dart';
import '../../services/permissions/permission_service.dart';
import '../../widgets/animated_gradient_backdrop.dart';
import '../../widgets/glass_surface.dart';
import '../../widgets/glowing_button.dart';

/// Screen 03: Bluetooth Permission
class BluetoothPermissionScreen extends ConsumerStatefulWidget {
  const BluetoothPermissionScreen({super.key});

  @override
  ConsumerState<BluetoothPermissionScreen> createState() =>
      _BluetoothPermissionScreenState();
}

class _BluetoothPermissionScreenState
    extends ConsumerState<BluetoothPermissionScreen> {
  PermissionCheckResult? _result;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    setState(() => _checking = true);
    try {
      final res =
          await ref.read(permissionServiceProvider).checkBluetoothPermissions();
      if (!mounted) return;
      setState(() {
        _result = res;
        _checking = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _checking = false);
    }
  }

  Future<void> _request() async {
    setState(() => _checking = true);
    final res =
        await ref.read(permissionServiceProvider).requestBluetoothPermissions();
    await ref.read(bluetoothStateProvider.notifier).refreshStatus();
    if (!mounted) return;
    setState(() {
      _result = res;
      _checking = false;
    });
    if (res.allGranted) {
      context.go('/discovery');
    }
  }

  @override
  Widget build(BuildContext context) {
    final btState = ref.watch(bluetoothStateProvider);
    final breakdown = _result?.breakdown ?? const {};
    final allGranted = _result?.allGranted ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('BLUETOOTH ACCESS'),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline_rounded),
            onPressed: () => context.push('/help'),
          ),
        ],
      ),
      body: AnimatedGradientBackdrop(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GlassSurface(
                  glowColor: AppColors.electricCyan,
                  child: Column(
                    children: [
                      const Icon(
                        Icons.security_rounded,
                        size: 52,
                        color: AppColors.electricCyan,
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Direct Radio Permissions',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'JIO REMOTE PRO communicates strictly over Bluetooth without Wi-Fi or location tracking. Grant Bluetooth Scan, Connect, and Advertise permissions to discover and control your JMSD200A.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (btState.isIosPlatform)
                  GlassSurface(
                    glowColor: AppColors.amberWarning,
                    borderColor: AppColors.amberWarning.withValues(alpha: 0.5),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline_rounded,
                            color: AppColors.amberWarning),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'iOS CoreBluetooth Notice: Apple restricts iPhones from emulating a Bluetooth HID remote peripheral (0x1812). You can still scan and inspect JMSD200A GATT services on iOS.',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textPrimary,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (btState.isIosPlatform) const SizedBox(height: 16),
                GlassSurface(
                  borderColor: AppColors.ultraviolet.withValues(alpha: 0.35),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PERMISSION STATUS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (breakdown.isEmpty)
                        const Text(
                          'Tap Grant Permissions below to verify system Bluetooth access.',
                          style: TextStyle(color: AppColors.textSecondary),
                        )
                      else
                        ...breakdown.entries.map(
                          (e) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  e.key,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                                Icon(
                                  e.value
                                      ? Icons.check_circle_rounded
                                      : Icons.radio_button_unchecked_rounded,
                                  color: e.value
                                      ? AppColors.emerald
                                      : AppColors.vibrantOrange,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                GlowingButton(
                  glowColor: allGranted
                      ? AppColors.emerald
                      : AppColors.electricCyan,
                  height: 56,
                  onPressed: _checking
                      ? null
                      : (allGranted
                          ? () => context.go('/discovery')
                          : _request),
                  child: Text(
                    _checking
                        ? 'CHECKING...'
                        : (allGranted
                            ? 'OPEN DEVICE SCANNER'
                            : 'GRANT BLUETOOTH PERMISSIONS'),
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.3,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (_result?.permanentlyDenied ?? false)
                  TextButton.icon(
                    onPressed: () => ref
                        .read(permissionServiceProvider)
                        .openSystemSettings(),
                    icon: const Icon(Icons.settings_rounded,
                        color: AppColors.vibrantOrange),
                    label: const Text(
                      'Open System App Settings',
                      style: TextStyle(color: AppColors.vibrantOrange),
                    ),
                  ),
                TextButton(
                  onPressed: () => context.go('/discovery'),
                  child: const Text(
                    'Continue to Discovery',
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
