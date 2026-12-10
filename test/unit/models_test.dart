import 'package:flutter_test/flutter_test.dart';
import 'package:jio_remote_pro/models/bluetooth_device_info.dart';
import 'package:jio_remote_pro/models/connection_state.dart';
import 'package:jio_remote_pro/models/gatt_inspection_report.dart';
import 'package:jio_remote_pro/models/remote_command.dart';
import 'package:jio_remote_pro/services/bluetooth/bluetooth_service.dart';

void main() {
  group('Domain Models', () {
    test('BluetoothDeviceInfo parses map and detects bonded state', () {
      final dev = BluetoothDeviceInfo.fromMap({
        'name': 'Android TV JMSD200A',
        'address': 'AA:BB:CC:11:22:33',
        'rssi': -48,
        'bondState': 'bonded',
        'transport': 'CLASSIC_OR_DUAL',
        'isLikelyJioStb': true,
      });

      expect(dev.name, 'Android TV JMSD200A');
      expect(dev.address, 'AA:BB:CC:11:22:33');
      expect(dev.rssi, -48);
      expect(dev.isBonded, isTrue);
      expect(dev.isLikelyJioStb, isTrue);
    });

    test('BtConnectionState parses all lifecycle states accurately', () {
      expect(BtConnectionStateX.fromString('disconnected'),
          BtConnectionState.disconnected);
      expect(
          BtConnectionStateX.fromString('scanning'), BtConnectionState.scanning);
      expect(BtConnectionStateX.fromString('pairing'), BtConnectionState.pairing);
      expect(BtConnectionStateX.fromString('connecting'),
          BtConnectionState.connecting);
      expect(BtConnectionStateX.fromString('connected').isConnected, isTrue);
      expect(BtConnectionStateX.fromString('failed'), BtConnectionState.failed);
      expect(BtConnectionStateX.fromString('unknown_value'),
          BtConnectionState.disconnected);
    });

    test('GattInspectionReport decodes services and characteristics', () {
      final report = GattInspectionReport.fromMap({
        'deviceAddress': 'AA:BB:CC:11:22:33',
        'deviceName': 'JMSD200A',
        'exposesHidService': true,
        'serviceCount': 1,
        'services': [
          {
            'uuid': '00001812-0000-1000-8000-00805f9b34fb',
            'label': 'Human Interface Device (HOGP)',
            'characteristics': [
              {
                'uuid': '00002a4d-0000-1000-8000-00805f9b34fb',
                'properties': ['READ', 'NOTIFY']
              }
            ]
          }
        ]
      });

      expect(report.exposesHidService, isTrue);
      expect(report.services.length, 1);
      expect(report.services.first.characteristics.first.properties,
          ['READ', 'NOTIFY']);
    });

    test('BluetoothAdapterStatus parses iOS limitation field', () {
      final status = BluetoothAdapterStatus.fromMap({
        'platform': 'ios',
        'bluetoothSupported': true,
        'bluetoothEnabled': true,
        'hidProfileSupported': false,
        'hidAppRegistered': false,
        'hasPermissions': true,
        'connectionState': 'disconnected',
        'isScanning': false,
        'iosLimitationReason': 'CoreBluetooth blocks 0x1812 HID peripheral.',
      });

      expect(status.platform, 'ios');
      expect(status.hidProfileSupported, isFalse);
      expect(status.iosLimitationReason, contains('0x1812'));
    });

    test('All RemoteCommand entries expose non-empty wire names', () {
      for (final cmd in RemoteCommand.values) {
        expect(cmd.wireName, isNotEmpty);
        expect(cmd.label, isNotEmpty);
      }
    });
  });
}
