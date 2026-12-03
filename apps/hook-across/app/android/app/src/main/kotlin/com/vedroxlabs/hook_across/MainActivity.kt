package com.vedroxlabs.hook_across

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    // Share intake (ACTION_SEND text/plain intent filter) and export (share
    // sheet). Neither needs an Android permission.
    private var channel: MethodChannel? = null
    private var pendingText: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        pendingText = sharedText(intent)
        val ch = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hook_across/share")
        ch.setMethodCallHandler { call, result ->
            when (call.method) {
                "takePendingText" -> {
                    val text = pendingText
                    pendingText = null
                    result.success(text)
                }
                "shareText" -> {
                    val text = call.arguments as? String
                    if (text == null) {
                        result.success(false)
                    } else {
                        val send = Intent(Intent.ACTION_SEND).apply {
                            type = "text/plain"
                            putExtra(Intent.EXTRA_TEXT, text)
                        }
                        try {
                            startActivity(Intent.createChooser(send, null))
                            result.success(true)
                        } catch (e: Exception) {
                            result.success(false)
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }
        channel = ch
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val text = sharedText(intent) ?: return
        // Keep the text until Dart takes it, so nothing is lost while the
        // app is still loading; then tell Dart that some is waiting.
        pendingText = text
        channel?.invokeMethod("sharedTextReady", null)
    }

    private fun sharedText(intent: Intent?): String? {
        if (intent?.action != Intent.ACTION_SEND) return null
        // Relaunched from Recents (e.g. after process death): the old share
        // is re-delivered; do not reopen Detect with stale text.
        if ((intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY) != 0) return null
        if (intent.type?.startsWith("text/plain") != true) return null
        return intent.getCharSequenceExtra(Intent.EXTRA_TEXT)?.toString()
    }
}
