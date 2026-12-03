package ch.oevi.oevi

import android.Manifest
import android.annotation.SuppressLint
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.net.Uri
import android.os.Build
import android.os.CancellationSignal
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Standort für „In der Nähe“: nur auf Anfrage, nur im Vordergrund, ohne
 * Google Play Services (nur der System-`LocationManager`). Es wird nichts
 * gespeichert und nichts im Hintergrund abgefragt.
 *
 * Protokoll siehe `lib/features/nearby/data/platform_location_source.dart`.
 */
class LocationChannel(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, CHANNEL)
    private val manager = activity.getSystemService(Context.LOCATION_SERVICE) as LocationManager
    private val handler = Handler(Looper.getMainLooper())
    private var pendingPermission: MethodChannel.Result? = null
    private var pendingPosition: MutableList<MethodChannel.Result> = mutableListOf()
    private var cancel: (() -> Unit)? = null

    init {
        channel.setMethodCallHandler(this)
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        cancel?.invoke()
        finishPosition(null, "unavailable")
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "permissionStatus" -> result.success(status(afterRequest = false))
            "requestPermission" -> requestPermission(result)
            "isServiceEnabled" -> result.success(manager.isLocationEnabled)
            "currentPosition" -> currentPosition(result)
            "openAppSettings" -> result.success(
                open(
                    Intent(
                        Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                        Uri.fromParts("package", activity.packageName, null),
                    ),
                ),
            )
            "openLocationSettings" -> result.success(
                open(Intent(Settings.ACTION_LOCATION_SOURCE_SETTINGS)),
            )
            else -> result.notImplemented()
        }
    }

    private fun has(permission: String) =
        activity.checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED

    private fun status(afterRequest: Boolean): String = when {
        has(Manifest.permission.ACCESS_FINE_LOCATION) -> "granted"
        has(Manifest.permission.ACCESS_COARSE_LOCATION) -> "approximate"
        // Nach einer Ablehnung ohne „Begründung zeigen“ fragt Android nicht
        // mehr: Dann hilft nur noch der Weg über die Einstellungen.
        afterRequest && PERMISSIONS.none { activity.shouldShowRequestPermissionRationale(it) } ->
            "deniedForever"
        afterRequest -> "denied"
        else -> "notDetermined"
    }

    private fun requestPermission(result: MethodChannel.Result) {
        if (has(Manifest.permission.ACCESS_COARSE_LOCATION)) {
            result.success(status(afterRequest = false))
            return
        }
        if (pendingPermission != null) {
            result.error("busy", "Anfrage läuft bereits", null)
            return
        }
        pendingPermission = result
        activity.requestPermissions(PERMISSIONS, REQUEST_CODE)
    }

    fun onPermissionResult(requestCode: Int) {
        if (requestCode != REQUEST_CODE) return
        pendingPermission?.success(status(afterRequest = true))
        pendingPermission = null
    }

    @SuppressLint("MissingPermission")
    private fun currentPosition(result: MethodChannel.Result) {
        if (!has(Manifest.permission.ACCESS_COARSE_LOCATION)) {
            result.error("permission", "Keine Standort-Erlaubnis", null)
            return
        }
        if (!manager.isLocationEnabled) {
            result.error("service", "Standortdienste ausgeschaltet", null)
            return
        }
        val providers = providers()
        // Eine frische Position (höchstens 2 Minuten alt) genügt.
        val recent = providers
            .mapNotNull { manager.getLastKnownLocation(it) }
            .filter { ageMillis(it) < 120_000 }
            .minByOrNull { it.accuracy }
        if (recent != null) {
            result.success(toMap(recent))
            return
        }
        val provider = providers.firstOrNull()
        if (provider == null) {
            result.error("unavailable", "Keine Ortungsquelle", null)
            return
        }
        pendingPosition.add(result)
        if (pendingPosition.size > 1) return

        val timeout = Runnable {
            cancel?.invoke()
            // Lieber eine ältere Position (bis 30 Minuten) als gar keine.
            val fallback = providers
                .mapNotNull { manager.getLastKnownLocation(it) }
                .filter { ageMillis(it) < 30 * 60_000 }
                .maxByOrNull { it.elapsedRealtimeNanos }
            finishPosition(fallback, "timeout")
        }
        handler.postDelayed(timeout, TIMEOUT_MILLIS)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val signal = CancellationSignal()
            cancel = { signal.cancel() }
            manager.getCurrentLocation(provider, signal, activity.mainExecutor) { location ->
                handler.removeCallbacks(timeout)
                finishPosition(location, "unavailable")
            }
        } else {
            val listener = object : LocationListener {
                override fun onLocationChanged(location: Location) {
                    handler.removeCallbacks(timeout)
                    manager.removeUpdates(this)
                    finishPosition(location, "unavailable")
                }
            }
            cancel = { manager.removeUpdates(listener) }
            @Suppress("DEPRECATION")
            manager.requestSingleUpdate(provider, listener, Looper.getMainLooper())
        }
    }

    /** Netzwerk zuerst (schnell, genau genug), dann das System-„fused“, dann GPS. */
    private fun providers(): List<String> {
        val candidates = buildList {
            add(LocationManager.NETWORK_PROVIDER)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) add(LocationManager.FUSED_PROVIDER)
            add(LocationManager.GPS_PROVIDER)
        }
        return candidates.filter {
            try {
                manager.isProviderEnabled(it)
            } catch (e: IllegalArgumentException) {
                false
            }
        }
    }

    private fun finishPosition(location: Location?, errorCode: String) {
        cancel = null
        val waiting = pendingPosition
        pendingPosition = mutableListOf()
        for (result in waiting) {
            if (location != null) {
                result.success(toMap(location))
            } else {
                result.error(errorCode, "Kein Standort", null)
            }
        }
    }

    private fun ageMillis(location: Location) =
        (SystemClock.elapsedRealtimeNanos() - location.elapsedRealtimeNanos) / 1_000_000

    private fun toMap(location: Location) = mapOf(
        "latitude" to location.latitude,
        "longitude" to location.longitude,
        "accuracy" to location.accuracy.toDouble(),
    )

    private fun open(intent: Intent): Boolean = try {
        activity.startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        true
    } catch (e: Exception) {
        false
    }

    companion object {
        const val CHANNEL = "ch.oevi/location"
        private const val REQUEST_CODE = 4711
        private const val TIMEOUT_MILLIS = 15_000L
        private val PERMISSIONS = arrayOf(
            Manifest.permission.ACCESS_FINE_LOCATION,
            Manifest.permission.ACCESS_COARSE_LOCATION,
        )
    }
}
