"""Draws the Flutter Jobs logo and writes every platform's app icons.

Run from the repo root: python3 tool/generate_icons.py [--preview out.png]
"""
import json
import math
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

NAVY = (11, 37, 69)
BLUE = (1, 117, 194)
CYAN = (84, 197, 248)
WHITE = (255, 255, 255)
SUPERSAMPLE = 4


def gradient(size):
    image = Image.new('RGBA', (size, size))
    pixels = image.load()
    for y in range(size):
        for x in range(size):
            t = (x + y) / (2 * (size - 1))
            pixels[x, y] = tuple(round(a + (b - a) * t) for a, b in zip(NAVY, BLUE)) + (255,)
    return image


def radar(size, scale, monochrome=False):
    """The radar art on a transparent canvas; `scale` is the art box / canvas."""
    canvas = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    art = size * scale
    cx = cy = size / 2

    def px(value):
        return value * art

    sweep = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    sweep_draw = ImageDraw.Draw(sweep)
    radius = px(0.42)
    box = [cx - radius, cy - radius, cx + radius, cy + radius]
    steps = 60
    for i in range(steps):
        start = 255 + i
        alpha = round(150 * (i + 1) / steps)
        sweep_draw.pieslice(box, start, start + 1.6, fill=WHITE + (alpha,))
    canvas = Image.alpha_composite(canvas, sweep)

    draw = ImageDraw.Draw(canvas)
    stroke = max(1, round(px(0.028)))
    for ring, alpha in [(0.42, 120), (0.29, 150), (0.16, 190)]:
        r = px(ring)
        draw.ellipse([cx - r, cy - r, cx + r, cy + r], outline=WHITE + (alpha,), width=stroke)

    edge = math.radians(315)
    draw.line(
        [cx, cy, cx + radius * math.cos(edge), cy + radius * math.sin(edge)],
        fill=WHITE + (255,),
        width=stroke,
    )
    dot = px(0.045)
    draw.ellipse([cx - dot, cy - dot, cx + dot, cy + dot], fill=WHITE + (255,))

    blip_angle = math.radians(300)
    bx = cx + px(0.30) * math.cos(blip_angle)
    by = cy + px(0.30) * math.sin(blip_angle)
    blip_color = WHITE if monochrome else CYAN

    glow = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    glow_r = px(0.13)
    ImageDraw.Draw(glow).ellipse(
        [bx - glow_r, by - glow_r, bx + glow_r, by + glow_r],
        fill=blip_color + (150,),
    )
    canvas = Image.alpha_composite(canvas, glow.filter(ImageFilter.GaussianBlur(px(0.05))))

    draw = ImageDraw.Draw(canvas)
    blip = px(0.065)
    draw.ellipse([bx - blip, by - blip, bx + blip, by + blip], fill=blip_color + (255,))
    core = px(0.03)
    draw.ellipse([bx - core, by - core, bx + core, by + core], fill=WHITE + (255,))

    if monochrome:
        alpha = canvas.getchannel('A')
        canvas = Image.new('RGBA', (size, size), WHITE + (0,))
        canvas.putalpha(alpha)
    return canvas


def render(size, *, background=True, rounded=False, scale=0.8, monochrome=False):
    big = size * SUPERSAMPLE
    image = gradient(big) if background else Image.new('RGBA', (big, big), (0, 0, 0, 0))
    image = Image.alpha_composite(image, radar(big, scale, monochrome))
    if rounded:
        mask = Image.new('L', (big, big), 0)
        ImageDraw.Draw(mask).rounded_rectangle([0, 0, big - 1, big - 1], radius=big * 0.22, fill=255)
        image.putalpha(mask)
    return image.resize((size, size), Image.LANCZOS)


def save(image, path, opaque=False):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    (image.convert('RGB') if opaque else image).save(path)


def android(res):
    densities = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}
    for name, factor in densities.items():
        folder = res / f'mipmap-{name}'
        save(render(round(48 * factor), rounded=True, scale=0.78), folder / 'ic_launcher.png')
        layer = round(108 * factor)
        save(gradient(layer), folder / 'ic_launcher_background.png')
        save(render(layer, background=False, scale=0.6), folder / 'ic_launcher_foreground.png')
        save(render(layer, background=False, scale=0.6, monochrome=True), folder / 'ic_launcher_monochrome.png')
    adaptive = res / 'mipmap-anydpi-v26' / 'ic_launcher.xml'
    adaptive.parent.mkdir(parents=True, exist_ok=True)
    adaptive.write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@mipmap/ic_launcher_background" />\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground" />\n'
        '    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />\n'
        '</adaptive-icon>\n'
    )


def ios(appiconset):
    contents = json.loads((appiconset / 'Contents.json').read_text())
    for entry in contents['images']:
        points = float(entry['size'].split('x')[0])
        pixels = round(points * int(entry['scale'].rstrip('x')))
        save(render(pixels, scale=0.8), appiconset / entry['filename'], opaque=True)


def web(folder):
    save(render(32, rounded=True, scale=0.86), folder / 'favicon.png')
    for size in (192, 512):
        save(render(size, rounded=True, scale=0.8), folder / 'icons' / f'Icon-{size}.png')
        save(render(size, scale=0.62), folder / 'icons' / f'Icon-maskable-{size}.png')


def main():
    if '--preview' in sys.argv:
        out = sys.argv[sys.argv.index('--preview') + 1]
        sheet = Image.new('RGBA', (1080, 300), (240, 240, 240, 255))
        sheet.alpha_composite(render(256, rounded=True), (20, 22))
        sheet.alpha_composite(render(256, scale=0.62), (296, 22))
        sheet.alpha_composite(render(256, background=False, scale=0.62, monochrome=True)
                              .resize((256, 256)), (572, 22))
        sheet.alpha_composite(render(48, rounded=True), (850, 126))
        sheet.alpha_composite(render(32, rounded=True, scale=0.86), (920, 134))
        sheet.alpha_composite(render(16, rounded=True, scale=0.86), (970, 142))
        sheet.save(out)
        return

    root = Path(__file__).resolve().parent.parent
    android(root / 'android/app/src/main/res')
    ios(root / 'ios/Runner/Assets.xcassets/AppIcon.appiconset')
    web(root / 'web')
    save(render(256, rounded=True), root / 'linux/runner/resources/app_icon.png')
    save(render(1024, rounded=True), root / 'tool/flutter_jobs_logo.png')


if __name__ == '__main__':
    main()
