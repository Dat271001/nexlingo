package app.nexlingo

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.content.Intent
import android.os.Bundle

class MainActivity : FlutterActivity() {
    private var browserResult: MethodChannel.Result? = null
    private var pendingCallback: String? = null
    private var channel: MethodChannel? = null
    private var activeRequest: Int? = null
    private var requestSequence = 7300

    override fun onCreate(savedInstanceState: Bundle?) {
        // Consume before Flutter creates the engine; never persist the callback.
        pendingCallback = OAuthBrowserActivity.pendingCallback
        OAuthBrowserActivity.pendingCallback = null
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.nexlingo/oauth_browser")
        channel?.setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasPendingCallback" -> result.success(pendingCallback != null)
                    "takePendingCallback" -> {
                        val callback = pendingCallback
                        pendingCallback = null
                        result.success(callback)
                    }
                    "open" -> {
                        val url = call.arguments as? String
                        val uri = url?.let { android.net.Uri.parse(it) }
                        if (browserResult != null || uri?.scheme != "https" || uri.host.isNullOrEmpty()) {
                            result.error("UNAVAILABLE", "Authentication cannot start.", null)
                        } else {
                            browserResult = result
                            activeRequest = ++requestSequence
                            OAuthBrowserActivity.setPending(this, true)
                            @Suppress("DEPRECATION")
                            startActivityForResult(Intent(this, OAuthBrowserActivity::class.java)
                                .putExtra(OAuthBrowserActivity.START_URL, url), requestSequence)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onNewIntent(intent: Intent) {
        val callback = OAuthBrowserActivity.pendingCallback
        OAuthBrowserActivity.pendingCallback = null
        super.onNewIntent(intent)
        setIntent(intent)
        if (callback != null) {
            val result = browserResult
            browserResult = null
            activeRequest = null
            if (result != null) result.success(callback) else {
                pendingCallback = callback
                channel?.invokeMethod("callbackAvailable", null)
            }
        }
    }

    @Deprecated("Activity result compatibility for the private OAuth activity")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != activeRequest || !OAuthBrowserActivity.isPending(this)) return
        activeRequest = null
        OAuthBrowserActivity.setPending(this, false)
        val result = browserResult
        browserResult = null
        if (data?.getBooleanExtra("failed", false) == true) {
            result?.error("UNAVAILABLE", "No authentication browser available.", null)
        } else {
            result?.success(null)
        }
    }
}
