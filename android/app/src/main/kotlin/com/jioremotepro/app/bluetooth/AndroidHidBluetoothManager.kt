package com.jioremotepro.app.bluetooth

import android.Manifest
import android.annotation.SuppressLint
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothHidDevice
import android.bluetooth.BluetoothHidDeviceAppSdpSettings
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothProfile
import android.bluetooth.le.BluetoothLeScanner
import android.bluetooth.le.ScanCallback
import android.bluetooth.le.ScanResult
import android.bluetooth.le.ScanSettings
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import androidx.core.content.ContextCompat
import java.util.concurrent.Executors

/**
 * Native Android Bluetooth HID Device & Discovery Engine for JioFiber JMSD200A (Android TV 11 / JioOS 2.0).
 *
 * Uses Android's official BluetoothHidDevice profile (API 28+) so the phone registers as a
 * standard Bluetooth Remote Control HID peripheral (Consumer Control + Keyboard + Mouse).
 * Connection state is driven strictly by real OS callbacks; never simulated.
 */
class AndroidHidBluetoothManager(
    private val context: Context,
    private val eventSink: (Map<String, Any?>) -> Unit
) {
    private val bluetoothManager: BluetoothManager? =
        context.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager
    private val bluetoothAdapter: BluetoothAdapter? = bluetoothManager?.adapter
    private val mainHandler = Handler(Looper.getMainLooper())
    private val hidExecutor = Executors.newSingleThreadExecutor()
    private val gattInspector = GattInspector(context)

    private var hidDevice: BluetoothHidDevice? = null
    private var isHidAppRegistered = false
    private var connectedDevice: BluetoothDevice? = null
    private var pendingTargetDevice: BluetoothDevice? = null
    private var lastConnectedAddress: String? = null
    private var currentState: String = "disconnected"
    private var isScanning = false
    private var receiversRegistered = false

    private val discoveredDevices = linkedMapOf<String, Map<String, Any?>>()

    private var connectionTimeoutRunnable: Runnable? = null
    private var scanTimeoutRunnable: Runnable? = null
    private var pendingPairCallback: ((Result<Boolean>) -> Unit)? = null
    private var pendingPairAddress: String? = null

    private val bleScanner: BluetoothLeScanner?
        get() = bluetoothAdapter?.bluetoothLeScanner

    private val bleScanCallback = object : ScanCallback() {
        @SuppressLint("MissingPermission")
        override fun onScanResult(callbackType: Int, result: ScanResult) {
            if (!hasConnectPermission()) return
            val device = result.device ?: return
            recordDiscoveredDevice(device, result.rssi, isBle = true)
        }

        override fun onScanFailed(errorCode: Int) {
            emitError("BLE_SCAN_FAILED", "BLE scanner error code: $errorCode")
        }
    }

    private val btBroadcastReceiver = object : BroadcastReceiver() {
        @SuppressLint("MissingPermission")
        override fun onReceive(ctx: Context?, intent: Intent?) {
            val action = intent?.action ?: return
            when (action) {
                BluetoothAdapter.ACTION_STATE_CHANGED -> {
                    val state = intent.getIntExtra(BluetoothAdapter.EXTRA_STATE, BluetoothAdapter.ERROR)
                    if (state == BluetoothAdapter.STATE_OFF || state == BluetoothAdapter.STATE_TURNING_OFF) {
                        handleUnexpectedDisconnect("Bluetooth radio turned off.")
                    } else if (state == BluetoothAdapter.STATE_ON) {
                        emitAdapterStatus()
                        ensureHidProfileProxy()
                    }
                }

                BluetoothDevice.ACTION_FOUND -> {
                    if (!hasConnectPermission()) return
                    val device = getParcelableDevice(intent) ?: return
                    val rssi = intent.getShortExtra(BluetoothDevice.EXTRA_RSSI, (-70).toShort()).toInt()
                    recordDiscoveredDevice(device, rssi, isBle = false)
                }

                BluetoothAdapter.ACTION_DISCOVERY_FINISHED -> {
                    if (isScanning) {
                        stopScanInternal()
                    }
                }

                BluetoothDevice.ACTION_BOND_STATE_CHANGED -> {
                    if (!hasConnectPermission()) return
                    val device = getParcelableDevice(intent) ?: return
                    val bondState = intent.getIntExtra(BluetoothDevice.EXTRA_BOND_STATE, BluetoothDevice.BOND_NONE)
                    val prevState = intent.getIntExtra(BluetoothDevice.EXTRA_PREVIOUS_BOND_STATE, BluetoothDevice.BOND_NONE)

                    recordDiscoveredDevice(device, -60, isBle = false)

                    if (device.address == pendingPairAddress) {
                        when (bondState) {
                            BluetoothDevice.BOND_BONDED -> {
                                pendingPairCallback?.invoke(Result.success(true))
                                clearPairCallback()
                            }
                            BluetoothDevice.BOND_NONE -> {
                                if (prevState == BluetoothDevice.BOND_BONDING) {
                                    pendingPairCallback?.invoke(
                                        Result.failure(IllegalStateException("Bluetooth pairing was rejected or timed out."))
                                    )
                                    clearPairCallback()
                                    updateState("failed", reason = "Bluetooth pairing failed or was declined on the STB.")
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private val hidCallback = object : BluetoothHidDevice.Callback() {
        @SuppressLint("MissingPermission")
        override fun onAppStatusChanged(pluggedDevice: BluetoothDevice?, registered: Boolean) {
            isHidAppRegistered = registered
            emitEvent(
                mapOf(
                    "type" to "hid_registration",
                    "registered" to registered,
                    "pluggedDeviceAddress" to pluggedDevice?.address
                )
            )
            if (registered && pendingTargetDevice != null) {
                val target = pendingTargetDevice
                pendingTargetDevice = null
                if (target != null) {
                    connectHidInternal(target)
                }
            }
        }

        @SuppressLint("MissingPermission")
        override fun onConnectionStateChanged(device: BluetoothDevice?, state: Int) {
            mainHandler.post {
                cancelConnectionTimeout()
                when (state) {
                    BluetoothProfile.STATE_CONNECTING -> {
                        updateState("connecting", device = device)
                    }
                    BluetoothProfile.STATE_CONNECTED -> {
                        connectedDevice = device
                        lastConnectedAddress = device?.address
                        updateState("connected", device = device)
                    }
                    BluetoothProfile.STATE_DISCONNECTING -> {
                        updateState("disconnecting", device = device)
                    }
                    BluetoothProfile.STATE_DISCONNECTED -> {
                        val wasConnected = currentState == "connected" || currentState == "connecting"
                        connectedDevice = null
                        if (wasConnected) {
                            updateState(
                                "disconnected",
                                device = device,
                                reason = "Disconnected from ${device?.name ?: device?.address ?: "device"}."
                            )
                        }
                    }
                }
            }
        }
    }

    private val profileListener = object : BluetoothProfile.ServiceListener {
        @SuppressLint("MissingPermission")
        override fun onServiceConnected(profile: Int, proxy: BluetoothProfile) {
            if (profile == BluetoothProfile.HID_DEVICE && proxy is BluetoothHidDevice) {
                hidDevice = proxy
                registerHidAppInternal()
            }
        }

        override fun onServiceDisconnected(profile: Int) {
            if (profile == BluetoothProfile.HID_DEVICE) {
                hidDevice = null
                isHidAppRegistered = false
                handleUnexpectedDisconnect("Android Bluetooth HID profile service disconnected.")
            }
        }
    }

    init {
        registerReceivers()
        if (hasConnectPermission() && isBluetoothEnabled()) {
            ensureHidProfileProxy()
        }
    }

    fun getStatus(): Map<String, Any?> {
        val adapter = bluetoothAdapter
        val dev = connectedDevice
        return mapOf(
            "platform" to "android",
            "bluetoothSupported" to (adapter != null),
            "bluetoothEnabled" to (adapter?.isEnabled == true),
            "hidProfileSupported" to true,
            "hidAppRegistered" to isHidAppRegistered,
            "hasPermissions" to hasAllRequiredPermissions(),
            "connectionState" to currentState,
            "isScanning" to isScanning,
            "connectedDevice" to if (dev != null && hasConnectPermission()) deviceToMap(dev, -50, isBle = false) else null,
            "supportedCommands" to HidKeyMapper.supportedCommandNames()
        )
    }

    fun hasAllRequiredPermissions(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            hasPermission(Manifest.permission.BLUETOOTH_SCAN) &&
                hasPermission(Manifest.permission.BLUETOOTH_CONNECT) &&
                hasPermission(Manifest.permission.BLUETOOTH_ADVERTISE)
        } else {
            hasPermission(Manifest.permission.ACCESS_FINE_LOCATION)
        }
    }

    private fun hasConnectPermission(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            hasPermission(Manifest.permission.BLUETOOTH_CONNECT)
        } else {
            true
        }
    }

    private fun hasScanPermission(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            hasPermission(Manifest.permission.BLUETOOTH_SCAN)
        } else {
            hasPermission(Manifest.permission.ACCESS_FINE_LOCATION)
        }
    }

    private fun hasPermission(permission: String): Boolean {
        return ContextCompat.checkSelfPermission(context, permission) == PackageManager.PERMISSION_GRANTED
    }

    fun isBluetoothAvailable(): Boolean = bluetoothAdapter != null
    fun isBluetoothEnabled(): Boolean = bluetoothAdapter?.isEnabled == true

    @SuppressLint("MissingPermission")
    fun getBondedDevices(): List<Map<String, Any?>> {
        if (!hasConnectPermission() || bluetoothAdapter == null) return emptyList()
        return bluetoothAdapter.bondedDevices.orEmpty().map { device ->
            deviceToMap(device, -55, isBle = false)
        }
    }

    @SuppressLint("MissingPermission")
    fun startScan(): Result<Boolean> {
        val adapter = bluetoothAdapter
            ?: return Result.failure(IllegalStateException("Bluetooth hardware is not available on this device."))
        if (!adapter.isEnabled) {
            return Result.failure(IllegalStateException("Bluetooth is turned off. Please enable Bluetooth."))
        }
        if (!hasScanPermission() || !hasConnectPermission()) {
            return Result.failure(SecurityException("Bluetooth scan/connect permissions have not been granted."))
        }

        stopScanInternal()
        discoveredDevices.clear()

        // Include already bonded devices first (e.g. previously paired JMSD200A / Android TV)
        for (bonded in adapter.bondedDevices.orEmpty()) {
            recordDiscoveredDevice(bonded, -55, isBle = false)
        }

        isScanning = true
        updateState("scanning")

        // Classic discovery detects Android TV / JMSD200A Bluetooth Classic SDP & HID host visibility
        if (adapter.isDiscovering) {
            adapter.cancelDiscovery()
        }
        adapter.startDiscovery()

        // BLE scan detects low-energy advertisements (e.g., JIO BLE Remote or STB BLE beacons)
        try {
            val settings = ScanSettings.Builder()
                .setScanMode(ScanSettings.SCAN_MODE_LOW_LATENCY)
                .build()
            bleScanner?.startScan(null, settings, bleScanCallback)
        } catch (_: Exception) {
            // Classic discovery continues even if BLE scanner throws on certain OEMs
        }

        scanTimeoutRunnable = Runnable {
            if (isScanning) {
                stopScanInternal()
            }
        }
        mainHandler.postDelayed(scanTimeoutRunnable!!, 15_000L)
        return Result.success(true)
    }

    @SuppressLint("MissingPermission")
    fun stopScan() {
        stopScanInternal()
    }

    @SuppressLint("MissingPermission")
    private fun stopScanInternal() {
        scanTimeoutRunnable?.let { mainHandler.removeCallbacks(it) }
        scanTimeoutRunnable = null
        if (!isScanning) return
        isScanning = false

        if (hasScanPermission()) {
            try {
                if (bluetoothAdapter?.isDiscovering == true) {
                    bluetoothAdapter.cancelDiscovery()
                }
            } catch (_: SecurityException) {
            }
            try {
                bleScanner?.stopScan(bleScanCallback)
            } catch (_: Exception) {
            }
        }

        if (currentState == "scanning") {
            updateState(if (connectedDevice != null) "connected" else "disconnected")
        }
    }

    @SuppressLint("MissingPermission")
    fun pairDevice(address: String, callback: (Result<Boolean>) -> Unit) {
        val adapter = bluetoothAdapter
        if (adapter == null || !adapter.isEnabled) {
            callback(Result.failure(IllegalStateException("Bluetooth is disabled or unavailable.")))
            return
        }
        if (!hasConnectPermission()) {
            callback(Result.failure(SecurityException("BLUETOOTH_CONNECT permission is required.")))
            return
        }

        stopScanInternal()
        val device = try {
            adapter.getRemoteDevice(address)
        } catch (e: IllegalArgumentException) {
            callback(Result.failure(e))
            return
        }

        if (device.bondState == BluetoothDevice.BOND_BONDED) {
            callback(Result.success(true))
            return
        }

        updateState("pairing", device = device)
        pendingPairAddress = address
        pendingPairCallback = callback

        val started = device.createBond()
        if (!started) {
            clearPairCallback()
            updateState("failed", device = device, reason = "Android rejected createBond() for $address.")
            callback(Result.failure(IllegalStateException("Failed to start Bluetooth pairing with $address.")))
        }
    }

    @SuppressLint("MissingPermission")
    fun connectDevice(address: String): Result<Boolean> {
        val adapter = bluetoothAdapter
            ?: return Result.failure(IllegalStateException("Bluetooth adapter unavailable."))
        if (!adapter.isEnabled) {
            return Result.failure(IllegalStateException("Bluetooth is turned off."))
        }
        if (!hasConnectPermission()) {
            return Result.failure(SecurityException("BLUETOOTH_CONNECT permission is missing."))
        }

        stopScanInternal()

        val device = try {
            adapter.getRemoteDevice(address)
        } catch (e: IllegalArgumentException) {
            return Result.failure(e)
        }

        lastConnectedAddress = address
        updateState("connecting", device = device)

        if (hidDevice == null) {
            pendingTargetDevice = device
            ensureHidProfileProxy()
            startConnectionTimeout(device)
            return Result.success(true)
        }

        if (!isHidAppRegistered) {
            pendingTargetDevice = device
            registerHidAppInternal()
            startConnectionTimeout(device)
            return Result.success(true)
        }

        val initiated = connectHidInternal(device)
        return if (initiated) {
            Result.success(true)
        } else {
            updateState(
                "failed",
                device = device,
                reason = "HID connection request rejected. Ensure ${device.name ?: address} is paired and supports Bluetooth HID Host."
            )
            Result.failure(IllegalStateException("BluetoothHidDevice.connect() returned false for $address."))
        }
    }

    @SuppressLint("MissingPermission")
    fun reconnectLastDevice(): Result<Boolean> {
        val targetAddress = lastConnectedAddress
            ?: return Result.failure(IllegalStateException("No previously connected device to reconnect."))
        updateState("reconnecting")
        return connectDevice(targetAddress)
    }

    @SuppressLint("MissingPermission")
    fun disconnect(): Boolean {
        cancelConnectionTimeout()
        val dev = connectedDevice ?: return true
        if (!hasConnectPermission()) return false
        val result = hidDevice?.disconnect(dev) ?: false
        if (!result) {
            connectedDevice = null
            updateState("disconnected", device = dev)
        }
        return result
    }

    @SuppressLint("MissingPermission")
    fun sendCommand(command: String): Result<Boolean> {
        val hid = hidDevice
            ?: return Result.failure(IllegalStateException("Bluetooth HID profile is not active."))
        val dev = connectedDevice
            ?: return Result.failure(IllegalStateException("Not connected to any Bluetooth device."))
        if (currentState != "connected") {
            return Result.failure(IllegalStateException("Device connection is not in CONNECTED state."))
        }
        if (!hasConnectPermission()) {
            return Result.failure(SecurityException("BLUETOOTH_CONNECT permission missing."))
        }

        val payload = HidKeyMapper.mapCommand(command)
            ?: return Result.failure(
                UnsupportedOperationException(
                    "Command '$command' has no verified standard HID mapping for JMSD200A."
                )
            )

        val pressOk = hid.sendReport(dev, payload.reportId, payload.pressBytes)
        if (!pressOk) {
            return Result.failure(IllegalStateException("Failed to transmit HID press report for '$command'."))
        }

        // Send key release after 45ms so the STB registers a clean single key tap
        mainHandler.postDelayed({
            if (connectedDevice != null && hasConnectPermission()) {
                hidDevice?.sendReport(dev, payload.reportId, payload.releaseBytes)
            }
        }, 45L)

        return Result.success(true)
    }

    @SuppressLint("MissingPermission")
    fun sendPointerMove(dx: Int, dy: Int, leftButton: Boolean): Result<Boolean> {
        val hid = hidDevice
            ?: return Result.failure(IllegalStateException("Bluetooth HID profile is not active."))
        val dev = connectedDevice
            ?: return Result.failure(IllegalStateException("Not connected to any Bluetooth device."))
        if (currentState != "connected") {
            return Result.failure(IllegalStateException("Device is not connected."))
        }
        if (!hasConnectPermission()) {
            return Result.failure(SecurityException("BLUETOOTH_CONNECT permission missing."))
        }

        val clampedX = dx.coerceIn(-127, 127).toByte()
        val clampedY = dy.coerceIn(-127, 127).toByte()
        val buttons = (if (leftButton) 0x01 else 0x00).toByte()

        val sent = hid.sendReport(dev, HidRemoteDescriptor.REPORT_ID_MOUSE, byteArrayOf(buttons, clampedX, clampedY))
        return if (sent) {
            Result.success(true)
        } else {
            Result.failure(IllegalStateException("Failed to send HID mouse pointer report."))
        }
    }

    @SuppressLint("MissingPermission")
    fun inspectGatt(address: String, callback: (Result<Map<String, Any?>>) -> Unit) {
        val adapter = bluetoothAdapter
        if (adapter == null || !adapter.isEnabled) {
            callback(Result.failure(IllegalStateException("Bluetooth is turned off.")))
            return
        }
        if (!hasConnectPermission()) {
            callback(Result.failure(SecurityException("BLUETOOTH_CONNECT permission missing.")))
            return
        }
        val device = try {
            adapter.getRemoteDevice(address)
        } catch (e: IllegalArgumentException) {
            callback(Result.failure(e))
            return
        }
        gattInspector.inspectDevice(device, callback)
    }

    fun dispose() {
        stopScanInternal()
        cancelConnectionTimeout()
        clearPairCallback()
        gattInspector.cleanup()
        if (receiversRegistered) {
            try {
                context.unregisterReceiver(btBroadcastReceiver)
            } catch (_: IllegalArgumentException) {
            }
            receiversRegistered = false
        }
        hidDevice?.let { proxy ->
            if (isHidAppRegistered && hasConnectPermission()) {
                try {
                    proxy.unregisterApp()
                } catch (_: SecurityException) {
                }
            }
            bluetoothAdapter?.closeProfileProxy(BluetoothProfile.HID_DEVICE, proxy)
        }
        hidDevice = null
        hidExecutor.shutdown()
    }

    private fun ensureHidProfileProxy() {
        val adapter = bluetoothAdapter ?: return
        if (hidDevice != null) return
        adapter.getProfileProxy(context, profileListener, BluetoothProfile.HID_DEVICE)
    }

    @SuppressLint("MissingPermission")
    private fun registerHidAppInternal() {
        val hid = hidDevice ?: return
        if (!hasConnectPermission() || isHidAppRegistered) return

        val sdpSettings = BluetoothHidDeviceAppSdpSettings(
            "JIO REMOTE PRO",
            "Direct Bluetooth HID Remote for JioFiber JMSD200A",
            "JIO REMOTE PRO",
            BluetoothHidDevice.SUBCLASS1_COMBO,
            HidRemoteDescriptor.REPORT_DESCRIPTOR
        )
        hid.registerApp(sdpSettings, null, null, hidExecutor, hidCallback)
    }

    @SuppressLint("MissingPermission")
    private fun connectHidInternal(device: BluetoothDevice): Boolean {
        val hid = hidDevice ?: return false
        if (!hasConnectPermission()) return false
        startConnectionTimeout(device)
        return hid.connect(device)
    }

    @SuppressLint("MissingPermission")
    private fun startConnectionTimeout(device: BluetoothDevice) {
        cancelConnectionTimeout()
        connectionTimeoutRunnable = Runnable {
            if (currentState == "connecting" || currentState == "reconnecting") {
                pendingTargetDevice = null
                updateState(
                    "failed",
                    device = device,
                    reason = "Connection timed out after 15 seconds. Ensure the JMSD200A STB is powered on and paired."
                )
            }
        }
        mainHandler.postDelayed(connectionTimeoutRunnable!!, 15_000L)
    }

    private fun cancelConnectionTimeout() {
        connectionTimeoutRunnable?.let { mainHandler.removeCallbacks(it) }
        connectionTimeoutRunnable = null
    }

    private fun handleUnexpectedDisconnect(reason: String) {
        connectedDevice = null
        cancelConnectionTimeout()
        updateState("disconnected", reason = reason)
    }

    @SuppressLint("MissingPermission")
    private fun recordDiscoveredDevice(device: BluetoothDevice, rssi: Int, isBle: Boolean) {
        val map = deviceToMap(device, rssi, isBle)
        discoveredDevices[device.address] = map
        emitEvent(
            mapOf(
                "type" to "device_discovered",
                "device" to map
            )
        )
    }

    @SuppressLint("MissingPermission")
    private fun deviceToMap(device: BluetoothDevice, rssi: Int, isBle: Boolean): Map<String, Any?> {
        val rawName = try {
            device.name
        } catch (_: SecurityException) {
            null
        }
        val safeName = if (rawName.isNullOrBlank()) "Unknown Bluetooth Device" else rawName
        val bondStateStr = when (device.bondState) {
            BluetoothDevice.BOND_BONDED -> "bonded"
            BluetoothDevice.BOND_BONDING -> "bonding"
            else -> "none"
        }
        val lower = safeName.lowercase()
        val isLikelyTarget = lower.contains("jmsd200a") ||
            lower.contains("jio") ||
            lower.contains("android tv") ||
            lower.contains("stb")

        return mapOf(
            "name" to safeName,
            "address" to device.address,
            "rssi" to rssi,
            "bondState" to bondStateStr,
            "transport" to if (isBle) "BLE" else "CLASSIC_OR_DUAL",
            "isLikelyJioStb" to isLikelyTarget
        )
    }

    @SuppressLint("MissingPermission")
    private fun updateState(state: String, device: BluetoothDevice? = null, reason: String? = null) {
        currentState = state
        emitEvent(
            mapOf(
                "type" to "connection_state",
                "state" to state,
                "reason" to reason,
                "device" to if (device != null && hasConnectPermission()) deviceToMap(device, -50, isBle = false) else null
            )
        )
    }

    private fun emitAdapterStatus() {
        emitEvent(
            mapOf(
                "type" to "adapter_status",
                "status" to getStatus()
            )
        )
    }

    private fun emitError(code: String, message: String) {
        emitEvent(
            mapOf(
                "type" to "error",
                "code" to code,
                "message" to message
            )
        )
    }

    private fun emitEvent(payload: Map<String, Any?>) {
        mainHandler.post {
            eventSink(payload)
        }
    }

    private fun clearPairCallback() {
        pendingPairCallback = null
        pendingPairAddress = null
    }

    private fun registerReceivers() {
        if (receiversRegistered) return
        val filter = IntentFilter().apply {
            addAction(BluetoothAdapter.ACTION_STATE_CHANGED)
            addAction(BluetoothDevice.ACTION_FOUND)
            addAction(BluetoothAdapter.ACTION_DISCOVERY_FINISHED)
            addAction(BluetoothDevice.ACTION_BOND_STATE_CHANGED)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            context.registerReceiver(btBroadcastReceiver, filter, Context.RECEIVER_EXPORTED)
        } else {
            context.registerReceiver(btBroadcastReceiver, filter)
        }
        receiversRegistered = true
    }

    private fun getParcelableDevice(intent: Intent): BluetoothDevice? {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE, BluetoothDevice::class.java)
        } else {
            @Suppress("DEPRECATION")
            intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE)
        }
    }
}
