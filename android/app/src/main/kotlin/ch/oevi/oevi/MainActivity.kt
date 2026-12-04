package ch.oevi.oevi

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var location: LocationChannel? = null
    private var widgets: WidgetChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        location = LocationChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        widgets = WidgetChannel(this, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        location?.onPermissionResult(requestCode)
    }

    override fun onDestroy() {
        location?.dispose()
        location = null
        widgets?.dispose()
        widgets = null
        super.onDestroy()
    }
}
