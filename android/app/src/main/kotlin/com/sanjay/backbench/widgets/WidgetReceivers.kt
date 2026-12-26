package com.sanjay.backbench.widgets

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** Today's classes, with a second tab for the deadlines. */
class TodayWidget : AppWidgetProvider() {
    // Called when a widget is added, after a restart, and every 30 minutes.
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) =
        HomeWidgets.refresh(context)

    override fun onDeleted(context: Context, ids: IntArray) = WidgetStore(context).forget(ids)
    override fun onDisabled(context: Context) = HomeWidgets.refresh(context)
}

/** The next deadline and the days left. */
class NextDeadlineWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) =
        HomeWidgets.refresh(context)

    override fun onDisabled(context: Context) = HomeWidgets.refresh(context)
}

/** Tab taps, planned redraws, and a changed clock or app version. */
class WidgetEvents : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getIntExtra(
            AppWidgetManager.EXTRA_APPWIDGET_ID,
            AppWidgetManager.INVALID_APPWIDGET_ID,
        )
        when (intent.action) {
            ACTION_TODAY -> HomeWidgets.showTab(context, id, deadlines = false)
            ACTION_DEADLINES -> HomeWidgets.showTab(context, id, deadlines = true)
            ACTION_REFRESH -> HomeWidgets.onPlanned(context, intent.getLongExtra(EXTRA_DUE, 0))
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            -> HomeWidgets.refresh(context)
        }
    }

    companion object {
        const val ACTION_REFRESH = "com.sanjay.backbench.widgets.REFRESH"
        const val EXTRA_DUE = "due"
        const val ACTION_TODAY = "com.sanjay.backbench.widgets.TODAY"
        const val ACTION_DEADLINES = "com.sanjay.backbench.widgets.DEADLINES"
    }
}
