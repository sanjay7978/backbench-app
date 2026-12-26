package com.sanjay.backbench.widgets

import android.content.Context
import android.util.Log
import java.io.File
import java.io.IOException
import java.time.LocalDate
import org.json.JSONArray
import org.json.JSONException
import org.json.JSONObject

/** The app's last snapshot, in its private storage, and each widget's open tab. */
class WidgetStore(context: Context) {
    private val file = File(context.filesDir, "widgets.json")
    private val tabs = context.getSharedPreferences("widget_tabs", Context.MODE_PRIVATE)

    fun readText(): String? = if (file.exists()) file.readText() else null

    /** Null deletes it. */
    fun writeText(json: String?) {
        if (json == null) {
            file.delete()
            return
        }
        // Written aside first, so a widget never reads half a file.
        val part = File(file.path + ".part")
        part.writeText(json)
        if (!part.renameTo(file)) throw IOException("Could not replace ${file.name}")
    }

    fun read(): Snapshot? = try {
        readText()?.let { parse(JSONObject(it)) }
    } catch (e: IOException) {
        Log.e(TAG, "Could not read the widget data", e)
        null
    } catch (e: JSONException) {
        Log.e(TAG, "The widget data is damaged", e)
        null
    }

    fun showsDeadlines(widgetId: Int) = tabs.getBoolean("$widgetId", false)

    fun setShowsDeadlines(widgetId: Int, value: Boolean) =
        tabs.edit().putBoolean("$widgetId", value).apply()

    fun forget(widgetIds: IntArray) =
        tabs.edit().apply { widgetIds.forEach { remove("$it") } }.apply()

    private fun parse(o: JSONObject) = Snapshot(
        hasTimetable = o.getBoolean("hasTimetable"),
        days = o.getJSONArray("days").objects().associate { d ->
            LocalDate.parse(d.getString("date")) to Day(
                off = d.text("off"),
                classes = d.getJSONArray("classes").objects().map { c ->
                    ClassBlock(
                        start = c.getInt("start"),
                        end = c.getInt("end"),
                        title = c.getString("title"),
                        room = c.text("room"),
                        // ARGB as an unsigned number: does not fit getInt.
                        color = c.getLong("color").toInt(),
                        course = c.getString("course"),
                    )
                },
            )
        },
        deadlines = o.getJSONArray("deadlines").objects().map { d ->
            Deadline(
                id = d.getInt("id"),
                title = d.getString("title"),
                subtitle = d.getString("subtitle"),
                color = d.getLong("color").toInt(),
                date = LocalDate.parse(d.getString("date")),
                minute = if (d.has("minute")) d.getInt("minute") else null,
            )
        },
    )

    private fun JSONArray.objects() = (0 until length()).map { getJSONObject(it) }
    private fun JSONObject.text(key: String) = if (has(key)) getString(key) else null

    private companion object {
        const val TAG = "BackbenchWidgets"
    }
}
