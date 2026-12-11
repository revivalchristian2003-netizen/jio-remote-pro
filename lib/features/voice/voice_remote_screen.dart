import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

/// Screen 10: Voice Remote
class VoiceRemoteScreen extends ConsumerStatefulWidget {
  const VoiceRemoteScreen({super.key});

  @override
  ConsumerState<VoiceRemoteScreen> createState() => _VoiceRemoteScreenState();
}

class _VoiceRemoteScreenState extends ConsumerState<VoiceRemoteScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveController;
  bool _pulseActive = false;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  Future<void> _triggerStbVoiceSearch() async {
    setState(() => _pulseActive = true);
    await ref
        .read(bluetoothStateProvider.notifier)
        .sendCommand(RemoteCommand.voiceSearch, haptic: HapticIntensity.heavy);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _pulseActive = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bt = ref.watch(bluetoothStateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('VOICE REMOTE')),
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
                      SizedBox(
                        height: 92,
                        child: AnimatedBuilder(
                          animation: _waveController,
                          builder: (_, __) {
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(18, (i) {
                                final phase =
                                    (_waveController.value * 2 * math.pi) +
                                        (i * 0.45);
                                final amp = _pulseActive
                                    ? (22 + 54 * (0.5 + 0.5 * math.sin(phase)))
                                    : (12 + 16 * (0.5 + 0.5 * math.sin(phase)));
                                return Container(
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 3),
                                  width: 5,
                                  height: amp,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(4),
                                    gradient: i.isEven
                                        ? AppColors.cyanVioletGradient
                                        : AppColors.magentaOrangeGradient,
                                  ),
                                );
                              }),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 28),
                      GlowingButton(
                        isCircular: true,
                        width: 118,
                        height: 118,
                        glowColor: _pulseActive
                            ? AppColors.neonMagenta
                            : AppColors.electricCyan,
                        onPressed: _triggerStbVoiceSearch,
                        child: const Icon(
                          Icons.mic_rounded,
                          size: 48,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'TRIGGER STB VOICE SEARCH',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                          color: AppColors.electricCyan,
                        ),
                      ),
                      const SizedBox(height: 16),
                      GlassSurface(
                        borderColor:
                            AppColors.amberWarning.withValues(alpha: 0.45),
                        child: const Text(
                          'Protocol Transparency: Sends standard HID AC Search (0x0221) to open the voice prompt on ${DeviceSpecs.targetModel}. Streaming raw phone-microphone PCM audio directly into ${DeviceSpecs.targetOs} requires replicating the proprietary GATT audio profile of ${DeviceSpecs.stockRemoteName} (${DeviceSpecs.stockRemoteFirmware}), which is not emulated without hardware packet verification.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const RemoteBottomDock(currentRoute: '/voice'),
            ],
          ),
        ),
      ),
    );
  }
}
