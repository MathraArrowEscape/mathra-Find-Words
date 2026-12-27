package com.mathraquotes.findwords

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private var pickResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "mathra/native")
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "versionName" ->
                            result.success(packageManager.getPackageInfo(packageName, 0).versionName)
                        "cacheDir" -> result.success(cacheDir.absolutePath)
                        "pickImage" -> pickImage(result)
                        "deleteImages" -> {
                            deleteBackgrounds(null)
                            result.success(null)
                        }
                        "installApk" -> result.success(installApk(call.argument<String>("path")!!))
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.error("native", e.message, null)
                }
            }
    }

    private fun pickImage(result: MethodChannel.Result) {
        if (pickResult != null) {
            result.success(null)
            return
        }
        val intent = Intent(Intent.ACTION_GET_CONTENT).apply {
            type = "image/*"
            addCategory(Intent.CATEGORY_OPENABLE)
        }
        startActivityForResult(intent, PICK_IMAGE)
        pickResult = result
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != PICK_IMAGE) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val result = pickResult ?: return
        pickResult = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null)
            return
        }
        Thread { copyImage(uri, result) }.start()
    }

    /** Keeps a private copy, so the background survives if the original is deleted. */
    private fun copyImage(uri: Uri, result: MethodChannel.Result) {
        try {
            val file = File(filesDir, "background_${System.currentTimeMillis()}")
            contentResolver.openInputStream(uri)!!.use { input ->
                file.outputStream().use { input.copyTo(it) }
            }
            deleteBackgrounds(file)
            runOnUiThread { result.success(file.absolutePath) }
        } catch (e: Exception) {
            runOnUiThread { result.error("pick", e.message, null) }
        }
    }

    private fun deleteBackgrounds(keep: File?) {
        filesDir.listFiles()
            ?.filter { it.name.startsWith("background_") && it.name != keep?.name }
            ?.forEach { it.delete() }
    }

    /** Returns false after sending the user to allow installs from this app. */
    private fun installApk(path: String): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            !packageManager.canRequestPackageInstalls()
        ) {
            startActivity(
                Intent(
                    Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                    Uri.parse("package:$packageName"),
                ),
            )
            return false
        }
        val uri = FileProvider.getUriForFile(this, "$packageName.files", File(path))
        startActivity(
            Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, "application/vnd.android.package-archive")
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
            },
        )
        return true
    }

    companion object {
        private const val PICK_IMAGE = 4711
    }
}
