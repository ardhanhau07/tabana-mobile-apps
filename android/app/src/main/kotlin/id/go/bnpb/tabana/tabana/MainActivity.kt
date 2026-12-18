package id.go.bnpb.tabana.tabana

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import android.provider.OpenableColumns
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "id.go.bnpb.tabana/media_picker"
        private const val REQ_CAPTURE_CAMERA = 9001
        private const val REQ_PICK_STORAGE = 9002
        private const val REQ_CAMERA_PERMISSION = 9003
    }

    private var pendingResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "pickFromCamera" -> {
                        pendingResult = result
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
                            checkSelfPermission(Manifest.permission.CAMERA) != PackageManager.PERMISSION_GRANTED
                        ) {
                            requestPermissions(arrayOf(Manifest.permission.CAMERA), REQ_CAMERA_PERMISSION)
                        } else {
                            launchCameraIntent()
                        }
                    }
                    "pickFromStorage" -> {
                        pendingResult = result
                        launchStorageIntent()
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun launchCameraIntent() {
        try {
            val intent = Intent(MediaStore.ACTION_IMAGE_CAPTURE)
            startActivityForResult(intent, REQ_CAPTURE_CAMERA)
        } catch (e: Exception) {
            pendingResult?.error("CAMERA_UNAVAILABLE", e.message ?: "Kamera tidak tersedia", null)
            pendingResult = null
        }
    }

    private fun launchStorageIntent() {
        try {
            val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                addCategory(Intent.CATEGORY_OPENABLE)
                type = "image/*"
            }
            startActivityForResult(intent, REQ_PICK_STORAGE)
        } catch (e: Exception) {
            try {
                val fallback = Intent(Intent.ACTION_GET_CONTENT).apply {
                    type = "image/*"
                }
                startActivityForResult(fallback, REQ_PICK_STORAGE)
            } catch (ex: Exception) {
                pendingResult?.error("STORAGE_UNAVAILABLE", ex.message ?: "Penyimpanan tidak tersedia", null)
                pendingResult = null
            }
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQ_CAMERA_PERMISSION) {
            if (grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                launchCameraIntent()
            } else {
                pendingResult?.error("PERMISSION_DENIED", "Izin akses kamera ditolak", null)
                pendingResult = null
            }
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        val callback = pendingResult ?: return

        if (requestCode == REQ_CAPTURE_CAMERA) {
            pendingResult = null
            if (resultCode != Activity.RESULT_OK) {
                callback.success(null)
                return
            }
            try {
                val bitmap: Bitmap? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    data?.extras?.getParcelable("data", Bitmap::class.java)
                } else {
                    @Suppress("DEPRECATION")
                    data?.extras?.get("data") as? Bitmap
                }

                if (bitmap != null) {
                    val fileName = "kamera_lapangan_${System.currentTimeMillis()}.jpg"
                    val outFile = File(cacheDir, fileName)
                    FileOutputStream(outFile).use { fos ->
                        bitmap.compress(Bitmap.CompressFormat.JPEG, 92, fos)
                    }
                    callback.success(
                        mapOf(
                            "path" to outFile.absolutePath,
                            "name" to fileName,
                            "size" to outFile.length(),
                            "source" to "Kamera"
                        )
                    )
                } else if (data?.data != null) {
                    val resultMap = copyUriToCache(data.data!!, "Kamera")
                    callback.success(resultMap)
                } else {
                    callback.success(null)
                }
            } catch (e: Exception) {
                callback.error("CAMERA_CAPTURE_ERROR", e.message, null)
            }
        } else if (requestCode == REQ_PICK_STORAGE) {
            pendingResult = null
            if (resultCode != Activity.RESULT_OK || data?.data == null) {
                callback.success(null)
                return
            }
            try {
                val uri = data.data!!
                val resultMap = copyUriToCache(uri, "Penyimpanan Internal")
                callback.success(resultMap)
            } catch (e: Exception) {
                callback.error("STORAGE_PICK_ERROR", e.message, null)
            }
        }
    }

    private fun copyUriToCache(uri: Uri, sourceLabel: String): Map<String, Any> {
        var displayName = "foto_${System.currentTimeMillis()}.jpg"
        var declaredSize = 0L

        contentResolver.query(uri, null, null, null, null)?.use { cursor ->
            if (cursor.moveToFirst()) {
                val nameIdx = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                if (nameIdx >= 0 && !cursor.isNull(nameIdx)) {
                    displayName = cursor.getString(nameIdx)
                }
                val sizeIdx = cursor.getColumnIndex(OpenableColumns.SIZE)
                if (sizeIdx >= 0 && !cursor.isNull(sizeIdx)) {
                    declaredSize = cursor.getLong(sizeIdx)
                }
            }
        }

        val safeName = displayName.replace(Regex("[^a-zA-Z0-9._-]"), "_")
        val outFile = File(cacheDir, "${System.currentTimeMillis()}_$safeName")
        contentResolver.openInputStream(uri)?.use { input ->
            FileOutputStream(outFile).use { output ->
                input.copyTo(output)
            }
        }

        val finalSize = if (outFile.exists() && outFile.length() > 0L) outFile.length() else declaredSize
        return mapOf(
            "path" to outFile.absolutePath,
            "name" to displayName,
            "size" to finalSize,
            "source" to sourceLabel
        )
    }
}
