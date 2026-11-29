# House style

The family style for German's apps, first used by Recall and Track. Every
future app starts here. Values live in [`tokens.json`](tokens.json); this sheet
says what they mean and how to use them. When the two disagree, fix whichever
is wrong in the same change; a test keeps the generated code in step with
`tokens.json`.

**The idea.** A quiet instrument that is plainly German's: warm charcoal, one
sand accent, DM Sans in sentence case, one big honest number per screen, one
panel for the main thing and ruled rows for everything else.

## Family signatures

Every app in the family shows these five things:

1. **Warm charcoal and one sand.** Flat canvas `#181A1C`, panels `#202325`.
   Sand `#D4C18D` means only "tap this" or "this is selected".
2. **DM Sans in sentence case**, with one big light numeral or statement
   leading each main screen.
3. **One bordered panel for the main thing**, hairline-ruled rows for the rest.
   Panels are never nested.
4. **Sand wash means selected**, from the bar pill to the smallest chip.
5. **The sand letter on charcoal** launcher icon, and the plain voice:
   "Sat 24 Oct", "7h 52m", "811 due · 23 new".

**Never:**

- a second accent, or decoration: gradients, glows, shadows, washes, textures,
  saturated colour outside data marks;
- shouting: UPPERCASE, Title Case headings, filled badges round ordinary text,
  weight above 600;
- shrinking, clipping or abbreviating text to make it fit, or letting sand mean
  "good". Status is teal or peach plus words. Missing is never zero.

## Colour

| Role | Token | Value | Use |
| --- | --- | --- | --- |
| Canvas | `canvas` | `#181A1C` | page, bar, rail, launch screen, icon background |
| Panel | `panel` | `#202325` | the one bordered panel, sheets, dialogs |
| Raised | `raised` | `#282C2E` | fields and pressed states inside a panel |
| Rule | `rule` | `#363B3D` | hairlines, panel borders, unselected outlines |
| Control outline | `controlOutline` | `#72787C` | outlines of fields and switches at rest |
| Primary text | `textPrimary` | `#EBEAE6` | titles, body, numbers |
| Secondary text | `textSecondary` | `#BEC5C7` | supporting text, unselected labels, header icons |
| Muted text | `textMuted` | `#AAB1B3` | captions, units, axis labels |
| Disabled text | `textDisabled` | `#92979A` | disabled controls only |
| Accent (sand) | `accent` | `#D4C18D` | the single main action, selected marks, focus |
| On accent | `onAccent` | `#181A1C` | text on a solid sand button |
| Sand wash | `accentWash` | `#2F2E2A` | selected fill (sand at 12% over canvas) |

Every text colour above reaches at least 4.5:1 on canvas, panel, raised and
sand wash; the kit's test checks every pair.

**Status** uses words first and colour second. Success is teal `#A7BFB0`.
Attention and problems are peach `#D4AA98`; the words say which. Information is
blue-grey `#ABC1CD`; neutral is muted text. Status colour is used for a small
mark or the status text itself, never as a filled badge or a washed background.

**Data colours.** Saturated colour lives only inside data marks: bars, lines,
blocks, legend dots. A single series is blue-grey `#ABC1CD`. At most three series (blue-grey, teal,
peach); more means separate charts. Sand never appears in a data mark. Score
scales: good teal, fair dim teal `#6F857A`, poor peach, missing a hollow outline. An app may keep
its own data palette (Track's sleep stages stay `#74B9F2` deep, `#C8A2E8`
light, `#60D2C3` REM, `#F2C66D` awake) on the same rule: the name beside a mark
is muted text with a colour dot, never coloured text.

## Type

DM Sans, bundled with each app under its real family name, weights 400, 500 and
600 only. Letter-spacing is 0 everywhere. Every number uses tabular figures.

