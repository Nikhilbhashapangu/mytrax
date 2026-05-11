package com.example.mytrax

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.widget.RemoteViews
import android.widget.RemoteViewsService
import es.antonborri.home_widget.HomeWidgetPlugin
import org.json.JSONArray
import org.json.JSONObject

class WidgetRemoteViewsFactory(
    private val context: Context,
    intent: Intent
) : RemoteViewsService.RemoteViewsFactory {

    private var sessions = mutableListOf<SessionData>()

    data class SessionData(
        val id: String,
        val name: String,
        val color: Int,
        val elapsed: Int,
        val target: Int,
        val isActive: Boolean
    )

    override fun onCreate() {
        loadSessions()
    }

    override fun onDataSetChanged() {
        loadSessions()
    }

    private fun loadSessions() {
        sessions.clear()
        try {
            val widgetData = HomeWidgetPlugin.getData(context)
            val sessionsJson = widgetData.getString("sessions", "[]").orEmpty()
            
            android.util.Log.d("WidgetFactory", "Loading sessions: $sessionsJson")
            
            if (sessionsJson.isNotBlank() && sessionsJson != "[]") {
                val jsonArray = JSONArray(sessionsJson)
                android.util.Log.d("WidgetFactory", "Found ${jsonArray.length()} sessions")
                
                for (i in 0 until jsonArray.length()) {
                    val obj = jsonArray.getJSONObject(i)
                    sessions.add(
                        SessionData(
                            id = obj.optString("id", ""),
                            name = obj.optString("name", "Unnamed"),
                            color = obj.optInt("color", Color.CYAN),
                            elapsed = obj.optInt("elapsed", 0),
                            target = obj.optInt("target", 0),
                            isActive = obj.optBoolean("isActive", false)
                        )
                    )
                }
            } else {
                android.util.Log.d("WidgetFactory", "No sessions found or empty array")
            }
        } catch (e: Exception) {
            android.util.Log.e("WidgetFactory", "Error loading sessions", e)
            e.printStackTrace()
        }
    }

    override fun getViewAt(position: Int): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_session_item)
        
        if (position >= sessions.size) {
            return views
        }
        
        val session = sessions[position]
        
        try {
            
            views.setTextViewText(R.id.session_name, session.name)
            views.setInt(R.id.session_color_indicator, "setBackgroundColor", session.color)
            
            
            val elapsedMin = session.elapsed / 60
            val elapsedSec = session.elapsed % 60
            val targetMin = session.target / 60
            val timeText = "${elapsedMin}m ${elapsedSec}s / ${targetMin}m"
            views.setTextViewText(R.id.session_time, timeText)
            
            
            val progress = if (session.target > 0) {
                ((session.elapsed.toFloat() / session.target) * 100).toInt().coerceIn(0, 100)
            } else 0
            views.setProgressBar(R.id.session_progress, 100, progress, false)
            
            
            val playPauseIcon = if (session.isActive) {
                android.R.drawable.ic_media_pause
            } else {
                android.R.drawable.ic_media_play
            }
            views.setImageViewResource(R.id.play_pause_button, playPauseIcon)
            
            
            val toggleIntent = Intent().apply {
                action = HomeWidgetProvider.ACTION_TOGGLE_SESSION
                putExtra(HomeWidgetProvider.EXTRA_SESSION_ID, session.id)
            }
            views.setOnClickFillInIntent(R.id.play_pause_button, toggleIntent)
            
            
            val resetIntent = Intent().apply {
                action = HomeWidgetProvider.ACTION_RESET_SESSION
                putExtra(HomeWidgetProvider.EXTRA_SESSION_ID, session.id)
            }
            views.setOnClickFillInIntent(R.id.reset_button, resetIntent)
        } catch (e: Exception) {
            e.printStackTrace()
        }
        
        return views
    }

    override fun getCount(): Int = sessions.size

    override fun getLoadingView(): RemoteViews? = null

    override fun getViewTypeCount(): Int = 1

    override fun getItemId(position: Int): Long = position.toLong()

    override fun hasStableIds(): Boolean = true

    override fun onDestroy() {
        sessions.clear()
    }
}
