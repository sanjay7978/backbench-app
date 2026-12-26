package com.sanjay.backbench.widgets

import java.time.LocalDate
import java.time.LocalDateTime
import java.time.temporal.ChronoUnit

// What the widgets show at a given moment. No Android code in here, so plain
// unit tests can check it (WidgetContentTest).

/** Written by the app, see lib/features/widgets/widget_snapshot.dart. */
data class Snapshot(
    val hasTimetable: Boolean,
    val days: Map<LocalDate, Day>,
    val deadlines: List<Deadline>,
)

/** [off] says why there are no classes, e.g. "Pongal". */
data class Day(val off: String?, val classes: List<ClassBlock>)

/** Times are minutes after midnight. */
data class ClassBlock(
    val start: Int,
    val end: Int,
    val title: String,
    val room: String?,
    val color: Int,
    val course: String,
)

/** [minute] is null for an all-day deadline. */
data class Deadline(
    val id: Int,
    val title: String,
    val subtitle: String,
    val color: Int,
    val date: LocalDate,
    val minute: Int?,
)

sealed interface Row {
    val route: String
}

data class MessageRow(
    val title: String,
    val subtitle: String,
    override val route: String,
) : Row

data class SectionRow(val text: String, override val route: String = HOME) : Row

enum class ClassState { NOW, NEXT, LATER }

/** [countdownTo]: when the class ends (NOW) or starts (NEXT, in the last hour). */
data class ClassRow(
    val block: ClassBlock,
    val state: ClassState,
    val countdownTo: LocalDateTime?,
) : Row {
    override val route get() = "/subjects/${block.course}"
    val detail get() = listOfNotNull(
        "${clock(block.start)}–${clock(block.end)}",
        block.room,
    ).joinToString(" · ")
}

data class DeadlineRow(
    val deadline: Deadline,
    val left: String,
    val due: String,
) : Row {
    override val route get() = "/deadline/${deadline.id}"
}

const val HOME = "/"
const val DEADLINES = "/deadlines"

/** Minutes before a class from which its countdown is shown. */
const val COUNTDOWN_MINUTES = 60

private val dayNames =
    listOf("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday")
private val monthNames =
    listOf("Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec")

/** "08:05". Not String.format: it would use the digits of the phone's language. */
fun clock(minute: Int): String =
    "${(minute / 60).toString().padStart(2, '0')}:${(minute % 60).toString().padStart(2, '0')}"

/** "Mon 28 Dec". */
fun shortDate(d: LocalDate): String =
    "${dayNames[d.dayOfWeek.value - 1].take(3)} ${d.dayOfMonth} ${monthNames[d.monthValue - 1]}"

fun dayTitle(day: LocalDate, today: LocalDate): String =
    if (day == today.plusDays(1)) "Tomorrow"
    else "${dayNames[day.dayOfWeek.value - 1]}, ${day.dayOfMonth} ${monthNames[day.monthValue - 1]}"

private fun LocalDate.at(minute: Int): LocalDateTime = atStartOfDay().plusMinutes(minute.toLong())

fun todayRows(s: Snapshot?, now: LocalDateTime): List<Row> {
    if (s == null || !s.hasTimetable) {
        return listOf(MessageRow("Add your timetable", "Open Backbench to get started", HOME))
    }
    val today = now.toLocalDate()
    // The snapshot covers 60 days from the last time the app was open.
    val day = s.days[today]
        ?: return listOf(MessageRow("Open Backbench to update", "Your classes are out of date here", HOME))

    val left = day.classes.filter { today.at(it.end) > now }
    if (left.isNotEmpty()) {
        val next = left.firstOrNull { today.at(it.start) > now }
        val rows = left.map { block ->
            val start = today.at(block.start)
            when {
                start <= now -> ClassRow(block, ClassState.NOW, today.at(block.end))
                block === next -> ClassRow(
                    block,
                    ClassState.NEXT,
                    start.takeIf { it <= now.plusMinutes(COUNTDOWN_MINUTES.toLong()) },
                )
                else -> ClassRow(block, ClassState.LATER, null)
            }
        }
        val done = day.classes.size - left.size
        return if (done == 0) rows
        else rows + SectionRow(if (done == 1) "1 class done" else "$done classes done")
    }

    val message = when {
        day.off != null -> MessageRow(day.off, "No classes today", HOME)
        day.classes.isNotEmpty() -> MessageRow("All done for today", "No more classes", HOME)
        else -> MessageRow("No classes today", "Enjoy the free day", HOME)
    }
    val next = s.days.entries
        .filter { it.key > today && it.value.classes.isNotEmpty() }
        .minByOrNull { it.key }
        ?: return listOf(message)
    return listOf(message, SectionRow(dayTitle(next.key, today))) +
        next.value.classes.map { ClassRow(it, ClassState.LATER, null) }
}

/** Not yet due, soonest first. An all-day deadline counts until its day is over. */
fun openDeadlines(s: Snapshot?, now: LocalDateTime): List<Deadline> =
    s?.deadlines.orEmpty()
        .filter {
            if (it.minute == null) it.date >= now.toLocalDate() else it.date.at(it.minute) > now
        }
        .sortedWith(compareBy({ it.date }, { it.minute ?: 0 }, { it.id }))

fun daysLeft(d: Deadline, now: LocalDateTime): Int =
    ChronoUnit.DAYS.between(now.toLocalDate(), d.date).toInt()

fun dueText(d: Deadline): String =
    if (d.minute == null) shortDate(d.date) else "${shortDate(d.date)}, ${clock(d.minute)}"

fun deadlineRows(s: Snapshot?, now: LocalDateTime): List<Row> {
    val open = openDeadlines(s, now)
    if (open.isEmpty()) {
        val route = if (s?.hasTimetable == true) DEADLINES else HOME
        return listOf(MessageRow("Nothing due", "Add quizzes and DAs in Backbench", route))
    }
    return open.map {
        val left = when (val days = daysLeft(it, now)) {
            0 -> "Today"
            1 -> "Tomorrow"
            else -> "$days days"
        }
        DeadlineRow(it, left, dueText(it))
    }
}

/** When the widgets look different next; at the latest at midnight. */
fun nextChange(s: Snapshot?, now: LocalDateTime): LocalDateTime {
    val today = now.toLocalDate()
    val classes = s?.days?.get(today)?.classes.orEmpty()
        .flatMap { listOf(it.start - COUNTDOWN_MINUTES, it.start, it.end) }
    val due = s?.deadlines.orEmpty().filter { it.date == today }.mapNotNull { it.minute }
    return (classes + due).map { today.at(it) }.filter { it > now }.minOrNull()
        ?.coerceAtMost(today.plusDays(1).atStartOfDay())
        ?: today.plusDays(1).atStartOfDay()
}

/**
 * When to set an inexact alarm so that it arrives at [due] at the latest (both
 * in epoch milliseconds).
 *
 * Android may deliver such an alarm late by 75% of the time until it is set,
 * and by an hour at most (AlarmManagerService.maxTriggerTime); usually it takes
 * all of that. An alarm that arrives early is simply planned again: each time
 * the rest is less than half, and the last ten seconds are exact.
 */
fun alarmTime(now: Long, due: Long): Long {
    val left = due - now
    if (left < 10_000) return due
    return maxOf(now + left * 4 / 7, due - 3_600_000)
}