| Style | Size / line | Weight | Use |
| --- | --- | --- | --- |
| `display` | 56 / 60 | 400 | the one big number per screen ("91%", "7h 52m"); its unit ("/100") in caption |
| `numeral` | 22 / 28 | 500 | stat strips ("189 days", "42.0 ms") |
| `pageTitle` | 24 / 30 | 600 | top-level page title |
| `pushedTitle` | 20 / 26 | 600 | title beside a back arrow |
| `section` | 18 / 24 | 600 | section heading |
| `body` | 16 / 24 | 400 | running text |
| `label` | 16 / 24 | 500 | row titles, buttons, tile labels |
| `supporting` | 14 / 20 | 400 | context lines and descriptions, secondary colour |
| `caption` | 12 / 16 | 500 | units, axis and bar labels, muted colour |
| `reading` | 22 / 32 | 400 | long reading text (a study card, a primer) |

Nothing is smaller than 12 sp. Headings and labels are sentence case. Text
wraps at word boundaries at every text size; a label never breaks mid-word and
is never cut with an ellipsis to fit a tile.

## Space and layout

- **Grid of 4:** 4, 8, 12, 16, 20, 24, 32. No other spacing values.
- **Rhythm:** 8 between related lines, 16 from a title to its content, 32
  between sections, 8 between tiles.
- **Page margin 20** on phones, **32 from 840 dp** wide. Title, panels and rows
  share that one left edge. Panel inner padding is 16.
- **Rows** are at least 56 high; every touch target is at least 48 × 48.
- **Window sizes:** below 600 dp a bottom bar; from 600 dp a navigation rail
  (this keeps an unfolded Fold on the rail); from 840 dp the wide margin. Each
  app sets its own content width cap.

## Shape

- Radius **16** for panels and sheets, **12** for controls (buttons, fields,
  tiles), **8** for chips. Fully round only for the bar pill, switch and slider
  thumb.
- Every surface is flat: elevation 0, no shadows. A panel is `panel` fill with
  a 1 dp `rule` border.

## Navigation

**Bottom bar.** Canvas colour, one 1 dp top rule, no shadow, 72 dp high. The
selected destination has a 64 × 32 sand-wash pill with the filled icon in sand
and the label in sand. Unselected destinations have the outlined icon and label
in secondary text. Labels are 12 sp, weight 500 in both states, always shown, so
the bar never changes width.

**Rail** (600 dp and up). 80 dp wide, the same pill and labels on canvas, a 1 dp
rule on its right, the app name in `section` style at the top and Settings at the bottom.

**Page header.** The title sits on the page margin and scrolls with the page,
with no app-bar fill or shadow. An optional one-line context sits under it in
supporting text ("811 due · 23 new"). At most two plain icon actions on the
right (24 dp, secondary colour); anything more goes in a "…" sheet. No
text-plus-icon header buttons in sand.

**Pushed pages** show a back arrow and the `pushedTitle` on one line.

**Settings** is always a gear: the last action in the first tab's header, or in
its "…" sheet when there is one.

## Panels and rows

