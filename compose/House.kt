/*
 * The house style, version 2, for Jetpack Compose. https://github.com/s0673468/house-style
 *
 * Copy this file and HouseTest.kt into your app, change the package, and import your own R. Put these four fonts from
 * flutter/fonts into res/font, and their OFL texts where your app keeps its licences:
 *   DMSans.ttf as dm_sans.ttf, STIXTwoText-Regular.ttf as stix_two_text.ttf, STIXTwoText-SemiBold.ttf as
 *   stix_two_text_semibold.ttf, STIXTwoText-Italic.ttf as stix_two_text_italic.ttf.
 *
 * It needs activity-compose 1.10 and Compose BOM 2026.03.00 or newer, with foundation, animation and material3. It holds
 * no words of its own: what a screen reader says comes in from the app, in the app's language. With animations turned
 * off in Android, Compose ends every movement here at once, and the opening does not play.
 */
@file:OptIn(ExperimentalTextApi::class, ExperimentalMaterial3Api::class)

package house.style

import android.app.Activity
import android.os.Build
import android.provider.Settings
import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.EaseInOut
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.ScrollableState
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.indication
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.IntrinsicSize
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.WindowInsetsSides
import androidx.compose.foundation.layout.asPaddingValues
import androidx.compose.foundation.layout.displayCutout
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.only
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.sizeIn
import androidx.compose.foundation.layout.statusBars
import androidx.compose.foundation.layout.union
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.layout.wrapContentHeight
import androidx.compose.foundation.layout.wrapContentWidth
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.selection.selectableGroup
import androidx.compose.foundation.selection.toggleable
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.LocalContentColor
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.material3.Typography
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.material3.ripple
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.SideEffect
import androidx.compose.runtime.compositionLocalOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.movableContentOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.runtime.withFrameNanos
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.clipRect
import androidx.compose.ui.graphics.drawscope.scale
import androidx.compose.ui.graphics.drawscope.translate
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.PointerEventPass
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.LayoutCoordinates
import androidx.compose.ui.layout.boundsInWindow
import androidx.compose.ui.layout.layout
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.platform.LocalWindowInfo
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.text.ExperimentalTextApi
import androidx.compose.ui.text.TextMeasurer
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.drawText
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontStyle
import androidx.compose.ui.text.font.FontVariation
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.rememberTextMeasurer
import androidx.compose.ui.text.style.LineHeightStyle
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextMotion
import androidx.compose.ui.unit.Constraints
import androidx.compose.ui.unit.Density
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.em
import androidx.compose.ui.unit.sp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.compose.ui.window.DialogWindowProvider
import kotlin.math.max
import kotlin.math.min
import kotlin.math.pow
import kotlin.math.roundToInt
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.withTimeoutOrNull

// <house values>
// Generated by tool/generate.dart from tokens.json. Change a value there, not here.
internal object House {
    val ground = Color(0xFF131517)
    val lift = Color(0xFF1C1F21)
    val lift2 = Color(0xFF262A2C)
    val line = Color(0xFF2C3033)
    val text = Color(0xFFEEEDE8)
    val soft = Color(0xFFB7BDC0)
    val quiet = Color(0xFF8F979B)
    val sand = Color(0xFFD9C590)
    val sandWash = Color(0xFF2E2C26)
    val sandLine = Color(0xFF8F8260)
    val onSand = Color(0xFF17181A)
    val sea = Color(0xFF9CCBDD)
    val seaLight = Color(0xFFDDF1F8)
    val seaWash = Color(0xFF1B2A31)
    val good = Color(0xFFA7BFB0)
    val care = Color(0xFFDDA88F)
    val controlOutline = Color(0xFF72787C)
    val scrim = Color(0xFF000000).copy(alpha = 0.7f)

    /** The app's name, and the title beside a back arrow. */
    val name = sans(21, 26, 600, -0.01f, text, 21f)
    /** The one big number that leads a screen. */
    val displayLarge = sans(96, 100, 300, -0.045f, text, 40f)
    /** A big number above a chart. */
    val display = sans(58, 62, 300, -0.03f, text, 40f)
    /** Section heading. */
    val section = sans(18, 24, 600, 0f, text, 18f)
    /** The one sentence under the big number. */
    val lead = sans(17, 24, 400, 0f, text, 17f)
    /** Running text and row titles. */
    val body = sans(16, 24, 400, 0f, text, 16f)
    /** Words you tap: choices, small buttons, sand links. */
    val label = sans(16, 24, 500, 0f, text, 16f)
    /** The main button. */
    val button = sans(17, 22, 600, 0f, text, 17f)
    /** The places along the bottom or down the side. */
    val word = sans(15, 20, 500, 0f, quiet, 15f)
    /** Small measured numbers, as in a stat strip. */
    val numeral = sans(18, 24, 400, 0f, sea, 18f)
    /** The second line and the value at the end of a row. */
    val supporting = sans(15, 20, 400, 0f, soft, 15f)
    /** Units, axis labels, small labels; nothing is smaller. */
    val caption = sans(13, 18, 400, 0f, quiet, 13f)
    /** A study question or the opening of a story. */
    val readingTitle = serif(27, 37, 400, text)
    /** The answer, or a heading inside reading text. */
    val readingStrong = serif(21, 29, 600, text)
    /** Long reading text. */
    val reading = serif(18, 28, 400, text)

    val ease = CubicBezierEasing(0.16f, 1f, 0.3f, 1f)

    object Layout {
        val pageMargin = 22.dp
        val pageMarginWide = 32.dp
        val wideFrom = 1000.dp
        val sideFrom = 1000.dp
        val nameRowTop = 48.dp
        val twoPagesFrom = 1000.dp
        val roomFrom = 600.dp
        val lowUnder = 500.dp
        val measure = 640.dp
        val readingGrowth = 1.2f
        val menuWidth = 352.dp
        val rowMinHeight = 48.dp
        val touchTarget = 48.dp
    }

    object Space {
        val grid = 4.dp
        val relatedLines = 8.dp
        val titleToContent = 16.dp
        val betweenSections = 32.dp
        val betweenTiles = 8.dp
        val objectPadding = 20.dp
    }

    object Radius {
        val `object` = 22.dp
        val sheet = 22.dp
        val button = 22.dp
        val word = 14.dp
        val full = 9999.dp
    }

    object Stroke {
        val rule = 1.dp
        val outline = 1.dp
        val selectedOutline = 1.5.dp
        val focus = 2.dp
        val focusOffset = 2.dp
    }

    object Dot {
        val size = 6.dp
        val gap = 2.5.dp
        val ringRadius = 7.2.dp
        val ringOpacity = 0.16f
        val glowRadius = 7.8.dp
        val glowBlur = 13.2.dp
        val glowOpacity = 0.28f
    }

