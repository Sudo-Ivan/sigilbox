package dev.quad4.sigilbox

import android.content.ComponentName
import android.content.pm.PackageManager
import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private val hardware by lazy { HardwareKey(this) }
    override fun onCreate(savedInstanceState: Bundle?) {
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        super.onCreate(savedInstanceState)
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
    }
}
