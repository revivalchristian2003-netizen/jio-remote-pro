import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/bluetooth_device_info.dart';
import '../../models/connection_state.dart';
import '../../models/gatt_inspection_report.dart';
import '../../models/remote_command.dart';
import '../haptics/haptic_service.dart';
import '../permissions/permission_service.dart';
import 'bluetooth_service.dart';

class AppSettingsState {
  final bool hapticsEnabled;
  final bool autoReconnectEnabled;
  final bool touchpadMouseMode;
  final bool onboardingCompleted;
  final String? lastDeviceAddress;
  final String? lastDeviceName;

  const AppSettingsState({
    this.hapticsEnabled = true,
    this.autoReconnectEnabled = true,
    this.touchpadMouseMode = false,
    this.onboardingCompleted = false,
    this.lastDeviceAddress,
    this.lastDeviceName,
  });

  AppSettingsState copyWith({
    bool? hapticsEnabled,
    bool? autoReconnectEnabled,
    bool? touchpadMouseMode,
    bool? onboardingCompleted,
    String? lastDeviceAddress,
    String? lastDeviceName,
  }) {
    return AppSettingsState(
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      autoReconnectEnabled: autoReconnectEnabled ?? this.autoReconnectEnabled,
      touchpadMouseMode: touchpadMouseMode ?? this.touchpadMouseMode,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      lastDeviceAddress: lastDeviceAddress ?? this.lastDeviceAddress,
      lastDeviceName: lastDeviceName ?? this.lastDeviceName,
    );
  }
}

class BluetoothControllerState {
  final BluetoothAdapterStatus adapterStatus;
  final BtConnectionState connectionState;
  final List<BluetoothDeviceInfo> discoveredDevices;
  final BluetoothDeviceInfo? selectedDevice;
  final BluetoothDeviceInfo? connectedDevice;
  final bool isScanning;
  final bool hidAppRegistered;
  final String? lastErrorMessage;
  final String? lastCommandFeedback;
  final GattInspectionReport? gattReport;
  final bool isInspectingGatt;
  final int reconnectAttempt;

  const BluetoothControllerState({
    required this.adapterStatus,
    this.connectionState = BtConnectionState.disconnected,
    this.discoveredDevices = const [],
    this.selectedDevice,
    this.connectedDevice,
    this.isScanning = false,
    this.hidAppRegistered = false,
    this.lastErrorMessage,
    this.lastCommandFeedback,
    this.gattReport,
    this.isInspectingGatt = false,
    this.reconnectAttempt = 0,
  });

  factory BluetoothControllerState.initial() =>
      BluetoothControllerState(adapterStatus: BluetoothAdapterStatus.initial());

  bool get isConnected =>
      connectionState == BtConnectionState.connected && connectedDevice != null;

  bool get isIosPlatform => adapterStatus.platform == 'ios';

  BluetoothControllerState copyWith({
    BluetoothAdapterStatus? adapterStatus,
    BtConnectionState? connectionState,
    List<BluetoothDeviceInfo>? discoveredDevices,
    BluetoothDeviceInfo? selectedDevice,
    BluetoothDeviceInfo? connectedDevice,
    bool clearConnectedDevice = false,
    bool? isScanning,
    bool? hidAppRegistered,
    String? lastErrorMessage,
    bool clearError = false,
    String? lastCommandFeedback,
    GattInspectionReport? gattReport,
    bool? isInspectingGatt,
    int? reconnectAttempt,
  }) {
    return BluetoothControllerState(
      adapterStatus: adapterStatus ?? this.adapterStatus,
      connectionState: connectionState ?? this.connectionState,
      discoveredDevices: discoveredDevices ?? this.discoveredDevices,
      selectedDevice: selectedDevice ?? this.selectedDevice,
      connectedDevice: clearConnectedDevice
          ? null
          : (connectedDevice ?? this.connectedDevice),
      isScanning: isScanning ?? this.isScanning,
      hidAppRegistered: hidAppRegistered ?? this.hidAppRegistered,
      lastErrorMessage: clearError
          ? null
          : (lastErrorMessage ?? this.lastErrorMessage),
      lastCommandFeedback: lastCommandFeedback ?? this.lastCommandFeedback,
      gattReport: gattReport ?? this.gattReport,
      isInspectingGatt: isInspectingGatt ?? this.isInspectingGatt,
      reconnectAttempt: reconnectAttempt ?? this.reconnectAttempt,
    );
  }
}

