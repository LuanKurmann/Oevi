package ch.oevi.oevi.widget

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.graphics.Paint
import android.net.Uri
import android.os.SystemClock
import android.text.format.DateFormat
import android.view.View
import android.widget.RemoteViews
import ch.oevi.oevi.MainActivity
import ch.oevi.oevi.R
import java.util.Date
import java.util.Locale

/** Zeichnet das Widget „Abfahrten“ aus dem Snapshot. */
object WidgetRenderer {
    private val rowIds = listOf(
        Row(R.id.row0, R.id.row0_badge_bg, R.id.row0_line, R.id.row0_destination, R.id.row0_quay, R.id.row0_time, R.id.row0_delay),
        Row(R.id.row1, R.id.row1_badge_bg, R.id.row1_line, R.id.row1_destination, R.id.row1_quay, R.id.row1_time, R.id.row1_delay),
        Row(R.id.row2, R.id.row2_badge_bg, R.id.row2_line, R.id.row2_destination, R.id.row2_quay, R.id.row2_time, R.id.row2_delay),
        Row(R.id.row3, R.id.row3_badge_bg, R.id.row3_line, R.id.row3_destination, R.id.row3_quay, R.id.row3_time, R.id.row3_delay),
        Row(R.id.row4, R.id.row4_badge_bg, R.id.row4_line, R.id.row4_destination, R.id.row4_quay, R.id.row4_time, R.id.row4_delay),
        Row(R.id.row5, R.id.row5_badge_bg, R.id.row5_line, R.id.row5_destination, R.id.row5_quay, R.id.row5_time, R.id.row5_delay),
        Row(R.id.row6, R.id.row6_badge_bg, R.id.row6_line, R.id.row6_destination, R.id.row6_quay, R.id.row6_time, R.id.row6_delay),
        Row(R.id.row7, R.id.row7_badge_bg, R.id.row7_line, R.id.row7_destination, R.id.row7_quay, R.id.row7_time, R.id.row7_delay),
    )

    private data class Row(
        val root: Int, val badge: Int, val line: Int, val destination: Int,
        val quay: Int, val time: Int, val delay: Int,
    )

    /**
     * Texte in der Sprache der App (Einstellung in Övi), nicht zwingend in der
     * Systemsprache. Unbekannte oder fehlende Sprache → Systemsprache.
     */
    fun localized(context: Context, language: String?): Context {
        if (language == null || language !in SUPPORTED_LANGUAGES) return context
        val config = Configuration(context.resources.configuration)
        config.setLocale(Locale(language))
        return context.createConfigurationContext(config)
    }

    private val SUPPORTED_LANGUAGES = setOf("de", "fr", "it", "en")

