# house_style

The [house style](../STYLE.md) as a dark Flutter theme and a small set of parts.

Pin the dependency to a commit in your app's `pubspec.yaml`.

```yaml
dependencies:
  house_style:
    git:
      url: https://github.com/s0673468/house-style.git
      path: flutter
      ref: <commit>
```

## A first page

```dart
Future<void> main() async {
  await HouseOpening.prepare();
  loadHouseReadingFont(); // Only when the app sets reading text (STIX Two Text).
  runApp(MaterialApp(
    theme: buildHouseTheme(),
    builder: (_, page) => HouseOpening(name: 'Journal', child: page!),
    home: const Home(),
  ));
}

HouseFrame(
  name: HouseName(
    'Journal',
    dot: syncing ? HouseDot.working : HouseDot.still,
    says: syncing ? 'Getting this morning’s entries.' : null,
  ),
  places: const ['Today', 'Entries', 'Trends'],
  current: place,
  onPlace: (index) => setState(() => place = index),
  action: HouseMainButton(label: 'Write today', onPressed: write),
  body: ListView(
    padding: EdgeInsets.symmetric(
      horizontal: HouseRoom.margin(MediaQuery.sizeOf(context).width),
    ),
    children: [
      HouseTopRow(trailing: HouseMoreButton(onPressed: more)),
      // The page.
    ],
  ),
);
```

`HouseFrame` puts the name, the words and the main action in their fixed
places, on a phone, folded or unfolded, and on a laptop. The body runs to the top edge, so give
it no top `SafeArea`, and starts with a `HouseTopRow`.

## The parts

| Part | Widget |
| --- | --- |
| The name and its dot | `HouseName`, `HouseDot`, `HouseTopRow`, `HouseMoreButton` |
| A pushed page's first row | `HousePushedHeader` |
| Words along the bottom, or at the left | `HouseFrame`, `HouseWordsBar`, `HouseWordsSide` |
| The main button and its place | `HouseMainButton`, `HouseUnderAction`, `HouseFoot` |
| The room of an unfolded phone: margin and larger reading text | `HouseRoom` |
| Two pages side by side, on a laptop | `HouseTwoPages` |
| The main button in parts | `HouseSplitStrip`, `HouseSplitPart` |
| Chosen and unchosen words | `HouseChoiceChip`, `HouseSegmented`, `HouseChoiceTile`, `HouseChoiceTileGrid`, `HouseCountTile` |
| Open sections and hairlines | `HouseSection`, `HouseRuledRow`, `HouseDisclosureRow`, `HouseSectionLabel` |
| A lifted object and a sheet | `HouseObject`, `showHouseSheet` |
| The big thin number | `HouseBigNumber` |
| Small measured numbers | `HouseStatStrip`, `HouseStat` |
| The sea line | `HouseSeaLine`, `HouseUsual`; `HouseSeaLinePainter` for a chart with its own axes |
| The way of opening | `HouseOpening` |
| Loading, empty, error | `HouseLoadingSkeleton`, `HouseEmptyState`, `HouseErrorState`, `HouseStatusBanner` |

- **The name.** `says` is one plain sentence. Give it whenever the dot is
  `needsYou`. Tapping the name shows it, with an optional button (`fixLabel`,
  `onFix`). A screen reader hears "Journal, needs you" and the sentence.
- **A page without a frame,** such as a full-screen exercise: put
  `HouseTopRow(name: …)` at the top of the page and `HouseFoot(action: …,
  under: …)` in `Scaffold.bottomNavigationBar`.
- **A sheet on a wide window.** Pass `under:`, the context of the button that was
  tapped, to `showHouseSheet`. From 600 wide the sheet then opens under that
  button instead of over the page. The name's own sentence already does. A
  `Builder` around the button gives you its context:
  `Builder(builder: (button) => HouseMoreButton(onPressed: () =>
  showHouseSheet(context, under: button, builder: …)))`.
- **Two pages.** When `HouseTwoPages.fit(context)` is true, put both in a
  `HouseTwoPages` below the `HouseTopRow` and give the main action to it instead
  of to the frame. The button then stands under the page it acts on: the second,
  or the first with `actionUnderFirst`.
- **The sea line** needs a `summary` for screen readers. A missing value is
  `null` and leaves a gap. Give it a `seenKey` when it can scroll away and come
  back, so it draws itself only once.
- **The opening** plays once per cold start. Set `enabled: false` when a
  notification or a link opened the app. Give the Android launch screen the
  ground colour and the launcher foreground from [`icons/`](../icons) as its
  icon. The opening starts from exactly that picture.
- **`HouseOpening.prepare()`** makes the opening wait until Android has taken its
  launch screen away, two seconds at most. Without it the start stays hidden. The
  package brings a small Android plugin for this. An app that registers its
  plugins by hand adds `house.style.HouseStylePlugin()`. An app that sets
  `splashScreen.setOnExitAnimationListener` itself has to stop doing so, because
  Android keeps only one.
- **Reading text** uses `HsType.reading`, `readingTitle` and `readingStrong`.
  The font is loaded by `loadHouseReadingFont()` and not declared in the
  pubspec, because a web app downloads every declared font before its first
  frame.
- `HouseFormat` takes English calendar fields as provided. Pass the reference
  `now` from the same calendar for relative dates or a different year.

## Moving from version 1

The old names still compile: `HouseScaffold`, `HouseBottomBar`, `HouseRail`,
`HouseDestination`, `HousePageHeader`, `HousePanel`, `HouseDisplayNumber`,
`HsColors.canvas` and the other version 1 colours, `HsType.pageTitle`,
`HsRadius.panel` and so on. After changing the commit an app builds and already
wears the new look. Then:

1. Replace `HouseScaffold` with `HouseFrame`, and the `HousePageHeader` on each
   tab with `HouseTopRow`. The name takes the place of the page title.
2. Move the one main action into `HouseFrame.action`.
3. Move sync lines, "updated" lines and badges into the name's dot and `says`,
   and drop `HousePendingLine`.
4. Take panels away from around sections. Keep `HouseObject` for things: a
   sheet, a tile, one card. Never one inside another.
5. Draw measured lines with `HouseSeaLine`, and keep sand out of charts.
6. Add `HouseOpening` and `HouseOpening.prepare()`, and copy the new launcher icon.

What behaves differently:

- **Fonts.** DM Sans is one variable file, `fonts/DMSans.ttf`. The files
  `DMSans-Regular.ttf`, `-Medium` and `-SemiBold` are gone. A test that loads
  them by name loads `packages/house_style/fonts/DMSans.ttf` once instead.
- **Copied text styles.** A style now also carries `fontVariations`. Code that
  builds a new `TextStyle` from an old one's fields must copy that field, or use
  `copyWith`.
- **Navigation.** Icons in `HouseDestination` are optional and no longer drawn.
  The side column is `HsRail.width` or wider, and starts at 600.
- **Page margin** is 22, was 20. The bar is 84 high and already includes the
  gesture area.
- **Panels, fields and quiet buttons** are filled and have no outline.
- **`HouseStat`** shows its label above the value, and the value is sea colour.
- **Colours** moved. Tests that compare with a hex value need the new one; tests
  that compare with a token keep working.

## Working on the kit

Run `dart run tool/generate.dart` from the repository root after editing
`tokens.json`. Run `flutter analyze` and `flutter test` from this directory.

Set `HOUSE_STYLE_BOARDS` to a directory and run `flutter test` to get pictures
of the parts, two first pages at 100% and 200% text, and the opening. Set
`HOUSE_STYLE_SHEET` to a PNG path for one long sheet with everything else.