class BluetoothStateNotifier extends StateNotifier<BluetoothControllerState> {
  final BluetoothService _service;
  final HapticService _haptics;
  final Future<void> Function(BluetoothDeviceInfo device)? _onSaveLastDevice;

  StreamSubscription<BluetoothEvent>? _subscription;

  BluetoothStateNotifier({
    required BluetoothService service,
    required HapticService haptics,
    Future<void> Function(BluetoothDeviceInfo device)? onSaveLastDevice,
  }) : _service = service,
       _haptics = haptics,
       _onSaveLastDevice = onSaveLastDevice,
       super(BluetoothControllerState.initial()) {
    _listenToEvents();
    refreshStatus();
  }

  void _listenToEvents() {
    try {
      _subscription = _service.events.listen(
        _handleEvent,
        onError: (Object error) {
          state = state.copyWith(lastErrorMessage: error.toString());
        },
      );
    } on MissingPluginException {
      state = state.copyWith(
        lastErrorMessage:
            'Native Bluetooth channel is unavailable in this runtime.',
      );
    }
  }

  void _handleEvent(BluetoothEvent event) {
    switch (event) {
      case DeviceDiscoveredEvent(:final device):
        final list = List<BluetoothDeviceInfo>.from(state.discoveredDevices);

        final idx = list.indexWhere((d) => d.address == device.address);

        if (idx >= 0) {
          list[idx] = device;
        } else {
          list.add(device);
        }

        list.sort((a, b) {
          if (a.isLikelyJioStb != b.isLikelyJioStb) {
            return a.isLikelyJioStb ? -1 : 1;
          }
          return b.rssi.compareTo(a.rssi);
        });

        state = state.copyWith(discoveredDevices: list);

      case ConnectionStateChangedEvent(
        state: final nextState,
        device: final device,
        reason: final reason,
      ):
        final isConnected = nextState == BtConnectionState.connected;

        final isScanning = nextState == BtConnectionState.scanning;

        if (isConnected && device != null) {
          _onSaveLastDevice?.call(device);
          _haptics.trigger(HapticIntensity.heavy);
        }

        state = state.copyWith(
          connectionState: nextState,
          connectedDevice: isConnected ? device : null,
          clearConnectedDevice: !isConnected,
          isScanning: isScanning,
          lastErrorMessage: reason,
          clearError: isConnected,
          reconnectAttempt: isConnected ? 0 : state.reconnectAttempt,
        );

      case HidRegistrationEvent(:final registered):
        state = state.copyWith(hidAppRegistered: registered);

      case AdapterStatusEvent(:final status):
        state = state.copyWith(
          adapterStatus: status,
          hidAppRegistered: status.hidAppRegistered,
          isScanning: status.isScanning,
          connectionState: status.connectionState,
          connectedDevice: status.connectedDevice,
          clearConnectedDevice: status.connectedDevice == null,
        );

      case BluetoothErrorEvent(:final message):
        state = state.copyWith(lastErrorMessage: message, isScanning: false);
    }
  }

