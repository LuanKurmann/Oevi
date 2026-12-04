package ch.oevi.oevi.widget

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.time.Instant

/**
 * Liest dieselbe Beispiel-Datei, die der Dart-Test aus der App erzeugt
 * (`test/features/home_widgets/widget_snapshot_test.dart`): So bleibt das
 * Format zwischen App und Widget kompatibel.
 */
class WidgetSnapshotTest {
    private val json = javaClass.getResource("/widget_snapshot.json")!!.readText()
    private val snapshot = WidgetSnapshot.parse(json)!!
    private val now = Instant.parse("2026-12-04T06:40:00Z").toEpochMilli()

    @Test
    fun liestAlleFelder() {
        assertEquals("de", snapshot.language)
        assertEquals(now, snapshot.generatedAt)
        assertEquals(listOf("Zuhause", "Zürich HB", "Ohne Tafel"), snapshot.favorites.map { it.title })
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
        assertEquals("hb", snapshot.favorite("hb")?.id)
        assertEquals("bern", snapshot.favorite("gibts-nicht")?.id)
        assertEquals("bern", snapshot.favorite(null)?.id)
        assertNull(WidgetSnapshot(0, emptyList()).favorite("x"))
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
        assertEquals(6, rowsForHeight(300))
    }

    @Test
    fun neuZeichnenNachDerNaechstenAbfahrt() {
        val next = nextRedraw(snapshot.favorites, now)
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
}
