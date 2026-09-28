package app.nexlingo

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import androidx.browser.customtabs.CustomTabsIntent

class OAuthBrowserActivity : Activity() {
    companion object {
        const val START_URL = "oauth_start_url"
        var pendingCallback: String? = null
        fun isPending(context: Context) = context.getSharedPreferences("oauth_browser", Context.MODE_PRIVATE)
            .getBoolean("pending", false)
        fun setPending(context: Context, pending: Boolean) {
            // Only the user-initiated browser marker survives death, never its URL/code.
            context.getSharedPreferences("oauth_browser", Context.MODE_PRIVATE)
                .edit().putBoolean("pending", pending).commit()
        }
    }

    private var launched = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (receiveCallback(intent)) return
        if (callingActivity?.packageName != packageName) {
            finish()
            return
        }
        launched = savedInstanceState?.getBoolean("launched") ?: false
        if (intent.getStringExtra(START_URL) == null) finish()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        receiveCallback(intent)
    }

    override fun onResume() {
        super.onResume()
        if (isFinishing) return
        if (launched) {
            finish()
            return
        }
        launched = true
        val uri = intent.getStringExtra(START_URL)?.let(Uri::parse)
        if (uri?.scheme != "https" || uri.host.isNullOrEmpty() || !isPending(this)) {
            setResult(RESULT_CANCELED, Intent().putExtra("failed", true))
            finish()
            return
        }
        try {
            CustomTabsIntent.Builder().setShowTitle(true).build().launchUrl(this, uri)
        } catch (_: android.content.ActivityNotFoundException) {
            setResult(RESULT_CANCELED, Intent().putExtra("failed", true))
            finish()
        } catch (_: SecurityException) {
            setResult(RESULT_CANCELED, Intent().putExtra("failed", true))
            finish()
        }
    }

    private fun receiveCallback(intent: Intent): Boolean {
        val uri = intent.data ?: return false
        if (uri.scheme != "englishapp" || uri.host != "oauth2" || uri.path != "/redirect") {
            finish()
            return true
        }
        if (isPending(this)) {
            setPending(this, false)
            pendingCallback = uri.toString()
            startActivity(Intent(this, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP))
        }
        intent.data = null
        finish()
        return true
    }

    override fun onSaveInstanceState(outState: Bundle) {
        outState.putBoolean("launched", launched)
        super.onSaveInstanceState(outState)
    }
}
