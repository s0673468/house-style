# house-style

The shared look of German's apps (Recall, Track and every future app): one
written style sheet, one values file any language can read, and a Flutter kit
built from them.

- [`STYLE.md`](STYLE.md): what the style is and how to use it.
- [`tokens.json`](tokens.json): the values. Change them here first.
- [`tokens.schema.json`](tokens.schema.json) validates the values file.
- [`tool/generate.dart`](tool/generate.dart) generates the Dart and CSS mirrors.
- [`css/`](css/) is for web pages: [`tokens.css`](css/tokens.css) has the values,
  [`house.css`](css/house.css) the parts, and [`parts.html`](css/parts.html)
  shows the markup of each one. Copy the whole folder, fonts included.
- [`flutter/`](flutter/) contains the Flutter package, bundled fonts and tests.
  See [package setup](flutter/README.md) for use in an app.

- [readcheck](tool/readcheck/README.md) checks replies, status lines, and reports.

Apps depend on this repository pinned to a commit.

## Launcher icons

Install `rsvg-convert` and run `python3 -m pip install -r tool/icons/requirements.txt` in a Python virtual environment.
Run `python3 tool/icons/make_icon.py R icons/R` with your app’s initial. Copy the generated `android/` contents into the app’s `src/main/res/` and use `@mipmap/ic_launcher` and `@mipmap/ic_launcher_round` in its manifest. See the [Recall and Track preview](icons/preview.png).
