#!/usr/bin/env python3
"""Draws the watch apps' art in the «ليل هندسي» look (handoff 07):

- the Wear OS background as a vector drawable (teal radial gradient to
  near-black with the app's Girih pattern at 13%: the geometry of
  GirihPainter in lib/core/theme/ornaments.dart),
- the watch icon «لوجو تبيان على تيل» (assets/brand/tibyan_logo.svg in
  cream on the same ground) for watchOS (1024, opaque), the Wear OS
  launcher (legacy, round and adaptive mipmaps) and the store exports.

Needs rsvg-convert and magick (Homebrew). Run from the repo root:
    python3 tools/watch/make_watch_art.py
"""
import math
import re
import subprocess
import tempfile
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
TEAL, DEEP, NIGHT = "#0e5f58", "#06302c", "#020c0b"
CREAM, GOLD = "#f4ecd8", "#d9b266"


def star(cx, cy, r, points=8, inner=0.765):
    """starPath() of ornaments.dart."""
    pts = []
    for i in range(points * 2):
        rr = r if i % 2 == 0 else r * inner
        a = -math.pi / 2 + i * math.pi / points
        pts.append((cx + math.cos(a) * rr, cy + math.sin(a) * rr))
    return "M" + "L".join(f"{x:.1f},{y:.1f}" for x, y in pts) + "Z"


def girih(w, h, cell):
    """GirihPainter.paint(): an 8-point star on every grid point and a
    4-point star in every cell's middle."""
    paths = []
    y = 0.0
    while y < h + cell:
        x = 0.0
        while x < w + cell:
            paths.append(star(x, y, cell * 0.5, inner=0.72))
            paths.append(star(x + cell / 2, y + cell / 2, cell * 0.22, points=4, inner=0.45))
            x += cell
        y += cell
    return paths



def ornament_path():
    svg = (ROOT / "assets/ornaments/home_arch_pattern.svg").read_text(encoding="utf-8")
    match = re.search(r'<path\b[^>]*\sd="([^"]+)"', svg, re.DOTALL)
    viewbox = re.search(r'<svg\b[^>]*\bviewBox="([^"]+)"', svg)
    if not match or not viewbox:
        raise ValueError("Could not read home_arch_pattern.svg")
    vx, vy, vw, vh = map(float, viewbox.group(1).replace(",", " ").split())
    return match.group(1), (vx, vy, vw, vh)


def wear_background():
    # Original Wear OS teal-night background with the original Girih.
    size, cell = 454, 112
    paths = "".join(girih(size, size, cell))
    radius = math.hypot(size / 2, size * 0.7)

    svg = f"""<svg xmlns="http://www.w3.org/2000/svg"
        width="1024" height="1024" viewBox="0 0 1024 1024">
        <defs>
            <radialGradient id="bg" cx="{size/2}" cy="{size*0.3:.1f}"
                r="{radius:.3f}" gradientUnits="userSpaceOnUse">
                <stop offset="0" stop-color="{TEAL}"/>
                <stop offset="0.58" stop-color="{DEEP}"/>
                <stop offset="1" stop-color="{NIGHT}"/>
            </radialGradient>
        </defs>
        <rect width="{size}" height="{size}" fill="url(#bg)"/>
        <g fill="none" stroke="#F4ECD8"
            stroke-opacity="{33/255:.6f}" stroke-width="2">
            {''.join(f'<path d="{path}"/>' for path in girih(size, size, cell))}
        </g>
    </svg>
    """

    out = ROOT / "android/wear/src/main/res/drawable-nodpi/watch_background.png"
    render(svg, out, 908, opaque=True)

    old_xml = ROOT / "android/wear/src/main/res/drawable/watch_background.xml"
    if old_xml.exists():
        old_xml.unlink()

    print(f"Original Girih Wear OS background created: {out}")

def logo_paths():
    svg = (ROOT / "assets/brand/tibyan_logo.svg").read_text(encoding="utf-8")
    paths = re.findall(r'<path\b[^>]*\sd="([^"]+)"', svg, re.DOTALL)
    match = re.search(r'<svg\b[^>]*\bviewBox="([^"]+)"', svg)
    if not match:
        raise ValueError("Logo SVG has no viewBox")
    vx, vy, vw, vh = map(float, match.group(1).replace(",", " ").split())
    if not paths:
        raise ValueError("No logo paths found")
    return paths, (vx, vy, vw, vh)



