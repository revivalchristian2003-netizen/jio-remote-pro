package com.jioremotepro.app.bluetooth

import android.content.Context
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class BluetoothChannelHandler(
    context: Context,
    messenger: BinaryMessenger
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    private var eventSink: EventChannel.EventSink? = null
    private val manager = AndroidHidBluetoothManager(context) { event ->
        eventSink?.success(event)
    }

    private val methodChannel = MethodChannel(messenger, METHOD_CHANNEL).apply {
        setMethodCallHandler(this@BluetoothChannelHandler)
    }
    private val eventChannel = EventChannel(messenger, EVENT_CHANNEL).apply {
        setStreamHandler(this@BluetoothChannelHandler)
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
        events?.success(
            mapOf(
                "type" to "adapter_status",
                "status" to manager.getStatus()
            )
        )
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getStatus" -> result.success(manager.getStatus())
            "getBondedDevices" -> result.success(manager.getBondedDevices())

            "startScan" -> {
                manager.startScan()
                    .onSuccess { result.success(true) }
                    .onFailure { err -> result.error("SCAN_ERROR", err.message, null) }
            }

            "stopScan" -> {
                manager.stopScan()
                result.success(true)
            }

            "pairDevice" -> {
                val address = call.argument<String>("address")
                if (address.isNullOrBlank()) {
                    result.error("INVALID_ARGS", "Device address is required.", null)
                    return
                }
                manager.pairDevice(address) { pairResult ->
                    pairResult
                        .onSuccess { result.success(true) }
                        .onFailure { err -> result.error("PAIR_ERROR", err.message, null) }
                }
            }

            "connect" -> {
                val address = call.argument<String>("address")
                if (address.isNullOrBlank()) {
                    result.error("INVALID_ARGS", "Device address is required.", null)
                    return
                }
                manager.connectDevice(address)
                    .onSuccess { result.success(true) }
                    .onFailure { err -> result.error("CONNECT_ERROR", err.message, null) }
            }

            "reconnect" -> {
                manager.reconnectLastDevice()
                    .onSuccess { result.success(true) }
                    .onFailure { err -> result.error("RECONNECT_ERROR", err.message, null) }
            }

            "disconnect" -> result.success(manager.disconnect())

            "sendCommand" -> {
                val command = call.argument<String>("command")
                if (command.isNullOrBlank()) {
                    result.error("INVALID_ARGS", "Command name is required.", null)
                    return
                }
                manager.sendCommand(command)
                    .onSuccess { result.success(true) }
                    .onFailure { err ->
                        val code = if (err is UnsupportedOperationException) "UNSUPPORTED_COMMAND" else "COMMAND_ERROR"
                        result.error(code, err.message, null)
                    }
            }

            "sendPointerMove" -> {
                val dx = call.argument<Int>("dx") ?: 0
                val dy = call.argument<Int>("dy") ?: 0
                val leftButton = call.argument<Boolean>("leftButton") ?: false
                manager.sendPointerMove(dx, dy, leftButton)
                    .onSuccess { result.success(true) }
                    .onFailure { err -> result.error("POINTER_ERROR", err.message, null) }
            }

            "inspectGatt" -> {
                val address = call.argument<String>("address")
                if (address.isNullOrBlank()) {
                    result.error("INVALID_ARGS", "Device address is required.", null)
                    return
                }
                manager.inspectGatt(address) { inspectResult ->
                    inspectResult
                        .onSuccess { data -> result.success(data) }
                        .onFailure { err -> result.error("GATT_INSPECT_ERROR", err.message, null) }
                }
            }

            else -> result.notImplemented()
        }
    }

    fun dispose() {
        methodChannel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
        manager.dispose()
    }

    companion object {
        const val METHOD_CHANNEL = "com.jioremotepro/bluetooth"
        const val EVENT_CHANNEL = "com.jioremotepro/bluetooth_events"
    }
}
