import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/constants/device_specs.dart';
import '../../models/remote_command.dart';
import '../../services/bluetooth/bluetooth_state_notifier.dart';
import '../../services/haptics/haptic_service.dart';
import '../../widgets/animated_gradient_backdrop.dart';
import '../../widgets/connection_status_pill.dart';
import '../../widgets/glass_surface.dart';
import '../../widgets/glowing_button.dart';
import '../../widgets/remote_bottom_nav.dart';
import 'widgets/circular_dpad.dart';

/// Screen 08: Main Remote Dashboard
class MainRemoteDashboardScreen extends ConsumerWidget {
  const MainRemoteDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bt = ref.watch(bluetoothStateProvider);
    final notifier = ref.read(bluetoothStateProvider.notifier);

    Future<void> send(
      RemoteCommand cmd, {
      HapticIntensity haptic = HapticIntensity.light,
    }) async {
      await notifier.sendCommand(cmd, haptic: haptic);
    }

    return Scaffold(
      body: AnimatedGradientBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              // Top Luxury Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: Row(
                  children: [
                    GlowingButton(
                      isCircular: true,
                      width: 44,
                      height: 44,
                      padding: EdgeInsets.zero,
                      glowColor: AppColors.crimsonError,
                      onPressed: () =>
                          send(RemoteCommand.power, haptic: HapticIntensity.heavy),
                      child: const Icon(
                        Icons.power_settings_new_rounded,
                        color: AppColors.crimsonError,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        children: [
                          ShaderMask(
                            shaderCallback: (b) =>
                                AppColors.primaryPrismGradient.createShader(b),
                            child: const Text(
                              DeviceSpecs.appName,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2.2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          ConnectionStatusBanner(
                            state: bt.connectionState,
                            deviceName: bt.connectedDevice?.name,
                            onTap: () => context.push('/discovery'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    GlowingButton(
                      isCircular: true,
                      width: 44,
                      height: 44,
                      padding: EdgeInsets.zero,
                      glowColor: AppColors.ultraviolet,
                      onPressed: () => context.push('/settings'),
                      child: const Icon(
                        Icons.tune_rounded,
                        color: AppColors.textPrimary,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),

              if (bt.lastCommandFeedback != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
                  child: Text(
                    bt.lastCommandFeedback!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: bt.isConnected
                          ? AppColors.emerald
                          : AppColors.amberWarning,
                    ),
                  ),
                ),

              // Main Remote Deck
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
                  child: Column(
                    children: [
                      // Circular D-Pad
                      CircularDpad(
                        size: 224,
                        onUp: () => send(RemoteCommand.dpadUp),
                        onDown: () => send(RemoteCommand.dpadDown),
                        onLeft: () => send(RemoteCommand.dpadLeft),
                        onRight: () => send(RemoteCommand.dpadRight),
                        onOk: () =>
                            send(RemoteCommand.ok, haptic: HapticIntensity.medium),
                      ),

                      const SizedBox(height: 16),

                      // Back / Home / Menu Row
                      Row(
                        children: [
                          Expanded(
                            child: GlowingButton(
                              height: 50,
                              glowColor: AppColors.vibrantOrange,
                              onPressed: () => send(RemoteCommand.back),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.arrow_back_rounded,
                                      size: 18, color: AppColors.vibrantOrange),
                                  SizedBox(width: 6),
                                  Text('BACK',
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: GlowingButton(
                              height: 50,
                              glowColor: AppColors.electricCyan,
                              onPressed: () => send(RemoteCommand.home,
                                  haptic: HapticIntensity.medium),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.home_rounded,
                                      size: 19, color: AppColors.electricCyan),
                                  SizedBox(width: 6),
                                  Text('HOME',
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: GlowingButton(
                              height: 50,
                              glowColor: AppColors.ultraviolet,
                              onPressed: () => send(RemoteCommand.menu),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.menu_rounded,
                                      size: 18, color: AppColors.ultraviolet),
                                  SizedBox(width: 6),
                                  Text('MENU',
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // Volume + Mute + Channel Rockers
                      Row(
                        children: [
                          Expanded(
                            child: _RockerModule(
                              title: 'VOL',
                              accent: AppColors.electricCyan,
                              onTop: () => send(RemoteCommand.volumeUp),
                              onBottom: () => send(RemoteCommand.volumeDown),
                              topIcon: Icons.volume_up_rounded,
                              bottomIcon: Icons.volume_down_rounded,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            children: [
                              GlowingButton(
                                isCircular: true,
                                width: 62,
                                height: 62,
                                padding: EdgeInsets.zero,
                                glowColor: AppColors.neonMagenta,
                                onPressed: () => send(RemoteCommand.mute,
                                    haptic: HapticIntensity.medium),
                                child: const Icon(
                                  Icons.volume_off_rounded,
                                  color: AppColors.neonMagenta,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(height: 10),
                              GlowingButton(
                                isCircular: true,
                                width: 62,
                                height: 62,
                                padding: EdgeInsets.zero,
                                glowColor: AppColors.ultraviolet,
                                onPressed: () {
                                  send(RemoteCommand.voiceSearch,
                                      haptic: HapticIntensity.medium);
                                  context.go('/voice');
                                },
                                child: const Icon(
                                  Icons.mic_rounded,
                                  color: AppColors.electricCyan,
                                  size: 26,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _RockerModule(
                              title: 'CH',
                              accent: AppColors.emerald,
                              onTop: () => send(RemoteCommand.channelUp),
                              onBottom: () => send(RemoteCommand.channelDown),
                              topIcon: Icons.keyboard_arrow_up_rounded,
                              bottomIcon: Icons.keyboard_arrow_down_rounded,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // Media Transport Strip
                      GlassSurface(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        borderColor:
                            AppColors.neonMagenta.withValues(alpha: 0.35),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            GlowingButton(
                              isCircular: true,
                              width: 52,
                              height: 52,
                              padding: EdgeInsets.zero,
                              glowColor: AppColors.royalBlue,
                              onPressed: () => send(RemoteCommand.rewind),
                              child: const Icon(Icons.fast_rewind_rounded,
                                  size: 24),
                            ),
                            GlowingButton(
                              isCircular: true,
                              width: 62,
                              height: 62,
                              padding: EdgeInsets.zero,
                              glowColor: AppColors.neonMagenta,
                              onPressed: () => send(RemoteCommand.playPause,
                                  haptic: HapticIntensity.medium),
                              child: const Icon(Icons.play_arrow_rounded,
                                  size: 30, color: AppColors.neonMagenta),
                            ),
                            GlowingButton(
                              isCircular: true,
                              width: 52,
                              height: 52,
                              padding: EdgeInsets.zero,
                              glowColor: AppColors.royalBlue,
                              onPressed: () => send(RemoteCommand.fastForward),
                              child: const Icon(Icons.fast_forward_rounded,
                                  size: 24),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Quick Mode Shortcuts (Touchpad / Keypad / Device Info)
                      Row(
                        children: [
                          Expanded(
                            child: GlowingButton(
                              height: 44,
                              glowColor: AppColors.electricCyan,
                              onPressed: () => context.go('/touchpad'),
                              child: const Text('TOUCHPAD',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: GlowingButton(
                              height: 44,
                              glowColor: AppColors.vibrantOrange,
                              onPressed: () => context.go('/keypad'),
                              child: const Text('KEYPAD 0-9',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: GlowingButton(
                              height: 44,
                              glowColor: AppColors.emerald,
                              onPressed: () => context.push('/device-info'),
                              child: const Text('STB INFO',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const RemoteBottomDock(currentRoute: '/remote'),
            ],
          ),
        ),
      ),
    );
  }
}

class _RockerModule extends StatelessWidget {
  final String title;
  final Color accent;
  final VoidCallback onTop;
  final VoidCallback onBottom;
  final IconData topIcon;
  final IconData bottomIcon;

  const _RockerModule({
    required this.title,
    required this.accent,
    required this.onTop,
    required this.onBottom,
    required this.topIcon,
    required this.bottomIcon,
  });

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      borderColor: accent.withValues(alpha: 0.42),
      borderRadius: BorderRadius.circular(26),
      child: Column(
        children: [
          GlowingButton(
            height: 48,
            borderRadius: 18,
            glowColor: accent,
            onPressed: onTop,
            child: Icon(topIcon, color: accent, size: 26),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              title,
              style: TextStyle(
                color: accent,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              ),
            ),
          ),
          GlowingButton(
            height: 48,
            borderRadius: 18,
            glowColor: accent,
            onPressed: onBottom,
            child: Icon(bottomIcon, color: accent, size: 26),
          ),
        ],
      ),
    );
  }
}
