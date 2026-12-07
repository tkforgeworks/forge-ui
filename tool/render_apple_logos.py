#!/usr/bin/env python3
"""Rasterise Apple's Sign in with Apple logo artwork for forge_ui.

Produces the files in assets/brand/providers/ (1x plus 2.0x/, 3.0x/, 4.0x/):

  apple_logo_black.png, apple_logo_white.png   logo for buttons with a title,
                                               drawn 40 px (button) tall
  apple_mark_black.png, apple_mark_white.png   logo-only art at 24 px, the
                                               account page's list mark

Source: Apple Design Resources, "Sign in with Apple"
(https://developer.apple.com/design/resources/#sign-in-with-apple), the disk
image https://devimages-cdn.apple.com/design/resources/download/Logo-Sign-in-with-Apple.dmg
(downloaded 2026-12-07). Unpack it (`7z x Logo-Sign-in-with-Apple.dmg` works
on Linux) and pass the `Logo-Sign-in-with-Apple/` folder. Files used:

  Sign in with Apple - Left Aligned/SVG/Logo - SIWA - Left-aligned - Black - Medium.svg
  Sign in with Apple - Left Aligned/SVG/Logo - SIWA - Left-aligned - White - Medium.svg
  Sign in with Apple - Logo Only/SVG/Logo - SIWA - Logo-only - Black.svg
  Sign in with Apple - Logo Only/SVG/Logo - SIWA - Logo-only - White.svg

("Black" is the black logo, for white buttons.) The art is used unchanged in
geometry and colour: the script drops only the artboard's solid background
<rect> (so the button's fill and ink show through), keeps the file's full
canvas and padding, and renders with librsvg through ImageMagick
(`magick rsvg:`) at an exact scale. The logo-only file is taken at its 44x44
button square (viewBox 6 6 44 44), exactly what Apple's own 44 pt PNG of that
file holds. Where a scaled width is fractional the canvas is widened on the
trailing edge to the next whole pixel; nothing is cropped or padded
vertically.

Usage: python3 -I tool/render_apple_logos.py <Logo-Sign-in-with-Apple dir> assets/brand/providers
Needs: Python 3, ImageMagick 7 with the RSVG delegate.
All rights in the artwork reserved by Apple Inc.; see NOTICE.
"""
import math, re, subprocess, sys, pathlib

src_dir, out_dir = map(pathlib.Path, sys.argv[1:3])
left = src_dir / 'Sign in with Apple - Left Aligned/SVG'
only = src_dir / 'Sign in with Apple - Logo Only/SVG'

jobs = [
    # (source svg, viewBox origin+size used, logical height, output name)
    (left / 'Logo - SIWA - Left-aligned - Black - Medium.svg', (0, 0, 31, 44), 40, 'apple_logo_black.png'),
    (left / 'Logo - SIWA - Left-aligned - White - Medium.svg', (0, 0, 31, 44), 40, 'apple_logo_white.png'),
    # Logo-only art: the 44x44 button square inside Sketch's 56x56 artboard,
    # i.e. exactly what Apple's own 44 pt PNG of the same file contains.
    (only / 'Logo - SIWA - Logo-only - Black.svg', (6, 6, 44, 44), 24, 'apple_mark_black.png'),
    (only / 'Logo - SIWA - Logo-only - White.svg', (6, 6, 44, 44), 24, 'apple_mark_white.png'),
]
for svg, (vx, vy, vw, vh), logical_h, name in jobs:
    text = svg.read_text()
    body = re.sub(r'<rect [^>]*></rect>', '', text, count=1)
    assert body != text and '<rect' not in body, svg
    for scale in (1, 2, 3, 4):
        h = logical_h * scale
        k = h / vh
        w = math.ceil(vw * k - 1e-9)
        out = body
        out = re.sub(r'width="[^"]*px" height="[^"]*px" viewBox="[^"]*"',
                     f'width="{w}px" height="{h}px" viewBox="{vx} {vy} {w / k:.6f} {vh}"', out, count=1)
        assert out != body, svg
        tmp = out_dir / f'tmp_{scale}_{name}.svg'
        tmp.write_text(out)
        dest = out_dir / ('' if scale == 1 else f'{scale}.0x') / name
        dest.parent.mkdir(parents=True, exist_ok=True)
        subprocess.run(['magick', '-background', 'none', f'rsvg:{tmp}',
                        '-strip', '-define', 'png:color-type=6', str(dest)], check=True)
        tmp.unlink()
        print(dest.relative_to(out_dir), w, 'x', h)
