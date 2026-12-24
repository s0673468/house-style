# House style, version 2: night shore

The one style for German's apps: Recall, Track, Pause, Green Blob, The People
vs. You, Pickety and every later one. Values live in
[`tokens.json`](tokens.json); this sheet says what they mean and how to use
them. When the two disagree, fix whichever is wrong in the same change. A test
keeps the generated code in step with `tokens.json`.

**The idea.** A black-sand beach at night. The ground is dark and quiet. Sand is
what you touch. Sea light is what is real and measured. One small dot says the
app is alive. It is always dark; there is no light version.

## Five things every app shares

**1. The name and its dot.** Every first page starts with the app's name at the
top left: DM Sans 600 at 21, 22 from the side, its row 48 from the top of the
screen, and lower only when the status bar is taller. A sand dot, 6 across,
stands where the full stop goes. The name takes the place of a page title,
because the words below already say where you are. A page that lies over another
one has a back arrow and its title, and no dot.

The dot is the only status light:

| Dot | Means |
| --- | --- |
| still, sand | all is well |
| breathing glow, sand | working: loading or syncing |
| still, peach | something needs him |

Tapping the name says what is going on in one plain sentence, with a button when
one tap settles it. A peach dot always has that sentence. There are no other sync
lines, "updated" lines or badges. A problem that blocks the page is still said in
words on the page. A screen reader hears the state in words.

At the top right there is at most one quiet control, usually three dots.

**2. One main button, always at the same height.** Solid sand with dark text, 62
high, radius 22, 22 from the sides, at most 560 wide. Its lower edge is 100 above
the bottom of the screen, gesture area included, on every screen that has a main
action. It moves up only for system buttons or very large text. Where there are
no words along the bottom, one quiet text action may sit under it. The page ends
above the button, or fades into the ground there. Nothing slides under it.

With two pages side by side, on a laptop, it stands under the page it acts on,
never in the middle. The other page keeps its full length.

In parts (Again, Hard, Good, Easy) it is one lifted strip. The sand part is 1.7
times as wide as the others and lies where the thumb already is. When the words
no longer fit, the strip takes two rows in the same order.

**3. Words along the bottom.** The places in the app are plain words, no icons,
15 at 500, each a full-height target. A hairline lies above them. A piece of it,
28 wide and 2 high, is sand over the current word and slides when you move. The
current word is in the text colour, the others are quiet. The bar is 84 high,
gesture area included. When the words no longer fit, they take two rows.

The bar is at most 560 wide, like the main button, so every word stays near the
hand.

**An unfolded phone is the folded one with more room,** upright and turned. The
name, the menu, the main button and the words stay where they were, and it is
still one page: no line down the middle, no halves. What follows on the folded
phone follows here too, so an answer comes under its question. The room is used,
not left over:

- Reading text stands in one measure, 640 wide in the middle, about 60 to 70
  characters to a line. From 600 wide the three reading styles are 1.2 times as
  large.
- Pictures and charts take the full width (`.h-wide` on the web). A picture stops
  growing at half the window's height, so its words stay in sight. Short cards
  may stand in more columns when that shows more and each stays easy to read.
- Unfolding or turning in the middle of something keeps the place, the scroll and
  what was typed.

Only a laptop window, from 1000 wide, has the words down the left side under the
name. The line stands between them and the page, and the sand piece moves along
it. There, as long as the text still fits, two pages that belong together may
stand side by side with a hairline between them. A phone lying down, under 500
high, has the words at the side too, because height is what it lacks. It still
shows one page.

**4. Open pages.** Things stand on the ground, separated by space and hairlines.
Something that really is an object, such as one card, a waiter's question or a
sheet, gets the lift colour and radius 22. It has no outline and no shadow. Never
a box in a box.

**5. The same way of opening.** The launch screen shows the launcher icon's letter
and dot on the ground. The letter shrinks from the middle to the top left, the
rest of the name is written between it and the dot, and the page rises 10 and
fades in. It takes 460 ms.

- It plays on a cold start from the launcher only. It does not play for a
  reminder, a link or a widget, or when Pause steps in front of another app.
- It never holds back a page that is ready. A touch goes through and ends it.
- Its first picture is the launch icon exactly: the letter as large, the dot as
  small and as close. The dot grows to its size in the name on the way.
- On Android it waits until the system has taken its own launch screen away, two
  seconds at most. Before that, the start would be hidden.

## Colour

| Name | Value | Only for |
| --- | --- | --- |
| `ground` | `#131517` | every page, the bar, the launch screen, icon backgrounds |
| `lift` | `#1C1F21` | objects, sheets, words that are not chosen, fields |
| `lift2` | `#262A2C` | pressed, fields and words inside something lifted, a disabled button |
| `line` | `#2C3033` | hairlines, the empty track of a bar |
| `text` | `#EEEDE8` | what you read |
| `soft` | `#B7BDC0` | the second line |
| `quiet` | `#8F979B` | labels and units; nothing important |
| `sand` | `#D9C590` | the thing to tap, the dot, the current place, focus |
| `sandWash`, `sandLine` | `#2E2C26`, `#8F8260` | chosen words and their 1.5 line |
| `onSand` | `#17181A` | text on sand |
| `sea`, `seaLight` | `#9CCBDD`, `#DDF1F8` | measured numbers and lines; the last point |
| `seaWash` | `#1B2A31` | the band of what is usual |
| `good` | `#A7BFB0` | a good score or state |
| `care` | `#DDA88F` | needs attention |
| `controlOutline` | `#72787C` | the outline of a switch at rest, a missing value |

