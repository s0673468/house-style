# house-style

The shared look of German's apps (Recall, Track and every future app): one
written style sheet, one values file any language can read, and a Flutter kit
built from them.

- [`STYLE.md`](STYLE.md): what the style is and how to use it.
- [`tokens.json`](tokens.json): the values. Change them here first.

Apps depend on this repository pinned to a commit.

## Launcher icons

Install `rsvg-convert` and run `python3 -m pip install -r tool/icons/requirements.txt` in a Python virtual environment.
Run `python3 tool/icons/make_icon.py R icons/R` with your app’s initial. Copy the generated `android/` contents into the app’s `src/main/res/` and use `@mipmap/ic_launcher` and `@mipmap/ic_launcher_round` in its manifest. See the [Recall and Track preview](icons/preview.png).
