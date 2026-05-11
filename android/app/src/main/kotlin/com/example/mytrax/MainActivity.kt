package com.example.mytrax

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.graphics.Color
import android.os.Build
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.mytrax/notification"
    private val NOTIFICATION_CHANNEL_ID = "mytrax_session_tracking"
    private val NOTIFICATION_ID = 1001
    private val TAG = "MyTraxNotification"
    
    private val ACTION_PAUSE_RESUME = "com.example.mytrax.PAUSE_RESUME"
    private val ACTION_RESET = "com.example.mytrax.RESET"
    
    private var currentSessionId: String? = null
    private var methodChannel: MethodChannel? = null

    private val notificationReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            when (intent?.action) {
                ACTION_PAUSE_RESUME -> {
                    val sessionId = intent.getStringExtra("sessionId")
                    Log.d(TAG, "Pause/Resume clicked for session: $sessionId")
                    sessionId?.let {
                        methodChannel?.invokeMethod("toggleSession", mapOf("sessionId" to it))
                    }
                }
                ACTION_RESET -> {
                    val sessionId = intent.getStringExtra("sessionId")
                    Log.d(TAG, "Reset clicked for session: $sessionId")
                    sessionId?.let {
                        methodChannel?.invokeMethod("resetSession", mapOf("sessionId" to it))
                    }
                }
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        Log.d(TAG, "Configuring Flutter Engine")
        
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(notificationReceiver, IntentFilter().apply {
                addAction(ACTION_PAUSE_RESUME)
                addAction(ACTION_RESET)
            }, RECEIVER_NOT_EXPORTED)
        } else {
            registerReceiver(notificationReceiver, IntentFilter().apply {
                addAction(ACTION_PAUSE_RESUME)
                addAction(ACTION_RESET)
            })
        }
        
        createNotificationChannel()
        
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel?.setMethodCallHandler { call, result ->
            Log.d(TAG, "Method called: ${call.method}")
            
            when (call.method) {
                "showNotification" -> {
                    try {
                        val sessionId = call.argument<String>("sessionId") ?: ""
                        val sessionName = call.argument<String>("sessionName") ?: "Session"
                        val elapsed = call.argument<Int>("elapsed") ?: 0
                        val target = call.argument<Int>("target") ?: 0
                        val percentage = call.argument<Int>("percentage") ?: 0
                        val isActive = call.argument<Boolean>("isActive") ?: false
                        
                        currentSessionId = sessionId
                        
                        Log.d(TAG, "Showing notification: $sessionName, $elapsed/$target min, $percentage%, active: $isActive")
                        
                        showSessionNotification(
                            sessionId,
                            sessionName,
                            elapsed,
                            target,
                            percentage,
                            isActive
                        )
                        result.success(true)
                    } catch (e: Exception) {
                        Log.e(TAG, "Error showing notification", e)
                        result.error("NOTIFICATION_ERROR", e.message, null)
                    }
                }
                "cancelNotification" -> {
                    try {
                        Log.d(TAG, "Canceling notification")
                        cancelNotification()
                        result.success(true)
                    } catch (e: Exception) {
                        Log.e(TAG, "Error canceling notification", e)
                        result.error("CANCEL_ERROR", e.message, null)
                    }
                }
                else -> {
                    Log.w(TAG, "Method not implemented: ${call.method}")
                    result.notImplemented()
                }
            }
        }
        
        Log.d(TAG, "Flutter Engine configured successfully")
    }

    override fun onDestroy() {
        super.onDestroy()
        try {
            unregisterReceiver(notificationReceiver)
        } catch (e: Exception) {
            Log.e(TAG, "Error unregistering receiver", e)
        }
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Log.d(TAG, "Creating notification channel")
            
            val name = "MyTrax Session Tracking"
            val descriptionText = "Track your active sessions"
            val importance = NotificationManager.IMPORTANCE_LOW
            val channel = NotificationChannel(NOTIFICATION_CHANNEL_ID, name, importance).apply {
                description = descriptionText
                setSound(null, null)
                enableVibration(false)
                enableLights(false)
                lockscreenVisibility = NotificationCompat.VISIBILITY_PUBLIC
            }
            
            val notificationManager: NotificationManager =
                getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            notificationManager.createNotificationChannel(channel)
            
            Log.d(TAG, "Notification channel created: $NOTIFICATION_CHANNEL_ID")
        }
    }

    private fun showSessionNotification(
        sessionId: String,
        sessionName: String,
        elapsed: Int,
        target: Int,
        percentage: Int,
        isActive: Boolean
    ) {
        Log.d(TAG, "Building notification...")
        
        val intent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK
        }
        
        val pendingIntentFlags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }
        
        val pendingIntent: PendingIntent = PendingIntent.getActivity(
            this, 
            0, 
            intent, 
            pendingIntentFlags
        )

        
        val pauseResumeIntent = Intent(ACTION_PAUSE_RESUME).apply {
            putExtra("sessionId", sessionId)
        }
        val pauseResumePendingIntent = PendingIntent.getBroadcast(
            this,
            1,
            pauseResumeIntent,
            pendingIntentFlags
        )

        
        val resetIntent = Intent(ACTION_RESET).apply {
            putExtra("sessionId", sessionId)
        }
        val resetPendingIntent = PendingIntent.getBroadcast(
            this,
            2,
            resetIntent,
            pendingIntentFlags
        )

        
        val statusIndicator = if (isActive) "🟢" else "🔴"
        
        
        val statusText = "$elapsed min / $target min  •  $percentage% completed"
        
        
        val title = "$statusIndicator MyTrax - $sessionName"

        Log.d(TAG, "Notification title: $title")
        Log.d(TAG, "Notification text: $statusText")

        try {
            val builder = NotificationCompat.Builder(this, NOTIFICATION_CHANNEL_ID)
                .setSmallIcon(R.drawable.ic_notification)
                .setContentTitle(title)
                .setContentText(statusText)
                .setPriority(NotificationCompat.PRIORITY_LOW)
                .setContentIntent(pendingIntent)
                .setOngoing(isActive)
                .setAutoCancel(false)
                .setShowWhen(false)
                .setProgress(100, percentage, false)
                .setCategory(NotificationCompat.CATEGORY_PROGRESS)
                .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
                .setColor(Color.parseColor("#6C63FF"))
                .setSound(null)
                .setVibrate(null)
                
                .addAction(
                    android.R.drawable.ic_menu_revert,
                    "Reset",
                    resetPendingIntent
                )
                .apply {
                    if (isActive) {
                        addAction(
                            android.R.drawable.ic_media_pause,
                            "Pause",
                            pauseResumePendingIntent
                        )
                    } else {
                        addAction(
                            android.R.drawable.ic_media_play,
                            "Resume",
                            pauseResumePendingIntent
                        )
                    }
                }

            val notificationManager = NotificationManagerCompat.from(this)
            
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                if (checkSelfPermission(android.Manifest.permission.POST_NOTIFICATIONS) 
                    == android.content.pm.PackageManager.PERMISSION_GRANTED) {
                    notificationManager.notify(NOTIFICATION_ID, builder.build())
                    Log.d(TAG, "Notification posted successfully")
                } else {
                    Log.e(TAG, "POST_NOTIFICATIONS permission not granted")
                }
            } else {
                notificationManager.notify(NOTIFICATION_ID, builder.build())
                Log.d(TAG, "Notification posted successfully")
            }
        } catch (e: SecurityException) {
            Log.e(TAG, "SecurityException: No permission to post notification", e)
        } catch (e: Exception) {
            Log.e(TAG, "Error posting notification", e)
        }
    }

    private fun cancelNotification() {
        try {
            val notificationManager = NotificationManagerCompat.from(this)
            notificationManager.cancel(NOTIFICATION_ID)
            Log.d(TAG, "Notification canceled successfully")
        } catch (e: Exception) {
            Log.e(TAG, "Error canceling notification", e)
        }
    }
}