import Foundation
import CoreBluetooth

/// Native iOS CoreBluetooth Central manager for JIO REMOTE PRO.
///
/// Important iOS Platform Constraint:
/// Apple iOS blocks third-party apps from publishing or advertising the Bluetooth SIG
/// HID Service (0x1812) via CBPeripheralManager and exposes no public Classic Bluetooth HID API.
/// Therefore, on iOS, this manager legitimately scans BLE peripherals and inspects real GATT
/// services on the target device, while clearly reporting the iOS HID peripheral limitation
/// unless a compatible writable non-HID GATT remote control characteristic is verified on the STB.
final class CoreBluetoothManager: NSObject, CBCentralManagerDelegate, CBPeripheralDelegate {
    private let eventSink: ([String: Any?]) -> Void
    private var centralManager: CBCentralManager?
    private var peripheralsById: [String: CBPeripheral] = [:]
    private var connectedPeripheral: CBPeripheral?
    private var discoveredServicesReport: [[String: Any?]] = []
    private var pendingInspectionCompletion: ((Result<[String: Any?], Error>) -> Void)?
    private var connectionTimeoutTimer: Timer?
    private var scanTimeoutTimer: Timer?
    private var currentState: String = "disconnected"
    private var isScanning: Bool = false

    init(eventSink: @escaping ([String: Any?]) -> Void) {
        self.eventSink = eventSink
        super.init()
        self.centralManager = CBCentralManager(delegate: self, queue: .main)
    }

    func getStatus() -> [String: Any?] {
        let managerState = centralManager?.state ?? .unknown
        let btEnabled = managerState == .poweredOn
        let hasPerms: Bool
        if #available(iOS 13.1, *) {
            hasPerms = CBCentralManager.authorization == .allowedAlways
        } else {
            hasPerms = managerState != .unauthorized
        }

