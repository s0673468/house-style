import base64
import json
import random
import shutil
import struct
import subprocess
import sys
import tempfile
import unittest
import zlib
from pathlib import Path
from unittest.mock import patch

from tool.readcheck import readcheck


HERE = Path(__file__).resolve().parent
FIXTURES = HERE / "fixtures"
NOW = readcheck.parse_iso("2026-12-10T10:00Z")
DARK_STYLE = "body { color: #eee; background: #12151b; print-color-adjust: exact; }"


def fixture(name):
    return (FIXTURES / name).read_text(encoding="utf-8")


def signatures(findings):
    return [(item.severity, item.rule) for item in findings]


def rules(findings):
    return [item.rule for item in findings]


def html(body="", css=DARK_STYLE, head=""):
    return f"<!doctype html><html><head><style>{css}</style>{head}</head><body>{body}</body></html>"


def chunk(name, data):
    return struct.pack(">I", len(data)) + name + data + struct.pack(">I", zlib.crc32(name + data))


def make_png(width, rows, kind=6, depth=8, palette=b"", transparency=b"", filters=None):
    header = struct.pack(">IIBBBBB", width, len(rows), depth, kind, 0, 0, 0)
    parts = [chunk(b"IHDR", header)]
    if palette:
        parts.append(chunk(b"PLTE", palette))
    if transparency:
        parts.append(chunk(b"tRNS", transparency))
    channels = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}[kind]
    previous = bytes(len(rows[0]))
    encoded = bytearray()
    for index, row in enumerate(rows):
        method = filters[index] if filters is not None else 0
        encoded.append(method)
        for column, value in enumerate(row):
            left = row[column - channels] if column >= channels else 0
            above = previous[column]
            corner = previous[column - channels] if column >= channels else 0
            # Use the Paeth estimate's closest neighbor, preferring left then above.
            nearest = min((left, above, corner), key=lambda neighbor: abs(left + above - corner - neighbor))
            predictor = (0, left, above, (left + above) // 2, nearest)[method]
            encoded.append((value - predictor) % 256)
        previous = row
    parts.extend([chunk(b"IDAT", zlib.compress(encoded)), chunk(b"IEND", b"")])
    return readcheck.PNG_SIGNATURE + b"".join(parts)


def solid_png(width, height, pixel):
    return make_png(width, [bytes(pixel) * width] * height)


def make_pdf(*colors):
    """Make a small PDF with a full-page grayscale rectangle per page."""
    objects = [b"<< /Type /Catalog /Pages 2 0 R >>"]
    kids = " ".join(f"{3 + index * 2} 0 R" for index in range(len(colors)))
    objects.append(f"<< /Type /Pages /Kids [{kids}] /Count {len(colors)} >>".encode())
    for index, gray in enumerate(colors):
        page = (f"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 72 72] "
                f"/Resources << >> /Contents {4 + index * 2} 0 R >>")
        drawing = f"{gray} g 0 0 72 72 re f\n".encode()
        objects += [page.encode(), f"<< /Length {len(drawing)} >>\nstream\n".encode() + drawing + b"endstream"]
    data = bytearray(b"%PDF-1.4\n")
    offsets = [0]
    for index, obj in enumerate(objects, 1):
        offsets.append(len(data))
        data.extend(f"{index} 0 obj\n".encode() + obj + b"\nendobj\n")
    xref = len(data)
    data.extend(f"xref\n0 {len(offsets)}\n0000000000 65535 f \n".encode())
    for offset in offsets[1:]:
        data.extend(f"{offset:010d} 00000 n \n".encode())
    data.extend(f"trailer\n<< /Size {len(offsets)} /Root 1 0 R >>\nstartxref\n{xref}\n%%EOF\n".encode())
    return bytes(data)


class ReplyTests(unittest.TestCase):
    def check(self, text, **kwargs):
        return readcheck.check_reply(text, NOW, **kwargs)

    def test_reply_fixtures(self):
        cases = {
            "good-reply.md": [],
            "long-sentence.md": [("ERROR", "sentence-long")],
            "early-ids.md": [("WARN", "ids-early")] * 2,
            "question.md": [("ERROR", "sr-count"), ("ERROR", "sr-question")],
            "approval.md": [("ERROR", "sr-approval")],
            "four-offers.md": [("ERROR", "sr-count")],
            "missing-offers.md": [("ERROR", "sr-missing")],
        }
        for name, expected in cases.items():
            with self.subTest(name=name):
                self.assertEqual(signatures(self.check(fixture(name))), expected)

    def test_suggestion_rules(self):
        reply = ("Done.\n\n**Suggested replies**\n\n1) I'll open the report\n"
                 "2) " + "word " * 19 + "\n\nA final note.")
        self.assertEqual(
            signatures(self.check(reply)),
            [("ERROR", "sr-not-last"), ("WARN", "sr-agent-voice"), ("WARN", "sr-long")],
        )
        self.assertEqual(rules(self.check("Done.\n\nSuggested replies:\n\n1. Open it\n3. Print it")), ["sr-count"])
        self.assertEqual(rules(self.check("Done.\n\nSuggested replies:\n\n1. Open it\n2. Do you want me to print it?")), ["sr-question"])
        # The reader's own question or request is a fine offer (a real case: "Why is the brake still closed?").
        self.assertEqual(rules(self.check("Done.\n\nSuggested replies:\n\n1. Open it\n2. Why is it still red?\n3. Can you print it")), [])

    def test_board_line_prefix_is_not_prose(self):
        line = ("- 2026-12-02T10:00Z [DONE topic=Track link=https://example.com/org/repo/pull/977] "
                "The Bedtime card is on your phone.")
        self.assertEqual(rules(readcheck.check_line(line, NOW)), [])

    def test_ids_tucked_at_the_end_pass(self):
        line = ("- 2026-12-09T22:00Z [DONE topic=Track] Backups are sturdier. They run when the sync fails. "
                "The old route is gone. Changes: #964, #965, #968, #973, #975.")
        self.assertEqual(rules(readcheck.check_line(line, NOW)), [])
        early = "- 2026-12-09T22:00Z [DONE topic=Track] Merged as 4e5713461b19 in ~/Code/x. It works."
        self.assertEqual(rules(readcheck.check_line(early, NOW)), ["ids-early", "ids-early"])
        middle = "Done. It works. Changes: #964, #965, #968, #973. Then more text follows here."
        self.assertIn("dense", rules(readcheck.check_line(middle, NOW)))

    def test_links_are_not_paths_or_jargon(self):
        reply = ("Desk: https://example.com/artifact/AbC123def456/api\n\nAll good today.\n\n"
                 "Suggested replies:\n\n1. Open the Desk\n2. Show me yesterday")
        self.assertEqual(rules(self.check(reply)), [])

    def test_bold_lead_label_is_not_part_of_the_sentence(self):
        body = " ".join(["word"] * 38)
        reply = f"**What was not checked:** {body}.\n\nSuggested replies:\n\n1. Open it\n2. Print it"
        self.assertEqual(signatures(self.check(reply)), [("WARN", "sentence-long")])

    def test_short_status_exception_and_fenced_heading(self):
        self.assertEqual(rules(self.check("Done.")), [])
        self.assertEqual(rules(self.check("word " * 41)), ["sentence-long", "sr-missing"])
        text = "The page is ready.\n\nUse the link below.\n~~~md\nSuggested replies:\n1. Print it\n~~~"
        self.assertEqual(rules(self.check(text)), ["sr-missing"])

    def test_sentences_lists_fences_and_tables(self):
        samples = (
            ("Done.\n\n" + "word " * 29, [("WARN", "sentence-long")]),
            ("Done.\n\nOne. Two. Three. Four. Five.", [("WARN", "paragraph-long")]),
            ("\n".join("- One. Two. Three." for _ in range(4)), []),
            ("Done.\n\n```sh\n" + "word " * 90 + "\n```", []),
            ("Done.\n\nLabel | Notes\n--- | ---\n" + "word " * 90 + "| #4 #6 #9 #12", [("WARN", "dense")]),
        )
        ending = "\n\nSuggested replies:\n\n1. Open it\n2. Print it"
        for text, expected in samples:
            with self.subTest(text=text[:50]):
                self.assertEqual(signatures(self.check(text + ending)), expected)

    def test_density_and_inline_code(self):
        results = readcheck.check_line("- #15 v1.2.3+4 1b3c5de #17.\n- #11 #12 #13 #14 #15 #16 #17.", NOW)
        self.assertEqual(signatures(results), [("WARN", "ids-early"), ("WARN", "dense"), ("ERROR", "dense")])
        self.assertEqual(rules(self.check("Use ``#11 #22 #33 #44 schema``.")), [])
        self.assertEqual(rules(self.check("Use `docs/example.md`.")), ["ids-early"])
        self.assertEqual(rules(self.check("Use abcdefa, 1234567, and words.")), [])

    def test_line_glossary_applies_to_every_line_and_stays_local(self):
        text = "- A widget.\n- A widget."
        self.assertEqual(rules(readcheck.check_line(text, NOW, iter(["widget"]))), ["jargon", "jargon"])
        self.assertEqual(rules(readcheck.check_line(text, NOW)), [])

    def test_jargon_and_explanations(self):
        text = "The API and cli use the same payload. The runtime uses regex. The API is stable."
        self.assertEqual(rules(self.check(text)), ["jargon"] * 5 + ["jargon-heavy"])
        for text in (
            "The CLI (a tool you type into) is open.",
            "The API is up, which means the apps can share data.",
            "The payload is small, i.e. the message has little data.",
            "The linter, meaning the tool that checks style, ran.",
            "The clipped recipe was replanted.",
        ):
            self.assertEqual(rules(self.check(text)), [])
        self.assertEqual(rules(self.check("The example uses a widget.", jargon_extra=("widget",))), ["jargon"])

    def test_reader_name_and_possessives(self):
        self.assertEqual(rules(self.check("Ana can open it on her phone.", readers=("Ana",))), ["third-person"] * 2)
        self.assertEqual(rules(self.check("Nia can open it on their current laptop.", readers=("Ana", "Nia"))),
                         ["third-person"] * 2)
        self.assertEqual(rules(self.check("Ana can open it on her phone.")), [])
        for text in (
            '“Ana can open it” was the example on her phone.',
            '"Ana" is the label on her phone.',
            "Use the `Ana` sample on her phone.",
            "Analysts can open it on their phone.",
            "> Ana can open it on her phone.",
        ):
            with self.subTest(text=text):
                self.assertNotIn("third-person", rules(self.check(text, readers=("Ana",))))


class TimeTests(unittest.TestCase):
    def test_weekdays(self):
        for text in ("Thursday 2026-12-10", "Thursday 10 Dec 2026", "Thu 2026-12-10", "2026-12-10, Thursday"):
            self.assertEqual(rules(readcheck.check_line(text, NOW)), [])
        for text in ("Friday 2026-12-10", "Fri 10 December 2026"):
            self.assertEqual(signatures(readcheck.check_line(text, NOW)), [("ERROR", "time-weekday")])

    def test_offsets(self):
        for text in ("09:00 UTC (06:00 BRT)", "09:00Z (06:00 BRT)", "23:00Z (00:00 CET)", "22:30 UTC (01:30 MSK)"):
            self.assertEqual(rules(readcheck.check_line(text, NOW)), [])
        self.assertEqual(signatures(readcheck.check_line("09:00 UTC (05:00 BRT)", NOW)), [("ERROR", "time-offset")])
        self.assertEqual(rules(readcheck.check_line("2026-12-10 09:00 UTC (05:00 BRT)", NOW)), ["time-offset"])

    def test_future_and_invalid(self):
        cases = {
            "Merged at 2026-12-10T23:00Z": [("WARN", "time-future")],
            "Finished at 2026-12-10T09:00-03:00": [("WARN", "time-future")],
            "Started 2026-12-11": [("WARN", "time-future")],
            "Finished at 2026-12-10T10:15Z": [],
            "The next run is 2026-12-10T23:00Z": [],
            "2026-02-30": [("ERROR", "time-invalid")],
            "13:61": [("ERROR", "time-invalid")],
            "24:30": [("ERROR", "time-invalid")],
            "2026-12-10T14:00+10:70": [("ERROR", "time-invalid")],
            "2026-12-10T24:30Z": [("ERROR", "time-invalid")],
            "`2026-02-30`": [("ERROR", "time-invalid")],
            "2026-12-10T10:00:00.9+0000": [],
        }
        for text, expected in cases.items():
            with self.subTest(text=text):
                self.assertEqual(signatures(readcheck.check_line(text, NOW)), expected)


class HTMLTests(unittest.TestCase):
    def test_reports(self):
        cases = {
            "dark.html": [],
            "white.html": ["html-light-bg", "html-print"],
            "light-print.html": ["html-print"],
        }
        for name, expected in cases.items():
            with self.subTest(name=name):
                self.assertEqual(rules(readcheck.check_html(fixture(name))), expected)

    def test_contrast_print_and_scheme(self):
        for css, expected in (
            ("body { color: #333; background: #111; print-color-adjust: exact }", ["html-contrast", "html-print"]),
            ("body { color: #eee; background: #101010 }", ["html-print"]),
            ("body { color: #eee; background: #101010 } @media print { body { background: #111 } }", []),
            (DARK_STYLE + "@media(prefers-color-scheme: light) { body { background: #fff } }", ["html-light-scheme"]),
            ("html { color-scheme: dark; print-color-adjust: exact }", []),
            ("html { color-scheme: light dark; print-color-adjust: exact }", ["html-light-bg", "html-print"]),
            ("* { -webkit-print-color-adjust: exact } body { background: #111; color: #eee }", []),
            (DARK_STYLE + '@media print { body { color: #111 } }', ["html-print"]),
        ):
            with self.subTest(css=css):
                self.assertEqual(rules(readcheck.check_html(html(css=css))), expected)
        meta = '<meta name="color-scheme" content="dark">'
        self.assertEqual(rules(readcheck.check_html(html(css="html { print-color-adjust: exact }", head=meta))), [])

    def test_css_cascade_colors_and_variables(self):
        examples = (
            """<style>html { background: navy; --ink: #eee; print-color-adjust: exact }
               body { color: var(--ink) }</style><body style="background: rgba(255, 255, 255, .1)">""",
            """<style>body { background: white; color: white; print-color-adjust: exact }
               body.note { background: hsla(225deg 30% 10% / 100%); }</style><body class="note">""",
            """<style>html { --base: #123f; --paper: var(--base) }
               body { --base: white; background: var(--paper); color: #f5f5f5ff;
               -webkit-print-color-adjust: exact }</style><body>""",
            """<style>body { background: #12151b !important; color: white;
               print-color-adjust: exact }</style><body style="background: white">""",
            """<style>html { --a: var(--b); --b: var(--a) }
               body { background: var(--a, rgb(0% 0% 0%)); color: white;
               print-color-adjust: exact }</style><body>""",
        )
        for example in examples:
            with self.subTest(example=example):
                self.assertEqual(rules(readcheck.check_html(example)), [])
        transparent = "body { background: #0002; color: black; print-color-adjust: exact }"
        self.assertIn("html-light-bg", rules(readcheck.check_html(html(css=transparent))))

    def test_property_style_dark_and_light_backgrounds(self):
        generated = random.Random(59)
        for _ in range(24):
            dark = "".join(generated.choice("0123") for _ in range(3))
            light = "".join(generated.choice("def") for _ in range(3))
            with self.subTest(dark=dark, light=light):
                css = f"body {{ background: #{dark}; color: #{light}; print-color-adjust: exact; }}"
                self.assertEqual(rules(readcheck.check_html(html(css=css))), [])
                css = f"body {{ background: #{light}; color: #{dark}; print-color-adjust: exact; }}"
                self.assertIn("html-light-bg", rules(readcheck.check_html(html(css=css))))

    def test_plotly_and_vega(self):
        cases = (
            ('<script>Plotly.newPlot("sample", [{x: [1, 2], name: "One, two"}]);</script>', ["html-chart-light"]),
            ('<script>const layout = {paper_bgcolor: "#101010", plot_bgcolor: "#151515"};'
             'Plotly.newPlot("sample", [], layout);</script>', []),
            ('<script>Plotly.newPlot("sample", [], {template: "plotly_dark"});</script>', []),
            ('<script>const note = "Plotly.newPlot()";</script>', []),
            ('<script>Plotly.newPlot("sample", [], {template: {layout: {paper_bgcolor: "#112", plot_bgcolor: "#001"}}});</script>', []),
            ('<script type="application/json">{"layout": {"paper_bgcolor": "#111", "plot_bgcolor": "#eee"}}</script>', ["html-chart-light"]),
            ('<script type="application/vnd.vegalite.v5+json">{"mark": "bar", "background": "#111"}</script>', []),
            ('<script type="application/json">{"$schema": "/schema/vega-lite/v5.json", "mark":"bar"}</script>', ["html-chart-light"]),
            ('<script>vegaEmbed("#sample", {mark: "bar", background: "white"});</script>', ["html-chart-light"]),
        )
        for body, expected in cases:
            with self.subTest(body=body):
                self.assertEqual(rules(readcheck.check_html(html(body))), expected)

    def test_svg_png_and_external(self):
        white = base64.b64encode(solid_png(151, 2, (255, 255, 255, 255))).decode()
        small = base64.b64encode(solid_png(150, 2, (255, 255, 255, 255))).decode()
        body = (
            '<svg width="12" height="12"><rect width="4" height="4" fill="black"/>'
            '<rect width="12" height="12" fill="#eee"/></svg>'
            '<svg style="background: rgb(245 245 245)"></svg>'
            f'<img src="data:image/png;base64,{white}"><img src="data:image/png;base64,{small}">'
        )
        self.assertEqual(rules(readcheck.check_html(html(body))), ["html-chart-light"] * 3)
        head = '<script src="https://example.com/sample.js"></script><link rel="stylesheet" href="//example.com/sample.css">'
        css = '@import "https://example.com/report.css"; @font-face {src:url(https://example.com/sample.woff2)}'
        self.assertEqual(rules(readcheck.check_html(html(css=css + DARK_STYLE, head=head))), ["html-external"] * 4)


class ImageTests(unittest.TestCase):
    def test_png_dark_light_alpha_and_border(self):
        for rgba, expected in (
            ((16, 16, 16, 255), []),
            ((255, 255, 255, 255), ["image-light"]),
            ((0, 0, 0, 0), ["image-light"]),
        ):
            with self.subTest(rgba=rgba):
                self.assertEqual(rules(readcheck.check_image(solid_png(4, 4, rgba), "png")), expected)
        rows = [bytes([255] * 32)] * 32
        rows[1:-1] = [bytes([255] + [0] * 30 + [255])] * 30
        result = list(readcheck.check_image(make_png(32, rows, kind=0)))
        self.assertEqual(rules(result), ["image-light"])
        self.assertIn("border", result[0].message)

    def test_all_five_filters_and_png_color_modes(self):
        rng = random.Random(31)
        for kind, channels in ((0, 1), (2, 3), (3, 1), (4, 2), (6, 4)):
            rows = [bytes(rng.randrange(2 if kind == 3 else 256) for _ in range(8 * channels)) for _ in range(5)]
            kwargs = {"palette": b"\x12\x13\x14\xff\xff\xff", "transparency": b"\xff\x00"} if kind == 3 else {}
            with self.subTest(kind=kind):
                plain = make_png(8, rows, kind, **kwargs)
                filtered = make_png(8, rows, kind, filters=range(5), **kwargs)
                self.assertEqual(readcheck.png_levels(plain), readcheck.png_levels(filtered))
        for kind, row, transparency in ((0, b"\0", b"\0\0"), (2, b"\0\0\0", bytes(6)), (4, b"\0\0", b"")):
            self.assertEqual(rules(readcheck.check_image(make_png(1, [row], kind, transparency=transparency))),
                             ["image-light"])

    def test_svg_background(self):
        examples = (
            ('<svg viewBox="0 0 32 24"><rect width="32" height="24" fill="black"/></svg>', []),
            ('<svg><rect width="100%" height="100%" fill="white"/></svg>', ["image-light"]),
            ('<svg viewBox="0 0 32 24"><rect width="16" height="24" fill="black"/></svg>', ["image-light"]),
            ('<svg><style>svg { background: #111 }</style></svg>', []),
            ('<svg><style>rect.bg { fill: #111 }</style><rect class="bg" width="100%" height="100%"/></svg>', []),
            ('<svg></svg>', ["image-light"]),
            # Real case: a transparent full-size hover area is not a background; the file is still transparent.
            ('<svg viewBox="0 0 220 26"><rect width="220" height="26" fill="transparent"/></svg>', ["image-light"]),
        )
        for data, expected in examples:
            with self.subTest(svg=data):
                self.assertEqual(rules(readcheck.check_image(data.encode())), expected)

    def test_inline_svg_with_transparent_hover_area_on_dark_page(self):
        page = ('<style>html{background:#181a1c;color:#eee;print-color-adjust:exact}</style>'
                '<svg viewBox="0 0 220 26"><circle r="5" fill="#338ced"/>'
                '<rect x="0" y="0" width="220" height="26" fill="transparent" class="hit"/></svg>')
        self.assertEqual(rules(readcheck.check_html(page)), [])

    def test_unsupported_png_without_converter(self):
        png = make_png(1, [b"\x00"], kind=0, depth=1)
        with patch.object(readcheck.shutil, "which", return_value=None):
            self.assertEqual(signatures(readcheck.check_image(png)), [("WARN", "image-unchecked")])

    @unittest.skipUnless(shutil.which("magick"), "magick is optional")
    def test_optional_png_converter(self):
        png = make_png(8, [b"\xff"] * 8, kind=0, depth=1)
        self.assertEqual(rules(readcheck.check_image(png)), ["image-light"])


class PDFTests(unittest.TestCase):
    @unittest.skipUnless(shutil.which("pdftoppm"), "pdftoppm is optional")
    def test_pdf_pages_and_limit(self):
        findings = list(readcheck.check_pdf(make_pdf(0, 1, 0, 0, 1, 1)))
        self.assertEqual(rules(findings), ["pdf-light", "pdf-light"])
        self.assertEqual([result.excerpt for result in findings], ["Page 2", "Page 5"])
        self.assertEqual(rules(readcheck.check_pdf(make_pdf(0))), [])

    def test_pgm_preserves_binary_pixels(self):
        data = b"P5\n# comment\n2 1\n255\n\x0a\x20P5\n1 1\n65535\n\x01\x00"
        results = [(width, height, maximum, list(pixels))
                   for width, height, maximum, pixels in readcheck.pgm_images(data)]
        self.assertEqual(results, [(2, 1, 255, [10, 32]), (1, 1, 65535, [256])])

    def test_pdf_without_renderer(self):
        with patch.object(readcheck.shutil, "which", return_value=None):
            self.assertEqual(signatures(readcheck.check_pdf(b"")), [("WARN", "pdf-unchecked")])


class CLITests(unittest.TestCase):
    def run_cli(self, *args, stdin=None):
        return subprocess.run([sys.executable, str(HERE / "readcheck.py"), *map(str, args)],
                              input=stdin, capture_output=True, text=True)

    def test_text_and_json_outputs(self):
        result = self.run_cli("auto", FIXTURES / "question.md")
        self.assertEqual(result.returncode, 1)
        self.assertIn("ERROR sr-question:", result.stdout)
        self.assertEqual(result.stdout.splitlines()[-1], "readcheck: 2 errors, 0 warnings, score 6")
        result = self.run_cli("auto", FIXTURES / "question.md", "--json", "--warn-only")
        self.assertEqual(result.returncode, 0)
        report = json.loads(result.stdout)
        self.assertEqual((report["errors"], report["warnings"], report["score"]), (2, 0, 6))
        self.assertEqual(report["findings"][1]["rule"], "sr-question")

    def test_stdin_clock_reader_and_unreadable_file(self):
        result = self.run_cli("reply", "-", "--reader", "Ana", "--reader", "Nia",
                              "--now", "2026-12-10T10:00Z", stdin="Nia merged at 2026-12-10T23:00Z.")
        self.assertEqual(result.returncode, 0)
        self.assertIn("WARN third-person:", result.stdout)
        self.assertIn("WARN time-future:", result.stdout)
        result = self.run_cli("line", "--reader", "Ana", stdin="- Ana opened the report on her phone.")
        self.assertEqual(result.stdout.strip(), "readcheck: 0 errors, 0 warnings, score 0")
        result = self.run_cli("auto", FIXTURES / "absent.md")
        self.assertEqual(result.returncode, 2)
        self.assertIn("readcheck:", result.stderr)

    def test_jargon_file(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "terms.txt"
            path.write_text("widget\n\n", encoding="utf-8")
            result = self.run_cli("line", "--jargon-extra", path, stdin="The widget opened.")
        self.assertEqual(result.returncode, 0)
        self.assertIn("WARN jargon:", result.stdout)


if __name__ == "__main__":
    unittest.main()
