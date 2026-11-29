from math import hypot
from pathlib import Path
import string
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest
from xml.etree import ElementTree

from fontTools.pens.boundsPen import BoundsPen
from fontTools.svgLib.path import parse_path
from fontTools.ttLib import TTFont
from PIL import Image, ImageChops, ImageColor

from tool.icons.make_icon import ANDROID_NS, ROOT, SVG_NS, load_style, outline


SCRIPT = Path(__file__).with_name("make_icon.py")
ANDROID = f"{{{ANDROID_NS}}}"
SVG = f"{{{SVG_NS}}}"
DENSITIES = (("mdpi", 48), ("hdpi", 72), ("xhdpi", 96), ("xxhdpi", 144), ("xxxhdpi", 192))


def asset_bytes(directory):
    return {p.relative_to(directory): p.read_bytes() for p in directory.rglob("*") if p.is_file()}


def bounds(path):
    pen = BoundsPen(None)
    parse_path(path, pen)
    return pen.bounds


class LauncherIconTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        directory = cls.enterClassContext(TemporaryDirectory())
        cls.generated = Path(directory)
        cls.style = load_style()
        for name in ("first", "second"):
            output = cls.generated / name
            for initial in "RT":
                subprocess.run([sys.executable, SCRIPT, initial, output / initial], check=True)
            subprocess.run([sys.executable, SCRIPT, "RT", output / "preview.png", "--preview"], check=True)

    def test_regeneration_is_byte_stable(self):
        first = asset_bytes(self.generated / "first")
        self.assertEqual(first, asset_bytes(self.generated / "second"))
        # Cairo versions can vary in antialiasing. Vector exports must match on every runner.
        for name, data in first.items():
            published = ROOT / "icons" / name
            self.assertTrue(published.is_file(), name)
            if name.suffix != ".png":
                self.assertEqual(data, published.read_bytes(), name)

    def test_cap_and_dot_fit_inside_safe_zone(self):
        inset = (self.style.canvas - self.style.safe_zone) / 2
        with TTFont(self.style.font) as font:
            for initial in string.ascii_uppercase:
                with self.subTest(initial=initial):
                    path = outline(initial, self.style, font)
                    left, top, right, bottom = bounds(path)
                    self.assertGreaterEqual(min(left, top), inset)
                    self.assertLessEqual(max(right, bottom), self.style.canvas - inset)
        for initial in "RT":
            with self.subTest(initial=initial):
                layer = self.generated / "first" / initial / "foreground.svg"
                path = ElementTree.parse(layer).getroot()[0].attrib["d"]
                # DM Sans has one final contour for the period.
                letter_path, dot_path = path.rsplit("M", 1)
                _, letter_top, letter_right, letter_bottom = bounds(letter_path)
                dot_left, _, _, dot_bottom = bounds("M" + dot_path)
                self.assertGreater(dot_left, letter_right)
                self.assertLessEqual(abs(dot_bottom - letter_bottom), 1.0)
                self.assertAlmostEqual(letter_bottom - letter_top, self.style.cap_height, delta=1)

    def test_layers_share_geometry_and_use_the_token_palette(self):
        for initial in "RT":
            with self.subTest(initial=initial):
                folder = self.generated / "first" / initial
                foreground = ElementTree.parse(folder / "foreground.svg").getroot()
                monochrome = ElementTree.parse(folder / "monochrome.svg").getroot()
                background = ElementTree.parse(folder / "background.svg").getroot()
                for layer in (foreground, monochrome, background):
                    self.assertEqual(layer.attrib["viewBox"], "0 0 108 108")
                    self.assertEqual(len(layer), 1)
                glyph, mono_glyph, canvas = foreground[0], monochrome[0], background[0]
                self.assertEqual(glyph.tag, f"{SVG}path")
                self.assertEqual(mono_glyph.tag, f"{SVG}path")
                self.assertEqual(canvas.tag, f"{SVG}rect")
                self.assertEqual(glyph.attrib["d"], mono_glyph.attrib["d"])
                self.assertEqual(glyph.attrib["fill"], self.style.foreground)
                self.assertEqual(mono_glyph.attrib["fill"], "#FFFFFF")
                self.assertEqual(canvas.attrib, {"fill": self.style.background, "width": "108", "height": "108"})
                for layer_name, path in (("foreground", glyph), ("monochrome", mono_glyph)):
                    vector = ElementTree.parse(folder / f"android/drawable/ic_launcher_{layer_name}.xml").getroot()
                    self.assertEqual(vector.attrib[f"{ANDROID}viewportWidth"], "108")
                    self.assertEqual(vector.attrib[f"{ANDROID}viewportHeight"], "108")
                    self.assertEqual(len(vector), 1)
                    self.assertEqual(vector[0].attrib[f"{ANDROID}pathData"], path.attrib["d"])
                    self.assertEqual(vector[0].attrib[f"{ANDROID}fillColor"], path.attrib["fill"])
                colors = ElementTree.parse(folder / "android/values/ic_launcher_background.xml").getroot()
                self.assertEqual(colors[0].text, self.style.background)
                for name in ("ic_launcher", "ic_launcher_round"):
                    adaptive = ElementTree.parse(folder / f"android/mipmap-anydpi-v26/{name}.xml").getroot()
                    self.assertEqual(adaptive.tag, "adaptive-icon")
                    self.assertEqual(
                        {layer.tag: layer.attrib[f"{ANDROID}drawable"] for layer in adaptive},
                        {
                            "background": "@color/ic_launcher_background",
                            "foreground": "@drawable/ic_launcher_foreground",
                            "monochrome": "@drawable/ic_launcher_monochrome",
                        },
                    )

    def test_raster_sizes_masks_and_palette(self):
        background = ImageColor.getrgb(self.style.background)
        foreground = ImageColor.getrgb(self.style.foreground)
        expected = {
            "web/icon-192.png": 192,
            "web/icon-512.png": 512,
            "web/icon-maskable-512.png": 512,
            "play-store/icon-512.png": 512,
        }
        for density, size in DENSITIES:
            expected[f"android/mipmap-{density}/ic_launcher.png"] = size
            expected[f"android/mipmap-{density}/ic_launcher_round.png"] = size

        for directory in (self.generated / "first", ROOT / "icons"):
            for initial in "RT":
                for name, size in expected.items():
                    with self.subTest(directory=directory, initial=initial, asset=name):
                        path = directory / initial / name
                        with Image.open(path) as image:
                            self.assertEqual(image.size, (size, size))
                            rgba = image.convert("RGBA")
                            if name.endswith("_round.png"):
                                self.assertEqual(rgba.getpixel((0, 0))[3], 0)
                                self.assertEqual(rgba.getpixel((size // 2, 1)), (*background, 255))
                                continue
                            self.assertEqual(rgba.getchannel("A").getextrema(), (255, 255))
                            self.assertEqual(rgba.getpixel((0, 0))[:3], background)
                            rgb = image.convert("RGB")
                            palette = {color for _, color in rgb.getcolors(65536)}
                            self.assertIn(foreground, palette)
                            for color in palette:
                                coverage = (color[0] - background[0]) / (foreground[0] - background[0])
                                self.assertTrue(0 <= coverage <= 1, color)
                                for value, canvas, sand in zip(color, background, foreground):
                                    self.assertAlmostEqual(value, canvas + coverage * (sand - canvas), delta=1.5)
                            if "maskable" in name:
                                left, top, right, bottom = ImageChops.difference(
                                    rgb, Image.new("RGB", image.size, background),
                                ).getbbox()
                                half = size / 2
                                self.assertLessEqual(
                                    max(hypot(x - half, y - half) for x in (left, right) for y in (top, bottom)),
                                    size * 0.4,
                                )
                            if name.startswith("play-store/"):
                                self.assertEqual(image.mode, "RGBA")
                                self.assertIn("srgb", image.info)
                                self.assertLessEqual(path.stat().st_size, 1024 * 1024)


if __name__ == "__main__":
    unittest.main()
