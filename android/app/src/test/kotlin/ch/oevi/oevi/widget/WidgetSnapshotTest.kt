package ch.oevi.oevi.widget

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.time.Instant
import java.time.ZoneId

/**
 * Liest dieselbe Beispiel-Datei, die der Dart-Test aus der App erzeugt
 * (`test/features/home_widgets/widget_snapshot_test.dart`): So bleibt das
 * Format zwischen App und Widget kompatibel.
 */
class WidgetSnapshotTest {
    private val json = javaClass.getResource("/widget_snapshot.json")!!.readText()
    private val snapshot = WidgetSnapshot.parse(json)!!
    // Freitag, 4. Dezember 2026, 07:40 in Zürich.
    private val now = Instant.parse("2026-12-04T06:40:00Z").toEpochMilli()
    private val zurich = ZoneId.of("Europe/Zurich")
    private fun at(iso: String) = Instant.parse(iso).toEpochMilli()

    @Test
    fun liestAlleFelder() {
        assertEquals("de", snapshot.language)
        assertEquals(now, snapshot.generatedAt)
        assertEquals(
            listOf("Zuhause", "Zürich HB", "Ohne Tafel", "Zur Arbeit"),
            snapshot.favorites.map { it.title },
        )
        val routine = snapshot.favorites[3]
        assertEquals("routine:arbeit", routine.id)
        assertEquals("hb", routine.linkStopId)
        assertEquals("bern", snapshot.favorites[0].linkStopId)
        assertEquals(WidgetWindow(setOf(1, 2, 3, 4, 5), 450, 495), routine.window)
        assertNull(snapshot.favorites[0].window)
        val bern = snapshot.favorites[0]
        assertEquals("🏠", bern.emoji)
        assertEquals("Bern, Zytglogge", bern.stopName)
        assertFalse(bern.stale)
        assertEquals("Umzug in der Altstadt", bern.disruptionTitle)
        assertTrue(bern.disruptionSevere)
        val tram = bern.departures[0]
        assertEquals("7", tram.line)
        assertEquals(0xFF0E7C86.toInt(), tram.color)
        assertEquals(2, tram.delay)
        assertEquals("A", tram.quay)
        assertTrue(tram.disruption)
        assertTrue(bern.departures[1].cancelled)
        val hb = snapshot.favorites[1].departures.single()
        assertTrue(hb.quayChanged)
        val empty = snapshot.favorites[2]
        assertTrue(empty.stale)
        assertNull(empty.updatedAt)
        assertNull(empty.emoji)
    }

    @Test
    fun waehltKonfiguriertenOderErstenFavoriten() {
        val evening = at("2026-12-04T18:00:00Z")
        assertEquals("hb", snapshot.favorite("hb", now, zurich)?.id)
        assertEquals("bern", snapshot.favorite("gibts-nicht", evening, zurich)?.id)
        assertEquals("bern", snapshot.favorite(null, evening, zurich)?.id)
        assertNull(WidgetSnapshot(0, emptyList()).favorite("x", now, zurich))
        // Nur Routinen: dann eben die erste.
        val onlyRoutine = WidgetSnapshot(0, listOf(snapshot.favorites[3]))
        assertEquals("routine:arbeit", onlyRoutine.favorite(null, evening, zurich)?.id)
    }

