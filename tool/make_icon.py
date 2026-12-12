"""Draws the Pic Color mark (spectrum ring + eyedropper) as PNGs."""
import colorsys, math, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter

import os, shutil
_FLUTTER = os.environ.get('FLUTTER_ROOT') or os.path.dirname(os.path.dirname(os.path.realpath(shutil.which('flutter') or 'flutter/bin/flutter')))
FONT = os.path.join(_FLUTTER, 'bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf')
# Run: python3 tool/make_icon.py <out_dir>
GLYPH = chr(0xF659)  # Icons.colorize_rounded
BG = (14, 15, 18, 255)      # palette background #0E0F12
INK = (244, 244, 246, 255)  # textPrimary #F4F4F6
S = 2048                    # work size, downsampled at the end

def spectrum_ring(size, ring_ratio):
    """A sweep gradient disc (hue 0 at the top, clockwise), with a hole."""
    img = Image.new('RGBA', (size, size))
    px = img.load()
    c = size / 2
    for y in range(size):
        for x in range(size):
            dx, dy = x - c + 0.5, y - c + 0.5
            ang = (math.degrees(math.atan2(dx, -dy)) + 360) % 360
            r, g, b = colorsys.hsv_to_rgb(ang / 360, 0.72, 1.0)
            px[x, y] = (int(r * 255), int(g * 255), int(b * 255), 255)
    mask = Image.new('L', (size, size), 0)
    d = ImageDraw.Draw(mask)
    d.ellipse((0, 0, size - 1, size - 1), fill=255)
    inset = size * ring_ratio
    d.ellipse((inset, inset, size - 1 - inset, size - 1 - inset), fill=0)
    img.putalpha(mask)
    return img

def mark(size, ring=0.054, glyph_ratio=0.43, disc=BG):
    """The bubble mark at [size]: ring, dark disc, eyedropper."""
    big = S
    out = Image.new('RGBA', (big, big), (0, 0, 0, 0))
    out.alpha_composite(spectrum_ring(big // 4, ring).resize((big, big), Image.LANCZOS))
    d = ImageDraw.Draw(out)
    inset = big * ring
    d.ellipse((inset, inset, big - inset, big - inset), fill=disc)
    font = ImageFont.truetype(FONT, int(big * glyph_ratio))
    box = d.textbbox((0, 0), GLYPH, font=font)
    w, h = box[2] - box[0], box[3] - box[1]
    d.text(((big - w) / 2 - box[0], (big - h) / 2 - box[1]), GLYPH, font=font, fill=INK)
    return out.resize((size, size), Image.LANCZOS)

ICON = dict(ring=0.085, glyph_ratio=0.5)

def on_square(size, mark_ratio, bg=BG, rounded=False):
    img = Image.new('RGBA', (size, size), bg if not rounded else (0, 0, 0, 0))
    if rounded:
        m = Image.new('L', (size * 4, size * 4), 0)
        ImageDraw.Draw(m).rounded_rectangle((0, 0, size * 4 - 1, size * 4 - 1), radius=size * 4 * 0.22, fill=255)
        bgimg = Image.new('RGBA', (size, size), bg)
        bgimg.putalpha(m.resize((size, size), Image.LANCZOS))
        img = bgimg
    ms = int(size * mark_ratio)
    img.alpha_composite(mark(ms, **ICON), ((size - ms) // 2, (size - ms) // 2))
    return img

out = sys.argv[1]
# Legacy/store icon: full square (the launcher masks it), mark at 70%.
on_square(1024, 0.74).save(f'{out}/icon_full.png')
# Adaptive foreground: transparent, mark inside the 66/108 safe zone.
fg = Image.new('RGBA', (1024, 1024), (0, 0, 0, 0))
ms = int(1024 * 0.88)  # flutter_launcher_icons insets it by 16%
fg.alpha_composite(mark(ms, **ICON), ((1024 - ms) // 2, (1024 - ms) // 2))
fg.save(f'{out}/icon_foreground.png')
# Splash mark (Flutter + native), transparent.
mark(768, **ICON).save(f'{out}/splash_mark.png')
# Preview of a rounded launcher icon.
on_square(512, 0.74, rounded=True).save(f'{out}/preview_rounded.png')
