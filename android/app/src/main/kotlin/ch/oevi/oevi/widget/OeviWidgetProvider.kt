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

    /** Wecker für alle Övi-Widgets (Abfahrten, Pendeln, Störungen). */
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == ACTION_REDRAW) {
            updateAll(context)
            return
        }
        super.onReceive(context, intent)
    }

    override fun onDeleted(context: Context, ids: IntArray) {
        val store = WidgetStore(context)
        ids.forEach(store::remove)
    }

    companion object {
        const val ACTION_REDRAW = "ch.oevi.oevi.widget.REDRAW"

        /** Zeichnet alle Övi-Widgets neu (nach neuem Snapshot oder Wecker). */
        fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, OeviWidgetProvider::class.java))
            ids.forEach { update(context, manager, it) }
            CommuteWidgetProvider.updateAll(context)
            DisruptionsWidgetProvider.updateAll(context)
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
        fun scheduleNextRedraw(context: Context) {
            val snapshot = WidgetStore(context).snapshot() ?: return
            val at = nextRedraw(snapshot.favorites, System.currentTimeMillis()) ?: return
            val manager = AppWidgetManager.getInstance(context)
            val any = listOf(
                OeviWidgetProvider::class.java,
                CommuteWidgetProvider::class.java,
                DisruptionsWidgetProvider::class.java,
            ).any { manager.getAppWidgetIds(ComponentName(context, it)).isNotEmpty() }
            if (!any) return
            val intent = Intent(context, OeviWidgetProvider::class.java).apply {
                action = ACTION_REDRAW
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