    @Test
    fun automatischDieLaufendeRoutine() {
        // 07:40 in Zürich: Routine 07:30–08:15 läuft.
        assertEquals("routine:arbeit", snapshot.favorite(null, now, zurich)?.id)
        // Fest gewählt bleibt fest gewählt.
        assertEquals("bern", snapshot.favorite("bern", now, zurich)?.id)
        // 07:05: schon 30 Minuten vorher.
        assertEquals("routine:arbeit", snapshot.favorite(null, at("2026-12-04T06:05:00Z"), zurich)?.id)
        assertEquals("bern", snapshot.favorite(null, at("2026-12-04T05:55:00Z"), zurich)?.id)
        // Ende 08:15 und Samstag: nicht mehr.
        assertEquals("bern", snapshot.favorite(null, at("2026-12-04T07:15:00Z"), zurich)?.id)
        assertEquals("bern", snapshot.favorite(null, at("2026-12-05T06:40:00Z"), zurich)?.id)
        // Heute pausiert („Homeoffice“).
        val routine = snapshot.favorites[3]
        val paused = snapshot.copy(
            favorites = snapshot.favorites.dropLast(1) +
                routine.copy(window = routine.window!!.copy(pausedOn = "2026-12-04")),
        )
        assertEquals("bern", paused.favorite(null, now, zurich)?.id)
        // Laufende vor baldiger Routine.
        val soon = routine.copy(id = "routine:bald", window = routine.window!!.copy(start = 470, end = 500))
        val both = snapshot.copy(favorites = snapshot.favorites + soon)
        assertEquals("routine:arbeit", both.favorite(null, now, zurich)?.id)
        val early = routine.copy(id = "routine:frueh", window = routine.window!!.copy(start = 455))
        val two = snapshot.copy(favorites = snapshot.favorites + early)
        assertEquals("routine:arbeit", two.favorite(null, now, zurich)?.id)
    }

    @Test
    fun neuZeichnenBeiBeginnUndEndeDerRoutine() {
        val window = snapshot.favorites[3].window!!
        // Freitag 07:40 → Ende 08:15.
        assertEquals(at("2026-12-04T07:15:00Z"), window.nextChange(now, zurich))
        // Freitagabend → Montag 07:00 (30 min vor Beginn).
        assertEquals(at("2026-12-07T06:00:00Z"), window.nextChange(at("2026-12-04T18:00:00Z"), zurich))
        assertNull(window.copy(days = emptySet()).nextChange(now, zurich))
        // Ohne Abfahrten zählt der Wechsel der Routine.
        val quiet = snapshot.favorites.map { it.copy(departures = emptyList()) }
        assertEquals(at("2026-12-04T07:15:00Z"), nextRedraw(quiet, now, zurich))
    }

    @Test
    fun abgefahreneVerschwinden() {
        val bern = snapshot.favorites[0]
        assertEquals(2, bern.upcoming(now).size)
        val later = Instant.parse("2026-12-04T06:46:00Z").toEpochMilli()
        assertEquals(listOf("12"), bern.upcoming(later).map { it.line })
    }

    @Test
    fun stimmungWieInDerApp() {
        val bern = snapshot.favorites[0]
        // Schwere Störung → traurig.
        assertEquals(Mood.SAD, moodFor(bern, now))
        val calm = bern.copy(disruptionTitle = null, disruptionSevere = false)
        assertEquals(Mood.WORRIED, moodFor(calm.copy(departures = listOf(calm.departures[0].copy(delay = 3))), now))
        assertEquals(Mood.HAPPY, moodFor(calm.copy(departures = listOf(calm.departures[0].copy(delay = 0))), now))
        assertEquals(Mood.WORRIED, moodFor(bern.copy(disruptionSevere = false), now))
        assertEquals(Mood.SLEEPING, moodFor(snapshot.favorites[2], now))
        assertEquals(Mood.SLEEPING, moodFor(null, now))
    }

    @Test
    fun zeilenJeGroesse() {
        assertEquals(4, rowsForHeight(0))
        assertEquals(2, rowsForHeight(110))
        assertEquals(4, rowsForHeight(180))
        assertEquals(8, rowsForHeight(300))
        assertEquals(8, rowsForHeight(600))
        // Hochformat: die grössere Höhe zählt (Fehler: nur 2 Zeilen).
        assertEquals(290, currentHeight(120, 290, portrait = true))
        assertEquals(120, currentHeight(120, 290, portrait = false))
        assertEquals(120, currentHeight(120, 0, portrait = true))
    }

