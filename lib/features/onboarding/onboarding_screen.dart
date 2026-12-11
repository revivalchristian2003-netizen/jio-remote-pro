import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/constants/device_specs.dart';
import '../../services/bluetooth/bluetooth_state_notifier.dart';
import '../../widgets/animated_gradient_backdrop.dart';
import '../../widgets/glass_surface.dart';
import '../../widgets/glowing_button.dart';

/// Screen 02: Onboarding
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  static const _slides = [
    (
      title: 'Zero Wi-Fi. Pure Bluetooth.',
      subtitle:
          'Engineered exclusively for direct phone-to-STB control of the ${DeviceSpecs.targetModel} (${DeviceSpecs.targetOs}) with zero router or internet dependency.',
      icon: Icons.bluetooth_connected_rounded,
      accent: AppColors.electricCyan,
    ),
    (
      title: 'Hardware-Grade HID Protocol',
      subtitle:
          'On Android, your phone registers as a native Bluetooth Remote Control (Consumer + Keyboard + Mouse HID) matching ${DeviceSpecs.stockRemoteName} navigation.',
      icon: Icons.memory_rounded,
      accent: AppColors.ultraviolet,
    ),
    (
      title: 'Transparent Platform Capabilities',
      subtitle:
          'Android supports full HID remote control. On iPhone, Apple blocks third-party HID emulation, so CoreBluetooth inspects real GATT services and reports limitations honestly.',
      icon: Icons.verified_user_rounded,
      accent: AppColors.neonMagenta,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _complete() async {
    await ref.read(appSettingsProvider.notifier).markOnboardingCompleted();
    if (!mounted) return;
    context.go('/permissions');
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _pageIndex == _slides.length - 1;

    return Scaffold(
      body: AnimatedGradientBackdrop(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      DeviceSpecs.appName,
                      style: TextStyle(
                        color: AppColors.electricCyan,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                        fontSize: 13,
                      ),
                    ),
                    TextButton(
                      onPressed: _complete,
                      child: const Text(
                        'SKIP',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _slides.length,
                    onPageChanged: (idx) => setState(() => _pageIndex = idx),
                    itemBuilder: (context, idx) {
                      final slide = _slides[idx];
                      return Center(
                        child: GlassSurface(
                          glowColor: slide.accent,
                          borderColor: slide.accent.withValues(alpha: 0.45),
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 92,
                                height: 92,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: slide.accent.withValues(alpha: 0.16),
                                  border: Border.all(
                                    color: slide.accent.withValues(alpha: 0.7),
                                    width: 1.8,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: slide.accent.withValues(alpha: 0.35),
                                      blurRadius: 28,
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  slide.icon,
                                  size: 44,
                                  color: slide.accent,
                                ),
                              ),
                              const SizedBox(height: 28),
                              Text(
                                slide.title,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                slide.subtitle,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                  height: 1.55,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_slides.length, (i) {
                    final active = i == _pageIndex;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      width: active ? 28 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        gradient:
                            active ? AppColors.cyanVioletGradient : null,
                        color: active ? null : AppColors.textMuted,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 22),
                GlowingButton(
                  glowColor: _slides[_pageIndex].accent,
                  height: 56,
                  onPressed: () {
                    if (isLast) {
                      _complete();
                    } else {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 320),
                        curve: Curves.easeOutCubic,
                      );
                    }
                  },
                  child: Text(
                    isLast ? 'CONFIGURE BLUETOOTH' : 'CONTINUE',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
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
