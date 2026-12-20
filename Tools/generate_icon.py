#!/usr/bin/env python3
"""Generate CleanMac's AppIcon.icns.

Requires Pillow (and numpy, available in the bundled runtime). The generated
artwork is committed under Resources/, so building the app does not require
this script. Run from the project root:

    python3 Tools/generate_icon.py
"""

from __future__ import annotations

import math
import shutil
import subprocess
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter


ROOT = Path(__file__).resolve().parent.parent
RESOURCES = ROOT / "Resources"
MASTER = RESOURCES / "AppIcon-1024.png"
ICNS = RESOURCES / "AppIcon.icns"

BASE = 1024
S = 2
W = BASE * S


def p(value: float) -> int:
    return int(round(value * S))


def box(values: tuple[float, float, float, float]) -> tuple[int, int, int, int]:
    return tuple(p(v) for v in values)  # type: ignore[return-value]


def rounded_mask(
    rect: tuple[float, float, float, float],
    radius: float,
    value: int = 255,
) -> Image.Image:
    mask = Image.new("L", (W, W), 0)
    draw = ImageDraw.Draw(mask)
    draw.rounded_rectangle(box(rect), radius=p(radius), fill=value)
    return mask


def vertical_gradient(
    rect: tuple[float, float, float, float],
    radius: float,
    top: tuple[int, int, int],
    bottom: tuple[int, int, int],
) -> Image.Image:
    x0, y0, x1, y1 = box(rect)
    strip = np.zeros((y1 - y0, W, 4), dtype=np.uint8)
    ts = np.linspace(0.0, 1.0, y1 - y0, dtype=np.float32)[:, None]
    top_arr = np.asarray(top, dtype=np.float32)
    bottom_arr = np.asarray(bottom, dtype=np.float32)
    rgb = top_arr[None, :] * (1 - ts) + bottom_arr[None, :] * ts
    strip[:, :, :3] = np.clip(rgb[:, None, :], 0, 255).astype(np.uint8)
    strip[:, :, 3] = 255

    layer = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    layer.paste(Image.fromarray(strip, mode="RGBA"), (x0, y0))
    layer.putalpha(ImageChops.multiply(layer.getchannel("A"), rounded_mask(rect, radius)))
    return layer


def four_point_star(
    center: tuple[float, float],
    outer: float,
    inner: float,
    fill: tuple[int, int, int, int],
    rotation: float = 0.0,
) -> Image.Image:
    layer = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    cx, cy = center
    points: list[tuple[float, float]] = []
    for i in range(8):
        angle = math.radians(-90 + rotation + i * 45)
        radius = outer if i % 2 == 0 else inner
        points.append((p(cx + math.cos(angle) * radius), p(cy + math.sin(angle) * radius)))
    draw.polygon(points, fill=fill)
    return layer


