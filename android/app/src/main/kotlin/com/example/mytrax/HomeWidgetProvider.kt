package com.example.mytrax

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin

class HomeWidgetProvider : AppWidgetProvider() {
    
    companion object {
        const val ACTION_TOGGLE_SESSION = "com.example.mytrax.TOGGLE_SESSION"
        const val ACTION_RESET_SESSION = "com.example.mytrax.RESET_SESSION"
        const val ACTION_REFRESH = "com.example.mytrax.REFRESH"
        const val EXTRA_SESSION_ID = "session_id"
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        appWidgetIds.forEach { widgetId ->
            updateWidget(context, appWidgetManager, widgetId)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        
        when (intent.action) {
            ACTION_TOGGLE_SESSION -> {
                val sessionId = intent.getStringExtra(EXTRA_SESSION_ID)
                sessionId?.let {
                    
                    val flutterIntent = Intent(context, MainActivity::class.java).apply {
                        action = "TOGGLE_SESSION"
                        putExtra("session_id", it)
                        flags = Intent.FLAG_ACTIVITY_NEW_TASK
                    }
                    context.startActivity(flutterIntent)
                    
                    
                    val appWidgetManager = AppWidgetManager.getInstance(context)
                    val ids = appWidgetManager.getAppWidgetIds(
                        android.content.ComponentName(context, HomeWidgetProvider::class.java)
                    )
                    ids.forEach { widgetId ->
                        updateWidget(context, appWidgetManager, widgetId)
                    }
                }
            }
            ACTION_RESET_SESSION -> {
                val sessionId = intent.getStringExtra(EXTRA_SESSION_ID)
                sessionId?.let {
                    val flutterIntent = Intent(context, MainActivity::class.java).apply {
                        action = "RESET_SESSION"
                        putExtra("session_id", it)
                        flags = Intent.FLAG_ACTIVITY_NEW_TASK
                    }
                    context.startActivity(flutterIntent)
                    
                    val appWidgetManager = AppWidgetManager.getInstance(context)
                    val ids = appWidgetManager.getAppWidgetIds(
                        android.content.ComponentName(context, HomeWidgetProvider::class.java)
                    )
                    ids.forEach { widgetId ->
                        updateWidget(context, appWidgetManager, widgetId)
                    }
                }
            }
            ACTION_REFRESH -> {
                val appWidgetManager = AppWidgetManager.getInstance(context)
                val ids = appWidgetManager.getAppWidgetIds(
                    android.content.ComponentName(context, HomeWidgetProvider::class.java)
                )
                ids.forEach { widgetId ->
                    updateWidget(context, appWidgetManager, widgetId)
                }
            }
        }
    }

    private fun updateWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        widgetId: Int
    ) {
        val views = RemoteViews(context.packageName, R.layout.home_widget)
        
        
        val serviceIntent = Intent(context, WidgetService::class.java).apply {
            putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
        }
        views.setRemoteAdapter(R.id.sessions_list, serviceIntent)
        
        
        val refreshIntent = Intent(context, HomeWidgetProvider::class.java).apply {
            action = ACTION_REFRESH
        }
        val refreshPendingIntent = PendingIntent.getBroadcast(
            context, 0, refreshIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        views.setOnClickPendingIntent(R.id.refresh_button, refreshPendingIntent)
        
        
        val clickIntent = Intent(context, HomeWidgetProvider::class.java)
        val clickPendingIntent = PendingIntent.getBroadcast(
            context, 0, clickIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
        )
        views.setPendingIntentTemplate(R.id.sessions_list, clickPendingIntent)
        
        appWidgetManager.updateAppWidget(widgetId, views)
        appWidgetManager.notifyAppWidgetViewDataChanged(widgetId, R.id.sessions_list)
    }
}