# House style

<!-- shared-rules:v1 -->
Shared rules, skills and helper roles load on their own from this machine's
global instructions. This file holds only what is special about this project.
A shared safety or approval rule wins over this file; for project facts, this
file wins.
<!-- /shared-rules -->

## What this is

Shared design values and components for Flutter, Compose and the web.
`STYLE.md` describes the design. `tokens.json` is the source of values.
The standalone writing and report checker lives in `tool/readcheck/`.

## How to run and check it

From the root, choose the smallest check for the change.

| Symptom | Check |
| --- | --- |
| Colours, spacing or fonts disagree | `dart run tool/generate.dart --check` |
| Flutter component regression | `cd flutter && flutter pub get && flutter test test/parts_test.dart` |
| Wrong wording or report warning | `python3 -m unittest tool/readcheck/test_readcheck.py` |
| Icon generation | Install `tool/icons/requirements.txt` in a virtual environment and run `python3 -m unittest tool/icons/test_make_icon.py` with `rsvg-convert` available |

For a single line, try `printf 'Saved.\n' | python3 tool/readcheck/readcheck.py line - --json`.
Exit 1 means a finding at error level and 2 means unreadable input.
Run `flutter analyze` and `flutter test` inside `flutter/` for package changes.

## What must not break

- Edit the source values, then run `dart run tool/generate.dart` and inspect
  all generated diffs. Keep `tokens.schema.json` and the checked outputs aligned.
- Keep the handwritten parts of `compose/House.kt` intact. Retain the font
  licences with distributed fonts.
- The checker treats reports as input. It never runs their scripts or fetches
  remote resources. Use invented text and local fixtures.

## How it ships

Flutter consumers pin a commit. Web and Compose consumers copy files and
record the source revision. A change here leaves those apps on their current
versions until they opt into a new revision.

## Skills this project leans on

Use `visual-acceptance` to check visible component changes in context.

## Where to look

- `tool/generate.dart` writes `css/tokens.css`, `flutter/lib/src/tokens.g.dart`
  and the values in `compose/House.kt`.
- `css/parts.html` demonstrates the web markup. `compose/HouseTest.kt` travels
  with the Compose source. Flutter checks include `test/tokens_drift_test.dart`.
- `tool/readcheck/README.md` describes input formats, scoring and optional
  image and PDF converters. Start with the matching example in `fixtures/` there.
