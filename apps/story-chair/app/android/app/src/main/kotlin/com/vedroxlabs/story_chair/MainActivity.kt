package com.vedroxlabs.story_chair

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            ReminderScheduler.CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "schedule" -> {
                    val hour = call.argument<Int>("hour") ?: 10
                    val minute = call.argument<Int>("minute") ?: 0
                    val title = call.argument<String>("title") ?: "Baithak Voice"
                    val body = call.argument<String>("body") ?: ""
                    ReminderScheduler.save(this, hour, minute, title, body)
                    ReminderScheduler.schedule(this)
                    result.success(null)
                }
                "cancel" -> {
                    ReminderScheduler.cancel(this)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }
}
