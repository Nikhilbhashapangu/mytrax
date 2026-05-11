package com.example.mytrax

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED || intent.action == Intent.ACTION_MY_PACKAGE_REPLACED) {
            android.util.Log.d("BootReceiver", "Received boot or package replacement event")
            
            
            val serviceIntent = Intent(context, SessionTrackingService::class.java)
            context.startService(serviceIntent)
        }
    }
}
