import 'package:flutter_test/flutter_test.dart';
import 'package:jio_remote_pro/models/bluetooth_device_info.dart';
import 'package:jio_remote_pro/models/connection_state.dart';
import 'package:jio_remote_pro/models/remote_command.dart';
import 'package:jio_remote_pro/services/bluetooth/bluetooth_service.dart';
import 'package:jio_remote_pro/services/bluetooth/bluetooth_state_notifier.dart';
import 'package:jio_remote_pro/services/haptics/haptic_service.dart';

import '../support/fake_bluetooth_service.dart';

void main() {
  late FakeBluetoothService fakeService;
  late BluetoothStateNotifier notifier;

  setUp(() {
    fakeService = FakeBluetoothService();
    notifier = BluetoothStateNotifier(
      service: fakeService,
      haptics: HapticService(enabled: false),
    );
  });

  tearDown(() {
    notifier.dispose();
  });

  test('starts strictly disconnected and blocks commands before connecting',
      () async {
    expect(notifier.state.isConnected, isFalse);
    final sent = await notifier.sendCommand(RemoteCommand.home);
    expect(sent, isFalse);
    expect(fakeService.sentCommands, isEmpty);
  });

  test('sorts likely Jio STB devices above unrelated peripherals', () async {
    fakeService.controller.add(const DeviceDiscoveredEvent(
      BluetoothDeviceInfo(
        name: 'Random Speaker',
        address: '11:22:33:44:55:66',
        rssi: -40,
        bondState: 'none',
        transport: 'BLE',
        isLikelyJioStb: false,
      ),
    ));
    fakeService.controller.add(const DeviceDiscoveredEvent(
      BluetoothDeviceInfo(
        name: 'Android TV JMSD200A',
        address: 'AA:BB:CC:DD:EE:FF',
        rssi: -62,
        bondState: 'bonded',
        transport: 'CLASSIC_OR_DUAL',
        isLikelyJioStb: true,
      ),
    ));

    await Future<void>.delayed(Duration.zero);

    expect(notifier.state.discoveredDevices.length, 2);
    expect(notifier.state.discoveredDevices.first.address, 'AA:BB:CC:DD:EE:FF');
  });

  test('dispatches HID command only after genuine native connected event',
      () async {
    const stb = BluetoothDeviceInfo(
      name: 'Android TV JMSD200A',
      address: 'AA:BB:CC:DD:EE:FF',
      rssi: -50,
      bondState: 'bonded',
      transport: 'CLASSIC_OR_DUAL',
      isLikelyJioStb: true,
    );

    fakeService.controller.add(const ConnectionStateChangedEvent(
      state: BtConnectionState.connected,
      device: stb,
    ));
    await Future<void>.delayed(Duration.zero);

    expect(notifier.state.isConnected, isTrue);
    final ok = await notifier.sendCommand(RemoteCommand.dpadUp);
    expect(ok, isTrue);
    expect(fakeService.sentCommands, [RemoteCommand.dpadUp]);

    fakeService.controller.add(const ConnectionStateChangedEvent(
      state: BtConnectionState.disconnected,
      reason: 'Link lost',
    ));
    await Future<void>.delayed(Duration.zero);

    expect(notifier.state.isConnected, isFalse);
    expect(notifier.state.connectedDevice, isNull);
  });
}
