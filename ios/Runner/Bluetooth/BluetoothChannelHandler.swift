import Foundation
import Flutter

final class BluetoothChannelHandler: NSObject, FlutterStreamHandler {
    private var eventSink: FlutterEventSink?
    private lazy var manager: CoreBluetoothManager = CoreBluetoothManager { [weak self] event in
        self?.eventSink?(event)
    }

    private let methodChannel: FlutterMethodChannel
    private let eventChannel: FlutterEventChannel

    init(messenger: FlutterBinaryMessenger) {
        self.methodChannel = FlutterMethodChannel(name: "com.jioremotepro/bluetooth", binaryMessenger: messenger)
        self.eventChannel = FlutterEventChannel(name: "com.jioremotepro/bluetooth_events", binaryMessenger: messenger)
        super.init()
        self.eventChannel.setStreamHandler(self)
        self.methodChannel.setMethodCallHandler(handle)
    }

    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        self.eventSink = events
        events([
            "type": "adapter_status",
            "status": manager.getStatus()
        ])
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        self.eventSink = nil
        return nil
    }

    private func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
        let args = call.arguments as? [String: Any]
        switch call.method {
        case "getStatus":
            result(manager.getStatus())
        case "getBondedDevices":
            result([[String: Any?]]())
        case "startScan":
            switch manager.startScan() {
            case .success(let ok): result(ok)
            case .failure(let err): result(FlutterError(code: "SCAN_ERROR", message: err.localizedDescription, details: nil))
            }
        case "stopScan":
            manager.stopScan()
            result(true)
        case "pairDevice":
            result(FlutterError(
                code: "IOS_PAIRING_MANAGED_BY_OS",
                message: "iOS manages Bluetooth HID pairing at the OS level and does not allow third-party HID peripheral emulation.",
                details: nil
            ))
        case "connect":
            guard let address = args?["address"] as? String else {
                result(FlutterError(code: "INVALID_ARGS", message: "Device address is required.", details: nil))
                return
            }
            switch manager.connect(address: address) {
            case .success(let ok): result(ok)
            case .failure(let err): result(FlutterError(code: "CONNECT_ERROR", message: err.localizedDescription, details: nil))
            }
        case "reconnect":
            result(FlutterError(code: "RECONNECT_ERROR", message: "Select a discovered BLE device to reconnect on iOS.", details: nil))
        case "disconnect":
            result(manager.disconnect())
        case "sendCommand":
            let cmd = (args?["command"] as? String) ?? ""
            switch manager.sendCommand(cmd) {
            case .success(let ok): result(ok)
            case .failure(let err): result(FlutterError(code: "IOS_HID_UNSUPPORTED", message: err.localizedDescription, details: nil))
            }
        case "sendPointerMove":
            result(FlutterError(code: "IOS_HID_UNSUPPORTED", message: "BLE HID Mouse emulation is blocked by Apple iOS CoreBluetooth.", details: nil))
        case "inspectGatt":
            guard let address = args?["address"] as? String else {
                result(FlutterError(code: "INVALID_ARGS", message: "Device address is required.", details: nil))
                return
            }
            manager.inspectGatt(address: address) { inspectResult in
                switch inspectResult {
                case .success(let report): result(report)
                case .failure(let err): result(FlutterError(code: "GATT_INSPECT_ERROR", message: err.localizedDescription, details: nil))
                }
            }
        default:
            result(FlutterMethodNotImplemented)
        }
    }
}
