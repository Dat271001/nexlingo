package app.nexlingo

import android.app.Application
import android.content.Context

class NexlingoApplication : Application() {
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
