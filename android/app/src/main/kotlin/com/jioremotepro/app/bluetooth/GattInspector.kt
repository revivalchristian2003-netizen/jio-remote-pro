package com.jioremotepro.app.bluetooth

import android.annotation.SuppressLint
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothGatt
import android.bluetooth.BluetoothGattCallback
import android.bluetooth.BluetoothGattCharacteristic
import android.bluetooth.BluetoothProfile
import android.content.Context
import android.os.Handler
import android.os.Looper
import java.util.UUID

/**
 * Inspects real BLE GATT services and characteristics exposed by a target Bluetooth device
 * (such as the JioFiber JMSD200A STB) without assuming or fabricating proprietary UUIDs.
 */
class GattInspector(private val context: Context) {
    private val mainHandler = Handler(Looper.getMainLooper())
    private var activeGatt: BluetoothGatt? = null

    @SuppressLint("MissingPermission")
    fun inspectDevice(
        device: BluetoothDevice,
        onComplete: (Result<Map<String, Any?>>) -> Unit
    ) {
        cleanup()
        var completed = false

        fun finish(result: Result<Map<String, Any?>>) {
            if (completed) return
            completed = true
            mainHandler.post {
                cleanup()
                onComplete(result)
            }
        }

        val timeoutRunnable = Runnable {
            finish(Result.failure(IllegalStateException("GATT service inspection timed out after 10s.")))
        }
        mainHandler.postDelayed(timeoutRunnable, 10_000L)

        val callback = object : BluetoothGattCallback() {
            override fun onConnectionStateChange(gatt: BluetoothGatt, status: Int, newState: Int) {
                if (status != BluetoothGatt.GATT_SUCCESS && newState != BluetoothProfile.STATE_CONNECTED) {
                    mainHandler.removeCallbacks(timeoutRunnable)
                    finish(
                        Result.failure(
                            IllegalStateException("GATT connection failed with status $status (device may not expose a BLE GATT server).")
                        )
                    )
                    return
                }
                if (newState == BluetoothProfile.STATE_CONNECTED) {
                    if (!gatt.discoverServices()) {
                        mainHandler.removeCallbacks(timeoutRunnable)
                        finish(Result.failure(IllegalStateException("Failed to start GATT service discovery.")))
                    }
                }
            }

            override fun onServicesDiscovered(gatt: BluetoothGatt, status: Int) {
                mainHandler.removeCallbacks(timeoutRunnable)
                if (status != BluetoothGatt.GATT_SUCCESS) {
                    finish(Result.failure(IllegalStateException("GATT service discovery failed with status $status.")))
                    return
                }

                val servicesList = gatt.services.map { service ->
                    val charsList = service.characteristics.map { ch ->
                        mapOf(
                            "uuid" to ch.uuid.toString().lowercase(),
                            "properties" to decodeProperties(ch.properties)
                        )
                    }
                    mapOf(
                        "uuid" to service.uuid.toString().lowercase(),
                        "label" to knownServiceName(service.uuid),
                        "characteristics" to charsList
                    )
                }

                val hidSupported = gatt.services.any { it.uuid == HID_SERVICE_UUID }
                val payload = mapOf(
                    "deviceAddress" to gatt.device.address,
                    "deviceName" to (gatt.device.name ?: "Unknown"),
                    "exposesHidService" to hidSupported,
                    "serviceCount" to servicesList.size,
                    "services" to servicesList
                )
                finish(Result.success(payload))
            }
        }

        activeGatt = device.connectGatt(context, false, callback, BluetoothDevice.TRANSPORT_LE)
        if (activeGatt == null) {
            mainHandler.removeCallbacks(timeoutRunnable)
            finish(Result.failure(IllegalStateException("Unable to initiate GATT connection to ${device.address}.")))
        }
    }

    @SuppressLint("MissingPermission")
    fun cleanup() {
        try {
            activeGatt?.disconnect()
            activeGatt?.close()
        } catch (_: SecurityException) {
        } finally {
            activeGatt = null
        }
    }

    private fun decodeProperties(props: Int): List<String> {
        val result = mutableListOf<String>()
        if ((props and BluetoothGattCharacteristic.PROPERTY_READ) != 0) result.add("READ")
        if ((props and BluetoothGattCharacteristic.PROPERTY_WRITE) != 0) result.add("WRITE")
        if ((props and BluetoothGattCharacteristic.PROPERTY_WRITE_NO_RESPONSE) != 0) result.add("WRITE_NO_RESPONSE")
        if ((props and BluetoothGattCharacteristic.PROPERTY_NOTIFY) != 0) result.add("NOTIFY")
        if ((props and BluetoothGattCharacteristic.PROPERTY_INDICATE) != 0) result.add("INDICATE")
        return result
    }

    private fun knownServiceName(uuid: UUID): String {
        return when (uuid.toString().lowercase()) {
            "00001800-0000-1000-8000-00805f9b34fb" -> "Generic Access"
            "00001801-0000-1000-8000-00805f9b34fb" -> "Generic Attribute"
            "0000180a-0000-1000-8000-00805f9b34fb" -> "Device Information"
            "0000180f-0000-1000-8000-00805f9b34fb" -> "Battery Service"
            "00001812-0000-1000-8000-00805f9b34fb" -> "Human Interface Device (HOGP)"
            else -> "Vendor / Custom Service"
        }
    }

    companion object {
        private val HID_SERVICE_UUID: UUID = UUID.fromString("00001812-0000-1000-8000-00805f9b34fb")
    }
}
