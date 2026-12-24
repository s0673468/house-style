/* The promises of House.kt. Copy it beside your other tests, change the package and run it with Robolectric. */
package house.style

import android.graphics.Bitmap
import android.provider.Settings
import androidx.activity.ComponentActivity
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.requiredWidth
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.toArgb
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.semantics.getOrNull
import androidx.compose.ui.test.DeviceConfigurationOverride
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.WindowInsets
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.assertIsSelected
import androidx.compose.ui.test.click
import androidx.compose.ui.test.getUnclippedBoundsInRoot
import androidx.compose.ui.test.hasClickAction
import androidx.compose.ui.test.isRoot
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.onRoot
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.text.TextLayoutResult
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.height
import androidx.compose.ui.unit.width
import androidx.core.graphics.Insets
import androidx.core.view.WindowInsetsCompat
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

@RunWith(RobolectricTestRunner::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(sdk = [35], qualifiers = "w390dp-h844dp-xhdpi")
@OptIn(ExperimentalTestApi::class)
class HouseTest {
    @get:Rule val rule = createAndroidComposeRule<ComponentActivity>()
    @After fun reset() { forgetOpening(); RuntimeEnvironment.setFontScale(1f) }

    private val places = listOf("Today", "Sleep", "Log", "Trends")
    private fun show(content: @Composable () -> Unit) = rule.setContent { HouseTheme(content) }
    private fun open(name: String = "Recall", page: @Composable () -> Unit) {
        rule.runOnUiThread { rule.activity.prepareHouseOpening() }
        show { HouseOpening(name, page = page) }
    }
    private fun near(wanted: Dp, real: Dp, what: String) = assertEquals(what, wanted.value, real.value, .6f)
    private fun text(words: String) = rule.onNodeWithText(words, useUnmergedTree = true).getUnclippedBoundsInRoot()
    private fun middle(words: String) = text(words).let { (it.top + it.bottom) / 2 }
    private fun screen() = rule.onAllNodes(isRoot())[0].getUnclippedBoundsInRoot()

    @Composable private fun Page(name: @Composable () -> Unit = { HouseName("Recall", "all well") }, action: (@Composable () -> Unit)? = { HouseMainButton("Show answer") {} },
                                 more: @Composable () -> Unit = { HouseMore("More") {} }) =
        HouseFrame(name, places, 1, {}, action = action) {
            val scroll = rememberScrollState()
            Column(Modifier.fillMaxSize().houseFade(scroll).verticalScroll(scroll).padding(horizontal = House.Layout.pageMargin)) {
                HouseTopRow(end = more)
                HouseBigNumber("88", unit = "of 100")
                HouseSeaLine(listOf(3f, 5f, null, 4f, 6f), "Six today, more than usual", usual = 2f..5f)
                HouseChoice("Walk", true) {}
                HouseRow("Resting heart rate", value = "52", onClick = {})
            }
        }

    @Test fun nameAndButtonStandAtTheFamilysHeight() {
        show { Page() }
        near(22.dp, text("Recall").left, "name from the left")
        near(72.dp, middle("Recall"), "middle of the name from the top")
        val button = rule.onNodeWithText("Show answer").getUnclippedBoundsInRoot()
        near(100.dp, screen().bottom - button.bottom, "button from the bottom")
        near(62.dp, button.height, "button height")
        near(22.dp, button.left, "button from the side")
    }

    @Test fun buttonKeepsItsHeightWithoutABar() {
        var under by mutableStateOf(true)
        show { Column { Box(Modifier.weight(1f)); HouseFoot({ HouseMainButton("Read menu") {} }, under = if (under) ({ HouseUnderAction("From a photo") {} }) else null) } }
        for (with in listOf(true, false)) {
            under = with
            near(100.dp, screen().bottom - rule.onNodeWithText("Read menu").getUnclippedBoundsInRoot().bottom, "button, quiet action: $with")
        }
    }

    @Test fun systemButtonsNeverLieOverTheWords() {
        val insets = WindowInsetsCompat.Builder().setInsets(WindowInsetsCompat.Type.navigationBars(), Insets.of(0, 0, 0, 96))
            .setInsets(WindowInsetsCompat.Type.statusBars(), Insets.of(0, 120, 0, 0)).build()
        show { DeviceConfigurationOverride(DeviceConfigurationOverride.WindowInsets(insets)) { Page() } }
        val word = rule.onNodeWithText("Sleep").getUnclippedBoundsInRoot()
        near(48.dp, screen().bottom - word.bottom, "words above the system buttons")
        near(16.dp, word.top - rule.onNodeWithText("Show answer").getUnclippedBoundsInRoot().bottom, "button above the words")
        near(84.dp, middle("Recall"), "name under a tall status bar")
    }

    @Test @Config(qualifiers = "w360dp-h740dp-xhdpi") fun everythingFitsAtTwiceTheTextSize() {
        RuntimeEnvironment.setFontScale(2f)
        show { Page(action = { HouseSplitStrip(listOf("Again", "Hard", "Good", "Easy").map { HouseSplitPart(it, "in 2 days") {} }, main = 2) }) }
        assertTouchable()
        assertWordsWhole()
        assertEquals("two words to a row", rule.onNodeWithText("Today").getUnclippedBoundsInRoot().left, rule.onNodeWithText("Log").getUnclippedBoundsInRoot().left)
        assertEquals("two parts to a row", rule.onNodeWithText("Again", true).getUnclippedBoundsInRoot().left, rule.onNodeWithText("Good", true).getUnclippedBoundsInRoot().left)
    }

    @Test fun everythingCanBeTouched() { show { Page(name = { HouseName("Track", "working", dot = HouseDot.Working, says = "Reading last night.") }) }; assertTouchable(); assertWordsWhole() }

    @Test fun theDotSaysWhatItMeans() {
        var fixed = false
        show { HouseName("Pause", "needs you", dot = HouseDot.NeedsYou, says = "Pause may not look at the screen.", fix = "Allow it", onFix = { fixed = true }) }
        rule.onNodeWithText("Pause").assert(SemanticsMatcher.expectValue(SemanticsProperties.StateDescription, "needs you. Pause may not look at the screen."))
            .assert(SemanticsMatcher.expectValue(SemanticsProperties.LiveRegion, LiveRegionMode.Polite)).assert(SemanticsMatcher.keyIsDefined(SemanticsProperties.Heading)).performClick()
        rule.onNodeWithText("Pause may not look at the screen.").assertExists()
        rule.onNodeWithText("Allow it").performClick()
        rule.waitForIdle()
        assertTrue(fixed)
        rule.onNodeWithText("Allow it").assertDoesNotExist()
    }

    @Test fun wordsAndChoicesSayWhatTheyAre() {
        var place by mutableIntStateOf(0)
        show { Column { HouseWordsBar(places, place) { place = it }; HouseChoice("Low", true, single = true) {}; HouseChoice("Walk", true) {} } }
        rule.onNodeWithText("Log").performClick()
        rule.onNodeWithText("Log").assertIsSelected().assert(SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.Tab))
        rule.onNodeWithText("Low").assertIsSelected().assert(SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.RadioButton))
        rule.onNodeWithText("Walk").assert(SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.Checkbox))
        assertTrue("sand over the current place", picture().has(House.sand))
        place = -1
        rule.waitForIdle()
        assertFalse("no sand where no place is current", picture().has(House.sand))
    }

    @Test @Config(qualifiers = "w840dp-h780dp-xhdpi") fun aMenuOpensUnderItsDotsOnAWideWindow() {
        var chosen = ""
        show { Page(name = { HouseName("Track", "needs you", dot = HouseDot.NeedsYou, says = "Garmin is asking you to sign in.") }) { HouseMenu("More") { close -> HouseRow("Settings") { close(); chosen = "Settings" } } } }
        val dots = rule.onNodeWithContentDescription("More").getUnclippedBoundsInRoot()
        rule.onNodeWithContentDescription("More").performClick()
        val row = rule.onNodeWithText("Settings").getUnclippedBoundsInRoot()
        near(House.Layout.menuWidth - House.Layout.pageMargin * 2, row.width, "menu width")
        near(dots.bottom + House.Space.objectPadding, row.top, "menu right under the dots")
        near(dots.right - House.Layout.pageMargin, row.right, "menu in line with the dots")
        rule.onNodeWithText("Settings").performClick()
        rule.waitForIdle()
        assertEquals("Settings", chosen)
        rule.onNodeWithText("Settings").assertDoesNotExist()
        val name = text("Track")
        rule.onNodeWithText("Track").performClick()
        val sentence = rule.onNodeWithText("Garmin is asking you to sign in.").getUnclippedBoundsInRoot()
        assertTrue("the sentence opens under the name", sentence.left < 60.dp && sentence.top > name.bottom && sentence.top < name.bottom + 50.dp)
    }

    @Test @Config(qualifiers = "w1040dp-h780dp-xhdpi") fun theActionStandsUnderThePageItActsOn() {
        var fits = false
        show { fits = houseTwoPagesFit(); HouseTwoPages({ Text("Question", Modifier.fillMaxWidth()) }, { Text("Answer", Modifier.fillMaxWidth()) }) { HouseMainButton("Show answer") {} } }
        assertTrue(fits)
        val page = rule.onNodeWithText("Answer").getUnclippedBoundsInRoot(); val button = rule.onNodeWithText("Show answer").getUnclippedBoundsInRoot()
        near(page.left + 22.dp, button.left, "button in line with its page")
        near(page.right - 22.dp, button.right, "button in line with its page")
        near(100.dp, screen().bottom - button.bottom, "button from the bottom")
    }

    @Test @Config(qualifiers = "w790dp-h884dp-xhdpi") fun unfoldedItIsOnePageWithTheWordsAlongTheBottom() = unfolded()
    @Test @Config(qualifiers = "w884dp-h790dp-xhdpi") fun turnedItIsOnePageWithTheWordsAlongTheBottom() = unfolded()
    private fun unfolded() {
        var fits = true
        show { fits = houseTwoPagesFit(); HouseFrame({ HouseName("Recall", "all well") }, places, 0, {}, action = { HouseMainButton("Show answer") {} }) {
            Column { HouseTopRow(Modifier.padding(horizontal = House.Layout.pageMargin)); Text("Question", Modifier.houseMeasure(), style = houseReading(House.readingTitle)) }
        } }
        assertFalse("one page", fits)
        near(22.dp, text("Recall").left, "name from the left")
        val button = rule.onNodeWithText("Show answer").getUnclippedBoundsInRoot()
        near(House.MainButton.maxWidth, button.width, "button width")
        near(100.dp, screen().bottom - button.bottom, "button from the bottom")
        val first = rule.onNodeWithText("Today").getUnclippedBoundsInRoot(); val last = rule.onNodeWithText("Trends").getUnclippedBoundsInRoot()
        assertEquals("words in one row", first.top, last.top)
        near(button.left, first.left, "words under the button"); near(button.right, last.right, "words under the button")
        near((screen().right - House.Layout.measure) / 2, text("Question").left, "one measure in the middle")
    }

    @Test @Config(qualifiers = "w960dp-h411dp-xhdpi") fun lyingDownThePhoneHasTheWordsAtTheSide() {
        show { Page(action = null) }
        assertEquals("words one under the other", rule.onNodeWithText("Today").getUnclippedBoundsInRoot().left, rule.onNodeWithText("Sleep").getUnclippedBoundsInRoot().left)
    }

    @Test @Config(qualifiers = "w1100dp-h800dp-xhdpi") fun aWiderWindowKeepsThePageAndMovesTheWords() {
        var width by mutableStateOf(390.dp)
        show { Box(Modifier.requiredWidth(width)) { HouseFrame({ HouseName("Recall", "all well") }, places, 0, {}) {
            var count by rememberSaveable { mutableIntStateOf(0) }
            Column { HouseTopRow(); HouseUnderAction("Seen $count") { count++ } }
        } } }
        rule.onNodeWithText("Seen 0").performClick()
        width = 1040.dp
        rule.onNodeWithText("Seen 1").assertExists()
        val today = rule.onNodeWithText("Today").getUnclippedBoundsInRoot()
        assertEquals("words one under the other", today.left, rule.onNodeWithText("Sleep").getUnclippedBoundsInRoot().left)
        near(72.dp, middle("Recall"), "middle of the name from the top")
        near(22.dp, text("Recall").left - today.left, "name in line with the words")
    }

    @Test fun theBigNumberTakesNoMoreRoomThanItsLine() {
        show { Column { HouseBigNumber("88", unit = "of 100"); Text("A good day") } }
        near(100.dp, text("A good day").top, "the line under the number")
        assertTrue("it hangs a little into the margin", text("88").left < 0.dp)
    }

    @Test fun onlyAPresentLastValueGlows() {
        var last by mutableStateOf<Float?>(4f)
        show { Box(Modifier.fillMaxSize().background(House.ground)) { HouseSeaLine(listOf(1f, 3f, 2f, last), "Steady") } }
        fun glows(): Boolean { rule.waitForIdle(); return picture().has(House.seaLight) }
        assertTrue(glows())
        last = null
        assertFalse(glows())
    }

    @Test fun theOpeningLandsExactlyOnTheName() {
        rule.mainClock.autoAdvance = false
        open { Page() }
        rule.mainClock.advanceTimeByFrame()
        val launch = picture()
        rule.mainClock.advanceTimeBy(1500)
        assertTrue("the letter waits for the launch screen", launch.sameAs(picture()))
        rule.mainClock.advanceTimeBy(700) // But not for ever, and here nothing says that it left.
        val during = name()
        rule.mainClock.advanceTimeBy(1000)
        val after = name()
        assertTrue("the letter is still on its way", different(during, after) > 200)
        forgetOpening()
        // The last picture of the opening against the page without it.
        rule.mainClock.autoAdvance = true
        assertEquals(0, different(after, name()))
    }

    @Test fun theOpeningStartsAsTheIcon() = startsAsTheIcon()
    @Test @Config(qualifiers = "w411dp-h914dp-420dpi") fun theOpeningStartsAsTheIconOnAnotherScreen() = startsAsTheIcon()
    @Test @Config(qualifiers = "w360dp-h740dp-xxxhdpi") fun theOpeningStartsAsTheIconWithLargeText() { RuntimeEnvironment.setFontScale(2f); startsAsTheIcon() }

    /** The P of icons/P in Android's launch screen, which draws the 108 of an icon at 288 dp, in the middle. */
    private fun startsAsTheIcon() {
        rule.mainClock.autoAdvance = false
        open("Pause") { }
        rule.mainClock.advanceTimeBy(100)
        val picture = picture()
        fun box(ink: Color, what: String, vararg wanted: Float) {
            val at = (0 until picture.height).flatMap { y -> (0 until picture.width).filter { picture.getPixel(it, y) == ink.toArgb() }.map { it to y } }
            val real = listOf(at.minOf { it.first } - picture.width / 2f, at.minOf { it.second } - picture.height / 2f, at.maxOf { it.first } + 1 - picture.width / 2f, at.maxOf { it.second } + 1 - picture.height / 2f)
            wanted.toList().zip(real).forEach { (icon, ours) -> assertEquals("$what $real", (icon - 54) * 288 / 108, ours / rule.density.density, .75f) }
        }
        box(House.text, "letter", 37.885f, 37.362f, 62.17f, 71.362f)
        box(House.sand, "dot", 65.862f, 64.611f, 73.196f, 71.605f)
    }

    @Test fun withoutPreparingThereIsNoOpening() {
        rule.mainClock.autoAdvance = false
        show { HouseOpening("Recall") { Page() } }
        rule.mainClock.advanceTimeByFrame()
        val first = name()
        rule.mainClock.advanceTimeBy(3000)
        assertEquals(0, different(first, name()))
    }

    @Test fun aTouchGoesThroughTheOpeningAndEndsIt() {
        var touched = 0
        rule.mainClock.autoAdvance = false
        open { Page(action = { HouseMainButton("Show answer") { touched++ } }) }
        rule.mainClock.advanceTimeBy(2100)
        rule.onNodeWithText("Show answer").performTouchInput { click() }
        rule.mainClock.advanceTimeByFrame(); rule.mainClock.advanceTimeByFrame()
        assertEquals(1, touched)
        val now = name()
        rule.mainClock.advanceTimeBy(1000)
        assertEquals("nothing moves after the touch", 0, different(now, name()))
    }

    @Test fun theOpeningPlaysOnceAndNotWithoutAnimations() {
        Settings.Global.putFloat(rule.activity.contentResolver, Settings.Global.ANIMATOR_DURATION_SCALE, 0f)
        rule.mainClock.autoAdvance = false
        open { Page() }
        rule.mainClock.advanceTimeByFrame()
        val first = name()
        rule.mainClock.advanceTimeBy(1000)
        assertEquals(0, different(first, name()))
    }

    private fun assertTouchable() = rule.onAllNodes(hasClickAction()).fetchSemanticsNodes().forEach { node ->
        val size = with(rule.density) { node.size.width.toDp() to node.size.height.toDp() }
        assertTrue("${node.config.getOrNull(SemanticsProperties.Text) ?: node.config.getOrNull(SemanticsProperties.ContentDescription)} is $size", size.first >= 47.5.dp && size.second >= 47.5.dp)
    }

    /** No word is cut off, broken in the middle, or outside the screen. */
    private fun assertWordsWhole() {
        val width = rule.onRoot().fetchSemanticsNode().size.width
        rule.onAllNodes(SemanticsMatcher.keyIsDefined(SemanticsProperties.Text), useUnmergedTree = true).fetchSemanticsNodes().forEach { node ->
            val found = mutableListOf<TextLayoutResult>()
            node.config.getOrNull(SemanticsActions.GetTextLayoutResult)?.action?.invoke(found)
            val layout = found.single()
            val words = layout.layoutInput.text.text
            assertFalse("$words is cut off", layout.didOverflowHeight || (0 until layout.lineCount).any { layout.getLineRight(it) - layout.getLineLeft(it) > node.size.width + 1 })
            for (line in 1 until layout.lineCount) assertTrue("$words is broken in a word", words[layout.getLineStart(line) - 1].isWhitespace())
            assertTrue("$words leaves the screen", node.positionInRoot.x >= -12 && node.positionInRoot.x + node.size.width <= width + 1)
        }
    }

    private fun picture(): Bitmap = rule.runOnUiThread {
        val page = rule.activity.window.decorView
        Bitmap.createBitmap(page.width, page.height, Bitmap.Config.ARGB_8888).also { page.draw(android.graphics.Canvas(it)) }
    }
    private fun name(): Bitmap = Bitmap.createBitmap(picture(), 0, 90, 300, 110)
    private fun different(a: Bitmap, b: Bitmap) = (0 until a.width).sumOf { x -> (0 until a.height).count { y -> far(a.getPixel(x, y), b.getPixel(x, y)) > 24 } }
    private fun Bitmap.has(color: Color): Boolean {
        val wanted = android.graphics.Color.rgb((color.red * 255).toInt(), (color.green * 255).toInt(), (color.blue * 255).toInt())
        return (0 until width).any { x -> (0 until height).any { y -> far(getPixel(x, y), wanted) < 12 } }
    }
    private fun far(a: Int, b: Int) = maxOf(kotlin.math.abs(android.graphics.Color.red(a) - android.graphics.Color.red(b)),
        kotlin.math.abs(android.graphics.Color.green(a) - android.graphics.Color.green(b)), kotlin.math.abs(android.graphics.Color.blue(a) - android.graphics.Color.blue(b)))
}