    object Bar {
        val height = 84.dp
        val wordHeight = 56.dp
        val gestureArea = 28.dp
        val lineInset = 22.dp
        val maxWidth = 560.dp
        val markLength = 28.dp
        val markThickness = 2.dp
    }

    object Rail {
        val width = 112.dp
        val wordHeight = 48.dp
    }

    object MainButton {
        val height = 62.dp
        val radius = House.Radius.button
        val side = 22.dp
        val fromBottom = 100.dp
        val gap = 16.dp
        val maxWidth = 560.dp
        val underFromBottom = 36.dp
    }

    object Split {
        val mainFlex = 1.7f
    }

    object Chart {
        val gridlinesMax = 4
        val lineWidth = 2.5.dp
        val lineStartOpacity = 0.25f
        val bandRadius = 8.dp
        val nowRadius = 5.dp
        val glowRadius = 20.dp
        val glowOpacity = 0.55f
    }

    object Opening {
        val letterScale = 4.4f
        val launchScale = 6.168f
        val dotSize = 3.1.dp
        val dotGap = 1.13.dp
        val rise = 10.dp
        /** Where the dot lies on each launcher icon, from its middle, in heights of the letter. */
        val launchDots = mapOf('P' to Offset(0.4567f, 0.4149f), 'R' to Offset(0.4632f, 0.4003f), 'T' to Offset(0.4515f, 0.4198f))
    }

    object Motion {
        val fast = 120
        val base = 220
        val slow = 320
        val opening = 460
        val draw = 640
        val breath = 2400
    }
}
// </house values>

private fun sans(size: Int, line: Int, weight: Int, tracking: Float, color: Color, optical: Float) = TextStyle(
    color = color, fontSize = size.sp, lineHeight = line.sp, letterSpacing = tracking.em, fontWeight = FontWeight(weight),
    fontFamily = FontFamily(Font(R.font.dm_sans, FontWeight(weight),
        variationSettings = FontVariation.Settings(FontVariation.weight(weight), FontVariation.Setting("opsz", optical)))),
    lineHeightStyle = evenLines)

private fun serif(size: Int, line: Int, weight: Int, color: Color) = TextStyle(
    color = color, fontSize = size.sp, lineHeight = line.sp, fontWeight = FontWeight(weight), fontFamily = readingFace,
    lineHeightStyle = evenLines)

private val readingFace by lazy {
    FontFamily(Font(R.font.stix_two_text), Font(R.font.stix_two_text_semibold, FontWeight.SemiBold),
        Font(R.font.stix_two_text_italic, style = FontStyle.Italic))
}
private val evenLines = LineHeightStyle(LineHeightStyle.Alignment.Center, LineHeightStyle.Trim.None)

/** Wrap the app in this once. Material parts that the app still uses get the family's colours. */
@Composable
internal fun HouseTheme(content: @Composable () -> Unit) = MaterialTheme(
    colorScheme = darkColorScheme(
        primary = House.sand, onPrimary = House.onSand, primaryContainer = House.sandWash, onPrimaryContainer = House.text,
        secondary = House.sand, onSecondary = House.onSand, secondaryContainer = House.sandWash, onSecondaryContainer = House.text,
        tertiary = House.sea, onTertiary = House.ground, error = House.care, onError = House.ground,
        background = House.ground, onBackground = House.text, surface = House.ground, onSurface = House.text,
        surfaceVariant = House.lift, onSurfaceVariant = House.soft, surfaceTint = Color.Transparent,
        surfaceContainerLowest = House.ground, surfaceContainerLow = House.lift, surfaceContainer = House.lift,
        surfaceContainerHigh = House.lift, surfaceContainerHighest = House.lift2,
        outline = House.controlOutline, outlineVariant = House.line, scrim = Color.Black),
    typography = Typography(
        titleLarge = House.name, titleMedium = House.section, titleSmall = House.label, bodyLarge = House.body,
        bodyMedium = House.body, bodySmall = House.supporting, labelLarge = House.label, labelMedium = House.supporting,
        labelSmall = House.caption),
) { CompositionLocalProvider(LocalContentColor provides House.text, content = content) }

// The name and its dot

/** The dot after the name is the only status light: all well, working, or needs you. */
internal enum class HouseDot(val color: Color) { Still(House.sand), Working(House.sand), NeedsYou(House.care) }

/**
 * The app's name with its dot, first on every first screen.
 *
 * [state] says the dot in words for a screen reader, such as "all well". [says] is one plain sentence about it, which a
 * tap on the name shows; give it whenever the dot is [HouseDot.NeedsYou]. [fix] is a button for when one tap settles it.
 * [ink] is for a name that stands on a picture.
 */
@Composable
internal fun HouseName(name: String, state: String, modifier: Modifier = Modifier, dot: HouseDot = HouseDot.Still,
                       says: String? = null, fix: String? = null, onFix: () -> Unit = {}, ink: Color = House.text) {
    var open by rememberSaveable { mutableStateOf(false) }
    val opening = LocalOpening.current
    val spot = remember { NameSpot() }
    DisposableEffect(opening, spot) {
        opening?.names?.add(spot)
        onDispose { opening?.names?.remove(spot) }
    }
    val touch = remember { MutableInteractionSource() }
    val tap = if (says == null) Modifier else Modifier.clickable(touch, null, role = Role.Button) { open = true }
    Box(modifier) {
        // The touch shows in a layer of its own, because its round corners would cut the working glow.
        Box(Modifier.matchParentSize().clip(RoundedCornerShape(House.Radius.word)).indication(touch, ripple()))
        Row(tap.heightIn(min = House.Layout.touchTarget).semantics(mergeDescendants = true) {
            heading()
            stateDescription = if (says == null) state else "$state. $says"
            if (dot == HouseDot.NeedsYou) liveRegion = LiveRegionMode.Polite
        }.drawWithContent { if (opening?.landing !== spot) drawContent() }, verticalAlignment = Alignment.CenterVertically) {
            Row {
                Text(name, Modifier.weight(1f, fill = false).alignByBaseline().onGloballyPositioned { spot.at = it }, color = ink, style = nameInMotion)
                Dot(dot, Modifier.alignBy { it.measuredHeight })
            }
        }
        if (open && says != null) HouseSheet(onDismiss = { open = false }, underButton = true) { close ->
            Text(says, style = House.lead)
            if (fix != null) {
                Spacer(Modifier.height(House.Space.betweenSections))
                HouseMainButton(fix) { close(); onFix() }
            }
        }
    }
}

