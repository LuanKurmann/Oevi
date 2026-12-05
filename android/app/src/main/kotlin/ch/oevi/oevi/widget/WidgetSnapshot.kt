package ch.oevi.oevi.widget

import org.json.JSONArray
import org.json.JSONObject
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId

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
    /**
     * Eintrag mit [id]. Ohne passende Wahl (Widget auf „Automatisch“): die
     * gerade laufende Routine, sonst der erste Favorit.
     */
    fun favorite(
        id: String?,
        now: Long = System.currentTimeMillis(),
        zone: ZoneId = ZoneId.systemDefault(),
    ): WidgetFavorite? =
        favorites.firstOrNull { it.id == id }
            ?: activeRoutine(now, zone)
            ?: favorites.firstOrNull { it.window == null }
            ?: favorites.firstOrNull()

    /** Routine, auf die Övi gerade schaut; laufende vor baldigen. */
    fun activeRoutine(now: Long, zone: ZoneId = ZoneId.systemDefault()): WidgetFavorite? =
        favorites
            .filter { it.window?.isWatched(now, zone) == true }
            .sortedWith(
                compareBy<WidgetFavorite> { if (it.window!!.isRunning(now, zone)) 0 else 1 }
                    .thenBy { it.window!!.start },
            )
            .firstOrNull()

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
                stopId = o.optString("stopId").ifEmpty { null },
                window = o.optJSONObject("window")?.let(::window),
            )
        }

        private fun window(o: JSONObject) = WidgetWindow(
            days = o.getJSONArray("days").let { a -> (0 until a.length()).map { a.getInt(it) }.toSet() },
            start = o.getInt("start"),
            end = o.getInt("end"),
            pausedOn = o.optString("pausedOn").ifEmpty { null },
            delay = o.optInt("delay", 3),
        )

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
    /** Nur Routinen: Haltestelle für den Link zur Tafel. */
    val stopId: String? = null,
    /** Nur Routinen: Wochentage und Zeitfenster. */
    val window: WidgetWindow? = null,
) {
    /** Haltestelle für den Link zur Tafel. */
    val linkStopId: String get() = stopId ?: id

    /** Noch nicht abgefahrene Kurse (30 s Toleranz wie in der App). */
    fun upcoming(now: Long): List<WidgetDeparture> =
        departures.filter { it.time >= now - 30_000 }

    /** Daten älter als [maxAgeMillis] oder als veraltet markiert. */
    fun isOutdated(now: Long, maxAgeMillis: Long = 30 * 60_000L): Boolean =
        stale || updatedAt == null || now - updatedAt > maxAgeMillis
}

/**
 * Zeitfenster einer Routine (Ortszeit, wie in der App): Övi schaut ab
 * 30 Minuten vor Beginn bis zum Ende.
 */