Use one bordered panel per screen-fold for the main interaction or result (the
study card, last night's sleep, automatic review). Everything else is an open
section: a `section` heading, then rows separated by 1 dp rules. Panels never
contain panels. A disclosure row (title, supporting line, chevron) holds detail
that most visits do not need.

A **stat strip** is a ruled row of two to four cells: `numeral` value over a
`caption` label, cells divided by 1 dp rules.

## Selection and controls

One selected look everywhere:

- **Selected:** sand-wash fill, 1.5 dp sand outline, label in primary text.
- **Unselected:** no fill, 1 dp rule outline, label in secondary text.
- No tick mark, and the same weight in both states, so labels keep their width.

This applies to chips, tiles and segmented choices. Count tiles (a counter such
as "Green 3") are not selections and never get the sand outline.

**Buttons.** Solid sand with dark text is kept for the single main action on a
screen (Show answer, Start review, Sign in, the suggested rating). Other buttons
are outlined (1 dp control outline, primary text) or plain text in sand. Every
button is at least 48 high with a 12 radius.

A disabled main button is raised fill with disabled text, never faded sand.
Destructive actions are outlined with a peach label and confirmed in a dialog,
never solid peach.

**Switch** on: sand-wash track, 1.5 dp sand outline, sand thumb. Off: no fill,
control outline, secondary thumb. **Slider:** 2 dp sand active line, rule
inactive, sand thumb; sliders announce their real value.

## Components

- **Field:** label above in supporting style; no fill (raised inside a panel),
  1 dp control outline, radius 12, 56 high; focus is a 1.5 dp sand outline; an
  error is a peach outline plus a peach supporting line.
- **Sheet:** panel fill, 16 top radius, 1 dp rule top edge, scrim (black at
  70%) behind.
- **Dialog:** panel fill, radius 16, 1 dp rule border, `section` title, body
  text, one text button plus one main action, right-aligned.
- **Snackbar:** raised fill, radius 12, 1 dp rule border, body text, one sand
  text action, above the bar inside the page margin.
- **Rules:** margin to margin in open sections; inside a panel inset 16, never
  edge to edge.
- **Charts:** horizontal 1 dp gridlines only (four at most), caption axis
  labels, flat square bars, 2 dp lines, no area fill; tooltip in raised, radius
  8, caption style, house date form.
- **Progress bar:** 4 dp, rule track; fill teal or peach by status, otherwise
  blue-grey.

## States

- **Loading:** a static skeleton in the final layout's shapes, in `raised`. No
  invented numbers, no shimmer.
- **Empty:** one plain sentence of what is missing and, when there is one, the
  next step ("No reviews yet today").
- **Error:** say it failed, in words, with a retry. A failed load never shows as
  "no data", and missing values never show as 0.
- **Pending:** writes waiting to sync show a quiet "Waiting to sync" line with
  the count; they are never dropped.
- **Status banners** are a one-line sentence-case message with a small status
  mark, inside the page margin; no filled colour block.

## Words, dates and numbers

Day first, no commas, no ISO dates, no slashes.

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
| Physical units | 5.63 km, 42 ms, 84 m (space and symbol) |
| Counts | 811, 11,113 (grouping from 10,000) |
| Percent | 91% |
| Score | 95 with "/100" in caption |
| Missing | – or plain words, never 0 |

Facts on one line are joined with a spaced middle dot: "811 due · 23 new".
Sentence case everywhere, including buttons and section headings.

## Motion

Short and functional: 120 ms feedback, 200 ms state changes and page fades,
280 ms expansion. Curves: standard `cubic(0.2, 0, 0, 1)`, decelerate
`cubic(0, 0, 0, 1)`, accelerate `cubic(0.3, 0, 1, 1)`. Tab changes fade only the
content region; the outgoing page stays mounted. Reduce Motion sets every
duration to 0. No bounce, hero flights, ambient animation or entrance effects on
ordinary refreshes. Haptics stay restrained.

## Icons

Material Symbols, outlined when unselected and filled when selected, 24 dp in
secondary text colour (sand only when selected). Decorative icons are left out;
no icon boxes.

**Launcher icons** follow one rule: the app's initial and a full stop ("R.",
"T.") in DM Sans SemiBold outlines, sand on flat canvas, full-bleed adaptive
background, cap height about 34 dp inside the 66 dp safe zone of the 108 dp
canvas, optically centred. No gradient, border, shadow or inner tile. The
monochrome layer (Android 13 themed icons) is the same outlines in one colour.
If the full stop looks fussy at home-screen size, drop it for every app at once.

**Launch screen:** canvas colour on every platform, so nothing flashes white.

## Accessibility floor

- Touch targets at least 48 × 48 dp.
- Text at least 4.5:1 against its background (the token pairs above all pass).
- Everything fits at 2× text on a 320–360 dp phone: wrap or stack, never clip
  or shrink.
- Keyboard focus shows a 2 dp sand outline 2 dp outside the control; pointer
  input hides it.
- Every control has a semantic label and action; charts give a one-line
  screen-reader summary; live changes (a rating, an undo) are announced.
- Colour never carries meaning alone.

## Using this in an app

- **Flutter:** depend on `house_style` from this repository, pinned to a commit.
  It provides the tokens, theme, fonts, navigation scaffolding and generic
  widgets. Apps add only their own screens and data widgets.
- **Anything else** (TypeScript, Kotlin): read `tokens.json`; `css/tokens.css`
  is generated from it for web pages.
- Each app keeps one short app-specific page for what is only its own (Track's
  sleep-stage colours, Recall's study layout). It never restates or overrides
  this sheet.
