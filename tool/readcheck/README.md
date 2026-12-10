# readcheck

Check replies, status lines, and reports against the reader's standing rules.
Run it from the repository root with Python 3.9 or newer.

```sh
python3 tool/readcheck/readcheck.py reply reply.md
python3 tool/readcheck/readcheck.py line - < status.txt
python3 tool/readcheck/readcheck.py html report.html
python3 tool/readcheck/readcheck.py pdf report.pdf
python3 tool/readcheck/readcheck.py image chart.png
python3 tool/readcheck/readcheck.py auto report.html --json --warn-only
```

Use `-` or omit the file to read from standard input. `auto` uses the file
extension and treats standard input as a reply. Line mode checks each status
line on its own. For replies, repeat `--reader NAME` to flag references to the
reader by name. Use `--jargon-extra FILE` for additional terms, one per line.
Use `--now 2026-12-10T10:00Z` to check times against a fixed clock.

The score is three points per error and one per warning. The checker exits
with 1 for errors, 2 for unreadable input, and 0 otherwise. `--warn-only`
keeps the same findings and score while letting checks with errors exit 0.

HTML checks read local styles and embedded charts without running scripts or
opening external resources. They cover solid backgrounds and common selectors.
PNG checks support non-interlaced 8-bit images and can use ImageMagick for
other PNGs. PDF checks use `pdftoppm` to read up to five pages. A missing
converter produces a warning when its format needs it.

```sh
python3 -m unittest tool/readcheck/test_readcheck.py
```
