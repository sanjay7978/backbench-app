package com.sanjay.backbench

import android.app.ActivityManager
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.CalendarContract
import android.provider.Settings
import com.sanjay.backbench.widgets.EXTRA_ROUTE
import com.sanjay.backbench.widgets.HomeWidgets
import com.sanjay.backbench.widgets.WidgetStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.IOException

class MainActivity : FlutterActivity() {
    private var widgets: MethodChannel? = null

    /** The page of a tapped widget, until the app is ready to open it. */
    private var waitingRoute: String? = null
    private var appListens = false

    override fun onCreate(savedInstanceState: Bundle?) {
        // Opened again from the recent apps, the old intent comes back: that
        // is not a new tap.
        val replayed = savedInstanceState != null ||
            intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (!replayed) waitingRoute = intent.getStringExtra(EXTRA_ROUTE)
        super.onCreate(savedInstanceState)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val route = intent.getStringExtra(EXTRA_ROUTE) ?: return
        if (appListens) widgets?.invokeMethod("open", route) else waitingRoute = route
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Reminder hint: phone brand, and a shortcut to Backbench's App info
        // page (Battery settings live there on every brand).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.sanjay.backbench/device")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "manufacturer" -> result.success(Build.MANUFACTURER ?: "")
                    // For problem reports, e.g. "vivo V2319, Android 16".
                    "describe" -> result.success(
                        "${Build.MANUFACTURER} ${Build.MODEL}, Android ${Build.VERSION.RELEASE}",
                    )
                    "openAppSettings" -> {
                        val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                            .setData(Uri.fromParts("package", packageName, null))
                        try {
                            startActivity(intent)
                            result.success(true)
                        } catch (e: ActivityNotFoundException) {
                            result.success(false)
                        }
                    }
                    // Same as "Clear data" in Android's settings: files,
                    // database, reminders and permissions. Android then
                    // closes the app.
                    "deleteAllData" -> {
                        // Widgets stay on the home screen: empty them first.
                        val shown = WidgetStore(this).readText()
                        HomeWidgets.save(this, null)
                        val cleared =
                            getSystemService(ActivityManager::class.java).clearApplicationUserData()
                        if (!cleared) HomeWidgets.save(this, shown)
                        result.success(cleared)
                    }
                    else -> result.notImplemented()
                }
            }
        // Home-screen widgets, see lib/features/widgets/home_widgets.dart.
        appListens = false
        widgets = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.sanjay.backbench/widgets",
        ).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "save" -> try {
                        HomeWidgets.save(this@MainActivity, call.arguments<String>())
                        result.success(null)
                    } catch (e: IOException) {
                        result.error("io", e.message, null)
                    }
                    "add" -> result.success(
                        HomeWidgets.requestPin(this@MainActivity, call.arguments<String>().orEmpty()),
                    )
                    "takeRoute" -> {
                        appListens = true
                        result.success(waitingRoute)
                        waitingRoute = null
                    }
                    else -> result.notImplemented()
                }
            }
        }
        // "Add to calendar": opens the user's calendar app with a pre-filled
        // new event. No calendar permission is needed because the user
        // confirms (and saves) the event inside their calendar app.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.sanjay.backbench/calendar")
            .setMethodCallHandler { call, result ->
                if (call.method != "insertEvent") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val intent = Intent(Intent.ACTION_INSERT)
                    .setData(CalendarContract.Events.CONTENT_URI)
                    .putExtra(CalendarContract.EXTRA_EVENT_BEGIN_TIME, (call.argument<Number>("beginMs"))!!.toLong())
                    .putExtra(CalendarContract.EXTRA_EVENT_END_TIME, (call.argument<Number>("endMs"))!!.toLong())
                    .putExtra(CalendarContract.EXTRA_EVENT_ALL_DAY, call.argument<Boolean>("allDay") ?: false)
                    .putExtra(CalendarContract.Events.TITLE, call.argument<String>("title"))
                    .putExtra(CalendarContract.Events.DESCRIPTION, call.argument<String>("description"))
                try {
                    startActivity(intent)
                    result.success(true)
                } catch (e: ActivityNotFoundException) {
                    result.success(false)
                }
            }
    }
}
