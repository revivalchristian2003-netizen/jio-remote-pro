import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme/app_colors.dart';
import '../../models/remote_command.dart';
import '../../services/bluetooth/bluetooth_state_notifier.dart';
import '../../services/haptics/haptic_service.dart';
import '../../widgets/animated_gradient_backdrop.dart';
import '../../widgets/connection_status_pill.dart';
import '../../widgets/glass_surface.dart';
import '../../widgets/glowing_button.dart';
import '../../widgets/remote_bottom_nav.dart';

/// Screen 12: Media Control
class MediaControlScreen extends ConsumerWidget {
  const MediaControlScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bt = ref.watch(bluetoothStateProvider);
    final notifier = ref.read(bluetoothStateProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('MEDIA DECK')),
      body: AnimatedGradientBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              ConnectionStatusBanner(
                state: bt.connectionState,
                deviceName: bt.connectedDevice?.name,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GlassSurface(
                        glowColor: AppColors.neonMagenta,
                        borderColor:
                            AppColors.neonMagenta.withValues(alpha: 0.45),
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            const Text(
                              'HID CONSUMER PLAYBACK',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.6,
                                color: AppColors.neonMagenta,
                              ),
                            ),
                            const SizedBox(height: 22),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                GlowingButton(
                                  isCircular: true,
                                  width: 60,
                                  height: 60,
                                  padding: EdgeInsets.zero,
                                  glowColor: AppColors.royalBlue,
                                  onPressed: () => notifier
                                      .sendCommand(RemoteCommand.prevTrack),
                                  child: const Icon(Icons.skip_previous_rounded,
                                      size: 28),
                                ),
                                GlowingButton(
                                  isCircular: true,
                                  width: 84,
                                  height: 84,
                                  padding: EdgeInsets.zero,
                                  glowColor: AppColors.neonMagenta,
                                  onPressed: () => notifier.sendCommand(
                                      RemoteCommand.playPause,
                                      haptic: HapticIntensity.heavy),
                                  child: const Icon(Icons.play_arrow_rounded,
                                      size: 42, color: AppColors.neonMagenta),
                                ),
                                GlowingButton(
                                  isCircular: true,
                                  width: 60,
                                  height: 60,
                                  padding: EdgeInsets.zero,
                                  glowColor: AppColors.royalBlue,
                                  onPressed: () => notifier
                                      .sendCommand(RemoteCommand.nextTrack),
                                  child: const Icon(Icons.skip_next_rounded,
                                      size: 28),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                GlowingButton(
                                  width: 84,
                                  height: 48,
                                  glowColor: AppColors.electricCyan,
                                  onPressed: () =>
                                      notifier.sendCommand(RemoteCommand.rewind),
                                  child: const Icon(Icons.fast_rewind_rounded),
                                ),
                                GlowingButton(
                                  width: 84,
                                  height: 48,
                                  glowColor: AppColors.crimsonError,
                                  onPressed: () =>
                                      notifier.sendCommand(RemoteCommand.stop),
                                  child: const Icon(Icons.stop_rounded,
                                      color: AppColors.crimsonError),
                                ),
                                GlowingButton(
                                  width: 84,
                                  height: 48,
                                  glowColor: AppColors.electricCyan,
                                  onPressed: () => notifier
                                      .sendCommand(RemoteCommand.fastForward),
                                  child: const Icon(Icons.fast_forward_rounded),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: GlowingButton(
                              height: 52,
                              glowColor: AppColors.electricCyan,
                              onPressed: () =>
                                  notifier.sendCommand(RemoteCommand.volumeDown),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.volume_down_rounded),
                                  SizedBox(width: 6),
                                  Text('VOL -',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w800)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          GlowingButton(
                            width: 68,
                            height: 52,
                            glowColor: AppColors.neonMagenta,
                            onPressed: () =>
                                notifier.sendCommand(RemoteCommand.mute),
                            child: const Icon(Icons.volume_off_rounded,
                                color: AppColors.neonMagenta),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: GlowingButton(
                              height: 52,
                              glowColor: AppColors.electricCyan,
                              onPressed: () =>
                                  notifier.sendCommand(RemoteCommand.volumeUp),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.volume_up_rounded),
                                  SizedBox(width: 6),
                                  Text('VOL +',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w800)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const RemoteBottomDock(currentRoute: '/media'),
            ],
          ),
        ),
      ),
    );
  }
}
