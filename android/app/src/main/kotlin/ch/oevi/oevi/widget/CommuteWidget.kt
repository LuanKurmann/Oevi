package ch.oevi.oevi.widget

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.net.Uri
import android.os.SystemClock
import android.text.format.DateFormat
import android.view.View
import android.widget.RemoteViews
import ch.oevi.oevi.R
import java.time.Instant
import java.time.ZoneId
import java.time.format.TextStyle
import java.util.Date
import java.util.Locale

/**
 * Widget „Pendeln“: die laufende Routine mit Ampel, nächster Abfahrt und
 * Countdown. Ohne laufende Routine: wann die nächste beginnt.
 */
class CommuteWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val snapshot = WidgetStore(context).snapshot()
        val now = System.currentTimeMillis()
        ids.forEach { manager.updateAppWidget(it, CommuteRenderer.render(context, snapshot, now, it)) }
        OeviWidgetProvider.scheduleNextRedraw(context)
    }

    companion object {
        fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, CommuteWidgetProvider::class.java))
            if (ids.isNotEmpty()) CommuteWidgetProvider().onUpdate(context, manager, ids)
        }
    }
}

object CommuteRenderer {
    fun render(
        context: Context,
        snapshot: WidgetSnapshot?,
        now: Long,
        requestCode: Int,
        zone: ZoneId = ZoneId.systemDefault(),
    ): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_commute)
        val texts = WidgetRenderer.localized(context, snapshot?.language)
        val clock = DateFormat.getTimeFormat(context)
        val routine = snapshot?.activeRoutine(now, zone)

        if (routine == null) {
            views.setImageViewResource(R.id.commute_oevi, R.drawable.widget_oevi_sleeping)
            views.setOnClickPendingIntent(R.id.commute_root, WidgetRenderer.open(context, "mehr/routinen", requestCode))
            listOf(R.id.commute_status_row, R.id.commute_next, R.id.commute_time_row, R.id.commute_subtitle)
                .forEach { views.setViewVisibility(it, View.GONE) }
            views.setViewVisibility(R.id.commute_empty, View.VISIBLE)
            val next = snapshot?.nextRoutine(now, zone)
            if (next == null) {
                views.setTextViewText(R.id.commute_title, "Övi")
                views.setTextViewText(R.id.commute_empty, texts.getString(R.string.widget_commute_none))
            } else {
                val (fav, start) = next
                views.setTextViewText(R.id.commute_title, listOfNotNull(fav.emoji, fav.title).joinToString(" "))
                val locale = texts.resources.configuration.locales[0] ?: Locale.getDefault()
                val day = Instant.ofEpochMilli(start).atZone(zone).dayOfWeek
                    .getDisplayName(TextStyle.SHORT, locale)
                views.setTextViewText(
                    R.id.commute_empty,
                    texts.getString(R.string.widget_commute_next, day, clock.format(Date(start))),
                )
            }
            return views
        }

        views.setOnClickPendingIntent(
            R.id.commute_root,
            WidgetRenderer.open(context, "heute/haltestelle/" + Uri.encode(routine.linkStopId), requestCode),
        )
        views.setViewVisibility(R.id.commute_empty, View.GONE)
        views.setTextViewText(R.id.commute_title, listOfNotNull(routine.emoji, routine.title).joinToString(" "))

        val light = lightFor(routine, now, zone)
        views.setImageViewResource(
            R.id.commute_oevi,
            WidgetRenderer.moodDrawable(
                when (light) {
                    Light.GREEN -> Mood.HAPPY
                    Light.YELLOW -> Mood.WORRIED
                    Light.RED -> Mood.SAD
                    Light.UNKNOWN -> Mood.SLEEPING
                },
            ),
        )
        views.setViewVisibility(R.id.commute_status_row, View.VISIBLE)
        views.setInt(R.id.commute_light, "setColorFilter", context.getColor(colorOf(light)))
        views.setTextViewText(R.id.commute_status, texts.getString(labelOf(light)))

        val window = routine.window!!
        val until = texts.getString(R.string.widget_commute_until, clock.format(Date(window.endOn(now, zone))))
        val stamp = routine.updatedAt?.let {
            if (routine.isOutdated(now)) {
                texts.getString(R.string.widget_stale, clock.format(Date(it)))
            } else {
                texts.getString(R.string.widget_updated, clock.format(Date(it)))
            }
        }
        views.setViewVisibility(R.id.commute_subtitle, View.VISIBLE)
        views.setTextViewText(R.id.commute_subtitle, listOfNotNull(until, stamp).joinToString(" · "))

        val next = routine.routineDepartures(now, zone).firstOrNull { !it.cancelled }
        if (next == null) {
            views.setViewVisibility(R.id.commute_next, View.GONE)
            views.setViewVisibility(R.id.commute_time_row, View.GONE)
            return views
        }
        views.setViewVisibility(R.id.commute_next, View.VISIBLE)
        views.setViewVisibility(R.id.commute_time_row, View.VISIBLE)
        views.setInt(R.id.commute_badge_bg, "setColorFilter", next.color)
        views.setTextViewText(R.id.commute_line, next.line)
        views.setTextViewText(R.id.commute_destination, next.destination)
        views.setViewVisibility(R.id.commute_delay, if (next.delay > 0) View.VISIBLE else View.GONE)
        if (next.delay > 0) views.setTextViewText(R.id.commute_delay, "+${next.delay}′")

        val untilNext = next.time - now
        if (untilNext in 0..60 * 60_000L) {
            views.setViewVisibility(R.id.commute_countdown, View.VISIBLE)
            views.setViewVisibility(R.id.commute_time, View.GONE)
            views.setChronometer(R.id.commute_countdown, SystemClock.elapsedRealtime() + untilNext, null, true)
            views.setChronometerCountDown(R.id.commute_countdown, true)
        } else {
            views.setViewVisibility(R.id.commute_countdown, View.GONE)
            views.setViewVisibility(R.id.commute_time, View.VISIBLE)
            views.setTextViewText(R.id.commute_time, clock.format(Date(next.time)))
        }
        return views
    }

    fun colorOf(light: Light) = when (light) {
        Light.GREEN -> R.color.widget_ok
        Light.YELLOW -> R.color.widget_warn
        Light.RED -> R.color.widget_danger
        Light.UNKNOWN -> R.color.widget_muted
    }

    fun labelOf(light: Light) = when (light) {
        Light.GREEN -> R.string.widget_light_green
        Light.YELLOW -> R.string.widget_light_yellow
        Light.RED -> R.string.widget_light_red
        Light.UNKNOWN -> R.string.widget_light_unknown
    }
}
