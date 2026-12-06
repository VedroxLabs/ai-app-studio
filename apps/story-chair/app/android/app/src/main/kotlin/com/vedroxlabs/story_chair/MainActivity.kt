package com.vedroxlabs.story_chair

import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pendingPermission: String? = null
    private var pendingResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, ReminderScheduler.CHANNEL).setMethodCallHandler { call, result ->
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
        // Runtime permissions (RECORD_AUDIO, POST_NOTIFICATIONS) without a
        // plugin. Requests only ever start from a Dart call after a user tap.
        MethodChannel(messenger, PERMISSIONS_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "status" -> result.success(status(permissionFor(call.argument<String>("name"))))
                "request" -> request(permissionFor(call.argument<String>("name")), result)
                "openSettings" -> {
                    val intent = Intent(
                        Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                        Uri.fromParts("package", packageName, null),
                    )
                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    startActivity(intent)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun permissionFor(name: String?): String? = when (name) {
        "microphone" -> "android.permission.RECORD_AUDIO"
        // Runtime permission only from Android 13; earlier it is granted.
        "notification" -> if (Build.VERSION.SDK_INT >= 33) "android.permission.POST_NOTIFICATIONS" else null
        else -> null
    }

    private fun askedPrefs() = getSharedPreferences("baithak_permissions", MODE_PRIVATE)

    private fun status(permission: String?): String {
        if (permission == null) return "granted"
        if (checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED) return "granted"
        val asked = askedPrefs().getBoolean(permission, false)
        return if (asked && !shouldShowRequestPermissionRationale(permission)) {
            "permanentlyDenied"
        } else {
            "denied"
        }
    }

    private fun request(permission: String?, result: MethodChannel.Result) {
        if (permission == null ||
            checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED
        ) {
            result.success("granted")
            return
        }
        if (pendingResult != null) {
            result.error("busy", "A permission request is already running", null)
            return
        }
        askedPrefs().edit().putBoolean(permission, true).apply()
        pendingPermission = permission
        pendingResult = result
        requestPermissions(arrayOf(permission), REQUEST_CODE)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != REQUEST_CODE) return
        val result = pendingResult ?: return
        val permission = pendingPermission
        pendingResult = null
        pendingPermission = null
        result.success(status(permission))
    }

    companion object {
        private const val PERMISSIONS_CHANNEL = "baithak_voice/permissions"
        private const val REQUEST_CODE = 4711
    }
}
