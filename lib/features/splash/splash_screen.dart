import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/constants/device_specs.dart';
import '../../services/bluetooth/bluetooth_state_notifier.dart';
import '../../widgets/animated_gradient_backdrop.dart';
import '../../widgets/radar_pulse_rings.dart';

/// Screen 01: Splash Screen
class SplashScreen extends ConsumerStatefulWidget {
  final bool autoNavigate;

  const SplashScreen({super.key, this.autoNavigate = true});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryController;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();

    _fadeAnim = CurvedAnimation(parent: _entryController, curve: Curves.easeOut);
    _scaleAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _entryController, curve: Curves.easeOutBack),
    );

    if (widget.autoNavigate) {
      Future.delayed(const Duration(milliseconds: 2200), _routeOnLaunch);
    }
  }

  Future<void> _routeOnLaunch() async {
    if (!mounted) return;
    final settings = ref.read(appSettingsProvider);
    final bt = ref.read(bluetoothStateProvider.notifier);

    if (!settings.onboardingCompleted) {
      context.go('/onboarding');
      return;
    }

    try {
      await bt.refreshStatus();
    } catch (_) {}
    if (!mounted) return;

    if (ref.read(bluetoothStateProvider).isConnected) {
      context.go('/remote');
      return;
    }

    final last = settings.lastDeviceAddress;
    if (settings.autoReconnectEnabled && last != null && last.isNotEmpty) {
      bool ok = false;
      try {
        ok = await bt
            .reconnect(fallbackAddress: last)
            .timeout(const Duration(seconds: 6), onTimeout: () => false);
      } catch (_) {}
      if (!mounted) return;
      if (ok || ref.read(bluetoothStateProvider).isConnected) {
        context.go('/remote');
        return;
      }
    }

    context.go('/permissions');
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedGradientBackdrop(
        child: SafeArea(
          child: Center(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: ScaleTransition(
                scale: _scaleAnim,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RadarPulseRings(
                        size: 200,
                        color: AppColors.electricCyan,
                        centerChild: Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.primaryPrismGradient,
                            boxShadow: [
                              BoxShadow(
                                color:
                                    AppColors.electricCyan.withValues(alpha: 0.45),
                                blurRadius: 32,
                              ),
                              BoxShadow(
                                color:
                                    AppColors.neonMagenta.withValues(alpha: 0.35),
                                blurRadius: 36,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.bluetooth_searching_rounded,
                            size: 46,
                            color: AppColors.midnightBlack,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      ShaderMask(
                        shaderCallback: (bounds) =>
                            AppColors.primaryPrismGradient.createShader(bounds),
                        child: const Text(
                          DeviceSpecs.appName,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 3.0,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'DIRECT BLUETOOTH HID ENGINE · ${DeviceSpecs.targetModel}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.6,
                        ),
                      ),
                      const SizedBox(height: 36),
                      SizedBox(
                        width: 140,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: const LinearProgressIndicator(
                            minHeight: 3,
                            backgroundColor: AppColors.surfaceGlass,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.electricCyan,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
