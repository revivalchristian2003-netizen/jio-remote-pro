# Bluetooth Compatibility & Protocol Report — JioFiber JMSD200A

- **Target STB:** Android TV / Model `JMSD200A` (`JioOS 2.0`, Build `JioSTB-JMSD200A-25.1.9`)
- **Stock Remote:** `JIO BLE Remote` (Firmware `A.0.3.A.1.16.26517`)

## 1. Android Support (`BluetoothHidDevice` — API 28+)
| Capability | Protocol / Usage | Status |
|---|---|---|
| D-Pad Up / Down / Left / Right | HID Keyboard (`0x07`: `0x52`, `0x51`, `0x50`, `0x4F`) | Supported via standard Android TV `Generic.kl` |
| OK / Select | HID Keyboard (`0x07`: `0x28` Enter) | Supported |
| Home / Back / Voice Search | HID Consumer (`0x0C`: `0x0223`, `0x0224`, `0x0221`) | Supported |
| Volume +/- & Mute | HID Consumer (`0x0C`: `0x00E9`, `0x00EA`, `0x00E2`) | Supported |
| Channel +/- & Digits `0–9` | HID Consumer (`0x009C`/`0x009D`) & Keyboard (`0x1E`–`0x27`) | Supported |
| Play/Pause, Rewind, Fast-Forward, Stop | HID Consumer (`0x00CD`, `0x00B4`, `0x00B3`, `0x00B7`) | Supported |
| Touchpad Cursor Mode | HID Mouse (`0x01/0x02` relative X/Y + button) | Supported |
| Phone Mic Raw PCM Audio Stream | Proprietary Jio BLE GATT audio profile (`A.0.3.A.1.16.26517`) | **Requires hardware packet inspection**; triggers STB `AC Search` instead |
| OTT App Direct Launch Keys | Vendor-specific scancodes | **Requires hardware verification** on `JMSD200A` |

## 2. iOS Support (`CoreBluetooth`)
- **Hard Apple OS Restriction:** `CBPeripheralManager` on iOS explicitly blocks publishing or advertising the Bluetooth SIG HID Service (`0x1812`), and iOS provides no public Classic Bluetooth HID Device API.
- **What iOS Does Support in This App:** Real `CBCentralManager` BLE scanning, connection, and live `CBPeripheral` GATT service/characteristic inspection (`inspectGatt`) so you can verify whether a target firmware exposes any non-HID GATT control service. Direct HID remote control requires Android or an external BLE HID bridge microcontroller (e.g., ESP32-C3).

## 3. Environment & Verification Notes
- Built and statically structured in a cloud Node.js sandbox where Flutter, Android SDK, Xcode, and physical Bluetooth hardware are absent.
- Running `flutter analyze`, `flutter test`, and `flutter build apk --release` is automated via `.github/workflows/build-android-apk.yml`.
- Physical pairing against a live `JMSD200A` STB must be verified on real Android hardware.
