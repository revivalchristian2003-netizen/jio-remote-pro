import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jio_remote_pro/app/router.dart';
import 'package:jio_remote_pro/app/theme/app_theme.dart';
import 'package:jio_remote_pro/models/bluetooth_device_info.dart';
import 'package:jio_remote_pro/models/connection_state.dart';
import 'package:jio_remote_pro/models/remote_command.dart';
import 'package:jio_remote_pro/services/bluetooth/bluetooth_service.dart';
import 'package:jio_remote_pro/services/bluetooth/bluetooth_state_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_bluetooth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'MainRemoteDashboardScreen renders controls, routes dock tabs, and dispatches HID when connected',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final fakeService = FakeBluetoothService();
    final router = createAppRouter(initialLocation: '/remote');

    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bluetoothServiceProvider.overrideWithValue(fakeService),
        ],
        child: MaterialApp.router(
          theme: AppTheme.darkTheme(),
          routerConfig: router,
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 150));

    expect(find.text('JIO REMOTE PRO'), findsOneWidget);
    expect(find.text('DISCONNECTED'), findsOneWidget);
    expect(find.text('OK'), findsOneWidget);
    expect(find.text('HOME'), findsOneWidget);
    expect(find.text('BACK'), findsOneWidget);
    expect(find.text('MENU'), findsOneWidget);

    fakeService.controller.add(
      const ConnectionStateChangedEvent(
        state: BtConnectionState.connected,
        device: BluetoothDeviceInfo(
          name: 'JMSD200A',
          address: 'AA:BB:CC:DD:EE:FF',
          rssi: -50,
          bondState: 'bonded',
          transport: 'CLASSIC_OR_DUAL',
          isLikelyJioStb: true,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 150));

    expect(find.text('CONNECTED · JMSD200A'), findsOneWidget);

    await tester.tap(find.text('HOME'));
    await tester.pump(const Duration(milliseconds: 150));

    expect(fakeService.sentCommands, contains(RemoteCommand.home));

    await tester.tap(find.text('KEYPAD 0-9'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('CHANNEL KEYPAD'), findsOneWidget);
  });
}
