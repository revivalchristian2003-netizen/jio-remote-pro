import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme/app_colors.dart';
import '../../models/app_shortcut.dart';
import '../../services/bluetooth/bluetooth_state_notifier.dart';
import '../../widgets/animated_gradient_backdrop.dart';
import '../../widgets/connection_status_pill.dart';
import '../../widgets/glass_surface.dart';
import '../../widgets/remote_bottom_nav.dart';

/// Screen 13: App Shortcuts
class AppShortcutsScreen extends ConsumerWidget {
  const AppShortcutsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bt = ref.watch(bluetoothStateProvider);
    final notifier = ref.read(bluetoothStateProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('APP SHORTCUTS')),
      body: AnimatedGradientBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              ConnectionStatusBanner(
                state: bt.connectionState,
                deviceName: bt.connectedDevice?.name,
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: GlassSurface(
                  padding: const EdgeInsets.all(12),
                  borderColor: AppColors.ultraviolet.withValues(alpha: 0.4),
                  child: const Text(
                    'Only standard HID-verified system shortcuts execute directly. OTT vendor app keys (JioCinema, Hotstar, Netflix) are marked unverified until their JioOS 2.0 HID scancodes are confirmed on hardware.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 14),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.18,
                  ),
                  itemCount: AppShortcutItem.defaults.length,
                  itemBuilder: (context, index) {
                    final item = AppShortcutItem.defaults[index];
                    return GestureDetector(
                      onTap: () {
                        if (item.fallbackHidCommand != null) {
                          notifier.sendCommand(item.fallbackHidCommand!);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: AppColors.surfaceElevated,
                              content: Text(
                                '${item.title}: Proprietary scancode requires hardware verification on JMSD200A. Use Home or STB Voice Search instead.',
                              ),
                            ),
                          );
                        }
                      },
                      child: GlassSurface(
                        glowColor: item.accentColor,
                        borderColor: item.accentColor.withValues(alpha: 0.45),
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Icon(item.icon,
                                    color: item.accentColor, size: 28),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(6),
                                    color: (item.requiresStbVerification
                                            ? AppColors.amberWarning
                                            : AppColors.emerald)
                                        .withValues(alpha: 0.2),
                                  ),
                                  child: Text(
                                    item.requiresStbVerification
                                        ? 'UNVERIFIED'
                                        : 'HID READY',
                                    style: TextStyle(
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w800,
                                      color: item.requiresStbVerification
                                          ? AppColors.amberWarning
                                          : AppColors.emerald,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  item.subtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 10.5,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const RemoteBottomDock(currentRoute: '/shortcuts'),
            ],
          ),
        ),
      ),
    );
  }
}