  Future<void> refreshStatus() async {
    try {
      final status = await _service.getStatus();
      final bonded = await _service.getBondedDevices();

      final merged = List<BluetoothDeviceInfo>.from(state.discoveredDevices);

      for (final dev in bonded) {
        if (!merged.any((d) => d.address == dev.address)) {
          merged.add(dev);
        }
      }

      state = state.copyWith(
        adapterStatus: status,
        hidAppRegistered: status.hidAppRegistered,
        connectionState: status.connectionState,
        connectedDevice: status.connectedDevice,
        clearConnectedDevice: status.connectedDevice == null,
        discoveredDevices: merged,
      );
    } on PlatformException catch (e) {
      state = state.copyWith(lastErrorMessage: e.message ?? e.code);
    } on MissingPluginException {
      state = state.copyWith(
        lastErrorMessage:
            'Native Bluetooth plugin unavailable in headless environment.',
      );
    }
  }

  Future<bool> startScan() async {
    state = state.copyWith(
      clearError: true,
      isScanning: true,
      discoveredDevices: const [],
    );

    try {
      final ok = await _service.startScan();

      if (!ok) {
        state = state.copyWith(isScanning: false);
      }

      return ok;
    } on PlatformException catch (e) {
      state = state.copyWith(
        isScanning: false,
        connectionState: BtConnectionState.failed,
        lastErrorMessage: e.message ?? 'Failed to start Bluetooth scan.',
      );

      return false;
    }
  }

  Future<void> stopScan() async {
    try {
      await _service.stopScan();
    } catch (_) {}

    state = state.copyWith(isScanning: false);
  }

  void selectDevice(BluetoothDeviceInfo device) {
    state = state.copyWith(selectedDevice: device, clearError: true);
  }

  Future<bool> pairAndConnect(BluetoothDeviceInfo device) async {
    state = state.copyWith(
      selectedDevice: device,
      clearError: true,
      connectionState: device.isBonded
          ? BtConnectionState.connecting
          : BtConnectionState.pairing,
    );

    try {
      if (!device.isBonded && !state.isIosPlatform) {
        final paired = await _service.pairDevice(device.address);

        if (!paired) {
          state = state.copyWith(
            connectionState: BtConnectionState.failed,
            lastErrorMessage: 'Bluetooth bonding did not complete.',
          );

          return false;
        }
      }

      state = state.copyWith(connectionState: BtConnectionState.connecting);

      return await _service.connect(device.address);
    } on PlatformException catch (e) {
      state = state.copyWith(
        connectionState: BtConnectionState.failed,
        lastErrorMessage: e.message ?? 'Connection failed.',
      );

      return false;
    }
  }

  Future<bool> reconnect({String? fallbackAddress}) async {
    state = state.copyWith(
      connectionState: BtConnectionState.reconnecting,
      reconnectAttempt: state.reconnectAttempt + 1,
      clearError: true,
    );

    try {
      if (fallbackAddress != null && fallbackAddress.isNotEmpty) {
        return await _service.connect(fallbackAddress);
      }

      return await _service.reconnect();
    } on PlatformException catch (e) {
      state = state.copyWith(
        connectionState: BtConnectionState.failed,
        lastErrorMessage: e.message ?? 'Reconnection failed.',
      );

      return false;
    }
  }

  Future<void> disconnect() async {
    try {
      await _service.disconnect();
    } on PlatformException catch (e) {
      state = state.copyWith(lastErrorMessage: e.message);
    }

    state = state.copyWith(
      connectionState: BtConnectionState.disconnected,
      clearConnectedDevice: true,
    );
  }

  Future<bool> sendCommand(
    RemoteCommand command, {
    HapticIntensity haptic = HapticIntensity.light,
  }) async {
    unawaited(_haptics.trigger(haptic).catchError((Object _) {}));

    if (!state.isConnected) {
      state = state.copyWith(
        lastCommandFeedback:
            'Not connected: Connect to JMSD200A over Bluetooth first.',
      );

      return false;
    }

    try {
      final ok = await _service.sendCommand(command);

      state = state.copyWith(
        lastCommandFeedback: ok
            ? 'Sent ${command.label} via HID'
            : 'Failed to transmit ${command.label}',
      );

      return ok;
    } on PlatformException catch (e) {
      state = state.copyWith(
        lastCommandFeedback:
            e.message ?? 'Command unsupported on this platform.',
      );

      return false;
    }
  }

