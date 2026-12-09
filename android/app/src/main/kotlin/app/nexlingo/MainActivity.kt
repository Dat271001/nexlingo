package app.nexlingo

import android.Manifest
import android.app.PendingIntent
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.BitmapFactory
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.nexlingo/push")
            .setMethodCallHandler { call, result ->
                if (call.method != "show") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val id = call.argument<String>("id").orEmpty()
                val title = call.argument<String>("title").orEmpty()
                val body = call.argument<String>("body").orEmpty()
                if (id.isNotEmpty() && (title.isNotBlank() || body.isNotBlank())) {
                    postPush(id, call.argument<String>("messageId"), title, body)
                }
                result.success(null)
            }
    }

    private fun postPush(id: String, messageId: String?, title: String, body: String) {
        if (Build.VERSION.SDK_INT >= 33 &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) return
        val manager = NotificationManagerCompat.from(this)
        if (!manager.areNotificationsEnabled()) return
        // FlutterFire stores incoming notification messages by transport ID and handles
        // this tap in onMessageOpenedApp/getInitialMessage, just like a background push.
        val open = Intent(this, MainActivity::class.java).apply {
            action = "$packageName.OPEN_PUSH.$id"
            flags = Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
            putExtra("google.message_id", messageId)
        }
        val tap = PendingIntent.getActivity(this, 0, open,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        val notification = NotificationCompat.Builder(this, getString(R.string.push_channel_id))
            .setSmallIcon(R.drawable.ic_launcher_monochrome)
            .setLargeIcon(BitmapFactory.decodeResource(resources, R.mipmap.ic_launcher))
            .setContentTitle(title.ifBlank { applicationInfo.loadLabel(packageManager).toString() })
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setDefaults(NotificationCompat.DEFAULT_ALL)
            .setContentIntent(tap)
            .setAutoCancel(true)
            .build()
        manager.notify(id, 0, notification)
    }
}
