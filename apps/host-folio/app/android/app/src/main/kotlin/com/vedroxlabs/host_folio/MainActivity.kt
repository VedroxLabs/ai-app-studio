package com.vedroxlabs.host_folio

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.OpenableColumns
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * Save and open files through the Storage Access Framework, so Host Folio
 * needs no storage permission (compliance-prebuild HF-2, HF-5). The user picks
 * the location; the app only touches the one document they chose.
 *
 * Reads and writes run on a background thread (slow providers such as cloud
 * drives or USB must not block the UI), opened files are capped at
 * [MAX_OPEN_BYTES], and every failure (including OutOfMemoryError) is
 * reported back to Dart as a channel error instead of crashing.
 */
class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null
    private var pendingBytes: ByteArray? = null
    private val io: ExecutorService = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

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
                        startForResult(intent, REQUEST_CREATE)
                    }
                    "openDocument" -> {
                        pending = result
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "*/*"
                        }
                        startForResult(intent, REQUEST_OPEN)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun startForResult(intent: Intent, request: Int) {
        try {
            startActivityForResult(intent, request)
        } catch (t: Throwable) {
            val result = pending
            pending = null
            pendingBytes = null
            result?.error("io", t.message ?: "No document picker", null)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != REQUEST_CREATE && requestCode != REQUEST_OPEN) return
        val result = pending ?: return
        pending = null
        val bytes = pendingBytes
        pendingBytes = null
        val uri: Uri? = if (resultCode == Activity.RESULT_OK) data?.data else null
        if (uri == null) {
            if (requestCode == REQUEST_CREATE) result.success(false) else result.success(null)
            return
        }
        io.execute {
            try {
                when (requestCode) {
                    REQUEST_CREATE -> {
                        if (bytes == null) {
                            post { result.success(false) }
                        } else {
                            val out = contentResolver.openOutputStream(uri, "wt")
                                ?: throw IllegalStateException("Cannot write to this location")
                            out.use { it.write(bytes) }
                            post { result.success(true) }
                        }
                    }
                    REQUEST_OPEN -> {
                        val size = sizeOf(uri)
                        if (size != null && size > MAX_OPEN_BYTES) {
                            post { result.error("tooLarge", "File is larger than the limit", null) }
                        } else {
                            val read = readCapped(uri)
                            if (read == null) {
                                post { result.error("tooLarge", "File is larger than the limit", null) }
                            } else {
                                post { result.success(read) }
                            }
                        }
                    }
                }
            } catch (t: Throwable) {
                post { result.error("io", t.message ?: t.javaClass.simpleName, null) }
            }
        }
    }

    private fun post(block: () -> Unit) {
        main.post(block)
    }

    /** Size reported by the provider, or null when it does not say. */
    private fun sizeOf(uri: Uri): Long? {
        contentResolver.query(uri, arrayOf(OpenableColumns.SIZE), null, null, null)?.use { c ->
            val i = c.getColumnIndex(OpenableColumns.SIZE)
            if (i >= 0 && c.moveToFirst() && !c.isNull(i)) return c.getLong(i)
        }
        return null
    }

    /** Reads at most [MAX_OPEN_BYTES]; null when the stream is longer. */
    private fun readCapped(uri: Uri): ByteArray? {
        val input = contentResolver.openInputStream(uri)
            ?: throw IllegalStateException("Cannot open this file")
        input.use { stream ->
            val buffer = java.io.ByteArrayOutputStream()
            val chunk = ByteArray(64 * 1024)
            var total = 0L
            while (true) {
                val n = stream.read(chunk)
                if (n < 0) break
                total += n
                if (total > MAX_OPEN_BYTES) return null
                buffer.write(chunk, 0, n)
            }
            return buffer.toByteArray()
        }
    }

    override fun onDestroy() {
        io.shutdown()
        super.onDestroy()
    }

    companion object {
        private const val REQUEST_CREATE = 4101
        private const val REQUEST_OPEN = 4102

        /** Backups are KB to a few MB; anything this large is the wrong file. */
        private const val MAX_OPEN_BYTES = 50L * 1024 * 1024
    }
}
