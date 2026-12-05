package ch.oevi.oevi.widget

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.os.Bundle

/**
 * Homescreen-Widget „Abfahrten“. Zeichnet aus dem Snapshot der App – es
 * fragt selbst keine API ab (Kontingent, Akku). Neu gezeichnet wird alle
 * 30 min, wenn die App einen Snapshot schreibt, und kurz nach jeder
 * Abfahrt (damit abgefahrene Kurse verschwinden).
 */
class OeviWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { update(context, manager, it) }
        scheduleNextRedraw(context)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        manager: AppWidgetManager,
        id: Int,
        options: Bundle,
    ) = update(context, manager, id)

    override fun onDeleted(context: Context, ids: IntArray) {
        val store = WidgetStore(context)
        ids.forEach(store::remove)
    }

    companion object {
        fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, OeviWidgetProvider::class.java))
            ids.forEach { update(context, manager, it) }
            scheduleNextRedraw(context)
        }

        fun update(context: Context, manager: AppWidgetManager, id: Int) {
            val store = WidgetStore(context)
            val options = manager.getAppWidgetOptions(id)
            // Bisher nur „min“ = Höhe im Querformat: im Hochformat zu wenig
            // Zeilen. Jetzt die Höhe passend zur Ausrichtung.
            val height = currentHeight(
                options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 0),
                options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0),
                context.resources.configuration.orientation != Configuration.ORIENTATION_LANDSCAPE,
            )
            val views = WidgetRenderer.render(
                context,
                store.snapshot(),
                store.stopFor(id),
                rowsForHeight(height),
                System.currentTimeMillis(),
                id,
            )
            manager.updateAppWidget(id, views)
        }

        /** Ungefährer Wecker zur nächsten Abfahrt (kein exakter Alarm nötig). */
        private fun scheduleNextRedraw(context: Context) {
            val snapshot = WidgetStore(context).snapshot() ?: return
            val at = nextRedraw(snapshot.favorites, System.currentTimeMillis()) ?: return
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, OeviWidgetProvider::class.java))
            if (ids.isEmpty()) return
            val intent = Intent(context, OeviWidgetProvider::class.java).apply {
                action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
            }
            val pending = PendingIntent.getBroadcast(
                context,
                0,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            context.getSystemService(AlarmManager::class.java)
                ?.set(AlarmManager.RTC, at, pending)
        }
    }
}
