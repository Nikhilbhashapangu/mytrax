package com.example.mytrax

import android.app.Service
import android.content.Intent
import android.os.IBinder
import android.os.Handler
import android.os.Looper
import android.content.Context
import android.content.SharedPreferences
import org.json.JSONArray
import org.json.JSONObject
import java.util.*

class SessionTrackingService : Service() {
    private var handler: Handler? = null
    private var updateRunnable: Runnable? = null
    private val updateInterval = 1000L 
    private var sharedPreferences: SharedPreferences? = null
    private var isRunning = false
    
    companion object {
        const val PREFS_NAME = "FlutterSharedPreferences"
        const val SESSION_KEY = "flutter.sessions"
        private var instance: SessionTrackingService? = null
        
        fun isServiceRunning(): Boolean {
            return instance != null && instance?.isRunning == true
        }
    }
    
    override fun onCreate() {
        super.onCreate()
        android.util.Log.d("SessionTracking", "Service created")
        sharedPreferences = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        handler = Handler(Looper.getMainLooper())
        instance = this
    }
    
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        android.util.Log.d("SessionTracking", "onStartCommand called with flags: $flags")
        if (!isRunning) {
            startTracking()
        }
        return START_STICKY_COMPATIBILITY
    }
    
    private fun startTracking() {
        android.util.Log.d("SessionTracking", "Starting tracking")
        isRunning = true
        
        
        if (updateRunnable != null) {
            handler?.removeCallbacks(updateRunnable!!)
        }
        
        updateRunnable = object : Runnable {
            override fun run() {
                try {
                    updateActiveSessions()
                    
                    if (isRunning) {
                        handler?.postDelayed(this, updateInterval)
                    }
                } catch (e: Exception) {
                    android.util.Log.e("SessionTracking", "Error updating sessions", e)
                    
                    if (isRunning) {
                        handler?.postDelayed(this, updateInterval)
                    }
                }
            }
        }
        handler?.post(updateRunnable!!)
    }
    
    private fun updateActiveSessions() {
        try {
            val sessionsJson = sharedPreferences?.getString(SESSION_KEY, null) ?: return
            
            val jsonArray = JSONArray(sessionsJson)
            var hasActive = false
            var updated = false
            var activeSessionIndex = -1
            
            for (i in 0 until jsonArray.length()) {
                val session = jsonArray.getJSONObject(i)
                if (session.optBoolean("isActive", false)) {
                    hasActive = true
                    activeSessionIndex = i
                    
                    val currentElapsed = session.optInt("elapsedSeconds", 0)
                    session.put("elapsedSeconds", currentElapsed + 1)
                    updated = true
                }
            }
            
            if (updated) {
                
                sharedPreferences?.edit()?.putString(SESSION_KEY, jsonArray.toString())?.apply()
                
                
                if (hasActive && activeSessionIndex >= 0) {
                    val session = jsonArray.getJSONObject(activeSessionIndex)
                    updateNotification(session)
                }
            }
        } catch (e: Exception) {
            android.util.Log.e("SessionTracking", "Error in updateActiveSessions", e)
        }
    }
    
    private fun updateNotification(session: JSONObject) {
        try {
            val sessionId = session.optString("id", "")
            val sessionName = session.optString("name", "Session")
            val elapsedSeconds = session.optInt("elapsedSeconds", 0)
            val targetMinutes = session.optInt("targetMinutes", 45)
            val elapsed = elapsedSeconds / 60
            val target = targetMinutes
            val percentage = ((elapsedSeconds.toFloat() / (targetMinutes * 60)) * 100).toInt().coerceIn(0, 100)
            
            NotificationService.showSessionNotification(
                this,
                sessionId,
                sessionName,
                elapsed,
                target,
                percentage,
                true 
            )
        } catch (e: Exception) {
            android.util.Log.e("SessionTracking", "Error updating notification", e)
        }
    }
    
    override fun onBind(intent: Intent?): IBinder? = null
    
    override fun onDestroy() {
        super.onDestroy()
        updateRunnable?.let { handler?.removeCallbacks(it) }
        handler = null
        updateRunnable = null
    }
}
