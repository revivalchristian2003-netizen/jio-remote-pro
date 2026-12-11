import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/app_colors.dart';
import '../../services/bluetooth/bluetooth_state_notifier.dart';
import '../../widgets/animated_gradient_backdrop.dart';
import '../../widgets/glass_surface.dart';
import '../../widgets/glowing_button.dart';

/// Screen 15: Settings
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final settingsNotifier = ref.read(appSettingsProvider.notifier);
    final bt = ref.watch(bluetoothStateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('SETTINGS')),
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
                      SwitchListTile(
                        title: const Text('Tactile Haptic Feedback',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: const Text(
                            'Vibrate softly on remote button & D-pad taps',
                            style: TextStyle(fontSize: 12)),
                        value: settings.hapticsEnabled,
                        activeThumbColor: AppColors.electricCyan,
                        onChanged: settingsNotifier.setHapticsEnabled,
                      ),
                      const Divider(color: Colors.white12),
                      SwitchListTile(
                        title: const Text('Auto Reconnect Prompt',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: const Text(
                            'Offer quick reconnection to last paired JMSD200A',
                            style: TextStyle(fontSize: 12)),
                        value: settings.autoReconnectEnabled,
                        activeThumbColor: AppColors.ultraviolet,
                        onChanged: settingsNotifier.setAutoReconnectEnabled,
                      ),
                      const Divider(color: Colors.white12),
                      SwitchListTile(
                        title: const Text('HID Mouse Pointer Mode',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: const Text(
                            'Use Touchpad as relative mouse cursor instead of D-pad swipe',
                            style: TextStyle(fontSize: 12)),
                        value: settings.touchpadMouseMode,
                        activeThumbColor: AppColors.neonMagenta,
                        onChanged: settingsNotifier.setTouchpadMouseMode,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GlowingButton(
                  glowColor: AppColors.electricCyan,
                  height: 52,
                  onPressed: () => context.push('/discovery'),
                  child: const Text('BLUETOOTH DEVICE SCANNER',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                ),
                const SizedBox(height: 10),
                GlowingButton(
                  glowColor: AppColors.vibrantOrange,
                  height: 52,
                  onPressed: () => context.push('/reconnecting'),
                  child: const Text('RECONNECT SAVED STB',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                ),
                const SizedBox(height: 10),
                GlowingButton(
                  glowColor: AppColors.ultraviolet,
                  height: 52,
                  onPressed: () => context.push('/device-info'),
                  child: const Text('DEVICE & GATT DIAGNOSTICS',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                ),
                const SizedBox(height: 10),
                GlowingButton(
                  glowColor: AppColors.emerald,
                  height: 52,
                  onPressed: () => context.push('/help'),
                  child: const Text('HELP & TROUBLESHOOTING',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                ),
                if (bt.isConnected) ...[
                  const SizedBox(height: 16),
                  GlowingButton(
                    glowColor: AppColors.crimsonError,
                    height: 52,
                    onPressed: () =>
                        ref.read(bluetoothStateProvider.notifier).disconnect(),
                    child: const Text(
                      'DISCONNECT BLUETOOTH',
                      style: TextStyle(
                        color: AppColors.crimsonError,
                        fontWeight: FontWeight.w800,
                      ),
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

