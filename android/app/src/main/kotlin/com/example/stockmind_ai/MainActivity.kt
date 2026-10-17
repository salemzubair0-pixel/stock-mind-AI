package com.example.stockmind_ai

import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.provider.OpenableColumns
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.net.URLDecoder

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.stockmind_ai/intent"
    private var pendingFilePath: String? = null
    private var pendingFileName: String? = null
    private var methodChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "getIncomingFile" -> {
                        if (pendingFilePath != null) {
                            val data = mapOf(
                                "path" to pendingFilePath,
                                "name" to pendingFileName
                            )
                            pendingFilePath = null
                            pendingFileName = null
                            result.success(data)
                        } else {
                            result.success(null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
        }

        // If there was a pending file before engine was configured, deliver it now
        if (pendingFilePath != null) {
            val data = mapOf(
                "path" to pendingFilePath,
                "name" to pendingFileName
            )
            pendingFilePath = null
            pendingFileName = null
            methodChannel?.invokeMethod("onFileReceived", data)
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handleIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleIntent(intent)
        if (pendingFilePath != null && methodChannel != null) {
            val data = mapOf(
                "path" to pendingFilePath,
                "name" to pendingFileName
            )
            pendingFilePath = null
            pendingFileName = null
            methodChannel?.invokeMethod("onFileReceived", data)
        }
    }

    private fun handleIntent(intent: Intent?) {
        if (intent == null) return
        val action = intent.action
        val uri: Uri? = when (action) {
            Intent.ACTION_SEND -> intent.getParcelableExtra(Intent.EXTRA_STREAM)
            Intent.ACTION_VIEW -> intent.data
            else -> null
        }

        if (uri != null) {
            try {
                var fileName = "imported_file.xlsx"
                if (uri.scheme == "content") {
                    contentResolver.query(uri, null, null, null, null)?.use { cursor ->
                        val nameIndex = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                        if (nameIndex != -1 && cursor.moveToFirst()) {
                            val name = cursor.getString(nameIndex)
                            if (!name.isNullOrBlank()) {
                                fileName = name
                            }
                        }
                    }
                } else if (uri.scheme == "file") {
                    val lastSegment = uri.lastPathSegment
                    if (!lastSegment.isNullOrBlank()) {
                        fileName = lastSegment
                    }
                }

                try {
                    fileName = URLDecoder.decode(fileName, "UTF-8")
                } catch (_: Exception) {}

                val cacheFile = File(cacheDir, fileName)
                contentResolver.openInputStream(uri)?.use { input ->
                    FileOutputStream(cacheFile).use { output ->
                        input.copyTo(output)
                    }
                }

                if (cacheFile.exists() && cacheFile.length() > 0) {
                    pendingFilePath = cacheFile.absolutePath
                    pendingFileName = fileName
                }
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }
    }
}
