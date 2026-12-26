package com.sanjay.backbench.widgets

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import androidx.core.widget.RemoteViewsCompat
import com.sanjay.backbench.MainActivity
import com.sanjay.backbench.R
import java.time.Duration
import java.time.LocalDateTime
import java.time.ZoneId

/** The page a tapped widget opens, see isWidgetRoute in home_widgets.dart. */
const val EXTRA_ROUTE = "backbench_route"

/** Draws the widgets. They run without Flutter, also while the app is closed. */
object HomeWidgets {
    private val india = ZoneId.of("Asia/Kolkata")

    /** Android plans no alarm closer than this, so a change may show this early. */
    private const val EARLY_SECONDS = 5L

    /** Stores a new snapshot (null: forget everything) and redraws. */
    fun save(context: Context, json: String?) {
        WidgetStore(context).writeText(json)
        refresh(context)
    }

    /** Redraws all widgets and plans the next redraw. */
    fun refresh(context: Context) {
        val manager = AppWidgetManager.getInstance(context) ?: return
        val today = manager.getAppWidgetIds(ComponentName(context, TodayWidget::class.java))
        val next = manager.getAppWidgetIds(ComponentName(context, NextDeadlineWidget::class.java))
        val alarms = context.getSystemService(AlarmManager::class.java)
        val wake = broadcast(context, WidgetEvents.ACTION_REFRESH, 0)
        if (today.isEmpty() && next.isEmpty()) {
            alarms.cancel(wake)
            return
        }
        val store = WidgetStore(context)
        val snapshot = store.read()
        val now = shownTime()
        for (id in today) manager.updateAppWidget(id, todayViews(context, id, store, snapshot, now))
        for (id in next) manager.updateAppWidget(id, nextDeadlineViews(context, snapshot, now))
        plan(context, nextChange(snapshot, now).atZone(india).toInstant().toEpochMilli())
    }

    /** A planned redraw arrived; [due] is when the widgets change. */
    fun onPlanned(context: Context, due: Long) {
        val early = due - System.currentTimeMillis() > EARLY_SECONDS * 1000
        if (early) plan(context, due) else refresh(context)
    }

    /**
     * Wakes us at [due] without the exact-alarm permission, see [alarmTime].
     * It does not wake a sleeping phone: then it arrives with the next use.
     */
    private fun plan(context: Context, due: Long) = context.getSystemService(AlarmManager::class.java)
        .set(
            AlarmManager.RTC,
            alarmTime(System.currentTimeMillis(), due),
            broadcast(context, WidgetEvents.ACTION_REFRESH, 0, due),
        )

    /** A redraw up to [EARLY_SECONDS] early already shows what follows. */
    private fun shownTime() = LocalDateTime.now(india).plusSeconds(EARLY_SECONDS)

    /** Slides to the other tab. Only changes what is needed, so it animates. */
    fun showTab(context: Context, widgetId: Int, deadlines: Boolean) {
        WidgetStore(context).setShowsDeadlines(widgetId, deadlines)
        val views = RemoteViews(context.packageName, R.layout.widget_today)
        views.setTab(if (deadlines) 1 else 0)
        if (!deadlines) {
            // Its countdown did not start while the page was hidden.
            val now = shownTime()
            views.setCurrent(context, todayRows(WidgetStore(context).read(), now))
        }
        AppWidgetManager.getInstance(context).partiallyUpdateAppWidget(widgetId, views)
    }