- **Sand is never in a chart, and sea is never on a button.** Sand never means
  "good".
- **Nothing glows** except the dot while the app is working and the last point of
  a line, which is now. When the last value is missing, nothing glows.
- **Status is words first,** colour second: a small mark or the words themselves,
  never a filled badge or a coloured block.
- **Charts** use one colour, sea. A chart with more series takes good and care as
  well; more than three means more than one chart. Scores are good, dim green
  `#6F857A` for fair, care for poor, and a hollow outline for missing. A name
  beside a mark is quiet text with a dot, never coloured text.
- An app may keep data colours of its own, such as Track's sleep stages: deep
  `#74B9F2`, light `#C8A2E8`, REM `#60D2C3`, awake `#F2C66D`. They stay inside the
  marks.
- No second accent, no gradients on surfaces, no shadows, no textures.

## Type

**DM Sans** is for everything you tap, scan or measure. It is one variable file
with an optical size. **STIX Two Text** is for things you sit and read: cards,
explainers, long stories. It appears nowhere else.

| Style | Size / line | Weight | Use |
| --- | --- | --- | --- |
| `name` | 21 / 26 | 600 | the app's name; the title beside a back arrow |
| `displayLarge` | 96 / 100 | 300 | the one big number that leads a screen |
| `display` | 58 / 62 | 300 | a big number above a chart |
| `section` | 18 / 24 | 600 | a section heading |
| `lead` | 17 / 24 | 400 | the one sentence under the big number |
| `body` | 16 / 24 | 400 | running text, row titles, words to choose |
| `label` | 16 / 24 | 500 | small buttons and sand links |
| `button` | 17 / 22 | 600 | the main button |
| `word` | 15 / 20 | 500 | the places in the app |
| `numeral` | 18 / 24 | 400 | small measured numbers, in sea |
| `supporting` | 15 / 20 | 400 | the second line, the value at the end of a row |
| `caption` | 13 / 18 | 400 | units, axis labels, small labels |
| `readingTitle` | 27 / 37 | 400 | a study question, the opening of a story |
| `readingStrong` | 21 / 29 | 600 | the answer, a heading inside reading text |
| `reading` | 18 / 28 | 400 | long reading text |

- **The big number is thin:** weight 300, 58 to 104, set close (-0.03 em at 58,
  -0.045 em at 96). There is one on a screen. Its unit is quiet and stands beside
  it on the same line.
- **Digits are not all equally wide.** DM Sans has no tabular figures, so asking
  for them does nothing. A number that counts while you watch stands in a box as
  wide as its widest value. Columns of numbers line up at their right edge.
- Sentence case everywhere, never capitals throughout. Nothing under 13, nothing
  heavier than 600.
- Text wraps between words at every size. It is never cut, shortened or shrunk to
  fit.

## Space and shape

- **Grid of 4:** 4, 8, 12, 16, 20, 24, 32. 8 between related lines, 16 from a
  title to its content, 32 between sections, 8 between tiles. An object has 20
  inside.
- **Page margin** 22, and 32 from 1000 wide. Everything on a page shares that left
  edge. On a laptop each app sets its own widest column.
- **Rows** are at least 48 high. Touch targets are at least 48 by 48, even when
  what you see is smaller.
- **Radius** 22 for objects, sheets and the main button, 14 for words, fields and
  small buttons. Fully round is only for switches and slider thumbs.
- Everything is flat: no shadows, no outlined boxes.

## Parts

- **Section:** a heading, then rows with a hairline between them. A row has its
  title at the left and its value at the right, or under it with large text. A row
  that opens more detail shows an arrow.
- **Words to choose:** 40 high to the eye, 48 to the finger. Chosen: sand wash, a
  1.5 sand line, text colour. Not chosen: lift, no line, soft. The weight is the
  same and there is no tick, so a word keeps its width. A tile that only counts is
  not a choice and never gets the line.
- **Small buttons** are lifted with text in the text colour, or plain sand words.
  A main button that cannot be used is `lift2` with quiet text, never pale sand.
  Something that cannot be undone is a peach word, never a solid peach button, and
  is confirmed first.
- **Stat strip:** two to four measured numbers side by side, each with a quiet
  label above it.
- **Sea line:** 2.5 wide, from faint at the old end to full at now, over the band
  of what is usual. It is smooth but never goes above or below its own values. A
  missing value leaves a gap. It draws itself once, left to right, the first time
  you see it.
