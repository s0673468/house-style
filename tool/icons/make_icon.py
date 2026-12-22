"""Generate house-style launcher assets from an app initial."""

import argparse
from dataclasses import dataclass
from io import BytesIO
import json
from pathlib import Path
import shutil
import subprocess

from fontTools.pens.boundsPen import BoundsPen
from fontTools.pens.momentsPen import MomentsPen
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont
from PIL import Image, PngImagePlugin


ROOT = Path(__file__).resolve().parents[2]
SVG_NS = "http://www.w3.org/2000/svg"
ANDROID_NS = "http://schemas.android.com/apk/res/android"
XML_HEADER = '<?xml version="1.0" encoding="utf-8"?>\n'
MONOCHROME = "#FFFFFF"
LEGACY_SIZES = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
MASKS = {
    "square": '<rect width="100" height="100"/>',
    "circle": '<circle cx="50" cy="50" r="50"/>',
    "squircle": (
        '<path d="M50 0 C89 0 100 11 100 50 S89 100 50 100 '
        'S0 89 0 50 S11 0 50 0 Z"/>'
    ),
}


@dataclass(frozen=True)
class Style:
    canvas: int
    safe_zone: int
    cap_height: int
    glyph_pattern: str
    font: Path
    background: str
    letter: str
    dot: str
    colors: dict[str, str]

    @property
    def launcher_viewport(self):
        # Android reserves the outer sixth of each edge for icon motion.
        return self.canvas * 2 / 3


def load_style():
    tokens = json.loads((ROOT / "tokens.json").read_text(encoding="utf-8"))
    icon = tokens["launcherIcon"]
    if icon["glyphFont"] != "DM Sans 600":
        raise ValueError(f"No bundled launcher font for {icon['glyphFont']}.")
    colors = tokens["color"]
    return Style(
        canvas=icon["canvasDp"],
        safe_zone=icon["safeZoneDp"],
        cap_height=icon["capHeightDp"],
        glyph_pattern=icon["glyph"],
        font=ROOT / "icons/fonts/DMSans-SemiBold.ttf",
        background=colors[icon["background"]],
        letter=colors[icon["letterColor"]],
        dot=colors[icon["dotColor"]],
        colors={name: colors[name] for name in ("lift2", "text", "soft")},
    )


def outline(initial, style, font):
    """Lay out the letter and period with the font's own side bearings.

    Returns one path for each, so they can take their own colours.
    """
    initial = initial.upper()
    if len(initial) != 1 or not initial.isalpha():
        raise ValueError("Pass one letter as the app initial.")

    glyphs = font.getGlyphSet()
    cmap = font.getBestCmap()
    text = style.glyph_pattern.format(initial=initial)
    if any(ord(char) not in cmap for char in text):
        raise ValueError(f"The bundled font does not contain all of {text!r}.")

    bounds = BoundsPen(glyphs)
    ink = MomentsPen(glyphs)
    advance = 0
    positioned_glyphs = []
    for char in text:
        glyph = glyphs[cmap[ord(char)]]
        positioned_glyphs.append((glyph, advance))
        offset = (1, 0, 0, 1, advance, 0)
        glyph.draw(TransformPen(bounds, offset))
        glyph.draw(TransformPen(ink, offset))
        advance += glyph.width

    # Preserve the font's overshoots and descenders at the same scale for every app.
    scale = style.cap_height / font["OS/2"].sCapHeight

    left, bottom, right, top = bounds.bounds
    box_x, box_y = (left + right) / 2, (bottom + top) / 2
    # Move a quarter of the way from the bounds center toward the ink center.
    # This balances the heavy capital and small period while keeping both centered as a group.
    center_x = 0.75 * box_x + 0.25 * ink.momentX / ink.area
    center_y = 0.75 * box_y + 0.25 * ink.momentY / ink.area
    half = style.canvas / 2
    extent = max(center_x - left, right - center_x, center_y - bottom, top - center_y)
    if extent * scale > style.safe_zone / 2:
        raise ValueError(f"{text!r} is too wide or tall for the launcher safe zone.")

    paths = []
    for glyph, offset in positioned_glyphs:
        path = SVGPathPen(glyphs, ntos=coordinate)
        transform = (scale, 0, 0, -scale, half + (offset - center_x) * scale, half + center_y * scale)
        glyph.draw(TransformPen(path, transform))
        paths.append(path.getCommands())
    return paths


