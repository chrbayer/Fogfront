#!/usr/bin/env python3
"""Draws the app icon for all platforms. Needs rsvg-convert and ImageMagick.

Usage: tool/art/make_icons.py
"""
import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
APP = ROOT / "app"
RES = APP / "android/app/src/main/res"

# The battleship of the map, read from the app itself.
glyphs = (APP / "lib/map/glyphs.dart").read_text()
part = glyphs.split("UnitType.battleship: _Glyph(")[1].split("),")[0]
ship = " ".join(re.findall(r"'([^']*)'", part.split("',\n")[0] + "'"))

DEFS = """
<defs>
 <linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#12293B"/><stop offset=".55" stop-color="#2F5871"/>
  <stop offset="1" stop-color="#C98352"/></linearGradient>
 <linearGradient id="sea" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#2A5872"/><stop offset="1" stop-color="#0E2233"/></linearGradient>
 <radialGradient id="glow"><stop offset="0" stop-color="#FFE3A0" stop-opacity=".9"/>
  <stop offset="1" stop-color="#FFD88A" stop-opacity="0"/></radialGradient>
</defs>"""
BACK = """
<rect width="108" height="74" fill="url(#sky)"/>
<circle cx="54" cy="52" r="40" fill="url(#glow)"/>
<circle cx="54" cy="50" r="22" fill="#F6C667"/>
<rect y="66" width="108" height="42" fill="url(#sea)"/>"""
FRONT = f"""
<g transform="translate(27.6 26.5) scale(2.2)"><path d="{ship}" fill="#12293B"/></g>
<path d="M0 68 q6.75 -6 13.5 0 t13.5 0 t13.5 0 t13.5 0 t13.5 0 t13.5 0 t13.5 0 t13.5 0 V108 H0 Z" fill="#2C6483"/>
<path d="M-7 74 q6.75 -6 13.5 0 t13.5 0 t13.5 0 t13.5 0 t13.5 0 t13.5 0 t13.5 0 t13.5 0 t13.5 0 V108 H-7 Z" fill="#1A415A"/>"""
MONO = f"""
<g transform="translate(27.6 26.5) scale(2.2)"><path d="{ship}" fill="#fff"/></g>
<path d="M24 74 q5 -5 10 0 t10 0 t10 0 t10 0 t10 0 t10 0" fill="none" stroke="#fff" stroke-width="3" stroke-linecap="round"/>"""


def svg(body, box="0 0 108 108", clip=""):
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{box}">{DEFS}{clip}{body}</svg>'


def png(source, size, target):
    target.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(["rsvg-convert", "-w", str(size), "-h", str(size), "-o", str(target)],
                   input=source.encode(), check=True)


full = svg(BACK + FRONT, "18 18 72 72")
rounded = svg(
    f'<g clip-path="url(#r)">{BACK}{FRONT}</g>', "15 15 78 78",
    '<clipPath id="r"><rect x="18" y="18" width="72" height="72" rx="15"/></clipPath>')
Path(__file__).with_name("icon.svg").write_text(rounded)

for name, scale in {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}.items():
    folder = RES / f"mipmap-{name}"
    png(rounded, int(48 * scale), folder / "ic_launcher.png")
    png(svg(BACK), int(108 * scale), folder / "ic_launcher_background.png")
    png(svg(FRONT), int(108 * scale), folder / "ic_launcher_foreground.png")
    png(svg(MONO), int(108 * scale), folder / "ic_launcher_monochrome.png")
adaptive = RES / "mipmap-anydpi-v26/ic_launcher.xml"
adaptive.parent.mkdir(exist_ok=True)
adaptive.write_text("""<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome"/>
</adaptive-icon>
""")

web = APP / "web"
png(rounded, 32, web / "favicon.png")
for size in (192, 512):
    png(rounded, size, web / f"icons/Icon-{size}.png")
    png(svg(BACK + FRONT, "9 9 90 90"), size, web / f"icons/Icon-maskable-{size}.png")
png(rounded, 256, APP / "linux/runner/icon.png")

sizes = [16, 32, 48, 256]
files = [ROOT / f"build/icon-{s}.png" for s in sizes]
for s, f in zip(sizes, files):
    png(rounded, s, f)
subprocess.run(["magick", *map(str, files), str(APP / "windows/runner/resources/app_icon.ico")], check=True)
for f in files:
    f.unlink()