- **Other charts:** hairlines only, level and four at most. Labels in `caption`,
  square bars, no filled areas.
- **Progress bar:** 3 high on a `line` track, sea, or good and care when it is a
  score.
- **Field:** its label above it in `supporting`, filled with lift, radius 14, 56
  high, no outline. Focus is a 1.5 sand line. An error is a peach line and a
  sentence under it.
- **Switch:** on is sand wash with a sand line and a sand thumb. Off is an outline
  and a soft thumb. **Slider:** 2 high, sand up to the thumb, `line` after it.
- **Sheet:** lifted, radius 22 at the top, no line and no handle, with black at 70%
  behind it. From 600 wide, a menu or a sentence that a button opens stands right
  under that button, 352 wide and round at every corner, so the page stays in
  sight. A dialog looks the same, with one text button and one main action.
- **Snackbar:** `lift2`, radius 14, one sand word to tap, above the bar.
- **Icons** are rare: Material Symbols, outlined, 24, soft. None in the bar, none
  as decoration, none in boxes.
- **Settings** are behind the three dots of the first page.

## States

- **Loading:** the dot breathes. A first load may show still shapes of the final
  layout in lift. No shimmer, no invented numbers.
- **Empty:** one plain sentence about what is missing and, if there is one, the
  next step: "No reviews yet today".
- **Error:** say in words that it failed, and offer to try again. A failed load
  never looks like "no data".
- **Missing** is – or plain words, never 0.
- **Waiting to sync:** the dot breathes while it works. When something stays behind,
  the dot turns peach and its sentence says how many. Nothing is dropped.

## Words, dates and numbers

Plain and calm, the way you would say it. Day first, no commas, no slashes.

| Kind | Form |
| --- | --- |
| With weekday | Sat 24 Oct |
| Compact, chart axes | 24 Oct |
| Another year | 24 Oct 2025 |
| Near days | Today, Yesterday, 36 days ago |
| Range in one month | 18–24 Oct |
| Range across months | 28 Oct – 3 Nov |
| Time | 07:15 (24-hour) |
| Duration | 7h 52m, 45m, 3d, 2mo |
| Physical units | 5.63 km, 42 ms, 84 m (a space and the symbol) |
| Counts | 811, 11,113 (grouping from 10,000) |
| Percent | 91% |
| Score | 95 with a quiet "/100" |
| Missing | – or plain words |

Facts on one line are joined with a spaced middle dot: "811 due · 23 new".

An app in more than one language keeps the order and calm of these forms and uses
each language's own words.

## Motion

120 ms for a touch, 220 for a change, 320 for something opening. Fast start, long
soft landing: `cubic(0.16, 1, 0.3, 1)`. Things move the short way from where they
were. Changing place only fades the page. No bounce, nothing that moves for its
own sake, nothing on an ordinary refresh. Haptics stay restrained.

With reduced motion everything is at once: no opening, no drawn line, and the
working dot glows without breathing.

## Accessibility

- Text has at least 4.5 to 1 against what it stands on. The kit's test checks every
  pair.
- Everything works at 200% text on a screen 360 wide: wrap or stack.
- The keyboard's place shows as a 2 wide sand line, 2 outside the control.
- Every control has a name and a role. A chart has one sentence. A change that
  matters, such as an undo or a peach dot, is announced.
- Colour never carries meaning alone.

## What stays each app's own

One world per app, inside this frame. That is how you know which one you opened.

- **Recall:** the page. Book face, paper that turns.
- **Track:** the sea line over the usual band.
- **Pause:** the shore itself, from dusk to deep night. While it is waiting it fills
  the screen, with no name and no words.
- **Green Blob:** the clay world, a window that melts into the ground. Clay keeps its
  own colours. Its icon is a picture, so the blob itself flies up and becomes the
  dot.
- **The People vs. You:** the late edition. Huge Anton headlines in off-white, red
  for shouting. A full-screen story or trial may drop the name and the words.
- **Pickety:** the chalk hand, for the headline and the waiter's question only.

Each app keeps one short page for what is only its own. It never repeats or
overrides this sheet. When something here does not fit an app, keep the five shared
things, and settle the rest here instead of starting a second style.

## Icons

**Launcher icons** of his own apps are the app's first letter and a full stop, in
DM Sans SemiBold: the letter off-white, the dot sand, on the ground. The letter is
34 high on the 108 canvas, balanced by eye and inside the safe zone. No outline,
gradient or inner tile. The one-colour layer for themed icons has the same shapes.
Apps in the store keep their picture icons.

**The launch screen** is the ground on every platform, with the letter icon's
foreground in the middle, so nothing flashes and the opening can start from it. An
app with a picture icon uses a letter there too, or its own way in, as Green Blob
does.

## Using this in an app

- **Flutter:** [`flutter/`](flutter/), pinned to a commit.
- **Jetpack Compose:** copy [`compose/House.kt`](compose/House.kt) and its test.
- **Web pages:** copy [`css/`](css/).
- **Anything else:** read [`tokens.json`](tokens.json).
