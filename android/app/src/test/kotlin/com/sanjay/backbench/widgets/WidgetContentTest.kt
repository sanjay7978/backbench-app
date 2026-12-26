package com.sanjay.backbench.widgets

import java.time.LocalDate
import java.time.LocalDateTime
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class WidgetContentTest {
    private val monday: LocalDate = LocalDate.of(2026, 12, 28)
    private fun at(hour: Int, minute: Int = 0, day: LocalDate = monday): LocalDateTime =
        day.atTime(hour, minute)

    private fun block(title: String, start: Int, end: Int) =
        ClassBlock(start * 60, end * 60, title, "SJT603", 0, "BCSE301")

    private fun deadline(id: Int, date: LocalDate, minute: Int? = null) =
        Deadline(id, "D$id", "Quiz", 0, date, minute)

    private val snapshot = Snapshot(
        hasTimetable = true,
        days = mapOf(
            monday to Day(null, listOf(block("A", 9, 10), block("B", 10, 11), block("C", 14, 15))),
            monday.plusDays(1) to Day("Pongal", emptyList()),
            monday.plusDays(2) to Day(null, listOf(block("A", 9, 10))),
            monday.plusDays(3) to Day(null, emptyList()),
        ),
        deadlines = listOf(
            deadline(3, monday.plusDays(4)),
            deadline(1, monday, 12 * 60),
            deadline(2, monday),
        ),
    )

    private fun classes(now: LocalDateTime) = todayRows(snapshot, now)
        .filterIsInstance<ClassRow>().map { it.block.title to it.state }

    @Test fun `the first class is next, with a countdown only in its last hour`() {
        assertEquals(
            listOf("A" to ClassState.NEXT, "B" to ClassState.LATER, "C" to ClassState.LATER),
            classes(at(7)),
        )
        assertNull((todayRows(snapshot, at(7)).first() as ClassRow).countdownTo)
        assertEquals(at(9), (todayRows(snapshot, at(8)).first() as ClassRow).countdownTo)
    }

    @Test fun `a class is over the minute the following one starts`() {
        val rows = todayRows(snapshot, at(10))
        assertEquals(listOf("B" to ClassState.NOW, "C" to ClassState.NEXT), classes(at(10)))
        assertEquals(at(11), (rows.first() as ClassRow).countdownTo)
        assertEquals(SectionRow("1 class done"), rows.last())
    }

    @Test fun `after the last class the following class day is shown`() {
        val rows = todayRows(snapshot, at(15))
        assertEquals("All done for today", (rows[0] as MessageRow).title)
        assertEquals("Wednesday, 30 Dec", (rows[1] as SectionRow).text) // over the holiday
        assertEquals(3, rows.size)
    }

    @Test fun `holidays and free days`() {
        val holiday = todayRows(snapshot, at(9, day = monday.plusDays(1)))
        assertEquals("Pongal", (holiday[0] as MessageRow).title)
        assertEquals("Tomorrow", (holiday[1] as SectionRow).text)
        val free = todayRows(snapshot, at(9, day = monday.plusDays(3)))
        assertEquals(listOf(MessageRow("No classes today", "Enjoy the free day", HOME)), free)
    }

    @Test fun `no timetable, and a snapshot that ran out`() {
        assertEquals("Add your timetable", (todayRows(null, at(9)).single() as MessageRow).title)
        assertEquals(
            "Open Backbench to update",
            (todayRows(snapshot, at(9, day = monday.plusDays(90))).single() as MessageRow).title,
        )
    }

    @Test fun `deadlines are sorted, and disappear once they are over`() {
        fun ids(now: LocalDateTime) = openDeadlines(snapshot, now).map { it.id }
        assertEquals(listOf(2, 1, 3), ids(at(11, 59)))
        assertEquals(listOf(2, 3), ids(at(12)))
        assertEquals(listOf(3), ids(at(0, day = monday.plusDays(1))))
        val rows = deadlineRows(snapshot, at(9)).map { it as DeadlineRow }
        assertEquals(listOf("Today", "Today", "4 days"), rows.map { it.left })
        assertEquals("Mon 28 Dec, 12:00", rows[1].due)
        assertEquals("Tomorrow", (deadlineRows(snapshot, at(9, day = monday.plusDays(3)))[0] as DeadlineRow).left)
    }

    @Test fun `an alarm is never planned so that it can arrive late`() {
        for (left in listOf(9_000L, 15_000L, 600_000L, 6_000_000L, 40_000_000L)) {
            val wait = alarmTime(0, left)
            val latest = wait + if (wait < 10_000) 0 else minOf(wait * 3 / 4, 3_600_000)
            assertTrue("$left", latest <= left)
        }
    }

    @Test fun `redraws when something changes, at the latest at midnight`() {
        assertEquals(at(8), nextChange(snapshot, at(0)))
        assertEquals(at(9), nextChange(snapshot, at(8)))
        assertEquals(at(12), nextChange(snapshot, at(11)))
        assertEquals(at(0, day = monday.plusDays(1)), nextChange(snapshot, at(15)))
        assertEquals(at(0, day = monday.plusDays(1)), nextChange(null, at(15)))
    }
}