  Future<bool> sendPointerMove(
    int dx,
    int dy, {
    bool leftButton = false,
  }) async {
    if (!state.isConnected) return false;

    try {
      return await _service.sendPointerMove(dx, dy, leftButton: leftButton);
    } on PlatformException {
      return false;
    }
  }

  Future<bool> sendKey(String key) async {
    unawaited(_haptics.trigger(HapticIntensity.light).catchError((Object _) {}));
    if (!state.isConnected) {
      state = state.copyWith(
        lastCommandFeedback:
            'Not connected: Connect to JMSD200A over Bluetooth first.',
      );
      return false;
    }
    try {
      return await _service.sendKey(key);
    } on PlatformException {
      return false;
    }
  }

  Future<void> inspectGatt(String address) async {
    state = state.copyWith(isInspectingGatt: true, clearError: true);

    try {
      final report = await _service.inspectGatt(address);

      state = state.copyWith(isInspectingGatt: false, gattReport: report);
    } on PlatformException catch (e) {
      state = state.copyWith(
        isInspectingGatt: false,
        lastErrorMessage: e.message ?? 'GATT inspection failed.',
      );
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _service.dispose();
    super.dispose();
  }
}

class AppSettingsNotifier extends StateNotifier<AppSettingsState> {
  final HapticService _hapticService;

  AppSettingsNotifier(this._hapticService) : super(const AppSettingsState()) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();

    final haptics = prefs.getBool('haptics_enabled') ?? true;

    _hapticService.enabled = haptics;

    state = state.copyWith(
      hapticsEnabled: haptics,
      autoReconnectEnabled: prefs.getBool('auto_reconnect') ?? true,
      touchpadMouseMode: prefs.getBool('touchpad_mouse_mode') ?? false,
      onboardingCompleted: prefs.getBool('onboarding_completed') ?? false,
      lastDeviceAddress: prefs.getString('last_device_address'),
      lastDeviceName: prefs.getString('last_device_name'),
    );
  }

  Future<void> setHapticsEnabled(bool enabled) async {
    _hapticService.enabled = enabled;
    state = state.copyWith(hapticsEnabled: enabled);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('haptics_enabled', enabled);
  }

  Future<void> setAutoReconnectEnabled(bool enabled) async {
    state = state.copyWith(autoReconnectEnabled: enabled);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('auto_reconnect', enabled);
  }

  Future<void> setTouchpadMouseMode(bool enabled) async {
    state = state.copyWith(touchpadMouseMode: enabled);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('touchpad_mouse_mode', enabled);
  }

  Future<void> markOnboardingCompleted() async {
    state = state.copyWith(onboardingCompleted: true);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', true);
  }

  Future<void> saveLastDevice(BluetoothDeviceInfo device) async {
    state = state.copyWith(
      lastDeviceAddress: device.address,
      lastDeviceName: device.name,
    );

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('last_device_address', device.address);
    await prefs.setString('last_device_name', device.name);
  }
}

final hapticServiceProvider = Provider<HapticService>((ref) => HapticService());

final permissionServiceProvider = Provider<PermissionService>(
  (ref) => PermissionService(),
);

final bluetoothServiceProvider = Provider<BluetoothService>(
  (ref) => PlatformBluetoothService(),
);

final appSettingsProvider =
    StateNotifierProvider<AppSettingsNotifier, AppSettingsState>((ref) {
      return AppSettingsNotifier(ref.watch(hapticServiceProvider));
    });

final bluetoothStateProvider =
    StateNotifierProvider<BluetoothStateNotifier, BluetoothControllerState>((
      ref,
    ) {
      return BluetoothStateNotifier(
        service: ref.watch(bluetoothServiceProvider),
        haptics: ref.watch(hapticServiceProvider),
        onSaveLastDevice: (device) =>
            ref.read(appSettingsProvider.notifier).saveLastDevice(device),
      );
    });
