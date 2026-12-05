package ch.oevi.oevi.widget

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.view.View
import android.widget.FrameLayout
import android.widget.TextView
import ch.oevi.oevi.R
import org.junit.Assert.assertEquals
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode
import java.io.File
import java.time.Instant
import java.util.TimeZone

/**
 * Zeichnet das echte Widget-Layout (RemoteViews) ohne Gerät. Mit
 * `WIDGET_SHOTS_DIR=…` landen die Bilder als PNG dort (docs/screenshots).
 */
@RunWith(RobolectricTestRunner::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(sdk = [34], qualifiers = "de-w400dp-h800dp-xxhdpi")
class WidgetRenderTest {
    private val context: Context = RuntimeEnvironment.getApplication()
    private val json = javaClass.getResource("/widget_snapshot.json")!!.readText()
    private val now = Instant.parse("2026-12-04T06:40:00Z").toEpochMilli()

    @Before
    fun zeitzone() {
        TimeZone.setDefault(TimeZone.getTimeZone("Europe/Zurich"))
    }

    private fun draw(name: String, views: android.widget.RemoteViews, widthDp: Int, heightDp: Int): View {
        val density = context.resources.displayMetrics.density
        val w = (widthDp * density).toInt()
        val h = (heightDp * density).toInt()
        val parent = FrameLayout(context)
        val view = views.apply(context, parent)
        parent.addView(view, FrameLayout.LayoutParams(w, h))
        parent.measure(
            View.MeasureSpec.makeMeasureSpec(w, View.MeasureSpec.EXACTLY),
            View.MeasureSpec.makeMeasureSpec(h, View.MeasureSpec.EXACTLY),
        )
        parent.layout(0, 0, w, h)
        System.getenv("WIDGET_SHOTS_DIR")?.let { dir ->
            val bitmap = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
            parent.draw(Canvas(bitmap))
            File(dir).mkdirs()
            File(dir, "$name.png").outputStream().use {
                bitmap.compress(Bitmap.CompressFormat.PNG, 100, it)
            }
        }
        return view
    }

    private fun render(
        name: String,
        snapshot: WidgetSnapshot?,
        stop: String?,
        rows: Int,
        widthDp: Int,
        heightDp: Int,
        at: Long = now,
    ): View {
        val views = WidgetRenderer.render(context, snapshot, stop, rows, at, 1)
        val density = context.resources.displayMetrics.density
        val w = (widthDp * density).toInt()
        val h = (heightDp * density).toInt()
        val parent = FrameLayout(context)
        val view = views.apply(context, parent)
        parent.addView(view, FrameLayout.LayoutParams(w, h))
        parent.measure(
            View.MeasureSpec.makeMeasureSpec(w, View.MeasureSpec.EXACTLY),
            View.MeasureSpec.makeMeasureSpec(h, View.MeasureSpec.EXACTLY),
        )
        parent.layout(0, 0, w, h)
        System.getenv("WIDGET_SHOTS_DIR")?.let { dir ->
            val bitmap = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
            parent.draw(Canvas(bitmap))
            File(dir).mkdirs()
            File(dir, "$name.png").outputStream().use {
                bitmap.compress(Bitmap.CompressFormat.PNG, 100, it)
            }
        }
        return view
    }

    private fun text(view: View, id: Int) = view.findViewById<TextView>(id).text.toString()

    @Test
    fun mittel() {
        val v = render("widget_mittel", WidgetSnapshot.parse(json), "bern", 4, 300, 190)
        assertEquals("🏠 Zuhause", text(v, R.id.title))
        assertEquals(View.VISIBLE, v.findViewById<View>(R.id.disruption).visibility)
        assertEquals(View.VISIBLE, v.findViewById<View>(R.id.row1).visibility)
        assertEquals(View.GONE, v.findViewById<View>(R.id.row2).visibility)
        assertEquals("fällt aus", text(v, R.id.row1_time))
        assertEquals(View.VISIBLE, v.findViewById<View>(R.id.row0_countdown).visibility)
    }

    @Test
    fun klein() {
        val v = render("widget_klein", WidgetSnapshot.parse(json), "hb", 2, 160, 150)
        assertEquals("Zürich HB", text(v, R.id.title))
        assertEquals("S3", text(v, R.id.row0_line))
        // Klein: kein Gleis, keine Störungszeile.
        assertEquals(View.GONE, v.findViewById<View>(R.id.row0_quay).visibility)
    }

    @Test
    fun ohneAbfahrtenUndOhneFavoriten() {
        val empty = render("widget_leer", WidgetSnapshot.parse(json), "leer", 4, 300, 190)
        assertEquals(View.VISIBLE, empty.findViewById<View>(R.id.empty).visibility)
        val none = render("widget_ohne_favoriten", null, null, 4, 300, 190)
        assertEquals("Övi", text(none, R.id.title))
        assertEquals(View.VISIBLE, none.findViewById<View>(R.id.empty).visibility)
    }

    @Test
    fun grossMitVielenAbfahrten() {
        val many = WidgetSnapshot.parse(json)!!.let { s ->
            val bern = s.favorites[0]
            val extra = (1..7).map { i ->
                bern.departures[0].copy(
                    line = listOf("6", "8", "9", "10", "12", "7", "19")[i - 1],
                    destination = listOf(
                        "Fischermätteli", "Brünnen Bhf", "Wankdorf Bahnhof", "Ostermundigen Rüti",
                        "Zentrum Paul Klee", "Bümpliz", "Elfenau",
                    )[i - 1],
                    color = if (i % 2 == 0) 0xFFC9622A.toInt() else 0xFF0E7C86.toInt(),
                    time = bern.departures[0].time + i * 4 * 60_000L,
                    planned = bern.departures[0].time + i * 4 * 60_000L,
                    delay = if (i == 3) 4 else 0,
                    disruption = false,
                    quay = listOf("A", "B", "C", "D", "E", "A", "F")[i - 1],
                )
            }
            s.copy(favorites = listOf(bern.copy(departures = bern.departures + extra, disruptionSevere = false)))
        }
        // Hohes Widget im Hochformat: 8 Abfahrten statt nur 2.
        val v = render("widget_gross", many, "bern", rowsForHeight(330), 320, 330)
        assertEquals(View.VISIBLE, v.findViewById<View>(R.id.row7).visibility)
    }

    @Test
    @Config(qualifiers = "de-w400dp-h800dp-night-xxhdpi")
    fun mittelDunkel() {
        render("widget_mittel_dunkel", WidgetSnapshot.parse(json), "bern", 4, 300, 190)
    }

    @Test
    fun franzoesisch() {
        // Systemsprache deutsch, in Övi Französisch gewählt.
        val fr = WidgetSnapshot.parse(json)!!.copy(language = "fr")
        val v = render("widget_mittel_fr", fr, "bern", 4, 300, 190)
        assertEquals("supprimé", text(v, R.id.row1_time))
    }

    @Test
    @Config(qualifiers = "en-w400dp-h800dp-xxhdpi")
    fun appSpracheStattSystemsprache() {
        // System englisch, App deutsch (Snapshot "lang": "de").
        val v = render("widget_sprache_app", WidgetSnapshot.parse(json), "bern", 4, 300, 190)
        assertEquals("fällt aus", text(v, R.id.row1_time))
        val english = WidgetSnapshot.parse(json)!!.copy(language = null)
        val w = render("widget_sprache_system", english, "bern", 4, 300, 190)
        assertEquals("cancelled", text(w, R.id.row1_time))
    }

    @Test
    fun automatischDieLaufendeRoutine() {
        // Widget ohne feste Wahl, 07:40: Routine „Zur Arbeit“ (nur S-Bahn).
        val v = render("widget_routine", WidgetSnapshot.parse(json), null, 4, 300, 190)
        assertEquals("💼 Zur Arbeit", text(v, R.id.title))
        assertEquals("S3", text(v, R.id.row0_line))
    }

    @Test
    fun pendelnMitAmpel() {
        val v = draw("widget_pendeln", CommuteRenderer.render(context, WidgetSnapshot.parse(json), now, 1), 180, 180)
        assertEquals("💼 Zur Arbeit", text(v, R.id.commute_title))
        assertEquals("Verspätung oder Änderung", text(v, R.id.commute_status))
        assertEquals("S3", text(v, R.id.commute_line))
        assertEquals("Wetzikon", text(v, R.id.commute_destination))
        assertEquals(View.VISIBLE, v.findViewById<View>(R.id.commute_countdown).visibility)
        assertEquals(true, text(v, R.id.commute_subtitle).startsWith("bis 08:15"))
    }

    @Test
    fun pendelnOhneLaufendeRoutine() {
        val evening = Instant.parse("2026-12-04T18:00:00Z").toEpochMilli()
        val v = draw("widget_pendeln_naechste", CommuteRenderer.render(context, WidgetSnapshot.parse(json), evening, 1), 180, 180)
        assertEquals(true, text(v, R.id.commute_empty).startsWith("Nächste Routine: Mo"))
        val none = draw("widget_pendeln_leer", CommuteRenderer.render(context, null, now, 1), 180, 180)
        assertEquals("Lege in Övi eine Pendel-Routine an.", text(none, R.id.commute_empty))
        // Routine ohne passende Abfahrt.
        val empty = WidgetSnapshot.parse(json)!!.let { s ->
            s.copy(favorites = s.favorites.map { if (it.window != null) it.copy(departures = emptyList()) else it })
        }
        val quiet = draw("widget_pendeln_ohne", CommuteRenderer.render(context, empty, now, 1), 180, 180)
        assertEquals("Keine passende Abfahrt", text(quiet, R.id.commute_status))
        assertEquals(View.GONE, quiet.findViewById<View>(R.id.commute_next).visibility)
        // Später als in einer Stunde: Uhrzeit statt Countdown.
        val later = WidgetSnapshot.parse(json)!!.let { s ->
            s.copy(
                favorites = s.favorites.map { f ->
                    if (f.window == null) f else f.copy(
                        window = f.window!!.copy(start = 0, end = 24 * 60),
                        departures = f.departures.map { it.copy(time = it.time + 2 * 3_600_000L, planned = it.planned + 2 * 3_600_000L, delay = 4) },
                    )
                },
            )
        }
        val l = draw("widget_pendeln_spaeter", CommuteRenderer.render(context, later, now, 1), 180, 180)
        assertEquals(View.VISIBLE, l.findViewById<View>(R.id.commute_time).visibility)
        assertEquals("+4′", text(l, R.id.commute_delay))
    }

    @Test
    fun stoerungen() {
        val v = draw("widget_stoerungen", DisruptionsRenderer.render(context, WidgetSnapshot.parse(json), 1), 250, 180)
        assertEquals("Störungen", text(v, R.id.dis_title))
        assertEquals("🏠 Zuhause", text(v, R.id.dis0_name))
        assertEquals("Umzug in der Altstadt", text(v, R.id.dis0_text))
        val mild = WidgetSnapshot.parse(json)!!.let { s ->
            s.copy(favorites = s.favorites.map { it.copy(disruptionSevere = false) })
        }
        draw("widget_stoerungen_mild", DisruptionsRenderer.render(context, mild, 1), 250, 180)
        val calm = WidgetSnapshot.parse(json)!!.let { s ->
            s.copy(favorites = s.favorites.map { it.copy(disruptionTitle = null, disruptionSevere = false) })
        }
        val ok = draw("widget_stoerungen_keine", DisruptionsRenderer.render(context, calm, 1), 250, 180)
        assertEquals(true, text(ok, R.id.dis_empty).startsWith("Alles im Lot"))
    }

    @Test
    @Config(qualifiers = "de-w400dp-h800dp-night-xxhdpi")
    fun pendelnDunkel() {
        draw("widget_pendeln_dunkel", CommuteRenderer.render(context, WidgetSnapshot.parse(json), now, 1), 180, 180)
    }
}