data class WidgetWindow(
    /** Wochentage, 1 = Montag. */
    val days: Set<Int>,
    /** Minuten nach Mitternacht. */
    val start: Int,
    val end: Int,
    /** Für diesen Tag pausiert (yyyy-mm-dd). */
    val pausedOn: String? = null,
    /** Ab so vielen Minuten Verspätung zeigt die Ampel Gelb. */
    val delay: Int = 3,
) {
    private fun local(now: Long, zone: ZoneId) = Instant.ofEpochMilli(now).atZone(zone)

    private fun runsOn(date: LocalDate) =
        days.contains(date.dayOfWeek.value) && pausedOn != date.toString()

    private fun minuteOf(now: Long, zone: ZoneId) =
        local(now, zone).let { it.hour * 60 + it.minute }

    /** Kurz vor (30 min) oder im Zeitfenster. */
    fun isWatched(now: Long, zone: ZoneId): Boolean {
        val date = local(now, zone).toLocalDate()
        val minute = minuteOf(now, zone)
        return runsOn(date) && minute >= start - LEAD_MINUTES && minute < end
    }

    /** Im Zeitfenster selbst. */
    fun isRunning(now: Long, zone: ZoneId): Boolean =
        isWatched(now, zone) && minuteOf(now, zone) >= start

    /** Ende des Zeitfensters am Tag von [now]. */
    fun endOn(now: Long, zone: ZoneId): Long =
        local(now, zone).toLocalDate().atStartOfDay(zone).toInstant().toEpochMilli() +
            end * 60_000L

    /** Nächster Beginn des Zeitfensters (ohne Vorlauf) nach [now]. */
    fun nextStart(now: Long, zone: ZoneId): Long? {
        val today = local(now, zone).toLocalDate()
        return (0..7L).asSequence()
            .map { today.plusDays(it) }
            .filter { runsOn(it) }
            .map { it.atStartOfDay(zone).toInstant().toEpochMilli() + start * 60_000L }
            .firstOrNull { it > now }
    }

    /** Nächster Zeitpunkt, an dem das Widget wechseln muss (Beginn oder Ende). */
    fun nextChange(now: Long, zone: ZoneId): Long? {
        val today = local(now, zone).toLocalDate()
        return (0..7L).asSequence()
            .map { today.plusDays(it) }
            .filter { runsOn(it) }
            .flatMap { day ->
                val midnight = day.atStartOfDay(zone).toInstant().toEpochMilli()
                sequenceOf(start - LEAD_MINUTES, end).map { midnight + it * 60_000L }
            }
            .firstOrNull { it > now }
    }

    companion object {
        const val LEAD_MINUTES = 30
    }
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

/** Höchstens so viele Zeilen hat das Layout. */
const val MAX_ROWS = 8

/**
 * Anzahl Zeilen für die tatsächliche Höhe des Widgets (dp): Kopf rund
 * 60 dp, jede Abfahrt rund 28 dp. Mindestens 2, höchstens [MAX_ROWS];
 * ohne Angabe 4.
 */
fun rowsForHeight(heightDp: Int): Int =
    if (heightDp <= 0) 4 else ((heightDp - 60) / 28).coerceIn(2, MAX_ROWS)

/**
 * Höhe, die das Widget gerade wirklich hat: Android meldet die Höhe im
 * Querformat als „min“ und im Hochformat als „max“.
 */
fun currentHeight(minHeightDp: Int, maxHeightDp: Int, portrait: Boolean): Int =
    if (portrait) maxOf(minHeightDp, maxHeightDp) else minHeightDp

/**
 * Zeitpunkt, zu dem das Widget neu zeichnen sollte: nach der nächsten
 * Abfahrt oder wenn eine Routine beginnt bzw. endet.
 */
fun nextRedraw(
    favorites: List<WidgetFavorite>,
    now: Long,
    zone: ZoneId = ZoneId.systemDefault(),
): Long? =
    (
        favorites.flatMap { it.upcoming(now) }.map { it.time + 30_000 } +
            favorites.mapNotNull { it.window?.nextChange(now, zone) }
        ).minOrNull()

/** Ampel des Pendel-Widgets (wie die Statuskarte in der App). */
enum class Light { GREEN, YELLOW, RED, UNKNOWN }

/** Abfahrten einer Routine bis zum Ende ihres Zeitfensters (heute). */
fun WidgetFavorite.routineDepartures(now: Long, zone: ZoneId): List<WidgetDeparture> {
    val end = window?.endOn(now, zone) ?: return upcoming(now)
    return upcoming(now).filter { it.planned < end }
}

/**
 * Rot bei Ausfall oder schwerer Störung, Gelb bei Verspätung ab der
 * Schwelle der Routine, Gleiswechsel oder Störungshinweis, sonst Grün.
 */
fun lightFor(favorite: WidgetFavorite, now: Long, zone: ZoneId): Light {
    val list = favorite.routineDepartures(now, zone)
    if (list.isEmpty()) return Light.UNKNOWN
    val threshold = favorite.window?.delay ?: 3
    return when {
        list.none { !it.cancelled } || list.any { it.cancelled } || favorite.disruptionSevere -> Light.RED
        list.any { it.delay >= threshold || it.quayChanged } || favorite.disruptionTitle != null -> Light.YELLOW
        else -> Light.GREEN
    }
}

/** Nächste Routine, die beginnt (für „Nächste Routine: Mo 07:15“). */
fun WidgetSnapshot.nextRoutine(now: Long, zone: ZoneId): Pair<WidgetFavorite, Long>? =
    favorites
        .mapNotNull { f -> f.window?.nextStart(now, zone)?.let { f to it } }
        .minByOrNull { it.second }

/** Favoriten mit Störung, schwere zuerst (für das Störungs-Widget). */
fun WidgetSnapshot.disrupted(): List<WidgetFavorite> =
    favorites
        .filter { it.window == null && it.disruptionTitle != null }
        .sortedByDescending { it.disruptionSevere }
