# house_style

A dark Flutter theme and generic widgets built from the [house style](../STYLE.md).

Pin the dependency to a commit in your app's `pubspec.yaml`.

```yaml
dependencies:
  house_style:
    git:
      url: https://github.com/s0673468/house-style.git
      path: flutter
      ref: <commit>
```

Import `package:house_style/house_style.dart`. Set `MaterialApp.theme` to
`buildHouseTheme()` and `MaterialApp.scrollBehavior` to
`const AppScrollBehavior()` if you need the web scroll behavior.
Use `HouseScaffold` for a responsive navigation shell and put
`HousePageHeader` inside the page's scrollable content. Supply labels, icons,
settings, authentication builders and data from the app. DM Sans is bundled.

`HouseChoiceTileGrid` uses three equal columns when they fit. At larger text
sizes it reduces the column count before a word would need to split.
`HouseFormat` takes English calendar fields as provided. Pass the reference
`now` from the same calendar when showing relative dates or a different year.

Run `dart run tool/generate.dart` from the repository root after editing
`tokens.json`. Run `flutter analyze` and `flutter test` from this directory.
To render the 412 dp kit sheet locally, set `HOUSE_STYLE_SHEET` to an absolute
PNG path and run `flutter test test/widgets_test.dart --plain-name 'renders the 412 dp kit sheet'`.