@Composable
private fun Dot(dot: HouseDot, modifier: Modifier) {
    val unit = with(LocalDensity.current) { House.name.fontSize.toDp() / House.name.fontSize.value }
    val color by animateColorAsState(dot.color, tween(House.Motion.base), label = "dot")
    val breath = if (dot != HouseDot.Working) null else rememberInfiniteTransition(label = "breath")
        .animateFloat(.3f, 1f, infiniteRepeatable(tween(House.Motion.breath / 2, easing = EaseInOut), RepeatMode.Reverse), label = "breath")
    Canvas(modifier.padding(start = unit * House.Dot.gap.value).size(unit * House.Dot.size.value)) {
        breath?.let {
            val glow = House.Dot.glowRadius.value * unit.toPx() + House.Dot.glowBlur.value * unit.toPx()
            val light = House.Dot.glowOpacity * it.value
            // A blurred disc, drawn as the gradient it comes down to.
            drawCircle(Brush.radialGradient(0f to color.copy(alpha = light * .5f), .37f to color.copy(alpha = light * .33f),
                .7f to color.copy(alpha = light * .09f), 1f to color.copy(alpha = 0f), radius = glow), glow)
            drawCircle(color.copy(alpha = House.Dot.ringOpacity * it.value), House.Dot.ringRadius.value * unit.toPx())
        }
        drawCircle(color)
    }
}

/** The free space above the row with the name or a page's title, so it stands at one height in every app. */
@Composable
internal fun houseTopSpace(): Dp = maxOf(House.Layout.nameRowTop,
    WindowInsets.statusBars.union(WindowInsets.displayCutout).asPaddingValues().calculateTopPadding())

/** The first row of a first page. Inside a [HouseFrame] leave [name] out: the frame places it. Its page runs to the top
 *  edge of the screen, without statusBarsPadding. [end] is at most one quiet control, usually [HouseMore]. */
@Composable
internal fun HouseTopRow(modifier: Modifier = Modifier, name: (@Composable () -> Unit)? = LocalFrameName.current, end: @Composable () -> Unit = {}) {
    Row(modifier.fillMaxWidth().padding(top = houseTopSpace()).heightIn(min = House.Layout.touchTarget), verticalAlignment = Alignment.CenterVertically) {
        Box(Modifier.weight(1f)) { name?.invoke() }
        end()
    }
}

/** The first row of a page that lies over another one: a back arrow and the page's title, no dot. */
@Composable
internal fun HousePushedRow(title: String, back: String, modifier: Modifier = Modifier, onBack: () -> Unit) {
    val flip = LocalLayoutDirection.current == LayoutDirection.Rtl
    Row(modifier.fillMaxWidth().padding(top = houseTopSpace()), verticalAlignment = Alignment.CenterVertically) {
        Box(Modifier.size(House.Layout.touchTarget).clip(RoundedCornerShape(House.Radius.word)).clickable(role = Role.Button, onClick = onBack)
            .semantics { contentDescription = back }, contentAlignment = Alignment.CenterStart) {
            Canvas(Modifier.size(24.dp).graphicsLayer { if (flip) scaleX = -1f }) {
                val arrow = Path().apply {
                    moveTo(20.dp.toPx(), 12.dp.toPx()); lineTo(4.dp.toPx(), 12.dp.toPx())
                    moveTo(11.dp.toPx(), 5.dp.toPx()); lineTo(4.dp.toPx(), 12.dp.toPx()); lineTo(11.dp.toPx(), 19.dp.toPx())
                }
                drawPath(arrow, House.soft, style = Stroke(2.dp.toPx(), cap = StrokeCap.Round, join = StrokeJoin.Round))
            }
        }
        Text(title, Modifier.weight(1f).semantics { heading() }, style = House.name)
    }
}

/** The three quiet dots at the top right. */
@Composable
internal fun HouseMore(says: String, modifier: Modifier = Modifier, onClick: () -> Unit) {
    Box(modifier.size(House.Layout.touchTarget).clip(RoundedCornerShape(House.Radius.word)).clickable(role = Role.Button, onClick = onClick)
        .semantics { contentDescription = says }, contentAlignment = Alignment.CenterEnd) {
        Canvas(Modifier.size(17.dp, 3.dp)) {
            for (i in 0..2) drawCircle(House.soft, size.height / 2, Offset(size.height / 2 + i * (size.width - size.height) / 2, size.height / 2))
        }
    }
}

/** The three quiet dots with what is behind them: a sheet at the foot of a phone, and right under the dots on a wide
 *  window. [content] is usually a few [HouseRow]s that call close and then do their thing. */
@Composable
internal fun HouseMenu(says: String, modifier: Modifier = Modifier, content: @Composable ColumnScope.(close: () -> Unit) -> Unit) {
    var open by rememberSaveable { mutableStateOf(false) }
    Box(modifier) {
        HouseMore(says) { open = true }
        if (open) HouseSheet(onDismiss = { open = false }, underButton = true, content = content)
    }
}

// The words

/**
 * The places of the app as plain words. The line above them turns sand over the current one, and that piece slides when
 * you move. When a word no longer fits, as four words at 200% text on a small phone, they take two rows. On a page that
 * is none of the places, give -1: the sand goes out.
 */
@Composable
internal fun HouseWordsBar(places: List<String>, current: Int, modifier: Modifier = Modifier, onPlace: (Int) -> Unit) {
    val measurer = rememberTextMeasurer()
    val below = WindowInsets.navigationBars.asPaddingValues().calculateBottomPadding()
    BoxWithConstraints(modifier.fillMaxWidth().background(House.ground).padding(horizontal = House.Bar.lineInset)
        .padding(bottom = maxOf(House.Bar.gestureArea, below)).wrapContentWidth().widthIn(max = House.Bar.maxWidth)) {
        val widest = with(LocalDensity.current) { places.maxOf { measurer.width(it, House.word) }.toDp() } + House.Space.relatedLines
        val columns = (1..places.size).map { (places.size + it - 1) / it }.firstOrNull { widest <= maxWidth / it } ?: 1
        val cell = maxWidth / columns
        val height = maxOf(House.Bar.wordHeight, lineHeight(House.word) + House.Space.grid * 2)
        val at = max(current, 0)
        val x by animateDpAsState(cell * (at % columns) + (cell - House.Bar.markLength) / 2, tween(House.Motion.base, easing = House.ease), label = "x")
        val y by animateDpAsState(height * (at / columns), tween(House.Motion.base, easing = House.ease), label = "y")
        Column(Modifier.selectableGroup()) {
            places.indices.chunked(columns).forEach { row ->
                Row(Modifier.fillMaxWidth().line(top = true)) {
                    row.forEach { i -> Word(places[i], i == current, Modifier.width(cell).height(height), Alignment.Center) { onPlace(i) } }
                }
            }
        }
        Box(Modifier.offset(x, y).size(House.Bar.markLength, House.Bar.markThickness)
            .background(mark(current), RoundedCornerShape(bottomStart = House.Bar.markThickness, bottomEnd = House.Bar.markThickness)))
    }
}

