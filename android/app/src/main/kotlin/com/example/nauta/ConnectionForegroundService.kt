package com.example.nauta

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import androidx.core.app.NotificationCompat

class ConnectionForegroundService : Service() {
    private var isServiceRunning = false

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            "ACTION_DISCONNECT" -> {
                Handler(Looper.getMainLooper()).post {
                    MainActivity.methodChannel?.invokeMethod("onNotificationDisconnect", null)
                }
                stopSelf()
                return START_NOT_STICKY
            }
            "ACTION_STOP" -> {
                stopSelf()
                return START_NOT_STICKY
            }
            "ACTION_UPDATE" -> {
                val title = intent.getStringExtra("TITLE") ?: "Conectado"
                val text = intent.getStringExtra("TEXT") ?: "Calculando tiempo..."
                if (!isServiceRunning) {
                    isServiceRunning = true
                    startForeground(1, buildNotification(title, text))
                } else {
                    updateNotification(title, text)
                }
                return START_STICKY
            }
            else -> {
                if (!isServiceRunning) {
                    isServiceRunning = true
                    startForeground(1, buildNotification("Conectado", "Calculando tiempo..."))
                }
                return START_STICKY
            }
        }
    }

    private fun buildNotification(title: String, text: String): Notification {
        val pendingIntent = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_SINGLE_TOP
            },
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val disconnectIntent = PendingIntent.getService(
            this,
            1,
            Intent(this, ConnectionForegroundService::class.java).apply {
                action = "ACTION_DISCONNECT"
            },
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        return NotificationCompat.Builder(this, "nauta_connection")
            .setContentTitle(title)
            .setContentText(text)
            .setSmallIcon(R.drawable.ic_cute_router)
            .setStyle(NotificationCompat.BigTextStyle().bigText(text))
            .setContentIntent(pendingIntent)
            .addAction(
                android.R.drawable.ic_menu_close_clear_cancel,
                "Desconectar",
                disconnectIntent
            )
            .setOngoing(true)
            .build()
    }

    private fun updateNotification(title: String, text: String) {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.notify(1, buildNotification(title, text))
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                "nauta_connection",
                "Conexión Nauta",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Muestra el estado de la conexión activa"
            }
            val manager = getSystemService(NotificationManager::class.java)
            manager.createNotificationChannel(channel)
        }
    }

    override fun onDestroy() {
        isServiceRunning = false
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