def coordinate(value):
    return f"{value:.3f}".rstrip("0").rstrip(".")


def svg(width, height, body):
    return (
        f'<svg xmlns="{SVG_NS}" width="{width}" height="{height}" '
        f'viewBox="0 0 {width} {height}">\n{body}\n</svg>\n'
    )


def vector(style, paths, fills):
    size = style.canvas
    body = "".join(
        f'    <path android:fillColor="{fill}" android:pathData="{path}" />\n'
        for path, fill in zip(paths, fills)
    )
    return (
        f'{XML_HEADER}<vector xmlns:android="{ANDROID_NS}"\n'
        f'    android:width="{size}dp" android:height="{size}dp"\n'
        f'    android:viewportWidth="{size}" android:viewportHeight="{size}">\n'
        f'{body}'
        '</vector>\n'
    )


def write_text(path, content):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8", newline="\n")


def artwork(style, paths, size, shape, viewport, x=0, y=0, palette=None):
    background, *inks = palette or (style.background, style.letter, style.dot)
    offset = coordinate((viewport - style.canvas) / 2)
    scale = coordinate(100 / viewport)
    mask_id = f"mask-{x}-{y}"
    transform = f"scale({scale}) translate({offset} {offset})"
    glyphs = "".join(
        f'<path d="{path}" fill="{ink}" transform="{transform}"/>' for path, ink in zip(paths, inks)
    )
    return (
        f'<svg x="{x}" y="{y}" width="{size}" height="{size}" viewBox="0 0 100 100">'
        f'<clipPath id="{mask_id}">{MASKS[shape]}</clipPath>'
        f'<g clip-path="url(#{mask_id})">'
        f'<rect width="100" height="100" fill="{background}"/>'
        f'{glyphs}'
        '</g></svg>'
    )


def render_png(path, document, *, play_store=False):
    path.parent.mkdir(parents=True, exist_ok=True)
    png = subprocess.run(
        ["rsvg-convert"], input=document.encode("utf-8"), check=True, stdout=subprocess.PIPE,
    ).stdout
    if play_store:
        # Google Play requires a 32-bit sRGB PNG, including for fully opaque artwork.
        metadata = PngImagePlugin.PngInfo()
        metadata.add(b"sRGB", b"\0")
        with Image.open(BytesIO(png)) as image:
            image.convert("RGBA").save(path, pnginfo=metadata)
    else:
        path.write_bytes(png)


def generate_icon(initial, output, style, font):
    paths = outline(initial, style, font)
    canvas = style.canvas
    for layer, fills in (("foreground", (style.letter, style.dot)), ("monochrome", (MONOCHROME, MONOCHROME))):
        body = "\n".join(f'<path fill="{fill}" d="{path}"/>' for path, fill in zip(paths, fills))
        write_text(output / f"{layer}.svg", svg(canvas, canvas, body))
        write_text(output / f"android/drawable/ic_launcher_{layer}.xml", vector(style, paths, fills))
    background = f'<rect width="{canvas}" height="{canvas}" fill="{style.background}"/>'
    write_text(output / "background.svg", svg(canvas, canvas, background))

    android = output / "android"
    write_text(
        android / "values/ic_launcher_background.xml",
        f'{XML_HEADER}<resources>\n'
        f'    <color name="ic_launcher_background">{style.background}</color>\n'
        '</resources>\n',
    )
    adaptive = (
        f'{XML_HEADER}<adaptive-icon xmlns:android="{ANDROID_NS}">\n'
        '    <background android:drawable="@color/ic_launcher_background" />\n'
        '    <foreground android:drawable="@drawable/ic_launcher_foreground" />\n'
        '    <monochrome android:drawable="@drawable/ic_launcher_monochrome" />\n'
        '</adaptive-icon>\n'
    )
    for name, shape in (("ic_launcher", "square"), ("ic_launcher_round", "circle")):
        write_text(android / f"mipmap-anydpi-v26/{name}.xml", adaptive)
        for density, size in LEGACY_SIZES.items():
            body = artwork(style, paths, size, shape, style.launcher_viewport)
            render_png(android / f"mipmap-{density}/{name}.png", svg(size, size, body))

    for filename, size, viewport in (
        ("web/icon-192.png", 192, style.launcher_viewport),
        ("web/icon-512.png", 512, style.launcher_viewport),
        ("web/icon-maskable-512.png", 512, canvas),
        ("play-store/icon-512.png", 512, style.launcher_viewport),
    ):
        body = artwork(style, paths, size, "square", viewport)
        render_png(output / filename, svg(size, size, body), play_store=filename.startswith("play-store/"))


