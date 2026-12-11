import 'package:material_ui/material_ui.dart';
import '../../app/theme/app_colors.dart';
import '../../core/constants/device_specs.dart';
import '../../widgets/animated_gradient_backdrop.dart';
import '../../widgets/glass_surface.dart';

/// Screen 18: Help & Troubleshooting
class HelpTroubleshootingScreen extends StatelessWidget {
  const HelpTroubleshootingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const items = [
      (
        title: '1. Preparing the JioFiber ${DeviceSpecs.targetModel} STB',
        body:
            'On your TV running ${DeviceSpecs.targetOs}, navigate to Settings → Remotes & Accessories → Add accessory. Keep this screen open while scanning from your Android phone.',
        accent: AppColors.electricCyan,
      ),
      (
        title: '2. How Direct Bluetooth HID Works (Android)',
        body:
            'JIO REMOTE PRO uses Android\'s native BluetoothHidDevice API (Android 9+). Your phone registers as a standard Consumer + Keyboard + Mouse HID remote over direct Bluetooth—zero Wi-Fi, router, or internet required.',
        accent: AppColors.emerald,
      ),
      (
        title: '3. Why iPhone (iOS) Has a Native Limitation',
        body:
            'Apple iOS blocks third-party apps from advertising or emulating the Bluetooth SIG HID service (UUID 0x1812) via CoreBluetooth. On iOS, the app legitimately scans BLE peripherals and inspects GATT tables, while direct HID remote control requires an Android device or an external BLE HID bridge.',
        accent: AppColors.amberWarning,
      ),
      (
        title: '4. Connection Times Out or Commands Do Not Respond',
        body:
            'Unpair any stale "JIO REMOTE PRO" entry in the STB\'s Remotes & Accessories list, toggle Bluetooth off/on on the phone, and pair again cleanly.',
        accent: AppColors.neonMagenta,
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('HELP & TROUBLESHOOTING')),
      body: AnimatedGradientBackdrop(
        child: SafeArea(
          child: ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (context, idx) {
              final item = items[idx];
              return GlassSurface(
                borderColor: item.accent.withValues(alpha: 0.45),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: TextStyle(
                        color: item.accent,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.body,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
