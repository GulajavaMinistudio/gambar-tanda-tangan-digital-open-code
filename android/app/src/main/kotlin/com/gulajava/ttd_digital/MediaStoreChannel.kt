package com.gulajava.ttd_digital

import android.content.ContentValues
import android.content.Context
import android.media.MediaScannerConnection
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import androidx.annotation.RequiresApi
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

/**
 * Platform channel untuk operasi MediaStore Android.
 *
 * Menangani branching API level secara internal (API 29+ vs API 21-28)
 * sehingga Flutter layer tidak perlu mengetahui detail API level (REQ-INF-009).
 *
 * Channel name: `ttd_digital/media_store`
 * Methods: `saveToMediaStore`, `fileExistsInMediaStore`, `checkMediaVisibility`
 */
class MediaStoreChannel : FlutterPlugin, MethodCallHandler {

    private lateinit var channel: MethodChannel
    private lateinit var context: Context

    companion object {
        const val CHANNEL_NAME = "ttd_digital/media_store"
        private const val FOLDER_NAME = "TTD_Digital"
        private const val RELATIVE_PATH = "Pictures/$FOLDER_NAME"
    }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, CHANNEL_NAME)
        channel.setMethodCallHandler(this)
        context = binding.applicationContext
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "saveToMediaStore" -> handleSave(call, result)
            "fileExistsInMediaStore" -> handleFileExists(call, result)
            // checkMediaVisibility uses same query as fileExists but semantically
            // signals gallery indexing check for acceptance testing (GUD-INF-002).
            "checkMediaVisibility" -> handleFileExists(call, result)
            else -> result.notImplemented()
        }
    }

    // ─── Save ────────────────────────────────────────────────────────────────

    private fun handleSave(call: MethodCall, result: Result) {
        val bytes = call.argument<ByteArray>("bytes")
            ?: return result.error("INVALID_ARGS", "bytes is null", null)
        val fileName = call.argument<String>("fileName")
            ?: return result.error("INVALID_ARGS", "fileName is null", null)
        val extension = call.argument<String>("extension")
            ?: return result.error("INVALID_ARGS", "extension is null", null)
        val mimeType = call.argument<String>("mimeType")
            ?: return result.error("INVALID_ARGS", "mimeType is null", null)

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                saveViaMediaStore(bytes, fileName, extension, mimeType, result)
            } else {
                saveViaFileSystem(bytes, fileName, extension, mimeType, result)
            }
        } catch (e: SecurityException) {
            result.error("PERMISSION_DENIED", e.message, null)
        } catch (e: java.io.IOException) {
            result.error("MEDIA_WRITE_FAILED", e.message, null)
        } catch (e: Exception) {
            result.error("UNKNOWN_FAILURE", e.message, null)
        }
    }

    /**
     * API 29+ — MediaStore dengan IS_PENDING untuk atomic write (GUD-INF-001).
     *
     * File tetap tidak terlihat di gallery (IS_PENDING=1) sampai write selesai
     * dan IS_PENDING di-clear ke 0. Ini memastikan file setengah jadi tidak
     * terekspos ke aplikasi gallery.
     */
    @RequiresApi(Build.VERSION_CODES.Q)
    private fun saveViaMediaStore(
        bytes: ByteArray,
        fileName: String,
        extension: String,
        mimeType: String,
        result: Result,
    ) {
        val displayName = "$fileName$extension"

        val pendingValues = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, displayName)
            put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
            put(MediaStore.MediaColumns.RELATIVE_PATH, RELATIVE_PATH)
            put(MediaStore.MediaColumns.IS_PENDING, 1)
        }

        val uri = context.contentResolver.insert(
            MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
            pendingValues,
        ) ?: return result.error(
            "MEDIA_INSERT_FAILED",
            "MediaStore insert returned null URI",
            null,
        )

        try {
            context.contentResolver.openOutputStream(uri)?.use { stream ->
                stream.write(bytes)
            } ?: run {
                context.contentResolver.delete(uri, null, null)
                return result.error("MEDIA_WRITE_FAILED", "Cannot open output stream", null)
            }

            // Atomic publish — clear IS_PENDING so gallery apps can see the file.
            val publishValues = ContentValues().apply {
                put(MediaStore.MediaColumns.IS_PENDING, 0)
            }
            context.contentResolver.update(uri, publishValues, null, null)

            result.success(
                mapOf("finalFileName" to displayName, "resultUri" to uri.toString()),
            )
        } catch (e: java.io.IOException) {
            // Clean up the incomplete pending entry on write failure.
            context.contentResolver.delete(uri, null, null)
            result.error("MEDIA_WRITE_FAILED", e.message, null)
        }
    }

    /**
     * API 21-28 — Direct file system write + MediaScannerConnection (REQ-INF-004).
     *
     * MediaScannerConnection.scanFile() dipanggil agar gallery app mendeteksi
     * file baru. Scan bersifat async; visibilitas tidak instan.
     */
    private fun saveViaFileSystem(
        bytes: ByteArray,
        fileName: String,
        extension: String,
        mimeType: String,
        result: Result,
    ) {
        @Suppress("DEPRECATION")
        val picturesDir =
            Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_PICTURES)
        val ttdDir = java.io.File(picturesDir, FOLDER_NAME)

        if (!ttdDir.exists() && !ttdDir.mkdirs()) {
            return result.error(
                "STORAGE_UNAVAILABLE",
                "Cannot create directory: ${ttdDir.absolutePath}",
                null,
            )
        }

        val displayName = "$fileName$extension"
        val file = java.io.File(ttdDir, displayName)
        file.writeBytes(bytes)

        // Trigger async media scan so the gallery app detects the new file.
        MediaScannerConnection.scanFile(
            context,
            arrayOf(file.absolutePath),
            arrayOf(mimeType),
            null,
        )

        result.success(
            mapOf(
                "finalFileName" to displayName,
                "resultUri" to "file://${file.absolutePath}",
            ),
        )
    }

    // ─── File Exists ─────────────────────────────────────────────────────────

    private fun handleFileExists(call: MethodCall, result: Result) {
        val fullName = call.argument<String>("fullName")
            ?: return result.error("INVALID_ARGS", "fullName is null", null)

        try {
            val exists =
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    fileExistsViaMediaStore(fullName)
                } else {
                    fileExistsViaFileSystem(fullName)
                }
            result.success(exists)
        } catch (e: Exception) {
            result.error("UNKNOWN_FAILURE", e.message, null)
        }
    }

    @RequiresApi(Build.VERSION_CODES.Q)
    private fun fileExistsViaMediaStore(fullName: String): Boolean {
        val projection = arrayOf(MediaStore.MediaColumns._ID)
        val selection =
            "${MediaStore.MediaColumns.DISPLAY_NAME} = ? AND " +
                "${MediaStore.MediaColumns.RELATIVE_PATH} LIKE ?"
        val selectionArgs = arrayOf(fullName, "%$FOLDER_NAME%")

        return context.contentResolver.query(
            MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
            projection,
            selection,
            selectionArgs,
            null,
        )?.use { cursor -> cursor.count > 0 } ?: false
    }

    private fun fileExistsViaFileSystem(fullName: String): Boolean {
        @Suppress("DEPRECATION")
        val picturesDir =
            Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_PICTURES)
        return java.io.File(picturesDir, "$FOLDER_NAME/$fullName").exists()
    }
}
