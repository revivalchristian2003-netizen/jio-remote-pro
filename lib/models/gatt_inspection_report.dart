class GattCharacteristicInfo {
  final String uuid;
  final List<String> properties;

  const GattCharacteristicInfo({
    required this.uuid,
    required this.properties,
  });

  factory GattCharacteristicInfo.fromMap(Map<dynamic, dynamic> map) {
    final props = (map['properties'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        const <String>[];
    return GattCharacteristicInfo(
      uuid: (map['uuid'] as String?) ?? '',
      properties: props,
    );
  }
}

class GattServiceInfo {
  final String uuid;
  final String label;
  final List<GattCharacteristicInfo> characteristics;

  const GattServiceInfo({
    required this.uuid,
    required this.label,
    required this.characteristics,
  });

  factory GattServiceInfo.fromMap(Map<dynamic, dynamic> map) {
    final chars = (map['characteristics'] as List<dynamic>?)
            ?.whereType<Map<dynamic, dynamic>>()
            .map(GattCharacteristicInfo.fromMap)
            .toList() ??
        const <GattCharacteristicInfo>[];
    return GattServiceInfo(
      uuid: (map['uuid'] as String?) ?? '',
      label: (map['label'] as String?) ?? 'Unknown Service',
      characteristics: chars,
    );
  }
}

class GattInspectionReport {
  final String deviceAddress;
  final String deviceName;
  final bool exposesHidService;
  final int serviceCount;
  final List<GattServiceInfo> services;

  const GattInspectionReport({
    required this.deviceAddress,
    required this.deviceName,
    required this.exposesHidService,
    required this.serviceCount,
    required this.services,
  });

  factory GattInspectionReport.fromMap(Map<dynamic, dynamic> map) {
    final services = (map['services'] as List<dynamic>?)
            ?.whereType<Map<dynamic, dynamic>>()
            .map(GattServiceInfo.fromMap)
            .toList() ??
        const <GattServiceInfo>[];
    return GattInspectionReport(
      deviceAddress: (map['deviceAddress'] as String?) ?? '',
      deviceName: (map['deviceName'] as String?) ?? 'Unknown',
      exposesHidService: (map['exposesHidService'] as bool?) ?? false,
      serviceCount: (map['serviceCount'] as num?)?.toInt() ?? services.length,
      services: services,
    );
  }
}
