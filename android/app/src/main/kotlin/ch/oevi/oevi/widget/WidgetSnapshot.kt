package ch.oevi.oevi.widget

import org.json.JSONArray
import org.json.JSONObject
import java.time.Instant

/**
 * Snapshot der App für die Homescreen-Widgets (Format v1, siehe
 * `docs/widget_snapshot.schema.json`). Reine Logik ohne Android-Abhängigkeit,
 * damit sie mit JUnit testbar ist.
 */
data class WidgetSnapshot(
    val generatedAt: Long,
    val favorites: List<WidgetFavorite>,
    /** Sprache der App („de“, „fr“, „it“, „en“); `null` = Systemsprache. */
    val language: String? = null,
) {
    /** Favorit mit [id], sonst der erste (Widget ohne Konfiguration). */
    fun favorite(id: String?): WidgetFavorite? =
        favorites.firstOrNull { it.id == id } ?: favorites.firstOrNull()

    companion object {
        const val VERSION = 1

        /** Liest den Snapshot; unbekannte Version oder kaputt → `null`. */
        fun parse(json: String?): WidgetSnapshot? {
            if (json.isNullOrBlank()) return null
            return try {
                val root = JSONObject(json)
                if (root.optInt("v") != VERSION) return null
                WidgetSnapshot(
                    generatedAt = time(root.getString("generatedAt")),
                    favorites = root.getJSONArray("favorites").objects().map(::favorite),
                    language = root.optString("lang").ifEmpty { null },
                )
            } catch (e: Exception) {
                null
            }
        }

        private fun favorite(o: JSONObject): WidgetFavorite {
            val disruption = o.optJSONObject("disruption")
            return WidgetFavorite(
                id = o.getString("id"),
                title = o.getString("title"),
                stopName = o.getString("stopName"),
                emoji = o.optString("emoji").ifEmpty { null },
                updatedAt = o.optString("updatedAt").ifEmpty { null }?.let(::time),
                stale = o.optBoolean("stale", true),
                disruptionTitle = disruption?.optString("title")?.ifEmpty { null },
                disruptionSevere = disruption?.optBoolean("severe") ?: false,
                departures = o.getJSONArray("departures").objects().map(::departure),
            )
        }

        private fun departure(o: JSONObject) = WidgetDeparture(
            line = o.getString("line"),
            mode = o.getString("mode"),
            color = color(o.getString("color")),
            destination = o.getString("destination"),
            planned = time(o.getString("planned")),
            time = time(o.getString("time")),
            delay = o.optInt("delay", 0),
            cancelled = o.optBoolean("cancelled", false),
            quay = o.optString("quay").ifEmpty { null },
            quayChanged = o.optBoolean("quayChanged", false),
            disruption = o.optBoolean("disruption", false),
        )

        private fun time(iso: String): Long = Instant.parse(iso).toEpochMilli()

        /** `#RRGGBB` → ARGB (ohne `android.graphics.Color`, JVM-tauglich). */
        fun color(hex: String): Int =
            (0xFF000000L or hex.removePrefix("#").toLong(16)).toInt()

        private fun JSONArray.objects(): List<JSONObject> =
            (0 until length()).map { getJSONObject(it) }
    }
}

data class WidgetFavorite(
    val id: String,
    val title: String,
    val stopName: String,
    val emoji: String?,
    val updatedAt: Long?,
    val stale: Boolean,
    val disruptionTitle: String?,
    val disruptionSevere: Boolean,
    val departures: List<WidgetDeparture>,
) {
    /** Noch nicht abgefahrene Kurse (30 s Toleranz wie in der App). */
    fun upcoming(now: Long): List<WidgetDeparture> =
        departures.filter { it.time >= now - 30_000 }

    /** Daten älter als [maxAgeMillis] oder als veraltet markiert. */
    fun isOutdated(now: Long, maxAgeMillis: Long = 30 * 60_000L): Boolean =
        stale || updatedAt == null || now - updatedAt > maxAgeMillis
}

data class WidgetDeparture(
    val line: String,
    val mode: String,
    val color: Int,
    val destination: String,
    val planned: Long,
    val time: Long,
    val delay: Int,
    val cancelled: Boolean,
    val quay: String?,
    val quayChanged: Boolean,
    val disruption: Boolean,
)

/** Övis Stimmung im Widget (wie in der App). */
enum class Mood { HAPPY, WORRIED, SAD, SLEEPING }

fun moodFor(favorite: WidgetFavorite?, now: Long): Mood {
    val next = favorite?.upcoming(now)?.firstOrNull() ?: return Mood.SLEEPING
    return when {
        next.cancelled || favorite.disruptionSevere -> Mood.SAD
        next.delay >= 3 || favorite.disruptionTitle != null -> Mood.WORRIED
        else -> Mood.HAPPY
    }
}

/** Anzahl Zeilen je Widgethöhe (dp): klein 2, mittel 4, gross 6. */
fun rowsForHeight(minHeightDp: Int): Int = when {
    minHeightDp <= 0 -> 4
    minHeightDp < 150 -> 2
    minHeightDp < 250 -> 4
    else -> 6
}

/** Zeitpunkt, zu dem das Widget neu zeichnen sollte (nächste Abfahrt). */
fun nextRedraw(favorites: List<WidgetFavorite>, now: Long): Long? =
    favorites.flatMap { it.upcoming(now) }.minOfOrNull { it.time + 30_000 }
