# JIO REMOTE PRO

Direct Bluetooth-only remote control application for the **JioFiber JMSD200A Android TV** set-top box (`JioOS 2.0`, build `JioSTB-JMSD200A-25.1.9`).

- **Zero Wi-Fi / Zero Internet:** Communicates strictly over direct Bluetooth.
- **Android Engine (`Kotlin`):** Native `BluetoothHidDevice` (`API 28+`) registering as a standard Consumer Control (`0x0C`) + Keyboard (`0x07`) + Mouse (`0x01/0x02`) remote control peripheral, plus live `BluetoothGatt` service inspection.
- **iOS Engine (`Swift`):** Native `CoreBluetooth` (`CBCentralManager`) scanner and GATT service inspector, with transparent reporting of Apple's OS-level block on third-party BLE HID (`0x1812`) peripheral emulation.
- **All 18 Screens Included:** Splash, Onboarding, Bluetooth Permissions, Discovery, Pairing, Connection Progress, Connection Success, Main Remote Dashboard, Gesture Touchpad, Voice Remote, Numeric Keypad, Media Control, App Shortcuts, Device Info, Settings, Connection Failure, Reconnection, and Help & Troubleshooting.

---

## How to Get Your Downloadable `app-release.apk` (No Local Android Studio Needed)

1. Push this repository to **GitHub**.
2. Open the **Actions** tab in your GitHub repository.
3. Select **Build JIO REMOTE PRO Android APK** (it runs automatically on push, or click **Run workflow**).
4. Once complete, scroll to **Artifacts** and download **`jio-remote-pro-app-release-apk`**.
5. Unzip and install `app-release.apk` on your Android 9+ smartphone.

---

## How to Build Locally

### Prerequisites
- Flutter SDK (`3.24+`)
- Java 17 JDK & Android SDK (API 35)
- (For iOS) macOS + Xcode 15+ + CocoaPods

### Android Release APK
```bash
cd jio_remote_pro
flutter pub get
flutter analyze
flutter test
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

### iOS Release IPA (macOS only)
```bash
cd jio_remote_pro
flutter pub get
flutter build ipa --release
# Output: build/ios/ipa/
```

---

## Pairing with JioFiber JMSD200A

1. On your Jio STB (`JMSD200A`), open **Settings → Remotes & Accessories → Add accessory**.
2. Open **JIO REMOTE PRO** on your Android phone, grant Bluetooth permissions, and scan for devices.
3. Select your **Android TV / JMSD200A** device, tap **Pair & Connect**, and confirm the pairing prompt on your TV screen if displayed.
4. Once the live indicator turns **CONNECTED**, all D-Pad, OK, Home, Back, Menu, Volume, Mute, Channel, Media, Keypad, and Touchpad controls operate directly over Bluetooth.
