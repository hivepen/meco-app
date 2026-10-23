package com.example.nauta

import android.content.Context
import android.content.Intent
import android.net.wifi.WifiManager
import android.os.Build
import android.os.Bundle
import androidx.core.content.pm.ShortcutInfoCompat
import androidx.core.content.pm.ShortcutManagerCompat
import androidx.core.graphics.drawable.IconCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "com.example.nauta/native"
        var methodChannel: MethodChannel? = null
    }

    private var pendingShortcutAccountId: Int? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handleShortcutIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleShortcutIntent(intent)
    }

    private fun handleShortcutIntent(intent: Intent?) {
        if (intent?.action == "com.example.nauta.CONNECT") {
            val accountId = intent.getIntExtra("ACCOUNT_ID", -1)
            if (accountId != -1) {
                val channel = methodChannel
                if (channel != null) {
                    channel.invokeMethod("onShortcutConnect", accountId)
                } else {
                    pendingShortcutAccountId = accountId
                }
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel = channel

        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "getInitialShortcutAccountId" -> {
                    val id = pendingShortcutAccountId
                    pendingShortcutAccountId = null
                    result.success(id)
                }
                "getWifiSignalStrength" -> {
                    result.success(getWifiSignalStrength())
                }
                "getGatewayIp" -> {
                    result.success(getGatewayIp())
                }
                "updateShortcuts" -> {
                    @Suppress("UNCHECKED_CAST")
                    val accounts = call.argument<List<Map<String, Any>>>("accounts") ?: emptyList()
                    updateShortcuts(accounts)
                    result.success(null)
                }
                "startConnectionService" -> {
                    val serviceIntent = Intent(this, ConnectionForegroundService::class.java)
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        startForegroundService(serviceIntent)
                    } else {
                        startService(serviceIntent)
                    }
                    result.success(null)
                }
                "updateConnectionNotification" -> {
                    val title = call.argument<String>("title") ?: "Conectado"
                    val text = call.argument<String>("text") ?: "Calculando tiempo..."
                    val serviceIntent = Intent(this, ConnectionForegroundService::class.java).apply {
                        action = "ACTION_UPDATE"
                        putExtra("TITLE", title)
                        putExtra("TEXT", text)
                    }
                    startService(serviceIntent)
                    result.success(null)
                }
                "stopConnectionService" -> {
                    val serviceIntent = Intent(this, ConnectionForegroundService::class.java).apply {
                        action = "ACTION_STOP"
                    }
                    startService(serviceIntent)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onDestroy() {
        if (methodChannel != null) {
            methodChannel = null
        }
        super.onDestroy()
    }

    @Suppress("DEPRECATION")
    private fun getWifiSignalStrength(): Int {
        return try {
            val wifiManager = applicationContext.getSystemService(Context.WIFI_SERVICE) as WifiManager
            val info = wifiManager.connectionInfo
            if (info != null && info.rssi != -127) {
                WifiManager.calculateSignalLevel(info.rssi, 100)
            } else {
                0
            }
        } catch (e: Exception) {
            0
        }
    }

    @Suppress("DEPRECATION")
    private fun getGatewayIp(): String? {
        return try {
            val wifiManager = applicationContext.getSystemService(Context.WIFI_SERVICE) as WifiManager
            val dhcp = wifiManager.dhcpInfo
            if (dhcp != null && dhcp.gateway != 0) {
                val ip = dhcp.gateway
                String.format(
                    "%d.%d.%d.%d",
                    ip and 0xFF,
                    ip shr 8 and 0xFF,
                    ip shr 16 and 0xFF,
                    ip shr 24 and 0xFF
                )
            } else {
                null
            }
        } catch (e: Exception) {
            null
        }
    }

    private fun updateShortcuts(accounts: List<Map<String, Any>>) {
        try {
            val shortcuts = accounts.take(4).mapNotNull { account ->
                val id = (account["id"] as? Number)?.toInt() ?: return@mapNotNull null
                val username = account["username"] as? String ?: return@mapNotNull null
                val domain = account["domain"] as? String ?: ""

                val intent = Intent(this, MainActivity::class.java).apply {
                    action = "com.example.nauta.CONNECT"
                    putExtra("ACCOUNT_ID", id)
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK
                }

                ShortcutInfoCompat.Builder(this, "shortcut_$id")
                    .setShortLabel(username)
                    .setLongLabel("Conectar a $domain")
                    .setIcon(IconCompat.createWithResource(this, R.mipmap.ic_launcher))
                    .setIntent(intent)
                    .build()
            }
            ShortcutManagerCompat.setDynamicShortcuts(this, shortcuts)
        } catch (e: Exception) {
            // Ignore shortcut errors on unsupported launchers
        }
    }
}
