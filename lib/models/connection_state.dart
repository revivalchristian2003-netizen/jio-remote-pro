enum BtConnectionState {
  disconnected,
  scanning,
  pairing,
  connecting,
  connected,
  disconnecting,
  reconnecting,
  failed,
  unsupported,
}

extension BtConnectionStateX on BtConnectionState {
  static BtConnectionState fromString(String? raw) {
    switch (raw) {
      case 'scanning':
        return BtConnectionState.scanning;
      case 'pairing':
        return BtConnectionState.pairing;
      case 'connecting':
        return BtConnectionState.connecting;
      case 'connected':
        return BtConnectionState.connected;
      case 'disconnecting':
        return BtConnectionState.disconnecting;
      case 'reconnecting':
        return BtConnectionState.reconnecting;
      case 'failed':
        return BtConnectionState.failed;
      case 'unsupported':
        return BtConnectionState.unsupported;
      default:
        return BtConnectionState.disconnected;
    }
  }

  String get displayLabel {
    switch (this) {
      case BtConnectionState.disconnected:
        return 'DISCONNECTED';
      case BtConnectionState.scanning:
        return 'SCANNING';
      case BtConnectionState.pairing:
        return 'PAIRING';
      case BtConnectionState.connecting:
        return 'CONNECTING';
      case BtConnectionState.connected:
        return 'CONNECTED';
      case BtConnectionState.disconnecting:
        return 'DISCONNECTING';
      case BtConnectionState.reconnecting:
        return 'RECONNECTING';
      case BtConnectionState.failed:
        return 'CONNECTION FAILED';
      case BtConnectionState.unsupported:
        return 'PLATFORM LIMITED';
    }
  }

  bool get isConnected => this == BtConnectionState.connected;
}
