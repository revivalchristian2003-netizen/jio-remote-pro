import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionCheckResult {
  final bool allGranted;
  final bool permanentlyDenied;
  final Map<String, bool> breakdown;

  const PermissionCheckResult({
    required this.allGranted,
    required this.permanentlyDenied,
    required this.breakdown,
  });
}

class PermissionService {
  Future<PermissionCheckResult> checkBluetoothPermissions() async {
    if (kIsWeb) {
      return const PermissionCheckResult(
        allGranted: false,
        permanentlyDenied: false,
        breakdown: {'web_unsupported': false},
      );
    }

    if (Platform.isAndroid) {
      final scan = await Permission.bluetoothScan.status;
      final connect = await Permission.bluetoothConnect.status;
      final advertise = await Permission.bluetoothAdvertise.status;
      final location = await Permission.locationWhenInUse.status;

      // On Android 12+ (API 31+), Scan/Connect/Advertise are required;
      // On Android 9-11 (API 28-30), permission_handler marks BT permissions granted and requires Location.
      final btModernGranted = scan.isGranted && connect.isGranted && advertise.isGranted;
      final allGranted = btModernGranted || (scan.isGranted && connect.isGranted && location.isGranted);
      final anyPermanent = scan.isPermanentlyDenied ||
          connect.isPermanentlyDenied ||
          advertise.isPermanentlyDenied;

      return PermissionCheckResult(
        allGranted: allGranted,
        permanentlyDenied: anyPermanent,
        breakdown: {
          'BLUETOOTH_SCAN': scan.isGranted,
          'BLUETOOTH_CONNECT': connect.isGranted,
          'BLUETOOTH_ADVERTISE': advertise.isGranted,
          'LOCATION_LEGACY': location.isGranted,
        },
      );
    }

    if (Platform.isIOS) {
      final bt = await Permission.bluetooth.status;
      return PermissionCheckResult(
        allGranted: bt.isGranted,
        permanentlyDenied: bt.isPermanentlyDenied,
        breakdown: {'CORE_BLUETOOTH': bt.isGranted},
      );
    }

    return const PermissionCheckResult(
      allGranted: false,
      permanentlyDenied: false,
      breakdown: {},
    );
  }

  Future<PermissionCheckResult> requestBluetoothPermissions() async {
    if (kIsWeb) {
      return const PermissionCheckResult(
        allGranted: false,
        permanentlyDenied: false,
        breakdown: {'web_unsupported': false},
      );
    }

    if (Platform.isAndroid) {
      final statuses = await [
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
        Permission.bluetoothAdvertise,
        Permission.locationWhenInUse,
      ].request();

      final scan = statuses[Permission.bluetoothScan] ?? PermissionStatus.denied;
      final connect = statuses[Permission.bluetoothConnect] ?? PermissionStatus.denied;
      final advertise = statuses[Permission.bluetoothAdvertise] ?? PermissionStatus.denied;
      final location = statuses[Permission.locationWhenInUse] ?? PermissionStatus.denied;

      final btModernGranted = scan.isGranted && connect.isGranted && advertise.isGranted;
      final allGranted = btModernGranted || (scan.isGranted && connect.isGranted && location.isGranted);
      final anyPermanent = scan.isPermanentlyDenied ||
          connect.isPermanentlyDenied ||
          advertise.isPermanentlyDenied;

      return PermissionCheckResult(
        allGranted: allGranted,
        permanentlyDenied: anyPermanent,
        breakdown: {
          'BLUETOOTH_SCAN': scan.isGranted,
          'BLUETOOTH_CONNECT': connect.isGranted,
          'BLUETOOTH_ADVERTISE': advertise.isGranted,
          'LOCATION_LEGACY': location.isGranted,
        },
      );
    }

    if (Platform.isIOS) {
      final bt = await Permission.bluetooth.request();
      return PermissionCheckResult(
        allGranted: bt.isGranted,
        permanentlyDenied: bt.isPermanentlyDenied,
        breakdown: {'CORE_BLUETOOTH': bt.isGranted},
      );
    }

    return const PermissionCheckResult(
      allGranted: false,
      permanentlyDenied: false,
      breakdown: {},
    );
  }

  Future<bool> openSystemSettings() => openAppSettings();
}
