package com.akidesoft.calc

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** Uygulama kısayolunun adresini (calc://history gibi) Flutter'a iletir. */
class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var initialRoute: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        initialRoute = routeOf(intent)
        channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.akidesoft.calc/deeplink",
        ).apply {
            setMethodCallHandler { call, result ->
                if (call.method == "getInitialRoute") {
                    result.success(initialRoute)
                    initialRoute = null
                } else {
                    result.notImplemented()
                }
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        routeOf(intent)?.let { channel?.invokeMethod("route", it) }
    }

    private fun routeOf(intent: Intent?): String? {
        // Son uygulamalardan dönünce eski kısayol yeniden çalışmasın.
        val flags = intent?.flags ?: 0
        if (flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return null
        return intent?.data?.takeIf { it.scheme == "calc" }?.toString()
    }
}
