#!/usr/bin/env python3
"""Generate every HERM OS image asset from code.

Deterministic: same inputs, same pixels. Run from the repo root:

    python3 themes/generate-branding.py

Writes:
  themes/herm-wallpaper/herm-wallpaper-2560x1440.png
  themes/herm-logo/herm-logo.png          1024x1024, transparent background
  themes/herm-logo/herm-logo-256.png      application icon
  themes/herm-plymouth/logo.png           256x256, the boot splash mark
  themes/herm-installer/herm-banner.png   800x75, the installer header

The mark is the one Ashraf chose for HERM AI: the letter H in gold. The palette is
near-black plus gold, so the desktop, the boot splash and the installer look like
the same product.
"""
import os

from PIL import Image, ImageDraw, ImageFont, features

HERE = os.path.dirname(os.path.abspath(__file__))

BG_TOP = (5, 8, 11)
BG_BOTTOM = (14, 26, 34)
INK = (11, 15, 20)
GOLD = (217, 180, 90)
GOLD_BRIGHT = (242, 212, 138)
GOLD_DIM = (138, 116, 66)
TEXT = (240, 238, 232)
TEXT_DIM = (150, 158, 165)

LATIN_BOLD = [
    "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
    "/usr/share/fonts/truetype/noto/NotoSans-Bold.ttf",
    "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf",
]
LATIN_REG = [
    "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
    "/usr/share/fonts/truetype/noto/NotoSans-Regular.ttf",
]
AR_BOLD = [
    "/usr/share/fonts/truetype/noto/NotoKufiArabic-Bold.ttf",
    "/usr/share/fonts/truetype/noto/NotoSansArabic-Bold.ttf",
]


def pick(paths):
    for p in paths:
        if os.path.exists(p):
            return p
    raise SystemExit("no usable font in: %s" % paths)


def font(paths, size):
    return ImageFont.truetype(pick(paths), size)


def gradient(w, h):
    img = Image.new("RGB", (1, h))
    px = img.load()
    for y in range(h):
        t = (y / max(1, h - 1)) ** 0.9
        px[0, y] = tuple(int(BG_TOP[i] + (BG_BOTTOM[i] - BG_TOP[i]) * t) for i in range(3))
    return img.resize((w, h), Image.BILINEAR)


def add_light(img, cx, cy, radius, colour, strength=0.22):
    """Additive radial light, done in plain Pillow (no numpy on the build host)."""
    w, h = img.size
    layer = Image.new("RGB", (w, h), (0, 0, 0))
    d = ImageDraw.Draw(layer)
    steps = 40
    for i in range(steps, 0, -1):
        r = radius * i / steps
        a = strength * (1 - i / steps) ** 2
        d.ellipse([cx - r, cy - r, cx + r, cy + r],
                  fill=tuple(int(c * a) for c in colour))
    return Image.blend(img, Image.blend(img, layer, 0.0), 0.0) if False else _add(img, layer)


def _add(a, b):
    from PIL import ImageChops
    return ImageChops.add(a, b)


def mark(size, background=None, padding=0.16, border=True):
    """The HERM mark: a gold H inside a rounded square."""
    s = size
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if background is not None:
        d.rounded_rectangle([0, 0, s - 1, s - 1], radius=int(s * 0.22), fill=background)
    if border:
        w = max(2, int(s * 0.012))
        d.rounded_rectangle([w, w, s - 1 - w, s - 1 - w], radius=int(s * 0.22),
                            outline=GOLD + (110,), width=w)
    pad = int(s * padding)
    f = font(LATIN_BOLD, s - 2 * pad)
    bbox = d.textbbox((0, 0), "H", font=f)
    tw, th = bbox[2] - bbox[0], bbox[3] - bbox[1]
    d.text(((s - tw) / 2 - bbox[0], (s - th) / 2 - bbox[1]), "H", font=f, fill=GOLD + (255,))
    return img


