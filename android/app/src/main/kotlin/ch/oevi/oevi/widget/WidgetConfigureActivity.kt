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

        val padding = dp(20)
        val title = TextView(this).apply {
            text = WidgetRenderer.localized(this@WidgetConfigureActivity, snapshot?.language)
                .getString(R.string.widget_configure_title)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 20f)
            setPadding(padding, padding, padding, padding / 2)
        }
        val list = ListView(this).apply {
            adapter = ArrayAdapter(
                this@WidgetConfigureActivity,
                android.R.layout.simple_list_item_1,
                favorites.map { listOfNotNull(it.emoji, it.title).joinToString(" ") },
            )
            setOnItemClickListener { _, _, position, _ ->
                store.setStop(widgetId, favorites[position].id)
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
