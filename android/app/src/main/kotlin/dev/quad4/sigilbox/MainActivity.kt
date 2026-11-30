package dev.quad4.sigilbox

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.ClipData
import android.content.ClipboardManager
import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.net.ConnectivityManager
import android.net.Uri
import android.provider.DocumentsContract
import android.net.NetworkCapabilities
import android.os.Build
import android.os.Bundle
import android.os.PersistableBundle
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import androidx.activity.result.contract.ActivityResultContracts
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private val hardware by lazy { HardwareKey(this) }
    private val bioKey by lazy { BioKey(this) }
    private var notifyPermissionResult: MethodChannel.Result? = null
    private val notificationPermission = registerForActivityResult(
        ActivityResultContracts.RequestPermission(),
    ) { granted ->
        notifyPermissionResult?.success(granted)
        notifyPermissionResult = null
    }
    private var pickFolderResult: MethodChannel.Result? = null
    private val openBackupTree = registerForActivityResult(
        ActivityResultContracts.OpenDocumentTree(),
    ) { uri ->
        val pending = pickFolderResult
        pickFolderResult = null
        if (pending == null) return@registerForActivityResult
        if (uri == null) {
            pending.success(null)
            return@registerForActivityResult
        }
        val flags = Intent.FLAG_GRANT_READ_URI_PERMISSION or
            Intent.FLAG_GRANT_WRITE_URI_PERMISSION
        try {
            contentResolver.takePersistableUriPermission(uri, flags)
        } catch (error: Exception) {
            // some providers do not offer persistable permissions; the
            // folder still works until reboot
        }
        val name = treeDisplayName(uri) ?: "Backup folder"
        pending.success(mapOf("uri" to uri.toString(), "name" to name))
    }
    override fun onCreate(savedInstanceState: Bundle?) {
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        super.onCreate(savedInstanceState)
        window.decorView.filterTouchesWhenObscured = true
        if (Build.VERSION.SDK_INT >= 31) {
            try {
                window.setHideOverlayWindows(true)
            } catch (error: Exception) {
                // the permission may not be granted on some builds
            }
        }
        if (Build.VERSION.SDK_INT >= 26) {
            window.decorView.rootView.importantForAutofill =
                View.IMPORTANT_FOR_AUTOFILL_NO_EXCLUDE_DESCENDANTS
        }
        if (Build.VERSION.SDK_INT >= 33) {
            setRecentsScreenshotEnabled(false)
        }
    }

    override fun dispatchTouchEvent(event: MotionEvent): Boolean {
        val obscured = MotionEvent.FLAG_WINDOW_IS_OBSCURED or
            MotionEvent.FLAG_WINDOW_IS_PARTIALLY_OBSCURED
        if (event.flags and obscured != 0) {
            return false
        }
        return super.dispatchTouchEvent(event)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "setSecure" -> {
                    val on = call.argument<Boolean>("on") ?: true
                    if (on) {
                        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    } else {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    }
                    result.success(null)
                }
                "setLauncher" -> {
                    setLauncher(call.argument<String>("which") ?: "sigil")
                    result.success(null)
                }
                "setAwake" -> {
                    val on = call.argument<Boolean>("on") ?: false
                    if (on) {
                        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    } else {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    }
                    result.success(null)
                }
                "copySensitive" -> {
                    val text = call.argument<String>("text") ?: ""
                    val clip = ClipData.newPlainText("sigilbox", text)
                    if (Build.VERSION.SDK_INT >= 33) {
                        val extras = PersistableBundle()
                        extras.putBoolean("android.content.extra.IS_SENSITIVE", true)
                        clip.description.extras = extras
                    }
                    val clipboard = getSystemService(ClipboardManager::class.java)
                    clipboard.setPrimaryClip(clip)
                    result.success(true)
                }
                "networkInfo" -> {
                    try {
                        result.success(networkInfo())
                    } catch (error: Exception) {
                        result.success(mapOf("transport" to "none"))
                    }
                }
                "hardwareHmac" -> {
                    val raw = call.argument<String>("challenge")
                    val slot = call.argument<Int>("slot") ?: 2
                    if (raw.isNullOrEmpty()) {
                        result.error("hardware", "Hardware key was not read", null)
                    } else {
                        Thread {
                            try {
                                val mac = hardware.hmac(android.util.Base64.decode(raw, android.util.Base64.DEFAULT), slot)
                                runOnUiThread {
                                    result.success(android.util.Base64.encodeToString(mac, android.util.Base64.NO_WRAP))
                                }
                            } catch (error: Exception) {
                                runOnUiThread {
                                    result.error("hardware", error.message ?: "Hardware key was not read", null)
                                }
                            }
                        }.start()
                    }
                }
                "bioStatus" -> {
                    try {
                        result.success(bioKey.status())
                    } catch (error: Exception) {
                        result.error("failed", error.message, null)
                    }
                }
                "bioEnroll" -> {
                    val dekB64 = call.argument<String>("dek")
                    val dek = try {
                        android.util.Base64.decode(dekB64 ?: "", android.util.Base64.NO_WRAP)
                    } catch (error: Exception) {
                        null
                    }
                    if (dek == null || dek.size != 32) {
                        result.error("failed", "Bad key material", null)
                    } else {
                        bioKey.enroll(dek, result)
                    }
                }
                "bioUnlock" -> {
                    bioKey.unlock(result)
                }
                "bioClear" -> {
                    bioKey.clear()
                    result.success(null)
                }
                "pickBackupFolder" -> {
                    if (pickFolderResult != null) {
                        result.error("busy", "A folder pick is already open", null)
                    } else {
                        pickFolderResult = result
                        openBackupTree.launch(null)
                    }
                }
                "writeBackup" -> {
                    val treeUri = call.argument<String>("treeUri") ?: ""
                    val fileName = call.argument<String>("fileName") ?: ""
                    val bytes = call.argument<ByteArray>("bytes")
                    if (treeUri.isEmpty() || fileName.isEmpty() || bytes == null) {
                        result.error("writeFailed", "Bad backup write call", null)
                    } else {
                        runBackupIo(result) {
                            writeBackupFile(treeUri, fileName, bytes)
                            null
                        }
                    }
                }
                "readBackup" -> {
                    val docUri = call.argument<String>("docUri") ?: ""
                    runBackupIo(result) { readBackupFile(docUri) }
                }
                "listBackups" -> {
                    val treeUri = call.argument<String>("treeUri") ?: ""
                    runBackupIo(result) { listBackupFiles(treeUri) }
                }
                "deleteBackup" -> {
                    val docUri = call.argument<String>("docUri") ?: ""
                    runBackupIo(result) {
                        deleteBackupFile(docUri)
                        null
                    }
                }
                "checkBackupFolder" -> {
                    val treeUri = call.argument<String>("treeUri") ?: ""
                    runBackupIo(result) { backupFolderWritable(treeUri) }
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ALERTS).setMethodCallHandler { call, result ->
            when (call.method) {
                "request" -> requestNotifications(result)
                "show" -> {
                    showAlert(
                        call.argument<Int>("id") ?: 7101,
                        call.argument<String>("title") ?: "Sigilbox",
                        call.argument<String>("body") ?: "",
                    )
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun requestNotifications(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < 33) {
            result.success(true)
            return
        }
        val granted = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.POST_NOTIFICATIONS,
        ) == PackageManager.PERMISSION_GRANTED
        if (granted) {
            result.success(true)
            return
        }
        notifyPermissionResult = result
        notificationPermission.launch(Manifest.permission.POST_NOTIFICATIONS)
    }

    private fun showAlert(id: Int, title: String, body: String) {
        val manager = getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= 26) {
            manager.createNotificationChannel(
                NotificationChannel(
                    "confirmations",
                    getString(R.string.channel_confirmations),
                    NotificationManager.IMPORTANCE_DEFAULT,
                ),
            )
        }
        val launch = packageManager.getLaunchIntentForPackage(packageName)
        val pending = PendingIntent.getActivity(
            this,
            0,
            launch,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            Notification.Builder(this, "confirmations")
        } else {
            Notification.Builder(this)
        }
        manager.notify(
            id,
            builder
                .setSmallIcon(R.drawable.ic_stat_sigil)
                .setContentTitle(title)
                .setContentText(body)
                .setAutoCancel(true)
                .setVisibility(Notification.VISIBILITY_SECRET)
                .setContentIntent(pending)
                .build(),
        )
    }

    private fun setLauncher(which: String) {
        val pm = packageManager
        val pkg = packageName
        val aliases = linkedMapOf(
            "sigil" to "$pkg.LauncherSigil",
            "calculator" to "$pkg.LauncherCalculator",
            "calendar" to "$pkg.LauncherCalendar",
        )
        val target = aliases[which] ?: aliases.getValue("sigil")
        pm.setComponentEnabledSetting(
            ComponentName(pkg, target),
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
            PackageManager.DONT_KILL_APP,
        )
        for ((key, name) in aliases) {
            if (key == which) continue
            pm.setComponentEnabledSetting(
                ComponentName(pkg, name),
                PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                PackageManager.DONT_KILL_APP,
            )
        }
    }

    private fun runBackupIo(result: MethodChannel.Result, work: () -> Any?) {
        Thread {
            try {
                val value = work()
                runOnUiThread { result.success(value) }
            } catch (error: SecurityException) {
                runOnUiThread {
                    result.error("permissionLost", error.message, null)
                }
            } catch (error: java.io.FileNotFoundException) {
                runOnUiThread {
                    result.error("folderMissing", error.message, null)
                }
            } catch (error: Exception) {
                runOnUiThread {
                    result.error("writeFailed", error.message, null)
                }
            }
        }.start()
    }

    private fun treeDisplayName(tree: Uri): String? {
        return try {
            val docId = DocumentsContract.getTreeDocumentId(tree)
            val docUri = DocumentsContract.buildDocumentUriUsingTree(tree, docId)
            contentResolver.query(
                docUri,
                arrayOf(DocumentsContract.Document.COLUMN_DISPLAY_NAME),
                null,
                null,
                null,
            )?.use { cursor ->
                if (cursor.moveToFirst()) cursor.getString(0) else null
            }
        } catch (error: Exception) {
            null
        }
    }

    private fun writeBackupFile(treeUri: String, fileName: String, bytes: ByteArray) {
        val tree = Uri.parse(treeUri)
        val docId = DocumentsContract.getTreeDocumentId(tree)
        val parent = DocumentsContract.buildDocumentUriUsingTree(tree, docId)
        val children = DocumentsContract.buildChildDocumentsUriUsingTree(tree, docId)
        var target: Uri? = null
        contentResolver.query(
            children,
            arrayOf(
                DocumentsContract.Document.COLUMN_DOCUMENT_ID,
                DocumentsContract.Document.COLUMN_DISPLAY_NAME,
            ),
            null,
            null,
            null,
        )?.use { cursor ->
            while (cursor.moveToNext()) {
                if (cursor.getString(1) == fileName) {
                    target = DocumentsContract.buildDocumentUriUsingTree(tree, cursor.getString(0))
                    break
                }
            }
        }
        var doc = target
        if (doc == null) {
            doc = DocumentsContract.createDocument(
                contentResolver,
                parent,
                "application/octet-stream",
                fileName,
            ) ?: throw java.io.IOException("the folder refused the new file")
        }
        val stream = contentResolver.openOutputStream(doc, "wt")
            ?: throw java.io.IOException("the backup file could not be opened")
        stream.use { it.write(bytes) }
    }

    private fun readBackupFile(docUri: String): ByteArray {
        val stream = contentResolver.openInputStream(Uri.parse(docUri))
            ?: throw java.io.FileNotFoundException("the backup file is gone")
        return stream.use { it.readBytes() }
    }

    private fun listBackupFiles(treeUri: String): List<Map<String, Any>> {
        val tree = Uri.parse(treeUri)
        val docId = DocumentsContract.getTreeDocumentId(tree)
        val children = DocumentsContract.buildChildDocumentsUriUsingTree(tree, docId)
        val out = mutableListOf<Map<String, Any>>()
        contentResolver.query(
            children,
            arrayOf(
                DocumentsContract.Document.COLUMN_DOCUMENT_ID,
                DocumentsContract.Document.COLUMN_DISPLAY_NAME,
                DocumentsContract.Document.COLUMN_SIZE,
                DocumentsContract.Document.COLUMN_MIME_TYPE,
            ),
            null,
            null,
            null,
        )?.use { cursor ->
            while (cursor.moveToNext()) {
                val mime = cursor.getString(3) ?: ""
                if (mime == DocumentsContract.Document.MIME_TYPE_DIR) continue
                val name = cursor.getString(1) ?: continue
                val uri = DocumentsContract.buildDocumentUriUsingTree(tree, cursor.getString(0))
                out.add(
                    mapOf(
                        "name" to name,
                        "uri" to uri.toString(),
                        "size" to cursor.getLong(2),
                    ),
                )
            }
        } ?: throw java.io.FileNotFoundException("the backup folder is gone")
        return out
    }

    private fun deleteBackupFile(docUri: String) {
        DocumentsContract.deleteDocument(contentResolver, Uri.parse(docUri))
    }

    private fun backupFolderWritable(treeUri: String): Boolean {
        val tree = Uri.parse(treeUri)
        val persisted = contentResolver.persistedUriPermissions.any {
            it.uri == tree && it.isWritePermission
        }
        if (!persisted) return false
        return try {
            listBackupFiles(treeUri)
            true
        } catch (error: Exception) {
            false
        }
    }

    companion object {
        private const val CHANNEL = "dev.quad4.sigilbox/guard"
        private const val ALERTS = "dev.quad4.sigilbox/alerts"
    }
    private fun networkInfo(): Map<String, Any> {
        val connectivity = getSystemService(ConnectivityManager::class.java)
            ?: return mapOf("transport" to "none")
        val network = connectivity.activeNetwork
            ?: return mapOf("transport" to "none")
        val capabilities = connectivity.getNetworkCapabilities(network)
            ?: return mapOf("transport" to "none")
        val transport = when {
            capabilities.hasTransport(NetworkCapabilities.TRANSPORT_VPN) &&
                !capabilities.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) &&
                !capabilities.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) -> "vpn"
            capabilities.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) -> "wifi"
            capabilities.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) -> "ethernet"
            capabilities.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> "cellular"
            capabilities.hasTransport(NetworkCapabilities.TRANSPORT_VPN) -> "vpn"
            else -> "none"
        }
        if (transport == "none" || transport == "cellular" || transport == "vpn") {
            return mapOf("transport" to transport)
        }
        val link = connectivity.getLinkProperties(network)
        var address = ""
        var prefix = 0
        var gateway = ""
        if (link != null) {
            for (linkAddress in link.linkAddresses) {
                val host = linkAddress.address.hostAddress ?: continue
                if (host.contains(".")) {
                    address = host
                    prefix = linkAddress.prefixLength
                    break
                }
            }
            for (route in link.routes) {
                val routeGateway = route.gateway
                if (route.isDefaultRoute && routeGateway != null) {
                    val host = routeGateway.hostAddress ?: continue
                    if (host.contains(".")) {
                        gateway = host
                        break
                    }
                }
            }
        }
        if (address.isEmpty()) return mapOf("transport" to "none")
        return mapOf(
            "transport" to transport,
            "gateway" to gateway,
            "prefix" to prefix,
            "address" to address,
        )
    }
}
