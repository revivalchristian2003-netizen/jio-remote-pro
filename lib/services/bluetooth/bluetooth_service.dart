import 'dart:async';
import 'package:flutter/services.dart';
import '../../models/bluetooth_device_info.dart';
import '../../models/connection_state.dart';
import '../../models/gatt_inspection_report.dart';
import '../../models/remote_command.dart';

class BluetoothAdapterStatus {
  final String platform;
  final bool bluetoothSupported;
  final bool bluetoothEnabled;
  final bool hidProfileSupported;
  final bool hidAppRegistered;
  final bool hasPermissions;
  final BtConnectionState connectionState;
  final bool isScanning;
  final BluetoothDeviceInfo? connectedDevice;
  final String? iosLimitationReason;
  final List<String> supportedCommands;

  const BluetoothAdapterStatus({
    required this.platform,
    required this.bluetoothSupported,
    required this.bluetoothEnabled,
    required this.hidProfileSupported,
    required this.hidAppRegistered,
    required this.hasPermissions,
    required this.connectionState,
    required this.isScanning,
    this.connectedDevice,
    this.iosLimitationReason,
    this.supportedCommands = const [],
  });

  factory BluetoothAdapterStatus.initial() => const BluetoothAdapterStatus(
        platform: 'unknown',
        bluetoothSupported: false,
        bluetoothEnabled: false,
        hidProfileSupported: false,
        hidAppRegistered: false,
        hasPermissions: false,
        connectionState: BtConnectionState.disconnected,
        isScanning: false,
      );

  factory BluetoothAdapterStatus.fromMap(Map<dynamic, dynamic> map) {
    final devMap = map['connectedDevice'];
    final rawCmds = map['supportedCommands'] as List<dynamic>?;
    return BluetoothAdapterStatus(
      platform: (map['platform'] as String?) ?? 'unknown',
      bluetoothSupported: (map['bluetoothSupported'] as bool?) ?? false,
      bluetoothEnabled: (map['bluetoothEnabled'] as bool?) ?? false,
      hidProfileSupported: (map['hidProfileSupported'] as bool?) ?? false,
      hidAppRegistered: (map['hidAppRegistered'] as bool?) ?? false,
      hasPermissions: (map['hasPermissions'] as bool?) ?? false,
      connectionState: BtConnectionStateX.fromString(map['connectionState'] as String?),
      isScanning: (map['isScanning'] as bool?) ?? false,
      connectedDevice: devMap is Map ? BluetoothDeviceInfo.fromMap(devMap) : null,
      iosLimitationReason: map['iosLimitationReason'] as String?,
      supportedCommands: rawCmds?.map((e) => e.toString()).toList() ?? const [],
    );
  }
}

sealed class BluetoothEvent {
  const BluetoothEvent();
}

class DeviceDiscoveredEvent extends BluetoothEvent {
  final BluetoothDeviceInfo device;
  const DeviceDiscoveredEvent(this.device);
}

class ConnectionStateChangedEvent extends BluetoothEvent {
  final BtConnectionState state;
  final BluetoothDeviceInfo? device;
  final String? reason;
  const ConnectionStateChangedEvent({required this.state, this.device, this.reason});
}

class HidRegistrationEvent extends BluetoothEvent {
  final bool registered;
  const HidRegistrationEvent(this.registered);
}

class AdapterStatusEvent extends BluetoothEvent {
  final BluetoothAdapterStatus status;
  const AdapterStatusEvent(this.status);
}

class BluetoothErrorEvent extends BluetoothEvent {
  final String code;
  final String message;
  const BluetoothErrorEvent({required this.code, required this.message});
}

abstract class BluetoothService {
  Stream<BluetoothEvent> get events;
  Future<BluetoothAdapterStatus> getStatus();
  Future<List<BluetoothDeviceInfo>> getBondedDevices();
  Future<bool> startScan();
  Future<void> stopScan();
  Future<bool> pairDevice(String address);
  Future<bool> connect(String address);
  Future<bool> reconnect();
  Future<bool> disconnect();
  Future<bool> sendCommand(RemoteCommand command);
  Future<bool> sendPointerMove(int dx, int dy, {bool leftButton = false});
  Future<bool> sendKey(String key);
  Future<GattInspectionReport> inspectGatt(String address);
  void dispose();
}

class PlatformBluetoothService implements BluetoothService {
  static const MethodChannel _methodChannel = MethodChannel('com.jioremotepro/bluetooth');
  static const EventChannel _eventChannel = EventChannel('com.jioremotepro/bluetooth_events');

