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

/// Screen 09: Gesture Touchpad
class TouchpadScreen extends ConsumerStatefulWidget {
  const TouchpadScreen({super.key});

  @override
  ConsumerState<TouchpadScreen> createState() => _TouchpadScreenState();
}

class _TouchpadScreenState extends ConsumerState<TouchpadScreen> {
  final List<Offset> _trail = [];
  Offset _accumulatedDelta = Offset.zero;
  String _lastGestureLabel = 'Swipe to navigate · Tap for OK';

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _trail.add(details.localPosition);
      if (_trail.length > 22) {
        _trail.removeAt(0);
      }
    });

    final mouseMode = ref.read(appSettingsProvider).touchpadMouseMode;
    final notifier = ref.read(bluetoothStateProvider.notifier);

    if (mouseMode) {
      notifier.sendPointerMove(
        (details.delta.dx * 1.4).round(),
        (details.delta.dy * 1.4).round(),
      );
      setState(() => _lastGestureLabel = 'HID Pointer Delta');
      return;
    }

    _accumulatedDelta += details.delta;
    const threshold = 42.0;

    if (_accumulatedDelta.dx.abs() > threshold ||
        _accumulatedDelta.dy.abs() > threshold) {
      if (_accumulatedDelta.dx.abs() > _accumulatedDelta.dy.abs()) {
        final cmd = _accumulatedDelta.dx > 0
            ? RemoteCommand.dpadRight
            : RemoteCommand.dpadLeft;
        notifier.sendCommand(cmd);
        setState(() => _lastGestureLabel = 'Swipe ${cmd.label}');
      } else {
        final cmd = _accumulatedDelta.dy > 0
            ? RemoteCommand.dpadDown
            : RemoteCommand.dpadUp;
        notifier.sendCommand(cmd);
        setState(() => _lastGestureLabel = 'Swipe ${cmd.label}');
      }
      _accumulatedDelta = Offset.zero;
    }
  }

  void _onPanEnd(DragEndDetails _) {
    _accumulatedDelta = Offset.zero;
    Future.delayed(const Duration(milliseconds: 220), () {
      if (mounted) {
        setState(() => _trail.clear());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bt = ref.watch(bluetoothStateProvider);
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(bluetoothStateProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('GESTURE TOUCHPAD')),
      body: AnimatedGradientBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ConnectionStatusBanner(
                      state: bt.connectionState,
                      deviceName: bt.connectedDevice?.name,
                    ),
                    FilterChip(
                      selected: settings.touchpadMouseMode,
                      label: Text(
                        settings.touchpadMouseMode ? 'MOUSE HID' : 'DPAD SWIPE',
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w800),
                      ),
                      selectedColor:
                          AppColors.electricCyan.withValues(alpha: 0.25),
                      onSelected: (val) => ref
                          .read(appSettingsProvider.notifier)
                          .setTouchpadMouseMode(val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: GestureDetector(
                    onTap: () {
                      if (settings.touchpadMouseMode) {
                        notifier.sendPointerMove(0, 0, leftButton: true);
                        Future.delayed(
                          const Duration(milliseconds: 50),
                          () => notifier.sendPointerMove(0, 0, leftButton: false),
                        );
                      } else {
                        notifier.sendCommand(RemoteCommand.ok,
                            haptic: HapticIntensity.medium);
                      }
                      setState(() => _lastGestureLabel = 'Tap → OK / Click');
                    },
                    onLongPress: () {
                      notifier.sendCommand(RemoteCommand.menu,
                          haptic: HapticIntensity.heavy);
                      setState(() => _lastGestureLabel = 'Long Press → Menu');
                    },
                    onPanUpdate: _onPanUpdate,
                    onPanEnd: _onPanEnd,
                    child: GlassSurface(
                      glowColor: AppColors.electricCyan,
                      borderColor:
                          AppColors.electricCyan.withValues(alpha: 0.45),
                      padding: EdgeInsets.zero,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CustomPaint(
                            painter: _TouchTrailPainter(trail: _trail),
                          ),
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  settings.touchpadMouseMode
                                      ? Icons.mouse_rounded
                                      : Icons.swipe_rounded,
                                  size: 46,
                                  color: AppColors.electricCyan
                                      .withValues(alpha: 0.65),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  _lastGestureLabel,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Long press for Context Menu',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: GlowingButton(
                        height: 48,
                        glowColor: AppColors.vibrantOrange,
                        onPressed: () => notifier.sendCommand(RemoteCommand.back),
                        child: const Text('BACK',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GlowingButton(
                        height: 48,
                        glowColor: AppColors.electricCyan,
                        onPressed: () => notifier.sendCommand(RemoteCommand.home),
                        child: const Text('HOME',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ),
                  ],
                ),
              ),
              const RemoteBottomDock(currentRoute: '/touchpad'),
            ],
          ),
        ),
      ),
    );
  }
}

class _TouchTrailPainter extends CustomPainter {
  final List<Offset> trail;

  _TouchTrailPainter({required this.trail});

  @override
  void paint(Canvas canvas, Size size) {
    if (trail.length < 2) return;
    for (int i = 1; i < trail.length; i++) {
      final t = i / trail.length;
      final paint = Paint()
        ..color = Color.lerp(AppColors.ultraviolet, AppColors.electricCyan, t)!
            .withValues(alpha: t * 0.85)
        ..strokeWidth = 3.0 + t * 5.0
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(trail[i - 1], trail[i], paint);
    }
  }

  @override
  bool shouldRepaint(covariant _TouchTrailPainter oldDelegate) => true;
}
