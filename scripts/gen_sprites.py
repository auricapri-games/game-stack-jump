"""Generate Stack Jump sprites with cosmic-space theme.

Reads palette from lib/ds/app_colors.dart:
  primary       #7303C0  (deep purple)
  secondary     #EC38BC  (magenta-pink)
  background    #03001E  (deep space)
  backgroundAlt #1A1A40  (navy)
  text          #FBFBFB  (white)
  accent        #FDEFF9  (pale pink)
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parent.parent / "assets" / "sprites"
OUT.mkdir(parents=True, exist_ok=True)
COVER_OUT = Path(__file__).resolve().parent.parent / "assets" / "cover"
COVER_OUT.mkdir(parents=True, exist_ok=True)


PRIMARY = (0x73, 0x03, 0xC0)
SECONDARY = (0xEC, 0x38, 0xBC)
BACKGROUND = (0x03, 0x00, 0x1E)
BG_ALT = (0x1A, 0x1A, 0x40)
TEXT = (0xFB, 0xFB, 0xFB)
ACCENT = (0xFD, 0xEF, 0xF9)
GOLD = (0xFF, 0xD7, 0x4A)
GOLD_DARK = (0xC9, 0x90, 0x12)


def _radial_gradient(size, inner, outer):
    """Make a square RGBA image filled with a radial gradient."""
    w, h = size, size
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    cx, cy = w / 2, h / 2
    rmax = (w / 2) ** 2 + (h / 2) ** 2
    px = img.load()
    for y in range(h):
        for x in range(w):
            d = ((x - cx) ** 2 + (y - cy) ** 2) / rmax
            if d > 1:
                d = 1
            t = d
            r = int(inner[0] + (outer[0] - inner[0]) * t)
            g = int(inner[1] + (outer[1] - inner[1]) * t)
            b = int(inner[2] + (outer[2] - inner[2]) * t)
            px[x, y] = (r, g, b, 255)
    return img


def _vertical_gradient(size, top, bottom):
    w, h = size
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = img.load()
    for y in range(h):
        t = y / max(1, h - 1)
        r = int(top[0] + (bottom[0] - top[0]) * t)
        g = int(top[1] + (bottom[1] - top[1]) * t)
        b = int(top[2] + (bottom[2] - top[2]) * t)
        for x in range(w):
            px[x, y] = (r, g, b, 255)
    return img


def _circle_mask(size, pad=0):
    m = Image.new("L", (size, size), 0)
    d = ImageDraw.Draw(m)
    d.ellipse([pad, pad, size - 1 - pad, size - 1 - pad], fill=255)
    return m


def _round_rect_mask(size, radius, pad=0):
    w, h = size
    m = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(m)
    d.rounded_rectangle(
        [pad, pad, w - 1 - pad, h - 1 - pad], radius=radius, fill=255
    )
    return m


def _drop_shadow(img, blur=6, offset=(0, 4), color=(0, 0, 0, 160)):
    """Return composited image: shadow under img."""
    w, h = img.size
    canvas_w = w + abs(offset[0]) + blur * 2
    canvas_h = h + abs(offset[1]) + blur * 2
    canvas = Image.new("RGBA", (canvas_w, canvas_h), (0, 0, 0, 0))

    alpha = img.split()[-1]
    shadow = Image.new("RGBA", (w, h), color)
    shadow.putalpha(alpha)
    shadow = shadow.filter(ImageFilter.GaussianBlur(blur))

    canvas.alpha_composite(shadow, (blur + offset[0], blur + offset[1]))
    canvas.alpha_composite(img, (blur, blur))
    return canvas


def gen_character():
    """Astronaut-like cosmic mascot: round body, helmet visor, glow."""
    # Render at 4x for anti-alias, downscale later
    sup = 4
    s = 50 * sup
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))

    # Body (rounded squircle in primary->secondary gradient)
    body_size = int(s * 0.78)
    body_pad_x = (s - body_size) // 2
    body_pad_y = int(s * 0.18)

    body_grad = _vertical_gradient((body_size, body_size), SECONDARY, PRIMARY)
    body_mask = Image.new("L", (body_size, body_size), 0)
    md = ImageDraw.Draw(body_mask)
    md.rounded_rectangle(
        [0, 0, body_size - 1, body_size - 1],
        radius=int(body_size * 0.42),
        fill=255,
    )
    body = Image.new("RGBA", (body_size, body_size), (0, 0, 0, 0))
    body.paste(body_grad, (0, 0), body_mask)
    img.alpha_composite(body, (body_pad_x, body_pad_y))

    # Helmet visor (oval, accent color, glossy)
    visor_w = int(body_size * 0.62)
    visor_h = int(body_size * 0.38)
    visor_x = body_pad_x + (body_size - visor_w) // 2
    visor_y = body_pad_y + int(body_size * 0.18)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle(
        [visor_x, visor_y, visor_x + visor_w, visor_y + visor_h],
        radius=int(visor_h * 0.5),
        fill=(255, 255, 255, 235),
    )
    # Visor inner gradient (sky/space)
    visor_inner = _vertical_gradient(
        (visor_w - 8 * sup, visor_h - 6 * sup), (40, 30, 90), (10, 5, 40)
    )
    visor_mask = Image.new("L", visor_inner.size, 0)
    ImageDraw.Draw(visor_mask).rounded_rectangle(
        [0, 0, visor_inner.size[0] - 1, visor_inner.size[1] - 1],
        radius=int(visor_inner.size[1] * 0.5),
        fill=255,
    )
    img.paste(visor_inner, (visor_x + 4 * sup, visor_y + 3 * sup), visor_mask)

    # Visor highlight
    hl_w = int(visor_w * 0.32)
    hl_h = int(visor_h * 0.5)
    d.rounded_rectangle(
        [
            visor_x + int(visor_w * 0.12),
            visor_y + int(visor_h * 0.18),
            visor_x + int(visor_w * 0.12) + hl_w,
            visor_y + int(visor_h * 0.18) + hl_h,
        ],
        radius=int(hl_h * 0.5),
        fill=(255, 255, 255, 200),
    )

    # Tiny eyes inside visor
    eye_r = int(s * 0.025)
    eye_y = visor_y + visor_h // 2 - eye_r
    eye_dx = visor_w // 4
    cx = visor_x + visor_w // 2
    for ex in (cx - eye_dx, cx + eye_dx):
        d.ellipse(
            [ex - eye_r, eye_y, ex + eye_r, eye_y + eye_r * 2],
            fill=(255, 255, 255, 255),
        )

    # Soft outer glow (around body)
    glow = Image.new("RGBA", img.size, (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.rounded_rectangle(
        [
            body_pad_x - 4 * sup,
            body_pad_y - 4 * sup,
            body_pad_x + body_size + 4 * sup,
            body_pad_y + body_size + 4 * sup,
        ],
        radius=int(body_size * 0.5),
        fill=(*SECONDARY, 100),
    )
    glow = glow.filter(ImageFilter.GaussianBlur(8 * sup))
    final = Image.alpha_composite(glow, img)

    # Downscale
    final = final.resize((50, 50), Image.LANCZOS)
    final.save(OUT / "character.png")
    print(f"Wrote {OUT/'character.png'}")


def gen_block():
    """Cosmic platform — wide, with neon edge glow."""
    sup = 4
    w, h = 80 * sup, 80 * sup
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))

    # Platform body (much wider than tall, anchored center)
    pw = int(w * 0.92)
    ph = int(h * 0.36)
    px = (w - pw) // 2
    py = (h - ph) // 2

    grad = _vertical_gradient((pw, ph), PRIMARY, BG_ALT)
    mask = _round_rect_mask((pw, ph), radius=int(ph * 0.45))
    block = Image.new("RGBA", (pw, ph), (0, 0, 0, 0))
    block.paste(grad, (0, 0), mask)
    img.alpha_composite(block, (px, py))

    # Top highlight (thin glossy strip)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle(
        [px + 6 * sup, py + 3 * sup, px + pw - 6 * sup, py + 12 * sup],
        radius=int(6 * sup),
        fill=(*SECONDARY, 140),
    )

    # Neon outline (secondary color blurred)
    glow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.rounded_rectangle(
        [px - 2 * sup, py - 2 * sup, px + pw + 2 * sup, py + ph + 2 * sup],
        radius=int(ph * 0.5),
        outline=(*SECONDARY, 220),
        width=int(2.5 * sup),
    )
    glow = glow.filter(ImageFilter.GaussianBlur(3 * sup))
    img = Image.alpha_composite(glow, img)

    # A few stars/sparkles on the platform
    for sx, sy, sr in [
        (px + int(pw * 0.18), py + int(ph * 0.55), 2 * sup),
        (px + int(pw * 0.45), py + int(ph * 0.7), int(1.5 * sup)),
        (px + int(pw * 0.78), py + int(ph * 0.45), 2 * sup),
    ]:
        ImageDraw.Draw(img).ellipse(
            [sx - sr, sy - sr, sx + sr, sy + sr], fill=(*ACCENT, 200)
        )

    img = img.resize((80, 80), Image.LANCZOS)
    img.save(OUT / "block.png")
    print(f"Wrote {OUT/'block.png'}")


def gen_coin():
    """Gold coin with star center, glow."""
    sup = 4
    s = 24 * sup
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))

    # Outer glow
    glow = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse(
        [2 * sup, 2 * sup, s - 2 * sup, s - 2 * sup],
        fill=(*GOLD, 180),
    )
    glow = glow.filter(ImageFilter.GaussianBlur(3 * sup))
    img = Image.alpha_composite(img, glow)

    # Coin body radial gradient
    body_size = int(s * 0.84)
    pad = (s - body_size) // 2
    grad = _radial_gradient(body_size, GOLD, GOLD_DARK)
    mask = _circle_mask(body_size)
    coin = Image.new("RGBA", (body_size, body_size), (0, 0, 0, 0))
    coin.paste(grad, (0, 0), mask)
    img.alpha_composite(coin, (pad, pad))

    # Outline
    d = ImageDraw.Draw(img)
    d.ellipse(
        [pad, pad, pad + body_size - 1, pad + body_size - 1],
        outline=(120, 80, 0, 220),
        width=max(1, int(0.6 * sup)),
    )

    # Center 4-point star
    cx, cy = s // 2, s // 2
    star_r = int(body_size * 0.32)
    points = []
    import math
    for i in range(8):
        angle = -math.pi / 2 + i * math.pi / 4
        r = star_r if i % 2 == 0 else star_r // 2
        points.append((cx + r * math.cos(angle), cy + r * math.sin(angle)))
    d.polygon(points, fill=(*ACCENT, 230))

    # Glossy highlight
    d.ellipse(
        [
            pad + int(body_size * 0.18),
            pad + int(body_size * 0.12),
            pad + int(body_size * 0.46),
            pad + int(body_size * 0.32),
        ],
        fill=(255, 255, 255, 150),
    )

    img = img.resize((24, 24), Image.LANCZOS)
    img.save(OUT / "coin.png")
    print(f"Wrote {OUT/'coin.png'}")


def gen_cover_placeholder():
    """Static cover (240x240) until animated webp pipeline runs."""
    sup = 2
    s = 240 * sup
    img = _vertical_gradient((s, s), BACKGROUND, BG_ALT)

    # Stars
    import random
    rng = random.Random(42)
    d = ImageDraw.Draw(img, "RGBA")
    for _ in range(80):
        x = rng.randint(0, s - 1)
        y = rng.randint(0, s - 1)
        r = rng.randint(1, 3) * sup
        a = rng.randint(80, 220)
        d.ellipse([x - r, y - r, x + r, y + r], fill=(*ACCENT, a))

    # Stack of 3 platforms
    for i, scale in enumerate([0.92, 0.78, 0.62]):
        pw = int(s * 0.7 * scale)
        ph = int(s * 0.07)
        py = int(s * (0.78 - i * 0.18))
        px = (s - pw) // 2
        grad = _vertical_gradient((pw, ph), PRIMARY, BG_ALT)
        mask = _round_rect_mask((pw, ph), radius=int(ph * 0.45))
        layer = Image.new("RGBA", (pw, ph), (0, 0, 0, 0))
        layer.paste(grad, (0, 0), mask)
        img.alpha_composite(layer, (px, py))

    # Mascot on top platform
    char_size = int(s * 0.25)
    char_x = (s - char_size) // 2
    char_y = int(s * (0.62 - char_size / s))
    body_grad = _vertical_gradient((char_size, char_size), SECONDARY, PRIMARY)
    body_mask = _round_rect_mask(
        (char_size, char_size), radius=int(char_size * 0.42)
    )
    body = Image.new("RGBA", (char_size, char_size), (0, 0, 0, 0))
    body.paste(body_grad, (0, 0), body_mask)
    img.alpha_composite(body, (char_x, char_y))

    img = img.resize((240, 240), Image.LANCZOS)
    img.save(COVER_OUT / "static.png")
    print(f"Wrote {COVER_OUT/'static.png'}")


if __name__ == "__main__":
    gen_character()
    gen_block()
    gen_coin()
    gen_cover_placeholder()