    fun render(
        context: Context,
        snapshot: WidgetSnapshot?,
        stopId: String?,
        rows: Int,
        now: Long,
        requestCode: Int,
    ): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_departures)
        val texts = localized(context, snapshot?.language)
        val favorite = snapshot?.favorite(stopId, now)
        val clock = DateFormat.getTimeFormat(context)

        views.setImageViewResource(R.id.oevi, moodDrawable(moodFor(favorite, now)))
        views.setOnClickPendingIntent(R.id.widget_root, openIntent(context, favorite, requestCode))
        rowIds.forEach { views.setViewVisibility(it.root, View.GONE) }
        views.setViewVisibility(R.id.row0_countdown, View.GONE)
        views.setViewVisibility(R.id.disruption, View.GONE)
        views.setViewVisibility(R.id.disruption_icon, View.GONE)

        if (favorite == null) {
            views.setTextViewText(R.id.title, "Övi")
            views.setTextViewText(R.id.subtitle, "")
            showEmpty(views, texts.getString(R.string.widget_no_favorites))
            return views
        }

        views.setTextViewText(
            R.id.title,
            listOfNotNull(favorite.emoji, favorite.title).joinToString(" "),
        )
        val stamp = favorite.updatedAt?.let { clock.format(Date(it)) }
        val state = when {
            stamp == null -> null
            favorite.isOutdated(now) -> texts.getString(R.string.widget_stale, stamp)
            else -> texts.getString(R.string.widget_updated, stamp)
        }
        views.setTextViewText(
            R.id.subtitle,
            listOfNotNull(
                favorite.stopName.takeIf { it != favorite.title },
                state,
            ).joinToString(" · "),
        )

        favorite.disruptionTitle?.let {
            views.setViewVisibility(R.id.disruption_icon, View.VISIBLE)
            if (rows > 2) {
                views.setViewVisibility(R.id.disruption, View.VISIBLE)
                views.setTextViewText(R.id.disruption, it)
            }
        }

        val departures = favorite.upcoming(now).take(rows)
        if (departures.isEmpty()) {
            showEmpty(views, texts.getString(R.string.widget_no_departures))
            return views
        }
        views.setViewVisibility(R.id.empty, View.GONE)
        val ink = context.getColor(R.color.widget_ink)
        val danger = context.getColor(R.color.widget_danger)
        departures.forEachIndexed { i, d ->
            val r = rowIds[i]
            views.setViewVisibility(r.root, View.VISIBLE)
            views.setInt(r.badge, "setColorFilter", d.color)
            views.setTextViewText(r.line, d.line)
            views.setTextViewText(r.destination, d.destination)
            views.setInt(
                r.destination,
                "setPaintFlags",
                Paint.ANTI_ALIAS_FLAG or if (d.cancelled) Paint.STRIKE_THRU_TEXT_FLAG else 0,
            )
            val quayVisible = d.quay != null && rows > 2
            views.setViewVisibility(r.quay, if (quayVisible) View.VISIBLE else View.GONE)
            if (quayVisible) views.setTextViewText(r.quay, d.quay)
            if (d.cancelled) {
                views.setTextViewText(r.time, texts.getString(R.string.widget_cancelled))
                views.setTextColor(r.time, danger)
                views.setViewVisibility(r.delay, View.GONE)
            } else {
                views.setTextViewText(r.time, clock.format(Date(d.time)))
                views.setTextColor(r.time, ink)
                views.setViewVisibility(r.delay, if (d.delay > 0) View.VISIBLE else View.GONE)
                if (d.delay > 0) views.setTextViewText(r.delay, "+${d.delay}′")
            }
            views.setContentDescription(
                r.root,
                listOfNotNull(
                    d.line,
                    d.destination,
                    if (d.cancelled) texts.getString(R.string.widget_cancelled) else clock.format(Date(d.time)),
                    if (d.delay > 0 && !d.cancelled) "+${d.delay}′" else null,
                    d.quay,
                ).joinToString(", "),
            )
        }

        // Countdown zur nächsten Abfahrt läuft ohne Netz weiter (Chronometer).
        val next = departures.first()
        val untilNext = next.time - now
        if (!next.cancelled && untilNext in 0..60 * 60_000L) {
            views.setViewVisibility(R.id.row0_countdown, View.VISIBLE)
            views.setChronometer(
                R.id.row0_countdown,
                SystemClock.elapsedRealtime() + untilNext,
                texts.getString(R.string.widget_countdown),
                true,
            )
            views.setChronometerCountDown(R.id.row0_countdown, true)
            views.setViewVisibility(rowIds[0].time, View.GONE)
        } else {
            views.setViewVisibility(rowIds[0].time, View.VISIBLE)
        }
        return views
    }

    private fun showEmpty(views: RemoteViews, text: String) {
        views.setViewVisibility(R.id.empty, View.VISIBLE)
        views.setTextViewText(R.id.empty, text)
    }

    fun moodDrawable(mood: Mood) = when (mood) {
        Mood.HAPPY -> R.drawable.widget_oevi_happy
        Mood.WORRIED -> R.drawable.widget_oevi_worried
        Mood.SAD -> R.drawable.widget_oevi_sad
        Mood.SLEEPING -> R.drawable.widget_oevi_sleeping
    }

    /** Tippen öffnet die Tafel der Haltestelle (Deep Link in die App). */
    private fun openIntent(context: Context, favorite: WidgetFavorite?, requestCode: Int): PendingIntent =
        open(context, favorite?.let { "heute/haltestelle/" + Uri.encode(it.linkStopId) }, requestCode)

    /** Öffnet die App, mit [path] (z. B. `stoerungen`) über einen Deep Link. */
    fun open(context: Context, path: String?, requestCode: Int): PendingIntent {
        val intent = Intent(context, MainActivity::class.java).apply {
            action = Intent.ACTION_VIEW
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            if (path != null) data = Uri.parse("oevi://open/$path")
        }
        return PendingIntent.getActivity(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }
}