    @Test
    fun neuZeichnenNachDerNaechstenAbfahrt() {
        val next = nextRedraw(snapshot.favorites, now, zurich)
        assertEquals(Instant.parse("2026-12-04T06:45:00Z").toEpochMilli() + 30_000, next)
        assertNull(nextRedraw(emptyList(), now))
    }

    @Test
    fun veraltet() {
        val bern = snapshot.favorites[0]
        assertFalse(bern.isOutdated(now))
        assertTrue(bern.isOutdated(now + 40 * 60_000L))
        assertTrue(snapshot.favorites[1].copy(stale = true).isOutdated(now))
    }

    @Test
    fun unbekannteVersionOderKaputt() {
        assertNull(WidgetSnapshot.parse(null))
        assertNull(WidgetSnapshot.parse(""))
        assertNull(WidgetSnapshot.parse("{kaputt"))
        assertNull(WidgetSnapshot.parse("""{"v":2,"generatedAt":"2026-12-04T06:40:00Z","favorites":[]}"""))
        assertEquals(0xFF123456.toInt(), WidgetSnapshot.color("#123456"))
    }

    @Test
    fun ampelDerRoutine() {
        val routine = snapshot.favorites[3]
        assertEquals(3, routine.window!!.delay)
        // S3 mit Gleiswechsel → Gelb.
        assertEquals(Light.YELLOW, lightFor(routine, now, zurich))
        val s3 = routine.departures.single()
        val calm = routine.copy(departures = listOf(s3.copy(quayChanged = false, delay = 0)))
        assertEquals(Light.GREEN, lightFor(calm, now, zurich))
        assertEquals(Light.YELLOW, lightFor(calm.copy(departures = listOf(s3.copy(quayChanged = false, delay = 3))), now, zurich))
        assertEquals(Light.GREEN, lightFor(calm.copy(departures = listOf(s3.copy(quayChanged = false, delay = 2))), now, zurich))
        assertEquals(Light.RED, lightFor(calm.copy(departures = listOf(s3.copy(cancelled = true))), now, zurich))
        assertEquals(Light.RED, lightFor(calm.copy(disruptionSevere = true), now, zurich))
        assertEquals(Light.YELLOW, lightFor(calm.copy(disruptionTitle = "Bauarbeiten"), now, zurich))
        assertEquals(Light.UNKNOWN, lightFor(calm.copy(departures = emptyList()), now, zurich))
        // Nach dem Ende des Fensters zählt die Abfahrt nicht mehr.
        val late = calm.copy(departures = listOf(s3.copy(planned = at("2026-12-04T07:30:00Z"), time = at("2026-12-04T07:30:00Z"))))
        assertEquals(Light.UNKNOWN, lightFor(late, now, zurich))
        // Favorit ohne Fenster: alle kommenden Abfahrten.
        assertEquals(2, snapshot.favorites[0].routineDepartures(now, zurich).size)
    }

    @Test
    fun naechsteRoutineUndStoerungen() {
        val evening = at("2026-12-04T18:00:00Z")
        val (routine, start) = snapshot.nextRoutine(evening, zurich)!!
        assertEquals("routine:arbeit", routine.id)
        // Montag 07:30 in Zürich.
        assertEquals(at("2026-12-07T06:30:00Z"), start)
        assertEquals(at("2026-12-04T07:15:00Z"), snapshot.favorites[3].window!!.endOn(now, zurich))
        assertNull(WidgetSnapshot(0, snapshot.favorites.take(3)).nextRoutine(now, zurich))
        assertNull(snapshot.favorites[3].window!!.copy(days = emptySet()).nextStart(now, zurich))
        assertEquals(listOf("Zuhause"), snapshot.disrupted().map { it.title })
        val mild = snapshot.favorites[1].copy(disruptionTitle = "Weiche", disruptionSevere = false)
        val both = snapshot.copy(favorites = listOf(mild) + snapshot.favorites)
        assertEquals(listOf("Zuhause", "Zürich HB"), both.disrupted().map { it.title })
    }
}
