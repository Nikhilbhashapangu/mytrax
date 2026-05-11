package com.example.mytrax

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import org.json.JSONArray

class NotificationActionReceiver : BroadcastReceiver() {
    companion object {
        const val PREFS_NAME = "FlutterSharedPreferences"
        const val SESSION_KEY = "flutter.sessions"
    }
    
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            NotificationService.ACTION_PAUSE_RESUME -> {
                val sessionId = intent.getStringExtra("session_id")
                sessionId?.let {
                    
                    toggleSessionInStorage(context, it)
                    
                    
                    val flutterIntent = Intent(context, MainActivity::class.java).apply {
                        action = "TOGGLE_SESSION"
                        putExtra("session_id", it)
                        flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
                    }
                    context.startActivity(flutterIntent)
                }
            }
        }
    }
    
    private fun toggleSessionInStorage(context: Context, sessionId: String) {
        try {
            val sharedPreferences = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val sessionsJson = sharedPreferences.getString(SESSION_KEY, null) ?: return
            
            val jsonArray = JSONArray(sessionsJson)
            var foundSession = false
            
            for (i in 0 until jsonArray.length()) {
                val session = jsonArray.getJSONObject(i)
                if (session.optString("id", "") == sessionId) {
                    val isActive = session.optBoolean("isActive", false)
                    session.put("isActive", !isActive)
                    foundSession = true
                    android.util.Log.d("NotificationAction", "Toggled session $sessionId, new isActive: ${!isActive}")
                    break
                }
            }
            
            if (foundSession) {
                
                sharedPreferences.edit().putString(SESSION_KEY, jsonArray.toString()).apply()
                
                
                val trackingIntent = Intent(context, SessionTrackingService::class.java)
                context.startService(trackingIntent)
                
                
                updateNotificationAfterToggle(context, sessionId, jsonArray)
            }
        } catch (e: Exception) {
            android.util.Log.e("NotificationAction", "Error toggling session", e)
        }
    }
    
    private fun updateNotificationAfterToggle(context: Context, sessionId: String, jsonArray: JSONArray) {
        try {
            for (i in 0 until jsonArray.length()) {
                val session = jsonArray.getJSONObject(i)
                if (session.optString("id", "") == sessionId) {
                    val sessionName = session.optString("name", "Session")
                    val elapsedSeconds = session.optInt("elapsedSeconds", 0)
                    val targetMinutes = session.optInt("targetMinutes", 45)
                    val elapsed = elapsedSeconds / 60
                    val target = targetMinutes
                    val percentage = ((elapsedSeconds.toFloat() / (targetMinutes * 60)) * 100).toInt().coerceIn(0, 100)
                    val isActive = session.optBoolean("isActive", false)
                    
                    if (isActive) {
                        
                        NotificationService.showSessionNotification(
                            context,
                            sessionId,
                            sessionName,
                            elapsed,
                            target,
                            percentage,
                            true
                        )
                    } else {
                        
                        NotificationService.showSessionNotification(
                            context,
                            sessionId,
                            sessionName,
                            elapsed,
                            target,
                            percentage,
                            false
                        )
                    }
                    break
                }
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
}
