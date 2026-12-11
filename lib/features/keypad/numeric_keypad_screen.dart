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

/// Screen 11: Numeric Keypad
class NumericKeypadScreen extends ConsumerStatefulWidget {
  const NumericKeypadScreen({super.key});

  @override
  ConsumerState<NumericKeypadScreen> createState() =>
      _NumericKeypadScreenState();
}

class _NumericKeypadScreenState extends ConsumerState<NumericKeypadScreen> {
  String _channelBuffer = '';

  // Full text keyboard -> HID keyboard
  final TextEditingController _textCtrl = TextEditingController();
  String _lastText = '';

  Future<void> _queue = Future.value();

  void _enqueue(List<String> keys) {
    final notifier = ref.read(bluetoothStateProvider.notifier);
    _queue = _queue.then((_) async {
      for (final k in keys) {
        await notifier.sendKey(k);
        // HID release is sent after 45 ms; wait so repeated letters register.
        await Future<void>.delayed(const Duration(milliseconds: 70));
      }
    });
  }

  void _onTextChanged(String value) {
    final old = _lastText;
    _lastText = value;
    int common = 0;
    while (common < old.length &&
        common < value.length &&
        old[common] == value[common]) {
      common++;
    }
    _enqueue([
      for (int i = 0; i < old.length - common; i++) 'delete',
      for (final ch in value.substring(common).split(''))
        ch == ' ' ? 'space' : ch,
    ]);
  }

  void _onTextSubmitted(String _) {
    _enqueue(['enter']);
    _textCtrl.clear();
    _lastText = '';
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _pressDigit(String digit, RemoteCommand cmd) async {
    setState(() {
      if (_channelBuffer.length >= 4) {
        _channelBuffer = digit;
      } else {
        _channelBuffer += digit;
      }
    });
    await ref.read(bluetoothStateProvider.notifier).sendCommand(cmd);
  }

  @override
  Widget build(BuildContext context) {
    final bt = ref.watch(bluetoothStateProvider);
    final notifier = ref.read(bluetoothStateProvider.notifier);

    final digits = [
      ('1', RemoteCommand.digit1),
      ('2', RemoteCommand.digit2),
      ('3', RemoteCommand.digit3),
      ('4', RemoteCommand.digit4),
      ('5', RemoteCommand.digit5),
      ('6', RemoteCommand.digit6),
      ('7', RemoteCommand.digit7),
      ('8', RemoteCommand.digit8),
      ('9', RemoteCommand.digit9),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('CHANNEL KEYPAD')),
      body: AnimatedGradientBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              ConnectionStatusBanner(
                state: bt.connectionState,
                deviceName: bt.connectedDevice?.name,
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GlassSurface(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  glowColor: AppColors.electricCyan,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'CH INPUT',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        _channelBuffer.isEmpty ? '---' : _channelBuffer,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 4,
                          color: AppColors.electricCyan,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GlassSurface(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  glowColor: AppColors.ultraviolet,
                  child: TextField(
                    controller: _textCtrl,
                    onChanged: _onTextChanged,
                    onSubmitted: _onTextSubmitted,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: TextInputAction.send,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      icon: Icon(Icons.keyboard_rounded,
                          color: AppColors.ultraviolet),
                      hintText: 'Type here to send to TV',
                      hintStyle: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: GridView.count(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.35,
                  children: [
                    ...digits.map(
                      (item) => GlowingButton(
                        glowColor: AppColors.electricCyan,
                        onPressed: () => _pressDigit(item.$1, item.$2),
                        child: Text(
                          item.$1,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    GlowingButton(
                      glowColor: AppColors.vibrantOrange,
                      onPressed: () {
                        setState(() {
                          if (_channelBuffer.isNotEmpty) {
                            _channelBuffer = _channelBuffer.substring(
                                0, _channelBuffer.length - 1);
                          }
                        });
                        notifier.sendCommand(RemoteCommand.backspace);
                      },
                      child: const Icon(Icons.backspace_rounded,
                          color: AppColors.vibrantOrange),
                    ),
                    GlowingButton(
                      glowColor: AppColors.electricCyan,
                      onPressed: () => _pressDigit('0', RemoteCommand.digit0),
                      child: const Text(
                        '0',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    GlowingButton(
                      glowColor: AppColors.emerald,
                      onPressed: () {
                        setState(() => _channelBuffer = '');
                        notifier.sendCommand(RemoteCommand.ok,
                            haptic: HapticIntensity.medium);
                      },
                      child: const Text(
                        'ENTER',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: AppColors.emerald,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const RemoteBottomDock(currentRoute: '/keypad'),
            ],
          ),
        ),
      ),
    );
  }
}