/** The same words down the left side of a wide window, with the name at its own spot above them. */
@Composable
internal fun HouseWordsSide(places: List<String>, current: Int, name: @Composable () -> Unit, modifier: Modifier = Modifier, onPlace: (Int) -> Unit) {
    val height = maxOf(House.Rail.wordHeight, lineHeight(House.word) + House.Space.grid * 2)
    val y by animateDpAsState(height * max(current, 0) + (height - House.Bar.markLength) / 2, tween(House.Motion.base, easing = House.ease), label = "y")
    Box(modifier.width(IntrinsicSize.Max).widthIn(min = House.Rail.width).fillMaxHeight().background(House.ground)) {
        Box(Modifier.align(Alignment.CenterEnd).padding(vertical = House.Bar.lineInset).width(House.Stroke.rule).fillMaxHeight().background(House.line))
        Column {
            Box(Modifier.padding(top = houseTopSpace()).padding(horizontal = House.Layout.pageMargin)) { name() }
            Spacer(Modifier.height(House.Space.titleToContent))
            Box(Modifier.weight(1f).verticalScroll(rememberScrollState())) {
                Column(Modifier.selectableGroup()) {
                    places.forEachIndexed { i, place ->
                        Word(place, i == current, Modifier.fillMaxWidth().height(height).padding(horizontal = House.Layout.pageMargin), Alignment.CenterStart) { onPlace(i) }
                    }
                }
                Box(Modifier.align(Alignment.TopEnd).offset(y = y).size(House.Bar.markThickness, House.Bar.markLength)
                    .background(mark(current), RoundedCornerShape(topStart = House.Bar.markThickness, bottomStart = House.Bar.markThickness)))
            }
        }
    }
}

@Composable
private fun mark(current: Int) = animateColorAsState(if (current < 0) House.sand.copy(alpha = 0f) else House.sand, tween(House.Motion.base), label = "mark").value

@Composable
private fun Word(word: String, here: Boolean, modifier: Modifier, align: Alignment, onClick: () -> Unit) {
    val color by animateColorAsState(if (here) House.text else House.quiet, tween(House.Motion.fast), label = "word")
    Box(Modifier.clip(RoundedCornerShape(House.Radius.word)).selectable(here, role = Role.Tab, onClick = onClick).then(modifier), contentAlignment = align) {
        Text(word, color = color, style = House.word, softWrap = false)
    }
}

/**
 * The frame around the first pages: the name, the words and the main action, each in its fixed place. On a laptop
 * window, from 1000 dp, and on a phone lying down the name and the words stand at the left; an unfolded phone keeps them
 * where they were. The page keeps its state when a phone unfolds.
 *
 * [page] runs to the top edge and brings its own side margin, such as [houseMeasure]. It starts with a [HouseTopRow]. [action] is a
 * [HouseMainButton] or a [HouseSplitStrip].
 */
@Composable
internal fun HouseFrame(name: @Composable () -> Unit, places: List<String>, current: Int, onPlace: (Int) -> Unit, modifier: Modifier = Modifier,
                        action: (@Composable () -> Unit)? = null, page: @Composable () -> Unit) {
    val latest by rememberUpdatedState(page)
    val kept = remember { movableContentOf { latest() } }
    BoxWithConstraints(modifier.fillMaxSize().background(House.ground).windowInsetsPadding(WindowInsets.safeDrawing.only(WindowInsetsSides.Horizontal))) {
        if (wordsBeside(maxWidth, maxHeight)) Row(Modifier.fillMaxSize()) {
            HouseWordsSide(places, current, name, onPlace = onPlace)
            Column(Modifier.weight(1f)) {
                Box(Modifier.weight(1f).fillMaxWidth()) { CompositionLocalProvider(LocalFrameName provides null) { kept() } }
                if (action != null) HouseFoot(action)
            }
        } else Column(Modifier.fillMaxSize()) {
            Box(Modifier.weight(1f).fillMaxWidth()) { CompositionLocalProvider(LocalFrameName provides name) { kept() } }
            HouseFoot(action, bar = { HouseWordsBar(places, current, onPlace = onPlace) })
        }
    }
}

/** Whether the words stand at the side: on a laptop, and on a phone lying down, because height is what it lacks. */
private fun wordsBeside(width: Dp, height: Dp) =
    width >= House.Layout.sideFrom || width >= House.Layout.roomFrom && height < House.Layout.lowUnder

/** Whether this is one page with room to spare, as on an unfolded phone. */
@Composable
internal fun houseRoomy(): Boolean {
    val width = houseWindowWidth()
    return width >= House.Layout.roomFrom && !wordsBeside(width, with(LocalDensity.current) { LocalWindowInfo.current.containerSize.height.toDp() })
}

/** A reading style, larger where the page has room for it. */
@Composable
internal fun houseReading(style: TextStyle): TextStyle =
    if (houseRoomy()) style.copy(fontSize = style.fontSize * House.Layout.readingGrowth, lineHeight = style.lineHeight * House.Layout.readingGrowth) else style

/** The page margin, and one comfortable measure in the middle where there is more room. */
internal fun Modifier.houseMeasure() = fillMaxWidth().wrapContentWidth()
    .widthIn(max = House.Layout.measure + House.Layout.pageMargin * 2).fillMaxWidth().padding(horizontal = House.Layout.pageMargin)

private val LocalFrameName = compositionLocalOf<(@Composable () -> Unit)?> { null }

// The main button and its place

/** The one main action of a screen: solid sand. [HouseFoot] keeps it at the family's height. */
@Composable
internal fun HouseMainButton(label: String, modifier: Modifier = Modifier, enabled: Boolean = true, onClick: () -> Unit) {
    val shape = RoundedCornerShape(House.MainButton.radius)
    Box(modifier.fillMaxWidth().clip(shape).background(if (enabled) House.sand else House.lift2)
        .clickable(remember { MutableInteractionSource() }, ripple(color = House.onSand), enabled, role = Role.Button, onClick = onClick)
        .heightIn(min = House.MainButton.height).padding(House.Space.objectPadding, House.Space.relatedLines), contentAlignment = Alignment.Center) {
        Text(label, color = if (enabled) House.onSand else House.quiet, style = House.button, textAlign = TextAlign.Center)
    }
}

/** The quiet words that may sit under the main button where there is no bar. */
@Composable
internal fun HouseUnderAction(label: String, modifier: Modifier = Modifier, onClick: () -> Unit) {
    Box(modifier.clip(RoundedCornerShape(House.Radius.word)).clickable(role = Role.Button, onClick = onClick)
        .sizeIn(minWidth = House.Layout.touchTarget, minHeight = House.Layout.touchTarget).padding(horizontal = House.Space.titleToContent),
        contentAlignment = Alignment.Center) { Text(label, color = House.soft, style = House.label, textAlign = TextAlign.Center) }
}

/** One part of a [HouseSplitStrip]. [note] is a second, smaller line, such as when a card comes back. */
internal class HouseSplitPart(val label: String, val note: String? = null, val enabled: Boolean = true, val onClick: () -> Unit)

/** The main button in parts: one lifted strip with a sand part, [main], where the thumb already is. When a word no longer
 *  fits, as at 200% text, it takes two rows in the same order. */
