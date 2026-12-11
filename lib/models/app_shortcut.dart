import 'package:material_ui/material_ui.dart';
import '../app/theme/app_colors.dart';
import 'remote_command.dart';

class AppShortcutItem {
  final String id;
  final String title;
  final String subtitle;
  final Color accentColor;
  final IconData icon;
  final RemoteCommand? fallbackHidCommand;
  final bool requiresStbVerification;

  const AppShortcutItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.icon,
    this.fallbackHidCommand,
    this.requiresStbVerification = true,
  });

  static const List<AppShortcutItem> defaults = [
    AppShortcutItem(
      id: 'home_launcher',
      title: 'JioOS Home',
      subtitle: 'Verified HID AC Home (0x0223)',
      accentColor: AppColors.electricCyan,
      icon: Icons.home_rounded,
      fallbackHidCommand: RemoteCommand.home,
      requiresStbVerification: false,
    ),
    AppShortcutItem(
      id: 'voice_search',
      title: 'STB Assistant',
      subtitle: 'Verified HID AC Search (0x0221)',
      accentColor: AppColors.ultraviolet,
      icon: Icons.mic_rounded,
      fallbackHidCommand: RemoteCommand.voiceSearch,
      requiresStbVerification: false,
    ),
    AppShortcutItem(
      id: 'live_tv_info',
      title: 'Channel Guide / Info',
      subtitle: 'Verified HID AC Properties (0x0209)',
      accentColor: AppColors.emerald,
      icon: Icons.live_tv_rounded,
      fallbackHidCommand: RemoteCommand.info,
      requiresStbVerification: false,
    ),
    AppShortcutItem(
      id: 'jiocinema',
      title: 'JioCinema',
      subtitle: 'Proprietary OEM scancode unverified over HID',
      accentColor: AppColors.neonMagenta,
      icon: Icons.movie_creation_rounded,
      requiresStbVerification: true,
    ),
    AppShortcutItem(
      id: 'youtube',
      title: 'YouTube TV',
      subtitle: 'Launch via STB Search or Home navigation',
      accentColor: AppColors.crimsonError,
      icon: Icons.play_circle_filled_rounded,
      requiresStbVerification: true,
    ),
    AppShortcutItem(
      id: 'hotstar',
      title: 'Disney+ Hotstar',
      subtitle: 'Proprietary OEM scancode unverified over HID',
      accentColor: AppColors.royalBlue,
      icon: Icons.auto_awesome_rounded,
      requiresStbVerification: true,
    ),
    AppShortcutItem(
      id: 'netflix',
      title: 'Netflix',
      subtitle: 'Proprietary OEM scancode unverified over HID',
      accentColor: AppColors.vibrantOrange,
      icon: Icons.theaters_rounded,
      requiresStbVerification: true,
    ),
    AppShortcutItem(
      id: 'settings_menu',
      title: 'STB Options Menu',
      subtitle: 'Verified HID Context Menu (0x65)',
      accentColor: AppColors.electricCyan,
      icon: Icons.tune_rounded,
      fallbackHidCommand: RemoteCommand.menu,
      requiresStbVerification: false,
    ),
  ];
}
