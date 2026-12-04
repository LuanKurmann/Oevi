package ch.oevi.oevi

import android.content.Context
import ch.oevi.oevi.widget.OeviWidgetProvider
import ch.oevi.oevi.widget.WidgetStore
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Nimmt den Widget-Snapshot der App entgegen und lässt die Widgets neu
 * zeichnen. Protokoll siehe
 * `lib/features/home_widgets/data/platform_widget_bridge.dart`.
 */
class WidgetChannel(context: Context, messenger: BinaryMessenger) {
    private val appContext = context.applicationContext
    private val channel = MethodChannel(messenger, "ch.oevi/widgets")

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "update" -> {
                    WidgetStore(appContext).snapshotJson = call.arguments as? String
                    OeviWidgetProvider.updateAll(appContext)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    fun dispose() = channel.setMethodCallHandler(null)
}