@Composable
internal fun HouseSplitStrip(parts: List<HouseSplitPart>, main: Int, modifier: Modifier = Modifier) {
    val measurer = rememberTextMeasurer()
    val shape = RoundedCornerShape(House.MainButton.radius)
    BoxWithConstraints(modifier.fillMaxWidth().clip(shape).background(House.lift)) {
        fun share(i: Int) = if (i == main) House.Split.mainFlex else 1f
        val need = parts.mapIndexed { i, part ->
            max(measurer.width(part.label, if (i == main) House.button else House.label), part.note?.let { measurer.width(it, House.caption) } ?: 0) +
                with(LocalDensity.current) { (House.Space.grid * 2).toPx() }
        }
        val columns = (1..parts.size).map { (parts.size + it - 1) / it }.firstOrNull { n ->
            parts.indices.chunked(n).all { row -> row.all { need[it] <= constraints.maxWidth * share(it) / row.sumOf { i -> share(i).toDouble() } } }
        } ?: 1
        Column {
            parts.indices.chunked(columns).forEach { row ->
                Row(Modifier.fillMaxWidth().height(IntrinsicSize.Min)) {
                    row.forEach { i ->
                        val part = parts[i]
                        val ink = if (!part.enabled) House.quiet else if (i == main) House.onSand else House.soft
                        Column(Modifier.weight(share(i)).fillMaxHeight().clip(shape)
                            .background(if (i != main) Color.Transparent else if (part.enabled) House.sand else House.lift2)
                            .clickable(remember { MutableInteractionSource() }, ripple(color = ink), part.enabled, role = Role.Button, onClick = part.onClick)
                            .heightIn(min = House.MainButton.height).padding(House.Space.grid, House.Space.relatedLines),
                            Arrangement.Center, Alignment.CenterHorizontally) {
                            Text(part.label, color = ink, style = if (i == main) House.button else House.label, textAlign = TextAlign.Center)
                            if (part.note != null) Text(part.note, color = if (i == main) ink else House.quiet, style = House.caption, textAlign = TextAlign.Center)
                        }
                    }
                }
            }
        }
    }
}

/**
 * The bottom of every screen. The lower edge of the main action lies 100 above the bottom of the screen, whatever is
 * below it: the [bar], one quiet action ([under]), or nothing. It moves up only for system buttons or 200% text.
 */
@Composable
internal fun HouseFoot(action: (@Composable () -> Unit)?, modifier: Modifier = Modifier, under: (@Composable () -> Unit)? = null, bar: (@Composable () -> Unit)? = null) {
    val system = WindowInsets.navigationBars.asPaddingValues().calculateBottomPadding()
    Column(modifier.fillMaxWidth().background(if (LocalLifted.current) House.lift else House.ground), horizontalAlignment = Alignment.CenterHorizontally) {
        if (action != null) {
            // The page ends here, so nothing slides under the button.
            Spacer(Modifier.height(House.MainButton.gap))
            Box(Modifier.padding(horizontal = House.MainButton.side).widthIn(max = House.MainButton.maxWidth)) { action() }
        }
        when {
            bar != null -> { if (action != null) Spacer(Modifier.height(House.MainButton.gap)); bar() }
            under != null -> {
                Spacer(Modifier.height(House.MainButton.gap)); under()
                Spacer(Modifier.height(maxOf(House.MainButton.underFromBottom, system)))
            }
            action != null -> Spacer(Modifier.height(maxOf(House.MainButton.fromBottom, system + House.MainButton.gap)))
        }
    }
}

/** Whether the window has room for [HouseTwoPages] at the reader's text size. */
@Composable
internal fun houseTwoPagesFit(): Boolean {
    val width = houseWindowWidth()
    return width >= House.Layout.twoPagesFrom && width / LocalDensity.current.fontScale >= House.MainButton.maxWidth
}

/**
 * Two pages side by side with a line between them, in a laptop window. The main [action] stands under the page it
 * acts on, at the family's height, and the other page keeps its full length. Put this below the [HouseTopRow] in a
 * [HouseFrame], and leave the frame's own action out.
 */
@Composable
internal fun HouseTwoPages(first: @Composable () -> Unit, second: @Composable () -> Unit, modifier: Modifier = Modifier,
                           actionUnderFirst: Boolean = false, action: (@Composable () -> Unit)? = null) {
    Row(modifier.fillMaxSize()) {
        for (isFirst in listOf(true, false)) {
            if (!isFirst) Box(Modifier.padding(bottom = House.Bar.lineInset).width(House.Stroke.rule).fillMaxHeight().background(House.line))
            Column(Modifier.weight(1f)) {
                Box(Modifier.weight(1f).fillMaxWidth()) { if (isFirst) first() else second() }
                if (action != null && isFirst == actionUnderFirst) HouseFoot(action)
            }
        }
    }
}

/** Lets a scrolling page fade out above the main button instead of being cut there. At the end of the page nothing
 *  fades, so its last line needs no extra room. Put it before verticalScroll, or on the list itself. */
internal fun Modifier.houseFade(scroll: ScrollableState, ground: Color = House.ground) = drawWithContent {
    drawContent()
    val length = House.Space.betweenSections.toPx()
    if (scroll.canScrollForward) drawRect(Brush.verticalGradient(0f to ground.copy(alpha = 0f), 1f to ground, startY = size.height - length, endY = size.height),
        Offset(0f, size.height - length), Size(size.width, length))
}

// Words to choose

/** A word to choose: on the sand wash with a fine sand line when chosen. It looks 40 high and takes touches over 48, so
 *  rows of them need no gap of their own. Set [single] when only one of the group can be chosen. */
@Composable
internal fun HouseChoice(word: String, chosen: Boolean, modifier: Modifier = Modifier, single: Boolean = false, onClick: () -> Unit) {
    val touch = remember { MutableInteractionSource() }
    val shape = RoundedCornerShape(House.Radius.word)
    val fill by animateColorAsState(if (chosen) House.sandWash else if (LocalLifted.current) House.lift2 else House.lift, tween(House.Motion.fast), label = "fill")
    val tap = if (single) Modifier.selectable(chosen, touch, null, role = Role.RadioButton, onClick = onClick)
        else Modifier.toggleable(chosen, touch, null, role = Role.Checkbox) { onClick() }
    Box(modifier.then(tap).sizeIn(minWidth = House.Layout.touchTarget, minHeight = House.Layout.touchTarget).padding(vertical = House.Space.grid),
        contentAlignment = Alignment.Center, propagateMinConstraints = true) {
        Box(Modifier.clip(shape).background(fill).indication(touch, ripple(color = House.text))
            .then(if (chosen) Modifier.border(House.Stroke.selectedOutline, House.sandLine, shape) else Modifier)
            .padding(horizontal = 14.dp, vertical = House.Space.relatedLines), contentAlignment = Alignment.Center) {
            Text(word, color = if (chosen) House.text else House.soft, style = House.body, textAlign = TextAlign.Center)
        }
    }
}

