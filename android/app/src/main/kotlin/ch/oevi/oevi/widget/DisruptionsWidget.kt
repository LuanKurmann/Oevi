package ch.oevi.oevi.widget

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.view.View
import android.widget.RemoteViews
import ch.oevi.oevi.R

/**
 * Widget „Störungen“: laufende Störungen an den Lieblingshaltestellen,
 * schwere zuerst, sonst „Alles im Lot“. Tippen öffnet den Tab „Störungen“.
 */
class DisruptionsWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val snapshot = WidgetStore(context).snapshot()
        ids.forEach { manager.updateAppWidget(it, DisruptionsRenderer.render(context, snapshot, it)) }
        OeviWidgetProvider.scheduleNextRedraw(context)
    }

    companion object {
        fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, DisruptionsWidgetProvider::class.java))
            if (ids.isNotEmpty()) DisruptionsWidgetProvider().onUpdate(context, manager, ids)
        }
    }
}

object DisruptionsRenderer {
    private val rows = listOf(
        Triple(R.id.dis0, R.id.dis0_name, R.id.dis0_text),
        Triple(R.id.dis1, R.id.dis1_name, R.id.dis1_text),
        Triple(R.id.dis2, R.id.dis2_name, R.id.dis2_text),
        Triple(R.id.dis3, R.id.dis3_name, R.id.dis3_text),
    )

    fun render(context: Context, snapshot: WidgetSnapshot?, requestCode: Int, maxRows: Int = 3): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_disruptions)
        val texts = WidgetRenderer.localized(context, snapshot?.language)
        views.setOnClickPendingIntent(R.id.dis_root, WidgetRenderer.open(context, "stoerungen", requestCode))
        views.setTextViewText(R.id.dis_title, texts.getString(R.string.widget_disruptions_title))
        rows.forEach { views.setViewVisibility(it.first, View.GONE) }

        val disrupted = snapshot?.disrupted().orEmpty()
        val mood = when {
            disrupted.isEmpty() -> Mood.HAPPY
            disrupted.any { it.disruptionSevere } -> Mood.SAD
            else -> Mood.WORRIED
        }
        views.setImageViewResource(R.id.dis_oevi, WidgetRenderer.moodDrawable(mood))
        if (disrupted.isEmpty()) {
            views.setViewVisibility(R.id.dis_empty, View.VISIBLE)
            views.setTextViewText(R.id.dis_empty, texts.getString(R.string.widget_disruptions_none))
            return views
        }
        views.setViewVisibility(R.id.dis_empty, View.GONE)
        val warn = context.getColor(R.color.widget_warn)
        val danger = context.getColor(R.color.widget_danger)
        disrupted.take(maxRows.coerceIn(1, rows.size)).forEachIndexed { i, f ->
            val (root, name, text) = rows[i]
            views.setViewVisibility(root, View.VISIBLE)
            views.setTextViewText(name, listOfNotNull(f.emoji, f.title).joinToString(" "))
            views.setTextViewText(text, f.disruptionTitle)
            views.setTextColor(text, if (f.disruptionSevere) danger else warn)
        }
        return views
    }
}
