package dev.quad4.sigilbox

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.ClipData
import android.content.ClipboardManager
import android.content.ComponentName
import android.content.pm.PackageManager
import android.net.ConnectivityManager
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
    private var notifyPermissionResult: MethodChannel.Result? = null
    private val notificationPermission = registerForActivityResult(
        ActivityResultContracts.RequestPermission(),
    ) { granted ->
        notifyPermissionResult?.success(granted)
        notifyPermissionResult = null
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
                    "Steam confirmations",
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