// Open sections, objects and sheets

/** An open heading with what belongs to it. Put a [HouseLine] between rows. */
@Composable
internal fun HouseSection(title: String, modifier: Modifier = Modifier, content: @Composable ColumnScope.() -> Unit) {
    Column(modifier.fillMaxWidth()) {
        Text(title, Modifier.semantics { heading() }, style = House.section)
        Spacer(Modifier.height(House.Space.titleToContent))
        content()
    }
}

@Composable
internal fun HouseLine(modifier: Modifier = Modifier) = Box(modifier.fillMaxWidth().height(House.Stroke.rule).background(House.line))

/** A row on the open page: what it is, and its value at the end, or under it with big text. */
@Composable
internal fun HouseRow(title: String, modifier: Modifier = Modifier, value: String? = null, onClick: (() -> Unit)? = null) {
    val row = modifier.fillMaxWidth().then(if (onClick == null) Modifier.semantics(mergeDescendants = true) {} else Modifier.clickable(role = Role.Button, onClick = onClick))
        .heightIn(min = House.Layout.rowMinHeight).padding(vertical = 12.dp)
    val end: @Composable () -> Unit = { if (value != null) Text(value, style = House.supporting) }
    if (LocalDensity.current.fontScale > 1.3f) Column(row) { Text(title, style = House.body); end() }
    else Row(row, verticalAlignment = Alignment.CenterVertically) { Text(title, Modifier.weight(1f).padding(end = House.Space.relatedLines), style = House.body); end() }
}

/** Something that really is an object, such as a card to hold up. It lifts by colour alone: no line, no shadow, and
 *  never one inside another. */
@Composable
internal fun HouseObject(modifier: Modifier = Modifier, onClick: (() -> Unit)? = null, content: @Composable ColumnScope.() -> Unit) {
    CompositionLocalProvider(LocalLifted provides true) {
        Column(modifier.fillMaxWidth().clip(RoundedCornerShape(House.Radius.`object`)).background(House.lift)
            .then(if (onClick == null) Modifier else Modifier.clickable(role = Role.Button, onClick = onClick)).padding(House.Space.objectPadding), content = content)
    }
}

/** Unchosen words inside something lifted take the second lift, so they still stand out. */
private val LocalLifted = compositionLocalOf { false }

/**
 * A sheet: lifted, rounded, no line, no shadow, no handle. [content] gets a way to close it.
 *
 * With [underButton], on a window from 600 wide it opens under the button that was tapped, where the hand is, and leaves
 * the page in sight. Write it in a Box together with that button. [HouseMenu] does so.
 */
@Composable
internal fun HouseSheet(onDismiss: () -> Unit, underButton: Boolean = false, content: @Composable ColumnScope.(close: () -> Unit) -> Unit) {
    if (underButton && houseWindowWidth() >= House.Layout.roomFrom) return SheetUnderButton(onDismiss, content)
    ModalBottomSheet(onDismissRequest = onDismiss, sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true),
        sheetMaxWidth = House.MainButton.maxWidth, shape = RoundedCornerShape(topStart = House.Radius.sheet, topEnd = House.Radius.sheet),
        containerColor = House.lift, contentColor = House.text, tonalElevation = 0.dp, scrimColor = House.scrim, dragHandle = null) {
        CompositionLocalProvider(LocalLifted provides true) {
            Column(Modifier.verticalScroll(rememberScrollState()).padding(House.Layout.pageMargin, House.Space.betweenSections)) { content(onDismiss) }
        }
    }
}

@Composable
private fun SheetUnderButton(onDismiss: () -> Unit, content: @Composable ColumnScope.(close: () -> Unit) -> Unit) {
    var button by remember { mutableStateOf<Rect?>(null) }
    // It has no size of its own; it only finds the box it is written in.
    Spacer(Modifier.onGloballyPositioned { button = it.parentLayoutCoordinates?.boundsInWindow() })
    val at = button ?: return
    Dialog(onDismiss, DialogProperties(usePlatformDefaultWidth = false, decorFitsSystemWindows = false)) {
        val window = (LocalView.current.parent as? DialogWindowProvider)?.window
        SideEffect { window?.setDimAmount(House.scrim.alpha) }
        val bars = WindowInsets.safeDrawing
        val density = LocalDensity.current
        val direction = LocalLayoutDirection.current
        Box(Modifier.fillMaxSize().pointerInput(Unit) { detectTapGestures { onDismiss() } }) {
            CompositionLocalProvider(LocalLifted provides true, LocalContentColor provides House.text) {
                Column(Modifier.layout { measurable, space ->
                    val edge = House.Space.titleToContent.roundToPx()
                    val start = bars.getLeft(density, direction) + edge
                    val end = space.maxWidth - bars.getRight(density, direction) - edge
                    val below = space.maxHeight - bars.getBottom(density) - edge - at.bottom.roundToInt()
                    val above = at.top.roundToInt() - bars.getTop(density) - edge
                    val up = below < 240.dp.roundToPx() && above > below
                    val width = min(House.Layout.menuWidth.roundToPx(), end - start)
                    val sheet = measurable.measure(Constraints(width, width, 0, max(0, if (up) above else below)))
                    val left = if (at.center.x > space.maxWidth / 2) at.right.roundToInt() - width else at.left.roundToInt()
                    layout(space.maxWidth, space.maxHeight) { sheet.place(left.coerceIn(start, end - width), if (up) at.top.roundToInt() - sheet.height else at.bottom.roundToInt()) }
                }.clip(RoundedCornerShape(House.Radius.sheet)).background(House.lift).pointerInput(Unit) { detectTapGestures { } }
                    .verticalScroll(rememberScrollState()).padding(House.Layout.pageMargin, House.Space.objectPadding)) { content(onDismiss) }
            }
        }
    }
}

@Composable
private fun houseWindowWidth(): Dp = with(LocalDensity.current) { LocalWindowInfo.current.containerSize.width.toDp() }

// Measured things

/** The one big number of a screen: thin and close set. [size] is 58 to 104. It grows with the text as far as the width
 *  allows and never gets smaller than its size. */
