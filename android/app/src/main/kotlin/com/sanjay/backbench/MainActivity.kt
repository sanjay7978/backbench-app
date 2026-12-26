package com.sanjay.backbench

import android.app.ActivityManager
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.CalendarContract
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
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
                    "deleteAllData" -> result.success(
                        getSystemService(ActivityManager::class.java).clearApplicationUserData(),
                    )
                    else -> result.notImplemented()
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
