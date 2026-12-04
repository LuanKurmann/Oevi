package ch.oevi.oevi.widget

import android.content.Context

/** Geteilter Speicher zwischen App und Widget (nur lokal). */
class WidgetStore(context: Context) {
    private val prefs = context.getSharedPreferences(FILE, Context.MODE_PRIVATE)

    var snapshotJson: String?
        get() = prefs.getString(KEY_SNAPSHOT, null)
        set(value) = prefs.edit().putString(KEY_SNAPSHOT, value).apply()

    fun snapshot(): WidgetSnapshot? = WidgetSnapshot.parse(snapshotJson)

    fun stopFor(widgetId: Int): String? = prefs.getString(stopKey(widgetId), null)

    fun setStop(widgetId: Int, stopId: String) =
        prefs.edit().putString(stopKey(widgetId), stopId).apply()

    fun remove(widgetId: Int) = prefs.edit().remove(stopKey(widgetId)).apply()

    private fun stopKey(id: Int) = "stop_$id"

    companion object {
        const val FILE = "oevi_widgets"
        private const val KEY_SNAPSHOT = "snapshot"
    }
}