def label(font, text, x, y, size, fill, centered=False):
    # Outline the captions too so the preview never depends on installed system fonts.
    glyphs = font.getGlyphSet()
    cmap = font.getBestCmap()
    letters = [glyphs[cmap[ord(char)]] for char in text]
    scale = size / font["head"].unitsPerEm
    if centered:
        x -= sum(glyph.width for glyph in letters) * scale / 2
    path = SVGPathPen(glyphs, ntos=coordinate)
    for glyph in letters:
        glyph.draw(TransformPen(path, (scale, 0, 0, -scale, x, y)))
        x += glyph.width * scale
    return f'<path fill="{fill}" d="{path.getCommands()}"/>'


def generate_preview(initials, output, style, font):
    icons = [outline(initial, style, font) for initial in initials]
    colors = style.colors
    width, height = 200 + max(224, len(icons) * 112) * 3, 559
    columns = [(width - 200) / 6 * (2 * index + 1) + 176 for index in range(3)]
    sheet = [
        f'<rect width="{width}" height="{height}" fill="{colors["lift2"]}"/>',
        label(font, "Launcher icons", 32, 45, 26, colors["text"]),
    ]

    def sample_row(size, shape, center, y, palette=None):
        span = len(icons) * size + (len(icons) - 1) * 14
        for index, paths in enumerate(icons):
            x = center - span / 2 + index * (size + 14)
            sheet.append(artwork(style, paths, size, shape, style.launcher_viewport, x, y, palette))

    for center, size in zip(columns, (48, 64, 96)):
        sheet.append(label(font, f"{size} dp", center, 83, 15, colors["soft"], centered=True))
    for index, shape in enumerate(("circle", "squircle", "square")):
        y = 146 + index * 111
        sheet.append(label(font, shape.capitalize(), 32, y + 5, 15, colors["soft"]))
        for center, size in zip(columns, (48, 64, 96)):
            sample_row(size, shape, center, y - size // 2)

    sheet.append(label(font, "Themed", 32, 480, 15, colors["soft"]))
    for center, caption, palette in (
        (columns[0], "Light on dark", (style.background, colors["text"], colors["text"])),
        (columns[1], "Dark on light", (colors["text"], style.background, style.background)),
    ):
        sample_row(64, "circle", center, 443, palette)
        sheet.append(label(font, caption, center, 530, 13, colors["soft"], centered=True))
    render_png(output, svg(width, height, "\n".join(sheet)))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("initial", help="app initial, or a string of initials in preview mode")
    parser.add_argument("output", type=Path, help="asset directory, or PNG path in preview mode")
    parser.add_argument("--preview", action="store_true", help="render a dark sheet of the launcher masks")
    args = parser.parse_args()
    if not shutil.which("rsvg-convert"):
        parser.error("Install rsvg-convert (librsvg2-bin on Ubuntu).")

    style = load_style()
    try:
        with TTFont(style.font) as font:
            if args.preview:
                if not args.initial or args.output.suffix.lower() != ".png":
                    raise ValueError("Preview mode needs one or more initials and a .png output path.")
                generate_preview(args.initial, args.output, style, font)
            else:
                generate_icon(args.initial, args.output, style, font)
    except ValueError as error:
        parser.error(str(error))


if __name__ == "__main__":
    main()