        return [
            "platform": "ios",
            "bluetoothSupported": managerState != .unsupported,
            "bluetoothEnabled": btEnabled,
            "hidProfileSupported": false,
            "hidAppRegistered": false,
            "hasPermissions": hasPerms,
            "connectionState": currentState,
            "isScanning": isScanning,
            "iosLimitationReason": "Apple iOS restricts CoreBluetooth peripheral emulation of Bluetooth HID (UUID 0x1812). Direct BLE GATT inspection is supported, while native HID remote control requires Android or an external BLE HID bridge.",
            "connectedDevice": connectedPeripheral.map { peripheralToMap($0, rssi: -50) },
            "supportedCommands": [String]()
        ]
    }

    func startScan() -> Result<Bool, Error> {
        guard let central = centralManager else {
            return .failure(NSError(domain: "JioRemotePro", code: 1, userInfo: [NSLocalizedDescriptionKey: "CoreBluetooth manager not initialized."]))
        }
        guard central.state == .poweredOn else {
            return .failure(NSError(domain: "JioRemotePro", code: 2, userInfo: [NSLocalizedDescriptionKey: "Bluetooth is not powered on (state: \(central.state.rawValue))."]))
        }

        stopScan()
        peripheralsById.removeAll()
        isScanning = true
        updateState("scanning")

        central.scanForPeripherals(withServices: nil, options: [CBCentralManagerScanOptionAllowDuplicatesKey: false])
        scanTimeoutTimer = Timer.scheduledTimer(withTimeInterval: 15.0, repeats: false) { [weak self] _ in
            self?.stopScan()
        }
        return .success(true)
    }

    func stopScan() {
        scanTimeoutTimer?.invalidate()
        scanTimeoutTimer = nil
        if isScanning {
            centralManager?.stopScan()
            isScanning = false
            if currentState == "scanning" {
                updateState(connectedPeripheral != nil ? "connected" : "disconnected")
            }
        }
    }

    func connect(address: String) -> Result<Bool, Error> {
        guard let central = centralManager, central.state == .poweredOn else {
            return .failure(NSError(domain: "JioRemotePro", code: 3, userInfo: [NSLocalizedDescriptionKey: "Bluetooth is not powered on."]))
        }
        guard let peripheral = peripheralsById[address] else {
            return .failure(NSError(domain: "JioRemotePro", code: 4, userInfo: [NSLocalizedDescriptionKey: "Peripheral \(address) was not found in scan results."]))
        }

        stopScan()
        updateState("connecting", peripheral: peripheral)
        peripheral.delegate = self

        connectionTimeoutTimer?.invalidate()
        connectionTimeoutTimer = Timer.scheduledTimer(withTimeInterval: 12.0, repeats: false) { [weak self] _ in
            guard let self = self, self.currentState == "connecting" else { return }
            self.centralManager?.cancelPeripheralConnection(peripheral)
            self.updateState("failed", peripheral: peripheral, reason: "CoreBluetooth GATT connection timed out after 12s.")
        }

        central.connect(peripheral, options: nil)
        return .success(true)
    }

    func disconnect() -> Bool {
        connectionTimeoutTimer?.invalidate()
        connectionTimeoutTimer = nil
        guard let peripheral = connectedPeripheral else { return true }
        centralManager?.cancelPeripheralConnection(peripheral)
        return true
    }

    func inspectGatt(address: String, completion: @escaping (Result<[String: Any?], Error>) -> Void) {
        if let connected = connectedPeripheral, connected.identifier.uuidString == address {
            pendingInspectionCompletion = completion
            discoveredServicesReport.removeAll()
            connected.delegate = self
            connected.discoverServices(nil)
            return
        }
        completion(.failure(NSError(
            domain: "JioRemotePro",
            code: 5,
            userInfo: [NSLocalizedDescriptionKey: "Connect to peripheral \(address) via BLE first to inspect its GATT services."]
        )))
    }

    func sendCommand(_ command: String) -> Result<Bool, Error> {
        return .failure(NSError(
            domain: "JioRemotePro",
            code: 6,
            userInfo: [NSLocalizedDescriptionKey: "Unsupported on iOS: CoreBluetooth cannot emulate a Bluetooth HID remote (0x1812) to send '\(command)', and no verified non-HID GATT remote characteristic is documented for JioOS 2.0 JMSD200A."]
        ))
    }

    // MARK: - CBCentralManagerDelegate

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if central.state != .poweredOn {
            isScanning = false
            connectedPeripheral = nil
            updateState("disconnected", reason: "iOS Bluetooth state changed: \(central.state.rawValue)")
        }
        eventSink([
            "type": "adapter_status",
            "status": getStatus()
        ])
    }

    func centralManager(
        _ central: CBCentralManager,
        didDiscover peripheral: CBPeripheral,
        advertisementData: [String: Any],
        rssi RSSI: NSNumber
    ) {
        let id = peripheral.identifier.uuidString
        peripheralsById[id] = peripheral
        let advName = advertisementData[CBAdvertisementDataLocalNameKey] as? String
        let map = peripheralToMap(peripheral, rssi: RSSI.intValue, overrideName: advName)
        eventSink([
            "type": "device_discovered",
            "device": map
        ])
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        connectionTimeoutTimer?.invalidate()
        connectionTimeoutTimer = nil
        connectedPeripheral = peripheral
        peripheral.delegate = self
        discoveredServicesReport.removeAll()
        peripheral.discoverServices(nil)
        updateState("connected", peripheral: peripheral)
    }

    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        connectionTimeoutTimer?.invalidate()
        connectionTimeoutTimer = nil
        updateState("failed", peripheral: peripheral, reason: error?.localizedDescription ?? "CoreBluetooth connection failed.")
    }

    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        connectionTimeoutTimer?.invalidate()
        connectionTimeoutTimer = nil
        connectedPeripheral = nil
        updateState("disconnected", peripheral: peripheral, reason: error?.localizedDescription ?? "Peripheral disconnected.")
    }

    // MARK: - CBPeripheralDelegate

    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        if let error = error {
            pendingInspectionCompletion?(.failure(error))
            pendingInspectionCompletion = nil
            return
        }
        guard let services = peripheral.services, !services.isEmpty else {
            finishInspection(for: peripheral)
            return
        }
        for service in services {
            peripheral.discoverCharacteristics(nil, for: service)
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        let chars: [[String: Any]] = (service.characteristics ?? []).map { ch in
            [
                "uuid": ch.uuid.uuidString.lowercased(),
                "properties": decodeProperties(ch.properties)
            ]
        }
        discoveredServicesReport.append([
            "uuid": service.uuid.uuidString.lowercased(),
            "label": service.uuid.uuidString == "1812" ? "Human Interface Device (HOGP)" : "GATT Service",
            "characteristics": chars
        ])

        let totalExpected = peripheral.services?.count ?? 0
        if discoveredServicesReport.count >= totalExpected {
            finishInspection(for: peripheral)
        }
    }

    private func finishInspection(for peripheral: CBPeripheral) {
        let exposesHid = (peripheral.services ?? []).contains { $0.uuid.uuidString.lowercased() == "1812" }
        let report: [String: Any?] = [
            "deviceAddress": peripheral.identifier.uuidString,
            "deviceName": peripheral.name ?? "Unknown BLE Device",
            "exposesHidService": exposesHid,
            "serviceCount": discoveredServicesReport.count,
            "services": discoveredServicesReport
        ]
        pendingInspectionCompletion?(.success(report))
        pendingInspectionCompletion = nil
    }

    private func decodeProperties(_ props: CBCharacteristicProperties) -> [String] {
        var list: [String] = []
        if props.contains(.read) { list.append("READ") }
        if props.contains(.write) { list.append("WRITE") }
        if props.contains(.writeWithoutResponse) { list.append("WRITE_NO_RESPONSE") }
        if props.contains(.notify) { list.append("NOTIFY") }
        if props.contains(.indicate) { list.append("INDICATE") }
        return list
    }

    private func peripheralToMap(_ peripheral: CBPeripheral, rssi: Int, overrideName: String? = nil) -> [String: Any?] {
        let name = (overrideName?.isEmpty == false ? overrideName : peripheral.name) ?? "Unknown BLE Device"
        let lower = name.lowercased()
        let isLikelyTarget = lower.contains("jmsd200a") || lower.contains("jio") || lower.contains("android tv") || lower.contains("stb")
        return [
            "name": name,
            "address": peripheral.identifier.uuidString,
            "rssi": rssi,
            "bondState": "unknown",
            "transport": "BLE",
            "isLikelyJioStb": isLikelyTarget
        ]
    }

    private func updateState(_ state: String, peripheral: CBPeripheral? = nil, reason: String? = nil) {
        currentState = state
        eventSink([
            "type": "connection_state",
            "state": state,
            "reason": reason,
            "device": peripheral.map { peripheralToMap($0, rssi: -50) }
        ])
    }
}
