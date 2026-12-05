package ch.oevi.oevi.widget

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.Intent
import android.os.Bundle
import android.util.TypedValue
import android.widget.ArrayAdapter
import android.widget.LinearLayout
import android.widget.ListView
import android.widget.TextView
import ch.oevi.oevi.R

/** Auswahl der Lieblingshaltestelle für ein Widget. */
class WidgetConfigureActivity : Activity() {
    private var widgetId = AppWidgetManager.INVALID_APPWIDGET_ID

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        widgetId = intent?.extras?.getInt(
            AppWidgetManager.EXTRA_APPWIDGET_ID,
            AppWidgetManager.INVALID_APPWIDGET_ID,
        ) ?: AppWidgetManager.INVALID_APPWIDGET_ID
        setResult(RESULT_CANCELED, result())
        if (widgetId == AppWidgetManager.INVALID_APPWIDGET_ID) {
            finish()
            return
        }

        val store = WidgetStore(this)
        val snapshot = store.snapshot()
        val favorites = snapshot?.favorites.orEmpty()
        // Ohne Favoriten: Widget trotzdem anlegen, es zeigt einen Hinweis.
        if (favorites.isEmpty()) {
            done()
            return
        }

        val texts = WidgetRenderer.localized(this, snapshot?.language)
        val padding = dp(20)
        val title = TextView(this).apply {
            text = texts.getString(R.string.widget_configure_title)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 20f)
            setPadding(padding, padding, padding, padding / 2)
        }
        // Erste Wahl „Automatisch“: laufende Routine, sonst erster Favorit.
        val labels = listOf(texts.getString(R.string.widget_auto)) +
            favorites.map {
                val name = listOfNotNull(it.emoji, it.title).joinToString(" ")
                if (it.window != null) texts.getString(R.string.widget_routine, name) else name
            }
        val list = ListView(this).apply {
            adapter = ArrayAdapter(
                this@WidgetConfigureActivity,
                android.R.layout.simple_list_item_1,
                labels,
            )
            setOnItemClickListener { _, _, position, _ ->
                if (position == 0) {
                    store.remove(widgetId)
                } else {
                    store.setStop(widgetId, favorites[position - 1].id)
                }
                done()
            }
        }
        setContentView(
            LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL
                addView(title)
                addView(list)
            },
        )
    }

    private fun done() {
        OeviWidgetProvider.update(this, AppWidgetManager.getInstance(this), widgetId)
        setResult(RESULT_OK, result())
        finish()
    }

    private fun result() = Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)

    private fun dp(value: Int) = (value * resources.displayMetrics.density).toInt()
}
