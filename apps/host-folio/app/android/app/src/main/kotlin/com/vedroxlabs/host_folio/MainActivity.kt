package com.vedroxlabs.host_folio

import android.app.Activity
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Save and open files through the Storage Access Framework, so Host Folio
 * needs no storage permission (compliance-prebuild HF-2, HF-5). The user picks
 * the location; the app only touches the one document they chose.
 */
class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null
    private var pendingBytes: ByteArray? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "host_folio/files")
            .setMethodCallHandler { call, result ->
                if (pending != null) {
                    result.error("busy", "Another file request is open", null)
                    return@setMethodCallHandler
                }
                when (call.method) {
                    "createDocument" -> {
                        val name = call.argument<String>("name") ?: "host-folio"
                        val mime = call.argument<String>("mime") ?: "application/octet-stream"
                        pendingBytes = call.argument<ByteArray>("bytes")
                        pending = result
                        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = mime
                            putExtra(Intent.EXTRA_TITLE, name)
                        }
                        startActivityForResult(intent, REQUEST_CREATE)
                    }
                    "openDocument" -> {
                        pending = result
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "*/*"
                        }
                        startActivityForResult(intent, REQUEST_OPEN)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != REQUEST_CREATE && requestCode != REQUEST_OPEN) return
        val result = pending ?: return
        pending = null
        val uri: Uri? = if (resultCode == Activity.RESULT_OK) data?.data else null
        try {
            when (requestCode) {
                REQUEST_CREATE -> {
                    val bytes = pendingBytes
                    pendingBytes = null
                    if (uri == null || bytes == null) {
                        result.success(false)
                    } else {
                        contentResolver.openOutputStream(uri, "wt")?.use { it.write(bytes) }
                        result.success(true)
                    }
                }
                REQUEST_OPEN -> {
                    if (uri == null) {
                        result.success(null)
                    } else {
                        val bytes = contentResolver.openInputStream(uri)?.use { it.readBytes() }
                        result.success(bytes)
                    }
                }
            }
        } catch (e: Exception) {
            result.error("io", e.message, null)
        }
    }

    companion object {
        private const val REQUEST_CREATE = 4101
        private const val REQUEST_OPEN = 4102
    }
}