@Composable
internal fun HouseBigNumber(value: String, modifier: Modifier = Modifier, unit: String? = null, size: Int = 96) {
    val measurer = rememberTextMeasurer()
    BoxWithConstraints(modifier.semantics(mergeDescendants = true) {}) {
        val density = LocalDensity.current
        // Larger figures sit closer together, -0.03 at 58 and -0.045 at 96, and hang into the margin, 0 at 58 and 5 at 96.
        val large = (size - 58) / 38f
        fun style(shown: Dp) = with(density) { House.displayLarge.copy(fontSize = shown.toSp(), lineHeight = (shown * (100 / 96f)).toSp(), letterSpacing = (-.03f - .015f * large).em) }
        val natural = with(density) { measurer.width(value, style(size.dp)).toDp() }
        val room = if (constraints.hasBoundedWidth) maxWidth / natural else Float.MAX_VALUE
        val growth = with(density) { size.sp.toDp() / size.dp }
        val shown = size.dp * max(1f, min(growth, room))
        val beside = unit == null || !constraints.hasBoundedWidth || with(density) { natural * (shown / size.dp) + House.Space.relatedLines + measurer.width(unit, House.supporting).toDp() } <= maxWidth
        // Compose gives a line at least the height of its font; the family's is closer.
        val number: @Composable (Modifier) -> Unit = {
            Text(value, it.height(shown * (100 / 96f)).wrapContentHeight(unbounded = true), style = style(shown), softWrap = false)
        }
        val words: @Composable (Modifier) -> Unit = { if (unit != null) Text(unit, it, color = House.quiet, style = House.supporting) }
        val hang = Modifier.offset(x = -shown * (5 / 96f * large))
        if (beside) Row(hang) { number(Modifier.alignByBaseline()); words(Modifier.alignByBaseline().padding(start = House.Space.relatedLines)) }
        else Column { number(hang); words(Modifier) }
    }
}

/**
 * A measured line in sea light, over the band of what is [usual]. Values are evenly spaced, oldest first; a missing one
 * is null and leaves a gap. Only the last value glows, because it is now; when it is missing, nothing glows. The line
 * draws itself once, when it first comes on screen. [says] is one sentence for a screen reader.
 */
@Composable
internal fun HouseSeaLine(values: List<Float?>, says: String, modifier: Modifier = Modifier, usual: ClosedFloatingPointRange<Float>? = null,
                          low: Float? = null, high: Float? = null, height: Dp = 84.dp) {
    var seen by rememberSaveable { mutableStateOf(false) }
    var visible by remember { mutableStateOf(false) }
    val drawn = remember { Animatable(if (seen) 1f else 0f) }
    LaunchedEffect(visible) { if (visible && !seen) { seen = true; drawn.animateTo(1f, tween(House.Motion.draw, easing = House.ease)) } else if (seen) drawn.snapTo(1f) }
    Canvas(modifier.fillMaxWidth().height(height).semantics { contentDescription = says }
        .onGloballyPositioned { if (!visible && !it.boundsInWindow().isEmpty) visible = true }) { drawSeaLine(values, usual, low, high, drawn.value) }
}

/** The same line for a chart with axes of its own. */
internal fun DrawScope.drawSeaLine(values: List<Float?>, usual: ClosedFloatingPointRange<Float>?, low: Float?, high: Float?, drawn: Float = 1f) {
    val all = values.filterNotNull() + listOfNotNull(usual?.start, usual?.endInclusive)
    if (all.isEmpty()) return
    // Air above and below, so neither the line nor the glow is cut.
    val air = if (all.max() == all.min()) 1f else (all.max() - all.min()) / 4
    val bottom = low ?: (all.min() - air)
    val top = (high ?: (all.max() + air)).let { if (it > bottom) it else bottom + 1 }
    fun y(value: Float) = size.height * (1 - (value - bottom) / (top - bottom))
    if (usual != null) {
        val from = y(usual.endInclusive).coerceIn(0f, size.height)
        drawRoundRect(House.seaWash, Offset(0f, from), Size(size.width, y(usual.start).coerceIn(0f, size.height) - from), CornerRadius(House.Chart.bandRadius.toPx()))
    }
    val glow = House.Chart.glowRadius.toPx()
    val width = max(0f, size.width - glow)
    val points = values.mapIndexed { i, value -> value?.let { Offset(if (values.size < 2) width else width * i / (values.size - 1), y(it)) } }
    val path = Path()
    var run = mutableListOf<Offset>()
    for (point in points + null) if (point != null) run += point else { if (run.isNotEmpty()) path.through(run); run = mutableListOf() }
    clipRect(-glow, -glow, size.width * drawn, size.height + glow) {
        drawPath(path, Brush.horizontalGradient(listOf(House.sea.copy(alpha = House.Chart.lineStartOpacity), House.sea), 0f, size.width),
            style = Stroke(House.Chart.lineWidth.toPx(), cap = StrokeCap.Round, join = StrokeJoin.Round))
    }
    // The point lights up as the line reaches it.
    val light = ((drawn - .9f) / .1f).coerceIn(0f, 1f)
    val now = points.lastOrNull() ?: return
    drawCircle(Brush.radialGradient(listOf(House.sea.copy(alpha = House.Chart.glowOpacity * light), House.sea.copy(alpha = 0f)), now, glow), glow, now)
    drawCircle(House.seaLight, House.Chart.nowRadius.toPx(), now, alpha = light)
}

/** A smooth line that never rises above or falls below its own points (monotone cubic, Fritsch and Carlson). */
private fun Path.through(points: List<Offset>) {
    moveTo(points[0].x, points[0].y)
    if (points.size == 1) return lineTo(points[0].x + .01f, points[0].y)
    val slopes = points.zipWithNext { a, b -> (b.y - a.y) / (b.x - a.x) }
    val bends = List(points.size) { i ->
        if (i == 0) slopes.first() else if (i == slopes.size) slopes.last()
        else if (slopes[i - 1] * slopes[i] <= 0) 0f else 2 / (1 / slopes[i - 1] + 1 / slopes[i])
    }
    points.zipWithNext().forEachIndexed { i, (a, b) ->
        val third = (b.x - a.x) / 3
        cubicTo(a.x + third, a.y + bends[i] * third, b.x - third, b.y - bends[i + 1] * third, b.x, b.y)
    }
}

// The opening

/**
 * The way every app in the family opens, once, on a cold start: the launcher icon's letter and dot shrink from the middle
 * to the top left, the rest of the name is written between them, and the page rises into place. It is a drawing over a
 * page that already works. A touch goes straight through and ends it. With animations off it does not play.
 *
 * Put it around everything, inside [HouseTheme], and call [prepareHouseOpening] in the activity's `onCreate`: without
 * that it does not play. Set [play] to false when something other than the launcher opened the app, or when the app steps
 * in front of another one.
 *
 * It starts from Android's launch screen, so that screen shows the same letter: the ground as its background, and the
 * foreground of the letter icon as its icon (windowSplashScreenAnimatedIcon, without a background of its own). Android
 * keeps that screen on top for a moment after the first frame. The letter waits below it until it leaves, two
 * seconds at most. When the launch screen had no icon, there is no letter to carry on from, and the page is simply there.
 */
