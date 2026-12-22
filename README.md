# house-style

The shared look of German's apps, version 2, "night shore": one written style
sheet, one values file any language can read, and the same parts for Flutter,
Jetpack Compose and web pages.

- [`STYLE.md`](STYLE.md): what the style is and how to use it.
- [`tokens.json`](tokens.json): the values. Change them here first.
- [`tokens.schema.json`](tokens.schema.json) validates the values file.
- [`tool/generate.dart`](tool/generate.dart) writes the values into
  the Dart, CSS and Kotlin files.
- [`css/`](css/) is for web pages: [`tokens.css`](css/tokens.css) has the values,
  [`house.css`](css/house.css) the parts, and [`parts.html`](css/parts.html)
  shows the markup of each one. Copy the whole folder, fonts included.
- [`compose/`](compose/) is for Jetpack Compose: [`House.kt`](compose/House.kt) is
  one file with the values and the parts, and
  [`HouseTest.kt`](compose/HouseTest.kt) its tests. Copy both, and the fonts named
  at the top of the first.
- [`flutter/`](flutter/) contains the Flutter package, bundled fonts and tests.
  See [package setup](flutter/README.md) for use in an app.

- [readcheck](tool/readcheck/README.md) checks replies, status lines, and reports.

Flutter apps depend on this repository pinned to a commit. The others copy the
files and note the commit they came from. Fix a part here first, then copy it
again.

## Launcher icons

Install `rsvg-convert` and run `python3 -m pip install -r tool/icons/requirements.txt` in a Python virtual environment.
Run `python3 tool/icons/make_icon.py R icons/R` with your app’s initial. Copy the generated `android/` contents into the app’s `src/main/res/` and use `@mipmap/ic_launcher` and `@mipmap/ic_launcher_round` in its manifest. See the [Recall, Track and Pause preview](icons/preview.png).