    /** False when the launcher has no "add widget" question. */
    fun requestPin(context: Context, kind: String): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        val widget = when (kind) {
            "today" -> TodayWidget::class.java
            "nextDeadline" -> NextDeadlineWidget::class.java
            else -> return false
        }
        val manager = AppWidgetManager.getInstance(context) ?: return false
        return manager.isRequestPinAppWidgetSupported &&
            manager.requestPinAppWidget(ComponentName(context, widget), null, null)
    }

    private fun todayViews(
        context: Context,
        id: Int,
        store: WidgetStore,
        snapshot: Snapshot?,
        now: LocalDateTime,
    ): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_today)
        // The day this was drawn for, not a running date: if the phone holds
        // back an update, yesterday's classes must not carry today's date.
        views.setTextViewText(R.id.widget_date, shortDate(now.toLocalDate()))
        views.setOnClickPendingIntent(R.id.widget_date, open(context, HOME))
        val count = openDeadlines(snapshot, now).size
        val label = if (count == 0) "Deadlines" else "Deadlines $count"
        views.setTextViewText(R.id.tab_deadlines_on, label)
        views.setTextViewText(R.id.tab_deadlines_off, label)
        views.setOnClickPendingIntent(R.id.tab_today_off, tabIntent(context, id, false))
        views.setOnClickPendingIntent(R.id.tab_deadlines_off, tabIntent(context, id, true))
        val rows = todayRows(snapshot, now)
        val hasCurrent = views.setCurrent(context, rows)
        views.setList(context, id, R.id.list_today, if (hasCurrent) rows.drop(1) else rows)
        views.setList(context, id, R.id.list_deadlines, deadlineRows(snapshot, now))
        // Setting the tab replays the slide, so only when it is not the default.
        if (store.showsDeadlines(id)) views.setTab(1)
        return views
    }

    /** Puts a class with a countdown above the list. False if there is none. */
    private fun RemoteViews.setCurrent(context: Context, rows: List<Row>): Boolean {
        removeAllViews(R.id.current)
        val first = rows.firstOrNull() as? ClassRow
        if (first?.countdownTo == null) return false
        val row = rowViews(context, first, first.countdownTo)
        row.setOnClickPendingIntent(R.id.row, open(context, first.route))
        addView(R.id.current, row)
        // The list's gap between rows, also below this one.
        addView(R.id.current, RemoteViews(context.packageName, R.layout.widget_gap))
        return true
    }

    /**
     * Both pages slide at once: each sits in its own flipper next to an empty
     * page, because one flipper can only slide in one direction.
     */
    private fun RemoteViews.setTab(tab: Int) {
        setDisplayedChild(R.id.tabs, tab)
        setDisplayedChild(R.id.page_today, tab)
        setDisplayedChild(R.id.page_deadlines, tab)
    }

    private fun RemoteViews.setList(
        context: Context,
        widgetId: Int,
        listId: Int,
        rows: List<Row>,
    ) {
        val items = RemoteViewsCompat.RemoteCollectionItems.Builder()
            .setHasStableIds(false)
            .setViewTypeCount(5)
        rows.forEachIndexed { i, row ->
            val item = rowViews(context, row)
            // Combined with the template below when the row is tapped.
            item.setOnClickFillInIntent(R.id.row, Intent().putExtra(EXTRA_ROUTE, row.route))
            items.addItem(i.toLong(), item)
        }
        RemoteViewsCompat.setRemoteAdapter(context, this, widgetId, listId, items.build())
        // Mutable so the row can add its page. Safe: it names our own activity.
        val mutable = if (Build.VERSION.SDK_INT >= 31) PendingIntent.FLAG_MUTABLE else 0
        setPendingIntentTemplate(
            listId,
            PendingIntent.getActivity(
                context,
                0,
                activity(context),
                PendingIntent.FLAG_UPDATE_CURRENT or mutable,
            ),
        )
    }

    private fun rowViews(context: Context, row: Row, to: LocalDateTime? = null): RemoteViews {
        fun views(layout: Int) = RemoteViews(context.packageName, layout)
        return when (row) {
            is MessageRow -> views(R.layout.widget_row_message).apply {
                setTextViewText(R.id.row_title, row.title)
                setTextViewText(R.id.row_detail, row.subtitle)
            }
            is SectionRow -> views(R.layout.widget_row_section).apply {
                setTextViewText(R.id.row, row.text)
            }
            is ClassRow -> {
                val current = row.state == ClassState.NOW
                views(if (current) R.layout.widget_row_now else R.layout.widget_row_class).apply {
                    setTextViewText(R.id.row_title, row.block.title)
                    setTextViewText(R.id.row_detail, row.detail)
                    if (!current) {
                        setInt(R.id.row_color, "setColorFilter", row.block.color)
                        setViewVisibility(
                            R.id.row_tag,
                            if (row.state == ClassState.NEXT) View.VISIBLE else View.GONE,
                        )
                    }
                    setViewVisibility(
                        R.id.row_countdown,
                        if (to == null) View.GONE else View.VISIBLE,
                    )
                    if (to != null) {
                        // Counts down by itself, without further updates.
                        val left = Duration.between(LocalDateTime.now(india), to).toMillis()
                        val base = SystemClock.elapsedRealtime() + left
                        setChronometerCountDown(R.id.row_countdown, true)
                        setChronometer(R.id.row_countdown, base, if (current) "%s left" else "in %s", true)
                    }
                }
            }
            is DeadlineRow -> views(R.layout.widget_row_deadline).apply {
                setTextViewText(R.id.row_title, row.deadline.title)
                setTextOrHide(R.id.row_detail, row.deadline.subtitle)
                setTextViewText(R.id.row_left, row.left)
                setTextViewText(R.id.row_due, row.due)
                setInt(R.id.row_color, "setColorFilter", row.deadline.color)
            }
        }
    }

    private fun nextDeadlineViews(
        context: Context,
        snapshot: Snapshot?,
        now: LocalDateTime,
    ): RemoteViews {
        val d = openDeadlines(snapshot, now).firstOrNull()
        if (d == null) {
            val route = if (snapshot?.hasTimetable == true) DEADLINES else HOME
            return RemoteViews(context.packageName, R.layout.widget_next_empty).apply {
                setOnClickPendingIntent(android.R.id.background, open(context, route))
            }
        }
        val days = daysLeft(d, now)
        return RemoteViews(context.packageName, R.layout.widget_next).apply {
            setInt(R.id.next_color, "setColorFilter", d.color)
            setTextOrHide(R.id.next_subject, d.subtitle)
            setTextViewText(R.id.next_title, d.title)
            setTextViewText(R.id.next_days, if (days == 0) "Today" else "$days")
            setViewVisibility(R.id.next_unit, if (days == 0) View.GONE else View.VISIBLE)
            setTextViewText(R.id.next_unit, if (days == 1) "day left" else "days left")
            setTextViewText(R.id.next_due, dueText(d))
            setOnClickPendingIntent(android.R.id.background, open(context, "/deadline/${d.id}"))
        }
    }

    private fun RemoteViews.setTextOrHide(id: Int, text: String) {
        setTextViewText(id, text)
        setViewVisibility(id, if (text.isEmpty()) View.GONE else View.VISIBLE)
    }

    private fun activity(context: Context) = Intent(context, MainActivity::class.java)
        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)

    /** The request code keeps the pages apart; Android ignores extras there. */
    private fun open(context: Context, route: String): PendingIntent = PendingIntent.getActivity(
        context,
        route.hashCode(),
        activity(context).putExtra(EXTRA_ROUTE, route),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    private fun tabIntent(context: Context, widgetId: Int, deadlines: Boolean) = broadcast(
        context,
        if (deadlines) WidgetEvents.ACTION_DEADLINES else WidgetEvents.ACTION_TODAY,
        widgetId,
    )

    private fun broadcast(
        context: Context,
        action: String,
        widgetId: Int,
        due: Long = 0,
    ): PendingIntent =
        PendingIntent.getBroadcast(
            context,
            widgetId,
            Intent(context, WidgetEvents::class.java)
                .setAction(action)
                .putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
                .putExtra(WidgetEvents.EXTRA_DUE, due),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
}
