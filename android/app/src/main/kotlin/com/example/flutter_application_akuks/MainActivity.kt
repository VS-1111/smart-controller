package com.example.flutter_application_akuks

import android.content.Context
import android.hardware.ConsumerIrManager
import android.media.AudioManager
import android.os.VibrationEffect
import android.os.Vibrator
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "veasna/ir")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "feedback" -> {
                        (getSystemService(Context.AUDIO_SERVICE) as AudioManager)
                            .playSoundEffect(AudioManager.FX_KEY_CLICK, 1.0f)
                        val v = getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
                        if (android.os.Build.VERSION.SDK_INT >= 26)
                            v.vibrate(VibrationEffect.createOneShot(35, VibrationEffect.DEFAULT_AMPLITUDE))
                        else @Suppress("DEPRECATION") v.vibrate(35)
                        result.success(null)
                    }
                    "send" -> {
                        val ir = getSystemService(Context.CONSUMER_IR_SERVICE) as? ConsumerIrManager
                        if (ir == null || !ir.hasIrEmitter()) result.success(false)
                        else try {
                            ir.transmit(call.argument<Int>("freq")!!,
                                call.argument<List<Int>>("pattern")!!.toIntArray())
                            result.success(true)
                        } catch (e: Exception) { result.success(false) }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}