def wallpaper():
    w, h = 2560, 1440
    img = gradient(w, h)

    # A faint mark in the bottom-right corner: presence, not a floating element a
    # person could mistake for a broken icon. The top-left stays empty because that
    # is where the desktop puts its icons.
    ghost = mark(1100, background=None, border=False).point(lambda v: int(v * 0.09))
    img.paste(ghost, (int(w * 0.66), int(h * 0.52)), ghost)
    img = add_light(img, int(w * 0.88), int(h * 0.12), int(w * 0.55), GOLD_BRIGHT, 0.16)
    img = add_light(img, int(w * 0.04), int(h * 0.98), int(w * 0.40), (26, 104, 124), 0.10)

    # Lockup on the right half, clear of the icons.
    x = int(w * 0.50)
    y = int(h * 0.44)
    d = ImageDraw.Draw(img)
    d.line([(x, y - 34), (x + int(w * 0.20), y - 34)], fill=GOLD_DIM, width=3)
    d.text((x, y), "HERM OS", font=font(LATIN_BOLD, 132), fill=TEXT)
    d.text((x + 4, y + 160), "Local AI operating system",
           font=font(LATIN_REG, 44), fill=GOLD)
    if features.check("raqm"):
        d.text((x + 2, y + 232), "نظام تشغيل بالذكاء الاصطناعي، على جهازك",
               font=font(AR_BOLD, 56), fill=TEXT_DIM, direction="rtl", language="ar")

    img.save(os.path.join(HERE, "herm-wallpaper", "herm-wallpaper-2560x1440.png"), optimize=True)
    print("wallpaper: 2560x1440")


def boot_splash():
    """The image behind the boot menu.

    Debian's live images draw their own header there, including the distribution
    name and the build date; replacing the image is what makes the first screen a
    person sees say HERM OS instead of Debian.
    """
    w, h = 640, 480
    img = Image.new("RGB", (w, h), BG_TOP)
    d = ImageDraw.Draw(img)
    for yy in range(h):
        t = yy / (h - 1)
        d.line([(0, yy), (w, yy)],
               fill=tuple(int(BG_TOP[i] + (BG_BOTTOM[i] - BG_TOP[i]) * t) for i in range(3)))
    logo = mark(92, background=INK, border=True)
    img.paste(logo, (28, 26), logo)
    d.text((134, 34), "HERM OS", font=font(LATIN_BOLD, 40), fill=TEXT)
    d.text((136, 82), "Local AI operating system", font=font(LATIN_REG, 17), fill=GOLD)
    d.line([(28, 136), (612, 136)], fill=GOLD_DIM, width=2)
    img.save(os.path.join(HERE, "herm-boot", "splash.png"))
    print("boot splash: 640x480")

    # GRUB (UEFI boot) draws its own background at 1024x768.
    g = Image.new("RGB", (1024, 768), BG_TOP)
    gd = ImageDraw.Draw(g)
    for yy in range(768):
        t = yy / 767
        gd.line([(0, yy), (1024, yy)],
                fill=tuple(int(BG_TOP[i] + (BG_BOTTOM[i] - BG_TOP[i]) * t) for i in range(3)))
    glogo = mark(150, background=INK, border=True)
    g.paste(glogo, (60, 52), glogo)
    gd.text((238, 70), "HERM OS", font=font(LATIN_BOLD, 64), fill=TEXT)
    gd.text((240, 152), "Local AI operating system", font=font(LATIN_REG, 26), fill=GOLD)
    gd.line([(60, 232), (964, 232)], fill=GOLD_DIM, width=3)
    g.save(os.path.join(HERE, "herm-boot", "grub-splash.png"))
    print("grub splash: 1024x768")


def logo_files():
    mark(1024, background=None, border=False).save(os.path.join(HERE, "herm-logo", "herm-logo.png"))
    mark(256, background=INK, border=True).save(os.path.join(HERE, "herm-logo", "herm-logo-256.png"))
    mark(256, background=None, border=False).save(os.path.join(HERE, "herm-plymouth", "logo.png"))

    svg = """<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" width="100" height="100">
  <rect x="1" y="1" width="98" height="98" rx="22" fill="#0b0f14" stroke="#d9b45a" stroke-opacity="0.45" stroke-width="1.2"/>
  <path d="M32 26 h10 v20 h16 V26 h10 v48 h-10 V55 H42 v19 H32 Z" fill="#d9b45a"/>
</svg>
"""
    open(os.path.join(HERE, "herm-logo", "herm-logo.svg"), "w", encoding="utf-8").write(svg)
    print("logo: png 1024, icon 256, plymouth 256, svg")


def banner():
    w, h = 800, 75
    img = Image.new("RGB", (w, h), INK)
    d = ImageDraw.Draw(img)
    d.line([(0, h - 2), (w, h - 2)], fill=GOLD_DIM, width=2)
    logo = mark(56, background=None, border=False)
    img.paste(logo, (18, (h - 56) // 2), logo)
    d.text((86, 22), "HERM OS", font=font(LATIN_BOLD, 30), fill=TEXT)
    d.text((w - 210, 28), "HERM OS installer", font=font(LATIN_REG, 18), fill=GOLD)
    img.save(os.path.join(HERE, "herm-installer", "herm-banner.png"))
    print("installer banner: 800x75")


if __name__ == "__main__":
    os.makedirs(os.path.join(HERE, "herm-boot"), exist_ok=True)
    wallpaper()
    logo_files()
    banner()
    boot_splash()
