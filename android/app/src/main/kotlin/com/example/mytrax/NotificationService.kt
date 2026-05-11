package com.example.mytrax

import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import androidx.core.app.NotificationCompat

object NotificationService {
    const val CHANNEL_ID = "session_channel"
    const val NOTIFICATION_ID = 1
    const val ACTION_PAUSE_RESUME = "com.example.mytrax.PAUSE_RESUME"
    
    fun showSessionNotification(
        context: Context,
        sessionId: String,
        sessionName: String,
        elapsed: Int,
        target: Int,
        percentage: Int,
        isActive: Boolean
    ) {
        val notificationManager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        
        
        val actionIntent = Intent(context, NotificationActionReceiver::class.java).apply {
            action = ACTION_PAUSE_RESUME
            putExtra("session_id", sessionId)
            flags = Intent.FLAG_RECEIVER_FOREGROUND
        }
        val actionPendingIntent = PendingIntent.getBroadcast(
            context,
            sessionId.hashCode() + 12345,
            actionIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_MUTABLE
        )
        
        
        val tapIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
        }
        val tapPendingIntent = PendingIntent.getActivity(
            context,
            0,
            tapIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        
        
        val buttonText = if (isActive) "Pause" else "Resume"
        val buttonIcon = if (isActive) android.R.drawable.ic_media_pause else android.R.drawable.ic_media_play
        
        val builder = NotificationCompat.Builder(context, CHANNEL_ID)
            .setContentTitle("MyTrax - $sessionName")
            .setContentText("$elapsed / $target min • $percentage%")
            .setSmallIcon(R.drawable.mytrax_logo)
            .setContentIntent(tapPendingIntent)
            .setOngoing(true)
            .setProgress(100, percentage, false)
            .addAction(
                buttonIcon,
                buttonText,
                actionPendingIntent
            )
            .setAutoCancel(false)
            .setPriority(NotificationCompat.PRIORITY_LOW)
        
        notificationManager.notify(NOTIFICATION_ID, builder.build())
    }
    
    fun cancelSessionNotification(context: Context) {
        val notificationManager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        notificationManager.cancel(NOTIFICATION_ID)
    }
}
