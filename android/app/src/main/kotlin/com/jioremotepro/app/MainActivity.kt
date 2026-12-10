package com.jioremotepro.app

import com.jioremotepro.app.bluetooth.BluetoothChannelHandler
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var bluetoothChannelHandler: BluetoothChannelHandler? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        bluetoothChannelHandler = BluetoothChannelHandler(
            context = applicationContext,
            messenger = flutterEngine.dartExecutor.binaryMessenger
        )
    }

    override fun onDestroy() {
        bluetoothChannelHandler?.dispose()
        bluetoothChannelHandler = null
        super.onDestroy()
    }
}
