class BluetoothDeviceInfo {
  final String name;
  final String address;
  final int rssi;
  final String bondState;
  final String transport;
  final bool isLikelyJioStb;

  const BluetoothDeviceInfo({
    required this.name,
    required this.address,
    required this.rssi,
    required this.bondState,
    required this.transport,
    required this.isLikelyJioStb,
  });

  bool get isBonded => bondState == 'bonded';

  factory BluetoothDeviceInfo.fromMap(Map<dynamic, dynamic> map) {
    return BluetoothDeviceInfo(
      name: (map['name'] as String?) ?? 'Unknown Bluetooth Device',
      address: (map['address'] as String?) ?? '',
      rssi: (map['rssi'] as num?)?.toInt() ?? -70,
      bondState: (map['bondState'] as String?) ?? 'none',
      transport: (map['transport'] as String?) ?? 'UNKNOWN',
      isLikelyJioStb: (map['isLikelyJioStb'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'address': address,
        'rssi': rssi,
        'bondState': bondState,
        'transport': transport,
        'isLikelyJioStb': isLikelyJioStb,
      };
}
