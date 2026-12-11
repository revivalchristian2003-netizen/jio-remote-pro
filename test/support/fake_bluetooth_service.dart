import 'dart:async';
import 'package:jio_remote_pro/models/bluetooth_device_info.dart';
import 'package:jio_remote_pro/models/connection_state.dart';
import 'package:jio_remote_pro/models/gatt_inspection_report.dart';
import 'package:jio_remote_pro/models/remote_command.dart';
import 'package:jio_remote_pro/services/bluetooth/bluetooth_service.dart';

class FakeBluetoothService implements BluetoothService {
  final StreamController<BluetoothEvent> controller =
      StreamController<BluetoothEvent>.broadcast();

  final List<RemoteCommand> sentCommands = [];
  bool scanStarted = false;
  bool connectCalled = false;

  @override
  Stream<BluetoothEvent> get events => controller.stream;

  @override
  Future<BluetoothAdapterStatus> getStatus() async {
    return const BluetoothAdapterStatus(
      platform: 'android',
      bluetoothSupported: true,
      bluetoothEnabled: true,
      hidProfileSupported: true,
      hidAppRegistered: true,
      hasPermissions: true,
      connectionState: BtConnectionState.disconnected,
      isScanning: false,
    );
  }

  @override
  Future<List<BluetoothDeviceInfo>> getBondedDevices() async => const [];

  @override
  Future<bool> startScan() async {
    scanStarted = true;
    return true;
  }

  @override
  Future<void> stopScan() async {
    scanStarted = false;
  }

  @override
  Future<bool> pairDevice(String address) async => true;

  @override
  Future<bool> connect(String address) async {
    connectCalled = true;
    return true;
  }

  @override
  Future<bool> reconnect() async => true;

  @override
  Future<bool> disconnect() async => true;

  @override
  Future<bool> sendCommand(RemoteCommand command) async {
    sentCommands.add(command);
    return true;
  }

  @override
  Future<bool> sendPointerMove(int dx, int dy,
          {bool leftButton = false}) async =>
      true;

  final List<String> sentKeys = [];

  @override
  Future<bool> sendKey(String key) async {
    sentKeys.add(key);
    return true;
  }

  @override
  Future<GattInspectionReport> inspectGatt(String address) async {
    return GattInspectionReport(
      deviceAddress: address,
      deviceName: 'JMSD200A',
      exposesHidService: true,
      serviceCount: 1,
      services: const [],
    );
  }

  @override
  void dispose() {
    controller.close();
  }
}
