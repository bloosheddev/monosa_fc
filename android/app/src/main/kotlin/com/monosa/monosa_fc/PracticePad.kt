package com.monosa.monosa_fc

import android.Manifest.permission.BLUETOOTH_ADVERTISE
import android.Manifest.permission.BLUETOOTH_CONNECT
import android.annotation.SuppressLint
import android.annotation.TargetApi
import android.app.Activity
import android.bluetooth.*
import android.content.Intent
import android.content.pm.PackageManager.PERMISSION_GRANTED
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

@TargetApi(28)
@SuppressLint("MissingPermission") // Start checks Nearby devices. Revocation is handled on every call.
class PracticePad(private val activity: Activity, private val channel: MethodChannel) :
    MethodChannel.MethodCallHandler {
    private val adapter get() = activity.getSystemService(BluetoothManager::class.java)?.adapter
    private val methods = setOf("start", "refresh", "pair", "connect", "report", "stop")
    private val handler = Handler(Looper.getMainLooper())
    private var hid: BluetoothHidDevice? = null
    private var session = 0
    private var registered = false
    private var requesting = false
    private var resumed = false
    private var target: BluetoothDevice? = null
    private var active: BluetoothDevice? = null
    private var report = ByteArray(6)
    private val timeout = Runnable { stop("Bluetooth timed out. Check pairing and try again.") }

    // Game Pad, report 1: 16 buttons followed by signed X, Y, Z and Rx.
    // Chrome on macOS indexes raw axes by usage minus 0x30. Rx keeps pitch
    // on right-stick Y (axis 3). Rz would leave a gap and put it on axis 5.
    private val descriptor = intArrayOf(
        0x05,1, 0x09,5, 0xA1,1, 0x85,1,
        0x05,9, 0x19,1, 0x29,16, 0x15,0, 0x25,1, 0x75,1, 0x95,16, 0x81,2,
        0x05,1, 0x09,0x30, 0x09,0x31, 0x09,0x32, 0x09,0x33,
        0x15,0x81, 0x25,0x7F, 0x75,8, 0x95,4, 0x81,2, 0xC0
    ).map { it.toByte() }.toByteArray()

    private fun state(phase: String, message: String, hosts: List<Map<String,String>> = emptyList()) {
        channel.invokeMethod("state", mapOf("phase" to phase, "message" to message, "hosts" to hosts))
    }

    private fun guarded(action: () -> Unit) {
        try { action() }
        catch (_: SecurityException) { stop("Allow Nearby devices in Android settings and try again.") }
        catch (_: RuntimeException) { stop("Bluetooth unavailable. Check your phone and try again.") }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method !in methods) {
            result.notImplemented()
            return
        }
        guarded {
            when (call.method) {
                "start" -> {
                    stop()
                    if (!permitted()) {
                        requesting = true
                        state("starting", "Waiting for Nearby devices permission")
                        activity.requestPermissions(arrayOf(BLUETOOTH_CONNECT, BLUETOOTH_ADVERTISE), 7401)
                    } else start()
                }
                "refresh" -> if (registered && target == null) listHosts()
                "pair" -> if (registered && target == null) {
                    activity.startActivity(Intent(BluetoothAdapter.ACTION_REQUEST_DISCOVERABLE)
                        .putExtra(BluetoothAdapter.EXTRA_DISCOVERABLE_DURATION, 120))
                }
                "connect" -> if (registered && target == null) {
                    val device = adapter?.bondedDevices?.firstOrNull { it.address == call.arguments }
                    if (device == null) listHosts()
                    else {
                        target = device
                        state("connecting", "Connecting to " + (device.name ?: "computer"))
                        handler.postDelayed(timeout, 18000)
                        val proxy = checkNotNull(hid)
                        if (proxy.getConnectionState(device) == BluetoothProfile.STATE_CONNECTED) ready(device)
                        else if (!proxy.connect(device)) stop("Connection failed. Check the Mac’s Bluetooth settings.")
                    }
                }
                "report" -> {
                    val data = call.arguments as? ByteArray
                    if (resumed && data?.size == 6 && active != null) send(data)
                }
                "stop" -> stop()
            }
        }
        result.success(null)
    }

    private fun permitted() = Build.VERSION.SDK_INT < 31 ||
        (activity.checkSelfPermission(BLUETOOTH_CONNECT) == PERMISSION_GRANTED &&
         activity.checkSelfPermission(BLUETOOTH_ADVERTISE) == PERMISSION_GRANTED)

    fun permissionResult() {
        if (!requesting) return
        requesting = false
        guarded {
            if (permitted()) start() else stop("Nearby devices access denied. Allow it in Android settings.")
        }
    }

    private fun listHosts() {
        val devices = adapter?.bondedDevices.orEmpty().map {
            mapOf("id" to it.address, "name" to (it.name ?: "Paired device"))
        }.sortedBy { it["name"] }
        state("ready", "Select your paired computer", devices)
    }

    private fun start() {
        val bt = adapter
        if (bt == null || !bt.isEnabled) return stop("Turn on Bluetooth in Android settings and retry.")
        val token = session
        state("starting", "Starting Bluetooth gamepad")
        handler.postDelayed(timeout, 12000)
        val listener = object : BluetoothProfile.ServiceListener {
            override fun onServiceConnected(profile: Int, proxy: BluetoothProfile) {
                guarded {
                    if (session != token) {
                        bt.closeProfileProxy(profile, proxy)
                        return@guarded
                    }
                    hid = proxy as BluetoothHidDevice
                    val info = BluetoothHidDeviceAppSdpSettings("Monosa FC", "Practice gamepad",
                        "Monosa", BluetoothHidDevice.SUBCLASS2_GAMEPAD, descriptor)
                    if (!proxy.registerApp(info, null, null, activity.mainExecutor, callbacks(token)))
                        stop("Android could not register the Bluetooth gamepad.")
                }
            }
            override fun onServiceDisconnected(profile: Int) {
                if (session == token) stop("Bluetooth service disconnected.")
            }
        }
        if (!bt.getProfileProxy(activity, listener, BluetoothProfile.HID_DEVICE))
            stop("This phone does not offer the Bluetooth HID device profile.")
    }

    private fun callbacks(token: Int) = object : BluetoothHidDevice.Callback() {
        override fun onAppStatusChanged(pluggedDevice: BluetoothDevice?, enabled: Boolean) {
            if (session != token) return
            handler.removeCallbacks(timeout)
            if (!enabled) return stop("Gamepad registration ended. Keep Monosa in the foreground.")
            registered = true
            guarded { listHosts() }
        }

        override fun onConnectionStateChanged(device: BluetoothDevice, status: Int) {
            if (session != token || !registered) return
            guarded {
                when (status) {
                    BluetoothProfile.STATE_CONNECTED -> {
                        if (device == target) ready(device)
                        else if (target == null) listHosts()
                        else hid?.disconnect(device)
                    }
                    BluetoothProfile.STATE_DISCONNECTED ->
                        if (device == target) stop("Computer disconnected. Start again to reconnect.")
                }
            }
        }

        override fun onGetReport(device: BluetoothDevice, type: Byte, id: Byte, bufferSize: Int) {
            if (session != token) return
            guarded {
                if (type == BluetoothHidDevice.REPORT_TYPE_INPUT && id.toInt() == 1)
                    hid?.replyReport(device, type, id, if (device == active) report else ByteArray(6))
                else hid?.reportError(device, BluetoothHidDevice.ERROR_RSP_INVALID_RPT_ID)
            }
        }
    }

    private fun ready(device: BluetoothDevice) {
        if (active == device) return
        handler.removeCallbacks(timeout)
        active = device
        state("connected", device.name ?: "Computer")
        send(ByteArray(6))
    }

    private fun send(bytes: ByteArray) {
        val device = active ?: return
        report = bytes
        if (hid?.sendReport(device, 1, bytes) != true) stop("Gamepad report failed. Reconnect your computer.")
    }

    fun resume() {
        resumed = true
        if (registered && target == null) guarded { listHosts() }
    }

    fun pause() {
        resumed = false
        guarded { send(ByteArray(6)) }
    }

    fun stop(message: String = "") {
        ++session
        handler.removeCallbacks(timeout)
        val proxy = hid
        active?.let { runCatching { proxy?.sendReport(it, 1, ByteArray(6)) } }
        target?.let { runCatching { proxy?.disconnect(it) } }
        runCatching { proxy?.unregisterApp() }
        if (proxy != null) runCatching { adapter?.closeProfileProxy(BluetoothProfile.HID_DEVICE, proxy) }
        active = null
        target = null
        report = ByteArray(6)
        registered = false
        requesting = false
        hid = null
        state("idle", message)
    }
}