def build_master() -> Image.Image:
    # ---- Rounded-square body -------------------------------------------------
    body_rect = (76, 74, 948, 946)
    body_radius = 208

    ys, xs = np.mgrid[0:W, 0:W].astype(np.float32)
    xn = xs / (W - 1)
    yn = ys / (W - 1)

    # Diagonal, slightly cool teal gradient.
    t = np.clip(0.34 * xn + 0.66 * yn, 0.0, 1.0)
    c0 = np.array([22, 92, 88], dtype=np.float32)
    c1 = np.array([5, 17, 28], dtype=np.float32)
    rgb = c0[None, None, :] * (1 - t[..., None]) + c1[None, None, :] * t[..., None]

    # Mint bloom above the keycap.
    cv = np.array([0.5, 0.38], dtype=np.float32)
    dist = np.sqrt((xn - cv[0]) ** 2 + (yn - cv[1]) ** 2)
    bloom = np.clip(1 - dist / 0.53, 0.0, 1.0) ** 2.2
    rgb += bloom[..., None] * np.array([35, 150, 135], dtype=np.float32)

    # Cool rim in the lower-right corner.
    dist2 = np.sqrt((xn - 0.95) ** 2 + (yn - 0.96) ** 2)
    rim = np.clip(1 - dist2 / 0.50, 0.0, 1.0) ** 2.5
    rgb += rim[..., None] * np.array([8, 36, 60], dtype=np.float32)

    rgb = np.clip(rgb, 0, 255).astype(np.uint8)
    alpha = np.asarray(rounded_mask(body_rect, body_radius), dtype=np.uint8)
    body_arr = np.dstack([rgb, alpha])
    body = Image.fromarray(body_arr, mode="RGBA")

    # Soft drop shadow under the icon tile.
    shadow_mask = Image.new("L", (W, W), 0)
    ImageDraw.Draw(shadow_mask).rounded_rectangle(
        box((88, 104, 956, 980)), radius=p(214), fill=150
    )
    shadow_mask = shadow_mask.filter(ImageFilter.GaussianBlur(p(27)))

    canvas = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    canvas.paste((0, 0, 0, 255), (0, 0), shadow_mask)
    canvas.alpha_composite(body)

    # ---- Subtle glassy highlight around the rounded-square edge ------------
    highlight = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    hd = ImageDraw.Draw(highlight)
    hd.rounded_rectangle(
        box((80, 78, 944, 942)),
        radius=p(205),
        outline=(255, 255, 255, 42),
        width=p(2.2),
    )
    canvas.alpha_composite(highlight)

    # ---- Mint glow behind the keycap ----------------------------------------
    glow = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    ImageDraw.Draw(glow).rounded_rectangle(
        box((282, 280, 744, 736)), radius=p(118), fill=(67, 228, 197, 95)
    )
    glow = glow.filter(ImageFilter.GaussianBlur(p(45)))
    canvas.alpha_composite(glow)

    # ---- Keycap shadow -------------------------------------------------------
    key_shadow = Image.new("L", (W, W), 0)
    ImageDraw.Draw(key_shadow).rounded_rectangle(
        box((284, 314, 744, 792)), radius=p(112), fill=160
    )
    key_shadow = key_shadow.filter(ImageFilter.GaussianBlur(p(24)))
    shadow_layer = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    shadow_layer.paste((0, 0, 0, 255), (0, 0), key_shadow)
    canvas.alpha_composite(shadow_layer)

    # ---- 3D keycap -----------------------------------------------------------
    canvas.alpha_composite(
        vertical_gradient((274, 288, 750, 766), 110, (69, 219, 192), (19, 131, 119))
    )
    canvas.alpha_composite(
        vertical_gradient((274, 272, 750, 724), 110, (249, 255, 252), (206, 246, 235))
    )

    # A soft inner top highlight on the keycap surface.
    inner_glow = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    ImageDraw.Draw(inner_glow).ellipse(
        box((322, 276, 706, 384)), fill=(255, 255, 255, 120)
    )
    inner_glow = inner_glow.filter(ImageFilter.GaussianBlur(p(32)))
    inner_glow.putalpha(
        ImageChops.multiply(
            inner_glow.getchannel("A"),
            rounded_mask((276, 274, 748, 722), 108),
        )
    )
    canvas.alpha_composite(inner_glow)

    # ---- Padlock silhouette --------------------------------------------------
    lock_mask = Image.new("L", (W, W), 0)
    ld = ImageDraw.Draw(lock_mask)
    ld.rounded_rectangle(box((437, 340, 587, 526)), radius=p(75), fill=255)
    ld.rounded_rectangle(box((476, 381, 548, 530)), radius=p(36), fill=0)
    ld.rounded_rectangle(box((404, 448, 624, 642)), radius=p(46), fill=255)

    lock_shadow = lock_mask.filter(ImageFilter.GaussianBlur(p(8)))
    lock_shadow_layer = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    lock_shadow_layer.paste((0, 30, 33, 255), (0, p(14)), lock_shadow)
    lock_shadow_layer.putalpha(
        lock_shadow_layer.getchannel("A").point(lambda v: int(v * 0.22))
    )
    canvas.alpha_composite(lock_shadow_layer)

    lock_pixels = np.zeros((W, W, 4), dtype=np.uint8)
    lock_top = np.array([10, 58, 60], dtype=np.float32)
    lock_bottom = np.array([12, 82, 80], dtype=np.float32)
    tt = np.clip((ys - 340 * S) / ((642 - 340) * S), 0.0, 1.0)
    lock_rgb = lock_top[None, None, :] * (1 - tt[..., None]) + lock_bottom[None, None, :] * tt[..., None]
    lock_pixels[:, :, :3] = lock_rgb.astype(np.uint8)
    lock_pixels[:, :, 3] = np.asarray(lock_mask, dtype=np.uint8)
    canvas.alpha_composite(Image.fromarray(lock_pixels, mode="RGBA"))

    # A small specular arc on the lock body.
    gloss = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    gd = ImageDraw.Draw(gloss)
    gd.arc(
        box((430, 466, 598, 600)),
        start=198,
        end=272,
        fill=(183, 255, 233, 46),
        width=p(5),
    )
    canvas.alpha_composite(gloss)

    # ---- Keyhole -------------------------------------------------------------
    keyhole = Image.new("L", (W, W), 0)
    kd = ImageDraw.Draw(keyhole)
    kd.ellipse(box((490, 492, 538, 540)), fill=255)
    kd.rounded_rectangle(box((500, 523, 528, 584)), radius=p(13), fill=255)

    keyhole_glow = keyhole.filter(ImageFilter.GaussianBlur(p(11)))
    keyhole_glow_layer = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    keyhole_glow_layer.paste((124, 250, 222, 255), (0, 0), keyhole_glow)
    keyhole_glow_layer.putalpha(
        keyhole_glow_layer.getchannel("A").point(lambda v: int(v * 0.34))
    )
    canvas.alpha_composite(keyhole_glow_layer)

    kh_top = np.array([225, 255, 245], dtype=np.float32)
    kh_bottom = np.array([121, 239, 211], dtype=np.float32)
    kt = np.clip((ys - 492 * S) / ((584 - 492) * S), 0.0, 1.0)
    kh_rgb = kh_top[None, None, :] * (1 - kt[..., None]) + kh_bottom[None, None, :] * kt[..., None]
    kh_pixels = np.zeros((W, W, 4), dtype=np.uint8)
    kh_pixels[:, :, :3] = kh_rgb.astype(np.uint8)
    kh_pixels[:, :, 3] = np.asarray(keyhole, dtype=np.uint8)
    canvas.alpha_composite(Image.fromarray(kh_pixels, mode="RGBA"))

    # ---- Clean sparkles ------------------------------------------------------
    canvas.alpha_composite(
        four_point_star((812, 235), 62, 13, (211, 255, 241, 245), rotation=0)
    )
    canvas.alpha_composite(
        four_point_star((863, 342), 27, 7, (196, 255, 236, 220), rotation=0)
    )
    canvas.alpha_composite(
        four_point_star((219, 782), 31, 8, (154, 251, 224, 205), rotation=0)
    )
    canvas.alpha_composite(
        four_point_star((246, 252), 18, 5, (188, 255, 236, 165), rotation=0)
    )

    # Downsample with Lanczos for crisp supersampled edges.
    return canvas.resize((BASE, BASE), Image.Resampling.LANCZOS)


def save_icns(master: Image.Image) -> None:
    if ICNS.exists():
        ICNS.unlink()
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
            size = points * scale
            image = master.resize((size, size), Image.Resampling.LANCZOS)
            image.save(iconset / filename, format="PNG")
        subprocess.run(
            ["iconutil", "-c", "icns", str(iconset), "-o", str(ICNS)],
            check=True,
        )


def main() -> None:
    RESOURCES.mkdir(parents=True, exist_ok=True)
    master = build_master()
    master.save(MASTER, format="PNG")
    save_icns(master)
    print(f"Wrote {MASTER.relative_to(ROOT)} and {ICNS.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
