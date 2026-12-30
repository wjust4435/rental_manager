package com.wjust4435.rental_manager

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.DocumentsContract
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {

    private val UPDATER_CHANNEL = "com.wjust4435.rental_manager/updater"
    private val BACKUP_FOLDER_CHANNEL = "com.wjust4435.rental_manager/backup_folder"
    private val REQ_PICK_BACKUP_FOLDER = 9104
    private val MAX_BACKUP_READ_BYTES = 100L * 1024L * 1024L // 100 MB safety cap
    private var pendingFolderResult: MethodChannel.Result? = null
    private val safExecutor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    private fun sanitizeFileName(raw: String): String {
        val cleaned = raw
            .replace(Regex("[<>:\"/\\\\|?*\\u0000-\\u001F\\u007F-\\u009F]"), "_")
            .replace(Regex("\\.\\.+"), "_")
            .trim()
        val dotOrUnderscoreOnly = Regex("^[._]+$")
        if (cleaned.isEmpty() || dotOrUnderscoreOnly.matches(cleaned)) return "RentalERP_Backup.zip"
        val lower = cleaned.lowercase()
        val ext = when {
            lower.endsWith(".zip.enc") -> cleaned.substring(cleaned.length - 8)
            lower.endsWith(".zip") -> cleaned.substring(cleaned.length - 4)
            lower.endsWith(".db") -> cleaned.substring(cleaned.length - 3)
            else -> ""
        }
        val stem = if (ext.isNotEmpty()) cleaned.substring(0, cleaned.length - ext.length) else cleaned
        val maxStem = (96 - ext.length).coerceAtLeast(16)
        val safeStem = (if (stem.isBlank() || dotOrUnderscoreOnly.matches(stem)) "RentalERP_Backup" else stem).take(maxStem)
        return "$safeStem$ext"
    }

    private fun isBackupName(name: String): Boolean {
        val lower = name.lowercase()
        return lower.endsWith(".zip") || lower.endsWith(".zip.enc")
    }

    private fun isValidContentUri(uriStr: String?): Uri? {
        if (uriStr.isNullOrBlank()) return null
        val uri = try {
            Uri.parse(uriStr)
        } catch (_: Exception) {
            return null
        }
        return if (uri.scheme == "content") uri else null
    }

    private fun resolveDisplayName(treeUri: Uri): String {
        return try {
            val docId = DocumentsContract.getTreeDocumentId(treeUri)
            val tail = docId.substringAfterLast(':').ifBlank { docId }
            tail.ifBlank { "Selected Folder" }
        } catch (_: Exception) {
            "Selected Folder"
        }
    }

    private fun postSuccess(result: MethodChannel.Result, value: Any?) {
        mainHandler.post { result.success(value) }
    }

    private fun postError(result: MethodChannel.Result, code: String, message: String?) {
        mainHandler.post { result.error(code, message, null) }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, UPDATER_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getSupportedAbis" -> {
                        try {
                            val abis = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                                Build.SUPPORTED_ABIS.toList()
                            } else {
                                listOf(Build.CPU_ABI, Build.CPU_ABI2).filter { !it.isNullOrEmpty() }
                            }
                            result.success(abis)
                        } catch (e: Exception) {
                            result.error("ABI_ERROR", e.message, null)
                        }
                    }
                    "installApk" -> {
                        val filePath = call.argument<String>("filePath")
                        if (filePath.isNullOrEmpty()) {
                            result.error("INVALID_PATH", "File path is required", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val updatesDir = File(context.cacheDir, "updates").canonicalFile
                            val file = File(filePath).canonicalFile
                            if (!file.path.startsWith(updatesDir.path + File.separator) ||
                                !file.name.lowercase().endsWith(".apk")
                            ) {
                                result.error("INVALID_PATH", "APK path must reside inside cacheDir/updates/", null)
                                return@setMethodCallHandler
                            }
                            if (!file.exists()) {
                                result.error("FILE_NOT_FOUND", "APK file does not exist", null)
                                return@setMethodCallHandler
                            }
                            val apkUri: Uri = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                                FileProvider.getUriForFile(
                                    context,
                                    "${context.packageName}.fileprovider",
                                    file
                                )
                            } else {
                                Uri.fromFile(file)
                            }
                            val intent = Intent(Intent.ACTION_VIEW).apply {
                                setDataAndType(apkUri, "application/vnd.android.package-archive")
                                flags = Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK
                            }
                            context.startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("INSTALL_ERROR", e.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BACKUP_FOLDER_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "pickFolder" -> {
                        if (pendingFolderResult != null) {
                            result.error("BUSY", "Folder picker is already open.", null)
                            return@setMethodCallHandler
                        }
                        pendingFolderResult = result
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
                            addFlags(
                                Intent.FLAG_GRANT_READ_URI_PERMISSION or
                                    Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
                                    Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION or
                                    Intent.FLAG_GRANT_PREFIX_URI_PERMISSION
                            )
                        }
                        try {
                            @Suppress("DEPRECATION")
                            startActivityForResult(intent, REQ_PICK_BACKUP_FOLDER)
                        } catch (e: Exception) {
                            val cb = pendingFolderResult
                            pendingFolderResult = null
                            cb?.error("PICKER_UNAVAILABLE", e.message ?: "Folder picker unavailable.", null)
                        }
                    }
                    "releaseUri" -> {
                        val treeUri = isValidContentUri(call.argument<String>("treeUri"))
                        if (treeUri != null) {
                            try {
                                val flags = Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
                                contentResolver.releasePersistableUriPermission(treeUri, flags)
                            } catch (_: Exception) {}
                        }
                        result.success(true)
                    }
                    "writeFile" -> {
                        val treeUri = isValidContentUri(call.argument<String>("treeUri"))
                        val rawName = call.argument<String>("fileName")
                        val bytes = call.argument<ByteArray>("bytes")
                        val mimeType = call.argument<String>("mimeType") ?: "application/octet-stream"
                        if (treeUri == null || rawName.isNullOrBlank() || bytes == null) {
                            result.error("INVALID_ARGS", "Valid treeUri, fileName, and bytes are required.", null)
                            return@setMethodCallHandler
                        }
                        val safeName = sanitizeFileName(rawName)
                        safExecutor.execute {
                            var createdUri: Uri? = null
                            try {
                                val parentDocUri = DocumentsContract.buildDocumentUriUsingTree(
                                    treeUri,
                                    DocumentsContract.getTreeDocumentId(treeUri)
                                )
                                val docUri = DocumentsContract.createDocument(
                                    contentResolver,
                                    parentDocUri,
                                    mimeType,
                                    safeName
                                ) ?: throw IllegalStateException("Could not create document in selected folder.")
                                createdUri = docUri
                                val outStream = try {
                                    contentResolver.openOutputStream(docUri, "wt")
                                } catch (_: Exception) {
                                    contentResolver.openOutputStream(docUri, "w")
                                } ?: throw IllegalStateException("Could not open output stream.")
                                outStream.use { out ->
                                    out.write(bytes)
                                    out.flush()
                                }
                                var actualName = safeName
                                var actualSize = bytes.size.toLong()
                                try {
                                    contentResolver.query(
                                        docUri,
                                        arrayOf(
                                            DocumentsContract.Document.COLUMN_DISPLAY_NAME,
                                            DocumentsContract.Document.COLUMN_SIZE
                                        ),
                                        null,
                                        null,
                                        null
                                    )?.use { cursor ->
                                        if (cursor.moveToFirst()) {
                                            val nIdx = cursor.getColumnIndex(DocumentsContract.Document.COLUMN_DISPLAY_NAME)
                                            val sIdx = cursor.getColumnIndex(DocumentsContract.Document.COLUMN_SIZE)
                                            if (nIdx >= 0 && !cursor.isNull(nIdx)) {
                                                actualName = cursor.getString(nIdx) ?: safeName
                                            }
                                            if (sIdx >= 0 && !cursor.isNull(sIdx)) {
                                                actualSize = cursor.getLong(sIdx)
                                            }
                                        }
                                    }
                                } catch (_: Exception) {}
                                postSuccess(
                                    result,
                                    mapOf("uri" to docUri.toString(), "name" to actualName, "size" to actualSize)
                                )
                            } catch (e: Exception) {
                                if (createdUri != null) {
                                    try {
                                        DocumentsContract.deleteDocument(contentResolver, createdUri)
                                    } catch (_: Exception) {}
                                }
                                postError(result, "SAF_WRITE_ERROR", e.message)
                            }
                        }
                    }
                    "listFiles" -> {
                        val treeUri = isValidContentUri(call.argument<String>("treeUri"))
                        if (treeUri == null) {
                            result.success(emptyList<Map<String, Any>>())
                            return@setMethodCallHandler
                        }
                        safExecutor.execute {
                            try {
                                val childrenUri = DocumentsContract.buildChildDocumentsUriUsingTree(
                                    treeUri,
                                    DocumentsContract.getTreeDocumentId(treeUri)
                                )
                                val out = mutableListOf<Map<String, Any>>()
                                val projection = arrayOf(
                                    DocumentsContract.Document.COLUMN_DOCUMENT_ID,
                                    DocumentsContract.Document.COLUMN_DISPLAY_NAME,
                                    DocumentsContract.Document.COLUMN_SIZE,
                                    DocumentsContract.Document.COLUMN_LAST_MODIFIED,
                                    DocumentsContract.Document.COLUMN_MIME_TYPE
                                )
                                contentResolver.query(childrenUri, projection, null, null, null)?.use { cursor ->
                                    val idIdx = cursor.getColumnIndex(DocumentsContract.Document.COLUMN_DOCUMENT_ID)
                                    val nameIdx = cursor.getColumnIndex(DocumentsContract.Document.COLUMN_DISPLAY_NAME)
                                    val sizeIdx = cursor.getColumnIndex(DocumentsContract.Document.COLUMN_SIZE)
                                    val modIdx = cursor.getColumnIndex(DocumentsContract.Document.COLUMN_LAST_MODIFIED)
                                    val mimeIdx = cursor.getColumnIndex(DocumentsContract.Document.COLUMN_MIME_TYPE)
                                    if (idIdx < 0 || nameIdx < 0) return@use
                                    while (cursor.moveToNext()) {
                                        val mime = if (mimeIdx >= 0 && !cursor.isNull(mimeIdx)) cursor.getString(mimeIdx) ?: "" else ""
                                        if (mime == DocumentsContract.Document.MIME_TYPE_DIR) continue
                                        val docId = if (!cursor.isNull(idIdx)) cursor.getString(idIdx) ?: "" else ""
                                        val name = if (!cursor.isNull(nameIdx)) cursor.getString(nameIdx) ?: "" else ""
                                        if (docId.isEmpty() || !isBackupName(name)) continue
                                        val docUri = DocumentsContract.buildDocumentUriUsingTree(treeUri, docId)
                                        val size = if (sizeIdx >= 0 && !cursor.isNull(sizeIdx)) cursor.getLong(sizeIdx) else 0L
                                        val mod = if (modIdx >= 0 && !cursor.isNull(modIdx)) cursor.getLong(modIdx) else 0L
                                        out.add(
                                            mapOf(
                                                "uri" to docUri.toString(),
                                                "name" to name,
                                                "size" to size,
                                                "lastModified" to mod
                                            )
                                        )
                                    }
                                }
                                postSuccess(result, out)
                            } catch (e: Exception) {
                                postError(result, "SAF_LIST_ERROR", e.message)
                            }
                        }
                    }
                    "readFile" -> {
                        val fileUri = isValidContentUri(call.argument<String>("fileUri"))
                        if (fileUri == null) {
                            result.error("INVALID_ARGS", "Valid fileUri is required.", null)
                            return@setMethodCallHandler
                        }
                        safExecutor.execute {
                            try {
                                val buffer = ByteArray(16 * 1024)
                                val out = ByteArrayOutputStream()
                                var total = 0L
                                contentResolver.openInputStream(fileUri)?.use { input ->
                                    while (true) {
                                        val read = input.read(buffer)
                                        if (read <= 0) break
                                        total += read
                                        if (total > MAX_BACKUP_READ_BYTES) {
                                            throw IllegalStateException("Backup file exceeds maximum supported size (100 MB).")
                                        }
                                        out.write(buffer, 0, read)
                                    }
                                } ?: throw IllegalStateException("Could not open input stream.")
                                postSuccess(result, out.toByteArray())
                            } catch (e: Exception) {
                                postError(result, "SAF_READ_ERROR", e.message)
                            }
                        }
                    }
                    "deleteFile" -> {
                        val fileUri = isValidContentUri(call.argument<String>("fileUri"))
                        if (fileUri == null) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        safExecutor.execute {
                            try {
                                val deleted = DocumentsContract.deleteDocument(contentResolver, fileUri)
                                postSuccess(result, deleted)
                            } catch (e: Exception) {
                                postError(result, "SAF_DELETE_ERROR", e.message)
                            }
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == REQ_PICK_BACKUP_FOLDER) {
            val cb = pendingFolderResult
            pendingFolderResult = null
            if (resultCode != RESULT_OK || data?.data == null) {
                cb?.success(null)
                return
            }
            val treeUri = data.data!!
            try {
                val persistFlags = Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
                contentResolver.takePersistableUriPermission(treeUri, persistFlags)
                cb?.success(mapOf("uri" to treeUri.toString(), "displayName" to resolveDisplayName(treeUri)))
            } catch (e: Exception) {
                cb?.error("SAF_PERMISSION_ERROR", e.message, null)
            }
            return
        }
        super.onActivityResult(requestCode, resultCode, data)
    }

    override fun onDestroy() {
        val cb = pendingFolderResult
        pendingFolderResult = null
        cb?.error("ACTIVITY_DESTROYED", "Activity was closed while picking a folder.", null)
        safExecutor.shutdown()
        super.onDestroy()
    }
}
