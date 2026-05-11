# MyTrax custom classes
-keep class com.example.mytrax.** { *; }
-keep class com.example.mytrax.NotificationService { *; }
-keep class com.example.mytrax.NotificationActionReceiver { *; }
-keep class com.example.mytrax.MainActivity { *; }
-keep class com.example.mytrax.HomeWidgetProvider { *; }
-keep class com.example.mytrax.WidgetService { *; }
-keep class com.example.mytrax.WidgetRemoteViewsFactory { *; }

# Preserve all public constructors
-keepclasseswithmembernames class * {
    public <methods>;
}

# Preserve all classes that are referenced by the app
-keepclasseswithmembers class * {
    *** *BroadcastReceiver(android.content.Context, android.content.Intent);
}

# Preserve font files - CRITICAL for Material Icons
-keep class android.graphics.Typeface { *; }
-keepresources **.ttf
-keepresources **.otf