@Composable
internal fun HouseOpening(name: String, play: Boolean = true, letterScale: Float = House.Opening.launchScale, page: @Composable () -> Unit) {
    val resolver = LocalContext.current.contentResolver
    val time = remember {
        val prepared = launchScreen != null || Build.VERSION.SDK_INT < Build.VERSION_CODES.S
        val starts = play && prepared && !opened && Settings.Global.getFloat(resolver, Settings.Global.ANIMATOR_DURATION_SCALE, 1f) > 0f
        opened = true
        Animatable(if (starts) 0f else 1f)
    }
    val opening = remember { Opening() }
    var over by remember { mutableStateOf(time.value == 1f) }
    var ground by remember { mutableStateOf<LayoutCoordinates?>(null) }
    LaunchedEffect(Unit) {
        withFrameNanos { }
        if (over) return@LaunchedEffect
        opening.landing = opening.names.firstOrNull { it.at?.isAttached == true }
        if (withTimeoutOrNull(OPENING_PATIENCE) { launchScreen?.await() } != false)
            time.animateTo(1f, tween(House.Motion.opening, easing = LinearEasing))
        over = true
    }
    if (over) opening.landing = null
    Box(Modifier.fillMaxSize().background(House.ground).pointerInput(Unit) {
        awaitPointerEventScope { while (!over) { awaitPointerEvent(PointerEventPass.Initial); over = true } }
    }) {
        Box(Modifier.fillMaxSize().graphicsLayer { translationY = if (over) 0f else House.Opening.rise.toPx() * (1 - glide(time.value, .37f)) }) {
            Box(Modifier.fillMaxSize().onGloballyPositioned { ground = it }) { CompositionLocalProvider(LocalOpening provides opening, content = page) }
        }
        if (!over) {
            // Compose rounds the width of a text to whole pixels, and the letter starts six times as large. So measure finely.
            val fine = LocalDensity.current.let { Density(it.density * FINE, it.fontScale) }
            val measurer = rememberTextMeasurer()
            val whole = measurer.measure(name, nameInMotion, softWrap = false, density = fine)
            // The spacing after the letter is added by hand: Android 15 leaves it out at the end of a line, older ones do not.
            val letter = measurer.measure(name.take(1), nameInMotion.copy(letterSpacing = 0.em), density = fine)
            val letterWidth = letter.size.width + with(fine) { House.name.fontSize.toPx() } * House.name.letterSpacing.value
            Canvas(Modifier.fillMaxSize()) {
                val t = time.value
                val cover = 1 - EaseInOut.transform(((t - .31f) / .47f).coerceIn(0f, 1f))
                drawRect(House.ground, alpha = cover)
                val spot = opening.landing?.at?.takeIf { it.isAttached }
                // Nowhere to land: the letter leaves together with the ground.
                val move = if (spot == null) 0f else glide(t, 0f)
                val write = if (spot == null) 0f else glide(t, .2f)
                val unit = with(fine) { House.name.fontSize.toPx() } / House.name.fontSize.value
                // The launch screen does not follow the reader's text size.
                val first = letterScale * density / unit
                // On the icon the dot is a full stop: smaller and closer to the letter than in the name.
                val startDot = House.Opening.dotSize.value * unit
                val startGap = House.Opening.dotGap.value * unit
                val hang = FULL_STOP_HANGS * unit
                val gap = startGap + (House.Dot.gap.value * unit - startGap) * move
                val dot = startDot + (House.Dot.size.value * unit - startDot) * move
                val icon = House.Opening.launchDots[name.first()] ?: Offset(.457f, .412f)
                val from = center + icon * (CAPITALS * letterScale * density) -
                    Offset(letterWidth + startGap + startDot / 2, whole.firstBaseline - startDot / 2 + hang) * first
                val to = spot?.let { ground?.localPositionOf(it) } ?: from
                val written = letterWidth + (whole.size.width - letterWidth) * write
                val at = from + (to - from) * move
                translate(at.x, at.y) {
                    scale(first + (1f / FINE - first) * move, Offset.Zero) {
                        val ink = if (spot == null) cover else 1f
                        drawText(letter, alpha = ink)
                        if (write > 0) clipRect(whole.getHorizontalPosition(1, true), -whole.size.height.toFloat(), written, whole.size.height * 2f) { drawText(whole) }
                        drawCircle(House.sand, dot / 2, Offset(written + gap + dot / 2, whole.firstBaseline - dot / 2 + hang * (1 - move)), alpha = ink)
                    }
                }
            }
        }
    }
}

/**
 * Call it in `onCreate`, before `setContent`: from the page it would be too late, because Android asks when the activity
 * resumes, and the page comes after that. Android then leaves the end of its launch screen to [HouseOpening] instead of
 * fading it away itself. An app that sets `splashScreen.setOnExitAnimationListener`, or androidx's own, has to stop doing
 * so: Android keeps only one.
 */
internal fun Activity.prepareHouseOpening() {
    if (opened || Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return
    val hadLetter = CompletableDeferred<Boolean>()
    launchScreen = hadLetter
    splashScreen.setOnExitAnimationListener {
        val letter = it.iconView != null
        it.remove()
        hadLetter.complete(letter)
    }
}

/** How far a part has come that starts at [from] of the whole: a fast start and a soft landing, a little gentler than the
 *  standard curve, because a cold start drops frames and the letter should be seen moving. */
private fun glide(time: Float, from: Float) = 1 - (1 - ((time - from) / (1 - from)).coerceIn(0f, 1f)).pow(3.2f)

/** How high the capital letters of the name stand: .7 of their size. */
private const val CAPITALS = 14.7f
/** How long the letter waits for a launch screen that never says it left. */
private const val OPENING_PATIENCE = 2000L
private const val FINE = 8
/** How far the full stop of the icon hangs below the line its letter stands on, at the size of the name. */
private const val FULL_STOP_HANGS = .14f
/** Text that moves and grows, so its letters stand where they are and not on whole pixels. */
private val nameInMotion = House.name.copy(textMotion = TextMotion.Animated)
private var opened = false
/** Completed when Android's launch screen is gone, with whether it showed an icon. */
private var launchScreen: CompletableDeferred<Boolean>? = null

/** For tests only: the next [HouseOpening] plays again. */
internal fun forgetOpening() { opened = false; launchScreen = null }

private class NameSpot { var at: LayoutCoordinates? = null }
private class Opening { val names = mutableListOf<NameSpot>(); var landing by mutableStateOf<NameSpot?>(null) }
private val LocalOpening = compositionLocalOf<Opening?> { null }

// Helpers

private fun TextMeasurer.width(text: String, style: TextStyle) = measure(text, style, softWrap = false).size.width

/** Android grows small text more than large, so a line's height follows its text, not its own number. */
@Composable
private fun lineHeight(style: TextStyle): Dp = with(LocalDensity.current) { style.fontSize.toDp() } * (style.lineHeight.value / style.fontSize.value)

private fun Modifier.line(top: Boolean) = drawWithContent {
    drawContent()
    drawRect(House.line, Offset(0f, if (top) 0f else size.height - House.Stroke.rule.toPx()), Size(size.width, House.Stroke.rule.toPx()))
}
