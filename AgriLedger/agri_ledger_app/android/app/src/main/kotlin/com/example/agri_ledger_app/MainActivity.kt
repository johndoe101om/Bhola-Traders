package com.example.agri_ledger_app

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.Text
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.util.UUID

class MainActivity : FlutterFragmentActivity() {
    companion object {
        private const val CHANNEL = "com.agriledger/upi_share"
        private const val REQ_PICK_IMAGE = 9101
        private const val MAX_IMAGE_BYTES = 20L * 1024L * 1024L
        private val ALLOWED_MIME_TYPES = setOf(
            "image/png",
            "image/jpeg",
            "image/jpg",
            "image/webp"
        )
    }

    private var methodChannel: MethodChannel? = null
    private var pendingSharedImagePath: String? = null
    private var pickImagePendingResult: MethodChannel.Result? = null
    private val textRecognizer by lazy {
        TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        captureShareIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        if (captureShareIntent(intent)) {
            methodChannel?.invokeMethod("onSharedImageAvailable", null)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "consumePendingSharedImage" -> {
                        val path = pendingSharedImagePath
                        pendingSharedImagePath = null
                        result.success(path)
                    }

                    "pickImage" -> {
                        if (pickImagePendingResult != null) {
                            result.error("BUSY", "Image picker already active", null)
                            return@setMethodCallHandler
                        }
                        pickImagePendingResult = result
                        val pickIntent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "image/*"
                        }
                        startActivityForResult(pickIntent, REQ_PICK_IMAGE)
                    }

                    "extractTextFromImage" -> {
                        val path = call.argument<String>("path")
                        if (path.isNullOrBlank()) {
                            result.error("INVALID_ARG", "Missing image path", null)
                            return@setMethodCallHandler
                        }
                        runOcrOnSafePath(path, result)
                    }

                    else -> result.notImplemented()
                }
            }
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == REQ_PICK_IMAGE) {
            val pending = pickImagePendingResult
            pickImagePendingResult = null
            if (pending == null) return

            if (resultCode != Activity.RESULT_OK || data?.data == null) {
                pending.success(null)
                return
            }

            val copied = copyUriToSafeCache(data.data!!)
            pending.success(copied)
        }
    }

    private fun captureShareIntent(incoming: Intent?): Boolean {
        if (incoming == null) return false
        if (incoming.action != Intent.ACTION_SEND) return false

        val mime = incoming.type?.lowercase() ?: ""
        if (!mime.startsWith("image/")) return false

        val streamUri: Uri? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            incoming.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
        } else {
            @Suppress("DEPRECATION")
            incoming.getParcelableExtra(Intent.EXTRA_STREAM) as? Uri
        } ?: incoming.clipData?.takeIf { it.itemCount > 0 }?.getItemAt(0)?.uri

        incoming.action = null
        if (streamUri == null) return false

        val copiedPath = copyUriToSafeCache(streamUri)
        if (copiedPath != null) {
            pendingSharedImagePath = copiedPath
            return true
        }
        return false
    }

    private fun copyUriToSafeCache(uri: Uri): String? {
        return try {
            val resolvedMime = contentResolver.getType(uri)?.lowercase()
            if (resolvedMime != null && !ALLOWED_MIME_TYPES.contains(resolvedMime)) {
                return null
            }

            val ext = when (resolvedMime) {
                "image/jpeg", "image/jpg" -> "jpg"
                "image/webp" -> "webp"
                else -> "png"
            }

            val dir = File(cacheDir, "shared_upi_imports").apply {
                if (!exists()) mkdirs()
            }
            cleanupOldCacheFiles(dir)

            val outFile = File(dir, "upi_${System.currentTimeMillis()}_${UUID.randomUUID()}.$ext")
            contentResolver.openInputStream(uri)?.use { input ->
                FileOutputStream(outFile).use { output ->
                    val buffer = ByteArray(8192)
                    var totalBytes = 0L
                    while (true) {
                        val read = input.read(buffer)
                        if (read == -1) break
                        totalBytes += read
                        if (totalBytes > MAX_IMAGE_BYTES) {
                            outFile.delete()
                            return null
                        }
                        output.write(buffer, 0, read)
                    }
                }
            } ?: return null

            if (!outFile.exists() || outFile.length() == 0L) {
                outFile.delete()
                return null
            }
            outFile.absolutePath
        } catch (_: Exception) {
            null
        }
    }

    private fun cleanupOldCacheFiles(dir: File) {
        val cutoff = System.currentTimeMillis() - (7L * 24L * 60L * 60L * 1000L)
        dir.listFiles()?.forEach { f ->
            if (f.isFile && f.lastModified() < cutoff) {
                f.delete()
            }
        }
    }

    private fun runOcrOnSafePath(rawPath: String, result: MethodChannel.Result) {
        try {
            val target = File(rawPath).canonicalFile
            val allowedRoots = listOf(cacheDir.canonicalFile, filesDir.canonicalFile)
            val isAllowed = allowedRoots.any { root ->
                target.path.startsWith(root.path + File.separator)
            }
            if (!isAllowed || !target.exists() || !target.isFile) {
                result.error("INVALID_FILE", "Screenshot file unavailable", null)
                return
            }

            val image = InputImage.fromFilePath(this, Uri.fromFile(target))
            textRecognizer.process(image)
                .addOnSuccessListener { visionText ->
                    val orderedLines = extractOrderedLines(visionText)
                    result.success(
                        mapOf(
                            "fullText" to visionText.text,
                            "lines" to orderedLines
                        )
                    )
                }
                .addOnFailureListener {
                    result.error("OCR_FAILED", "Could not read screenshot text", null)
                }
        } catch (_: Exception) {
            result.error("OCR_ERROR", "Unable to inspect screenshot", null)
        }
    }

    private fun extractOrderedLines(visionText: Text): List<String> {
        val lines = mutableListOf<Pair<Int, String>>()
        for (block in visionText.textBlocks) {
            for (line in block.lines) {
                val clean = line.text.trim()
                if (clean.isNotEmpty()) {
                    lines.add((line.boundingBox?.top ?: Int.MAX_VALUE) to clean)
                }
            }
        }
        return lines.sortedBy { it.first }.map { it.second }
    }

    override fun onDestroy() {
        textRecognizer.close()
        super.onDestroy()
    }
}