def icon_svg(size=1024, logo=True, ground=True, logo_width=0.6, ring=True):
    """The icon on a square: full bleed, the logo inside the circle."""
    parts = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{size}" height="{size}" viewBox="0 0 1024 1024">']
    if ground:
        parts.append(f"""<defs><radialGradient id="g" cx="512" cy="400" r="760"
gradientUnits="userSpaceOnUse">
<stop offset="0" stop-color="{TEAL}"/><stop offset=".58" stop-color="{DEEP}"/><stop offset="1" stop-color="{NIGHT}"/></radialGradient></defs>
<rect width="1024" height="1024" fill="url(#g)"/>
""")
        ornament, (vx, vy, vw, vh) = ornament_path()
        parts.append(
            f'<svg x="0" y="0" width="1024" height="1024" '
            f'viewBox="{vx} {vy} {vw} {vh}" preserveAspectRatio="xMidYMid slice">'
            f'<path d="{ornament}" fill="{CREAM}" fill-opacity=".13"/>'
            f'</svg>'
        )
    if ring:
        parts.append(f'<circle cx="512" cy="512" r="452" fill="none" stroke="{GOLD}" stroke-opacity=".8" stroke-width="10"/>')
    if logo:
        paths, (vx, vy, vw, vh) = logo_paths()
        w = 1024 * logo_width
        scale = w / vw
        h = vh * scale
        tx = (1024 - w) / 2 - vx * scale
        ty = (1024 - h) / 2 + 10 - vy * scale
        parts.append(f'<g transform="translate({tx:.3f},{ty:.3f}) scale({scale:.6f})" fill="{CREAM}">')
        parts += [f'<path d="{path}"/>' for path in paths]
        parts.append("</g>")
    parts.append("</svg>")
    return "".join(parts)


def render(svg, out, size, opaque=False):
    svg = svg.replace(
        'width="1024" height="1024" viewBox="0 0 1024 1024"',
        f'width="{size}" height="{size}" viewBox="0 0 1024 1024"',
        1
    )
    out.parent.mkdir(parents=True, exist_ok=True)
    chrome = Path(r"C:\Program Files\Google\Chrome\Application\chrome.exe")
    if not chrome.is_file():
        raise FileNotFoundError(f"Chrome not found: {chrome}")

    with tempfile.TemporaryDirectory(prefix="noor_svg_") as temp:
        temp_dir = Path(temp)
        svg_file = temp_dir / "input.svg"
        profile_dir = temp_dir / "chrome-profile"
        svg_file.write_text(svg, encoding="utf-8")
        subprocess.run([
            str(chrome),
            "--headless",
            "--disable-gpu",
            "--no-first-run",
            "--no-default-browser-check",
            "--hide-scrollbars",
            "--force-device-scale-factor=1",
            "--default-background-color=00000000",
            f"--user-data-dir={profile_dir}",
            f"--screenshot={out.resolve()}",
            f"--window-size={size},{size}",
            svg_file.resolve().as_uri()
        ], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    if not out.is_file():
        raise RuntimeError(f"Chrome did not create the image: {out}")

    with Image.open(out) as source:
        image = source.convert("RGBA")
    if image.size != (size, size):
        raise RuntimeError(f"Unexpected image size: {image.size}")
    if opaque:
        background = Image.new("RGBA", image.size, NIGHT)
        image = Image.alpha_composite(background, image).convert("RGB")
    image.save(out)

def tile_background():
    # Tiles take bitmaps: the same ground as a PNG.
    render(icon_svg(logo=False, ring=False), ROOT / "android/wear/src/main/res/drawable-nodpi/tile_background.png", 454, opaque=True)


def icons():
    full = icon_svg()
    render(full, ROOT / "apple/TibyanWatch/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png", 1024, opaque=True)
    render(full, ROOT / "docs/brand/appstore/watch/icon-1024.png", 1024, opaque=True)
    render(full, ROOT / "docs/brand/play/wear/icon-512.png", 512, opaque=True)
    res = ROOT / "android/wear/src/main/res"
    for name, scale in {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}.items():
        d = res / f"mipmap-{name}"
        render(full, d / "ic_launcher.png", int(48 * scale), opaque=True)
        render(full, d / "ic_launcher_round.png", int(48 * scale), opaque=True)
        # Adaptive layers are 108dp; the logo stays in the 66dp safe circle.
        render(icon_svg(ground=False, logo_width=0.5), d / "ic_launcher_foreground.png", int(108 * scale))
        render(icon_svg(logo=False, ring=False), d / "ic_launcher_background.png", int(108 * scale), opaque=True)
    any_dpi = res / "mipmap-anydpi-v26"
    any_dpi.mkdir(parents=True, exist_ok=True)
    adaptive = """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
"""
    for n in ("ic_launcher.xml", "ic_launcher_round.xml"):
        (any_dpi / n).write_text(adaptive)


if __name__ == "__main__":
    wear_background()
    tile_background()
    icons()




