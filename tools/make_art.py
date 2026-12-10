"""Generates all marketing/store art procedurally (original, no external assets).
Run: python3 tools/make_art.py  -> writes marketing/*.png"""
import math, random, os
from PIL import Image, ImageDraw, ImageFilter, ImageFont

OUT = os.path.join(os.path.dirname(__file__), "..", "marketing")
os.makedirs(OUT, exist_ok=True)
FONT = "/usr/share/fonts/opentype/inter/Inter-Black.otf"
if not os.path.exists(FONT):
    FONT = "/usr/share/fonts/opentype/inter/InterDisplay-Bold.otf"

def font(size):
    return ImageFont.truetype(FONT, size)

def space_bg(w, h, seed=1):
    rnd = random.Random(seed)
    img = Image.new("RGB", (w, h))
    px = img.load()
    for y in range(h):
        t = y / h
        r = int(25 + 40 * t); g = int(10 + 15 * t); b = int(60 + 60 * (1 - t))
        for x in range(w):
            px[x, y] = (r, g, b)
    d = ImageDraw.Draw(img)
    for _ in range(int(w * h / 900)):
        x, y = rnd.randrange(w), rnd.randrange(h)
        s = rnd.choice([1, 1, 1, 2, 2, 3])
        c = rnd.randint(170, 255)
        d.ellipse([x, y, x + s, y + s], fill=(c, c, 255))
    # nebula glow
    glow = Image.new("RGB", (w, h))
    gd = ImageDraw.Draw(glow)
    for _ in range(6):
        cx, cy, rr = rnd.randrange(w), rnd.randrange(h), rnd.randint(w // 6, w // 3)
        col = rnd.choice([(120, 40, 200), (200, 60, 160), (40, 80, 200)])
        gd.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], fill=col)
    glow = glow.filter(ImageFilter.GaussianBlur(w // 10))
    return Image.blend(img, glow, 0.35)

def meteor(img, cx, cy, r, color, trail=True, seed=0):
    rnd = random.Random(seed)
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    if trail:
        for i in range(30, 0, -1):
            t = i / 30
            tx, ty = cx - r * 2.6 * t, cy - r * 2.6 * t
            rr = r * (1 - t * 0.7)
            a = int(160 * (1 - t))
            d.ellipse([tx - rr, ty - rr, tx + rr, ty + rr], fill=(255, 200, 90, a))
    halo = Image.new("RGBA", img.size, (0, 0, 0, 0))
    hd = ImageDraw.Draw(halo)
    hd.ellipse([cx - r * 1.5, cy - r * 1.5, cx + r * 1.5, cy + r * 1.5], fill=color + (150,))
    halo = halo.filter(ImageFilter.GaussianBlur(r * 0.5))
    layer = Image.alpha_composite(halo, layer)
    d = ImageDraw.Draw(layer)
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=color + (255,))
    dark = tuple(max(0, int(c * 0.55)) for c in color)
    for _ in range(7):
        a = rnd.uniform(0, math.tau); dist = rnd.uniform(0, r * 0.6); cr = rnd.uniform(r * 0.08, r * 0.22)
        x, y = cx + math.cos(a) * dist, cy + math.sin(a) * dist
        d.ellipse([x - cr, y - cr, x + cr, y + cr], fill=dark + (255,))
    light = tuple(min(255, int(c * 1.3 + 40)) for c in color)
    d.ellipse([cx - r * 0.55, cy - r * 0.65, cx - r * 0.1, cy - r * 0.25], fill=light + (200,))
    img.alpha_composite(layer) if img.mode == "RGBA" else img.paste(layer, (0, 0), layer)

def text(img, s, cx, cy, size, fill=(255, 230, 80), stroke=(40, 10, 70), sw=None):
    d = ImageDraw.Draw(img)
    f = font(size)
    sw = sw or max(3, size // 9)
    d.text((cx, cy), s, font=f, fill=fill, anchor="mm", stroke_width=sw, stroke_fill=stroke)

COLORS = [(255, 120, 50), (90, 180, 255), (255, 205, 50), (170, 70, 255), (60, 230, 120), (230, 30, 80), (255, 80, 220)]

def icon():
    img = space_bg(512, 512, 3).convert("RGBA")
    meteor(img, 330, 300, 120, (255, 110, 40), seed=1)
    meteor(img, 140, 150, 55, (90, 180, 255), seed=2)
    meteor(img, 150, 400, 45, (60, 230, 120), trail=False, seed=3)
    text(img, "+", 220, 260, 120, fill=(255, 255, 255))
    text(img, "METEOR", 256, 60, 78)
    text(img, "MERGE", 256, 462, 92)
    img.convert("RGB").save(os.path.join(OUT, "icon_512.png"))

def thumb(idx, headline, sub):
    img = space_bg(1920, 1080, 10 + idx).convert("RGBA")
    rnd = random.Random(idx)
    sizes = [60, 85, 115, 150, 200]
    xs = [260, 560, 900, 1290, 1700]
    for i, (x, s) in enumerate(zip(xs, sizes)):
        meteor(img, x, 650 - i * 20, s, COLORS[(i + idx) % len(COLORS)], trail=(i == 4), seed=i + idx)
        if i < 4:
            text(img, "+", x + s + (xs[i + 1] - sizes[i + 1] - x - s) / 2, 650 - i * 20, 90, fill=(255, 255, 255))
    text(img, "METEOR MERGE", 960, 160, 170)
    text(img, headline, 960, 930, 96, fill=(255, 255, 255))
    if sub:
        text(img, sub, 960, 1030, 52, fill=(170, 255, 170))
    img.convert("RGB").save(os.path.join(OUT, f"thumbnail_{idx}.png"))

def pass_icon(name, label, color, glyph):
    img = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse([16, 16, 496, 496], fill=(35, 20, 70, 255), outline=color + (255,), width=22)
    meteor(img, 256, 230, 110, color, trail=False, seed=len(name))
    text(img, glyph, 256, 235, 120, fill=(255, 255, 255))
    text(img, label, 256, 410, 70)
    img.save(os.path.join(OUT, f"pass_{name}.png"))

if __name__ == "__main__":
    icon()
    thumb(1, "MERGE METEORS. GROW A GALAXY.", "35 cosmic tiers to discover!")
    thumb(2, "FROM PEBBLE TO BLACK HOLE", "Merge • Upgrade • Rebirth")
    thumb(3, "CAN YOU REACH THE BIG BANG?", "")
    pass_icon("DoubleCash", "2X CASH", (60, 200, 90), "$")
    pass_icon("AutoMerge", "AUTO", (255, 130, 40), "∞")
    pass_icon("ExtraSlots", "+6 SLOTS", (70, 120, 240), "+6")
    pass_icon("VIP", "VIP", (255, 200, 40), "★")
    print("ok")
