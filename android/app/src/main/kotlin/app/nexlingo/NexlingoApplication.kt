package app.nexlingo

import android.app.Application
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.os.Build

class NexlingoApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = getSystemService(NotificationManager::class.java) ?: return
            val id = getString(R.string.push_channel_id)
            // Reuse the FCM fallback ID so upgrades respect existing channel settings.
            if (manager.getNotificationChannel(id) == null) {
                manager.createNotificationChannel(
                    NotificationChannel(id, "NexLingo", NotificationManager.IMPORTANCE_HIGH)
                )
            }
        }
    }

    override fun attachBaseContext(base: Context) {
        super.attachBaseContext(base)
        // Runs before FirebaseInitProvider. A persisted SDK override otherwise
        // wins over manifest=false and can upload before Dart evaluates policy.
        // SDK storage keys: DataCollectionArbiter / CommonUtils. Recheck on upgrades.
        val preferences = getSharedPreferences(
            "com.google.firebase.crashlytics", Context.MODE_PRIVATE
        )
        preferences.edit()
            .putBoolean("firebase_crashlytics_collection_enabled", false)
            .apply()
    }
}
