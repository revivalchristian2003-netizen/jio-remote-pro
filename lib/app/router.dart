import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../features/bluetooth/bluetooth_discovery_screen.dart';
import '../features/bluetooth/bluetooth_permission_screen.dart';
import '../features/bluetooth/connection_failure_screen.dart';
import '../features/bluetooth/connection_progress_screen.dart';
import '../features/bluetooth/connection_success_screen.dart';
import '../features/bluetooth/device_pairing_screen.dart';
import '../features/bluetooth/reconnection_screen.dart';
import '../features/keypad/media_control_screen.dart';
import '../features/keypad/numeric_keypad_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/remote/main_remote_dashboard_screen.dart';
import '../features/settings/device_info_screen.dart';
import '../features/settings/help_troubleshooting_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/shortcuts/app_shortcuts_screen.dart';
import '../features/splash/splash_screen.dart';
import '../features/touchpad/touchpad_screen.dart';
import '../features/voice/voice_remote_screen.dart';

CustomTransitionPage<void> _cinematicPage(
  GoRouterState state,
  Widget child,
) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

GoRouter createAppRouter({String initialLocation = '/'}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/',
        pageBuilder: (_, s) => _cinematicPage(s, const SplashScreen()),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (_, s) => _cinematicPage(s, const OnboardingScreen()),
      ),
      GoRoute(
        path: '/permissions',
        pageBuilder: (_, s) =>
            _cinematicPage(s, const BluetoothPermissionScreen()),
      ),
      GoRoute(
        path: '/discovery',
        pageBuilder: (_, s) =>
            _cinematicPage(s, const BluetoothDiscoveryScreen()),
      ),
      GoRoute(
        path: '/pairing',
        pageBuilder: (_, s) => _cinematicPage(s, const DevicePairingScreen()),
      ),
      GoRoute(
        path: '/connecting',
        pageBuilder: (_, s) =>
            _cinematicPage(s, const ConnectionProgressScreen()),
      ),
      GoRoute(
        path: '/connected',
        pageBuilder: (_, s) =>
            _cinematicPage(s, const ConnectionSuccessScreen()),
      ),
      GoRoute(
        path: '/remote',
        pageBuilder: (_, s) =>
            _cinematicPage(s, const MainRemoteDashboardScreen()),
      ),
      GoRoute(
        path: '/touchpad',
        pageBuilder: (_, s) => _cinematicPage(s, const TouchpadScreen()),
      ),
      GoRoute(
        path: '/voice',
        pageBuilder: (_, s) => _cinematicPage(s, const VoiceRemoteScreen()),
      ),
      GoRoute(
        path: '/keypad',
        pageBuilder: (_, s) => _cinematicPage(s, const NumericKeypadScreen()),
      ),
      GoRoute(
        path: '/media',
        pageBuilder: (_, s) => _cinematicPage(s, const MediaControlScreen()),
      ),
      GoRoute(
        path: '/shortcuts',
        pageBuilder: (_, s) => _cinematicPage(s, const AppShortcutsScreen()),
      ),
      GoRoute(
        path: '/device-info',
        pageBuilder: (_, s) => _cinematicPage(s, const DeviceInfoScreen()),
      ),
      GoRoute(
        path: '/settings',
        pageBuilder: (_, s) => _cinematicPage(s, const SettingsScreen()),
      ),
      GoRoute(
        path: '/connection-failure',
        pageBuilder: (_, s) =>
            _cinematicPage(s, const ConnectionFailureScreen()),
      ),
      GoRoute(
        path: '/reconnecting',
        pageBuilder: (_, s) => _cinematicPage(s, const ReconnectionScreen()),
      ),
      GoRoute(
        path: '/help',
        pageBuilder: (_, s) =>
            _cinematicPage(s, const HelpTroubleshootingScreen()),
      ),
    ],
  );
}
