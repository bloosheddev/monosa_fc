package com.monosa.monosa_fc

import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.os.Build
import android.os.Bundle
import android.view.WindowManager.LayoutParams
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    private var pad: PracticePad? = null
    private var practiceChannel: MethodChannel? = null

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (Build.VERSION.SDK_INT >= 28 && requestCode == 7401) pad?.permissionResult()
    }

    override fun onPause() {
        if (Build.VERSION.SDK_INT >= 28) pad?.pause()
        super.onPause()
    }

    override fun onResume() {
        super.onResume()
        if (Build.VERSION.SDK_INT >= 28) pad?.resume()
    }

    override fun onStop() {
        if (Build.VERSION.SDK_INT >= 28) pad?.stop()
        super.onStop()
    }

    private var alert: AudioTrack? = null
    private var channel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val practice = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "monosa/practice")
        practiceChannel = practice
        if (Build.VERSION.SDK_INT >= 28) {
            pad = PracticePad(this, practice).also { practice.setMethodCallHandler(it) }
        } else {
            practice.setMethodCallHandler { _, result ->
                result.error("unsupported", "Bluetooth gamepad requires Android 9 or newer.", null)
            }
        }
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "monosa/alert")
        channel?.setMethodCallHandler { call, result ->
            val wave = call.arguments as? ByteArray
            if (call.method != "play" || wave == null || wave.size <= 44) {
                result.notImplemented()
                return@setMethodCallHandler
            }
            try {
                // AlertTone supplies mono 16-bit PCM after a 44-byte WAV header.
                val track = alert ?: AudioTrack.Builder()
                    .setAudioAttributes(AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build())
                    .setAudioFormat(AudioFormat.Builder()
                        .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                        .setSampleRate(48000)
                        .setChannelMask(AudioFormat.CHANNEL_OUT_MONO).build())
                    .setTransferMode(AudioTrack.MODE_STATIC)
                    .setBufferSizeInBytes(wave.size - 44)
                    .build().also {
                        alert = it
                        check(it.write(wave, 44, wave.size - 44) == wave.size - 44)
                    }
                if (track.playState == AudioTrack.PLAYSTATE_PLAYING) track.stop()
                track.reloadStaticData()
                track.play()
                result.success(null)
            } catch (error: RuntimeException) {
                alert?.release()
                alert = null
                result.error("audio", error.message, null)
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        practiceChannel?.setMethodCallHandler(null)
        practiceChannel = null
        if (Build.VERSION.SDK_INT >= 28) pad?.stop()
        pad = null
        channel?.setMethodCallHandler(null)
        channel = null
        alert?.release()
        alert = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            window.attributes = window.attributes.apply {
                layoutInDisplayCutoutMode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                    LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_ALWAYS
                } else {
                    LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
                }
            }
        }
    }
}
