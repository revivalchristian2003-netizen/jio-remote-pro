import 'package:material_ui/material_ui.dart';
import '../app/theme/app_colors.dart';
import '../models/connection_state.dart';

class ConnectionStatusBanner extends StatefulWidget {
  final BtConnectionState state;
  final String? deviceName;
  final VoidCallback? onTap;

  const ConnectionStatusBanner({
    super.key,
    required this.state,
    this.deviceName,
    this.onTap,
  });

  @override
  State<ConnectionStatusBanner> createState() => _ConnectionStatusBannerState();
}

class _ConnectionStatusBannerState extends State<ConnectionStatusBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Color _statusColor() {
    switch (widget.state) {
      case BtConnectionState.connected:
        return AppColors.emerald;
      case BtConnectionState.scanning:
      case BtConnectionState.connecting:
      case BtConnectionState.pairing:
      case BtConnectionState.reconnecting:
        return AppColors.electricCyan;
      case BtConnectionState.failed:
        return AppColors.crimsonError;
      case BtConnectionState.unsupported:
        return AppColors.amberWarning;
      case BtConnectionState.disconnected:
      case BtConnectionState.disconnecting:
        return AppColors.vibrantOrange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor();
    final label = widget.state.isConnected && widget.deviceName != null
        ? 'CONNECTED · ${widget.deviceName}'
        : widget.state.displayLabel;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: AppColors.surfaceGlass.withValues(alpha: 0.78),
          border: Border.all(color: color.withValues(alpha: 0.55), width: 1.1),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.2),
              blurRadius: 12,
              spreadRadius: -2,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _pulse,
              builder: (_, __) => Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color,
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.4 + 0.5 * _pulse.value),
                      blurRadius: 8 + 4 * _pulse.value,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