  Stream<BluetoothEvent>? _cachedStream;

  @override
  Stream<BluetoothEvent> get events {
    _cachedStream ??= _eventChannel.receiveBroadcastStream().map((raw) {
      if (raw is! Map) {
        return const BluetoothErrorEvent(code: 'MALFORMED_EVENT', message: 'Invalid native event payload.');
      }
      final type = raw['type'] as String?;
      switch (type) {
        case 'device_discovered':
          final dev = raw['device'];
          if (dev is Map) {
            return DeviceDiscoveredEvent(BluetoothDeviceInfo.fromMap(dev));
          }
          return const BluetoothErrorEvent(code: 'MALFORMED_DEVICE', message: 'Missing device payload.');
        case 'connection_state':
          final dev = raw['device'];
          return ConnectionStateChangedEvent(
            state: BtConnectionStateX.fromString(raw['state'] as String?),
            device: dev is Map ? BluetoothDeviceInfo.fromMap(dev) : null,
            reason: raw['reason'] as String?,
          );
        case 'hid_registration':
          return HidRegistrationEvent((raw['registered'] as bool?) ?? false);
        case 'adapter_status':
          final st = raw['status'];
          if (st is Map) {
            return AdapterStatusEvent(BluetoothAdapterStatus.fromMap(st));
          }
          return AdapterStatusEvent(BluetoothAdapterStatus.initial());
        case 'error':
          return BluetoothErrorEvent(
            code: (raw['code'] as String?) ?? 'UNKNOWN',
            message: (raw['message'] as String?) ?? 'Unknown Bluetooth error.',
          );
        default:
          return const BluetoothErrorEvent(code: 'UNKNOWN_EVENT', message: 'Unhandled Bluetooth event type.');
      }
    }).asBroadcastStream();
    return _cachedStream!;
  }

  @override
  Future<BluetoothAdapterStatus> getStatus() async {
    final map = await _methodChannel.invokeMapMethod<dynamic, dynamic>('getStatus');
    if (map == null) return BluetoothAdapterStatus.initial();
    return BluetoothAdapterStatus.fromMap(map);
  }

  @override
  Future<List<BluetoothDeviceInfo>> getBondedDevices() async {
    final list = await _methodChannel.invokeListMethod<dynamic>('getBondedDevices');
    if (list == null) return const [];
    return list
        .whereType<Map<dynamic, dynamic>>()
        .map(BluetoothDeviceInfo.fromMap)
        .toList();
  }

  @override
  Future<bool> startScan() async {
    return (await _methodChannel.invokeMethod<bool>('startScan')) ?? false;
  }

  @override
  Future<void> stopScan() async {
    await _methodChannel.invokeMethod<bool>('stopScan');
  }

  @override
  Future<bool> pairDevice(String address) async {
    return (await _methodChannel.invokeMethod<bool>('pairDevice', {'address': address})) ?? false;
  }

  @override
  Future<bool> connect(String address) async {
    return (await _methodChannel.invokeMethod<bool>('connect', {'address': address})) ?? false;
  }

  @override
  Future<bool> reconnect() async {
    return (await _methodChannel.invokeMethod<bool>('reconnect')) ?? false;
  }

  @override
  Future<bool> disconnect() async {
    return (await _methodChannel.invokeMethod<bool>('disconnect')) ?? false;
  }

  @override
  Future<bool> sendCommand(RemoteCommand command) async {
    return (await _methodChannel.invokeMethod<bool>(
          'sendCommand',
          {'command': command.wireName},
        )) ??
        false;
  }

  @override
  Future<bool> sendPointerMove(int dx, int dy, {bool leftButton = false}) async {
    return (await _methodChannel.invokeMethod<bool>(
          'sendPointerMove',
          {'dx': dx, 'dy': dy, 'leftButton': leftButton},
        )) ??
        false;
  }

  @override
  Future<bool> sendKey(String key) async {
    return (await _methodChannel.invokeMethod<bool>(
          'sendCommand',
          {'command': 'key:$key'},
        )) ??
        false;
  }

  @override
  Future<GattInspectionReport> inspectGatt(String address) async {
    final map = await _methodChannel.invokeMapMethod<dynamic, dynamic>(
      'inspectGatt',
      {'address': address},
    );
    if (map == null) {
      throw PlatformException(code: 'GATT_EMPTY', message: 'Empty GATT inspection response.');
    }
    return GattInspectionReport.fromMap(map);
  }

  @override
  void dispose() {}
}
