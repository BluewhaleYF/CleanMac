#!/usr/bin/env python3
"""Build CleanMac's macOS app icon from the user-provided artwork.

The source artwork lives at Resources/AppIcon-source.png. This script turns it
into a macOS-style rounded icon (transparent corners, standard tile size and a
subtle shadow), writes the 1024 px master, and builds AppIcon.icns.

Requires Pillow. The outputs are committed, so building the app itself does not
need this script. Run from the project root:

    python3 Tools/generate_icon.py
"""

from __future__ import annotations

import subprocess
import tempfile
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter


ROOT = Path(__file__).resolve().parent.parent
RESOURCES = ROOT / "Resources"
SOURCE = RESOURCES / "AppIcon-source.png"
MASTER = RESOURCES / "AppIcon-1024.png"
ICNS = RESOURCES / "AppIcon.icns"

CANVAS = 1024
TILE = 824
MARGIN = (CANVAS - TILE) // 2
CORNER_RADIUS = 185
SHADOW_OFFSET_Y = 12
SHADOW_BLUR = 22
SHADOW_ALPHA = 85


def rounded_mask(size: int, radius: int) -> Image.Image:
    """A supersampled rounded-square alpha mask."""
    scale = 4
    mask = Image.new("L", (size * scale, size * scale), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, size * scale - 1, size * scale - 1),
        radius=radius * scale,
        fill=255,
    )
    return mask.resize((size, size), Image.Resampling.LANCZOS)


def build_master(source: Image.Image) -> Image.Image:
    tile = source.convert("RGB").resize((TILE, TILE), Image.Resampling.LANCZOS)
    tile = tile.convert("RGBA")
    tile.putalpha(rounded_mask(TILE, CORNER_RADIUS))

    # Soft drop shadow behind the white tile.
    shadow = Image.new("L", (CANVAS, CANVAS), 0)
    ImageDraw.Draw(shadow).rounded_rectangle(
        (
            MARGIN,
            MARGIN + SHADOW_OFFSET_Y,
            MARGIN + TILE,
            MARGIN + TILE + SHADOW_OFFSET_Y,
        ),
        radius=CORNER_RADIUS,
        fill=SHADOW_ALPHA,
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(SHADOW_BLUR))

    master = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    master.paste((0, 0, 0, 255), (0, 0), shadow)
    master.alpha_composite(tile, (MARGIN, MARGIN))

    # A hairline edge keeps the white tile readable on light backgrounds.
    edge = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    ImageDraw.Draw(edge).rounded_rectangle(
        (MARGIN, MARGIN, MARGIN + TILE - 1, MARGIN + TILE - 1),
        radius=CORNER_RADIUS,
        outline=(0, 0, 0, 30),
        width=2,
    )
    master.alpha_composite(edge)
    return master


def save_icns(master: Image.Image) -> None:
    with tempfile.TemporaryDirectory() as temp:
        iconset = Path(temp) / "AppIcon.iconset"
        iconset.mkdir()
        specs = [
            (16, "icon_16x16.png", 1),
            (16, "icon_16x16@2x.png", 2),
            (32, "icon_32x32.png", 1),
            (32, "icon_32x32@2x.png", 2),
            (128, "icon_128x128.png", 1),
            (128, "icon_128x128@2x.png", 2),
            (256, "icon_256x256.png", 1),
            (256, "icon_256x256@2x.png", 2),
            (512, "icon_512x512.png", 1),
            (512, "icon_512x512@2x.png", 2),
        ]
        for points, filename, scale in specs:
            image = master.resize(
                (points * scale, points * scale),
                Image.Resampling.LANCZOS,
            )
            image.save(iconset / filename, format="PNG")
        ICNS.unlink(missing_ok=True)
        subprocess.run(
            ["iconutil", "-c", "icns", str(iconset), "-o", str(ICNS)],
            check=True,
        )


def main() -> None:
    source = Image.open(SOURCE)
    if source.width != source.height:
        raise SystemExit("AppIcon-source.png must be square")
    if source.width < CANVAS:
        raise SystemExit("AppIcon-source.png must be at least 1024 px square")

    master = build_master(source)
    master.save(MASTER, format="PNG")
    save_icns(master)
    print(f"Wrote {MASTER.relative_to(ROOT)} and {ICNS.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
