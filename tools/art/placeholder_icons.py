"""Ícones PROVISÓRIOS de Memória (64x64) para itens da loja ainda sem arte.
Troque pelos de verdade (prompts em docs/05_ai_handoffs/prompts_arte_loja.md) com o mesmo nome.
Uso: python3 tools/art/placeholder_icons.py
"""
import math
import os
from PIL import Image, ImageDraw, ImageFilter

OUT = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "ui", "memorias")
S = 4  # desenha em 4x e reduz (bordas suaves)


def glow(size, center, radius, color):
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    d.ellipse([center[0] - radius, center[1] - radius, center[0] + radius, center[1] + radius], fill=color)
    return layer.filter(ImageFilter.GaussianBlur(radius * 0.45))


def luz_reconfortante():
    n = 64 * S
    im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    c = (n / 2, n / 2)
    im.alpha_composite(glow(n, c, 22 * S, (255, 190, 100, 170)))
    d = ImageDraw.Draw(im)
    for i in range(12):  # raios
        a = i * math.pi / 6
        r0, r1 = 11 * S, (24 if i % 2 == 0 else 19) * S
        d.line([(c[0] + math.cos(a) * r0, c[1] + math.sin(a) * r0), (c[0] + math.cos(a) * r1, c[1] + math.sin(a) * r1)],
               fill=(242, 214, 150, 255), width=2 * S)
    d.ellipse([c[0] - 9 * S, c[1] - 9 * S, c[0] + 9 * S, c[1] + 9 * S], fill=(255, 236, 190, 255),
              outline=(150, 112, 60, 255), width=S)
    d.ellipse([c[0] - 4 * S, c[1] - 4 * S, c[0] + 4 * S, c[1] + 4 * S], fill=(255, 250, 232, 255))
    return im.resize((64, 64), Image.LANCZOS)


def lamina_sagrada():
    n = 64 * S
    im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    im.alpha_composite(glow(n, (n / 2, n / 2), 20 * S, (255, 235, 170, 140)))
    blade = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(blade)
    cx = n / 2
    d.polygon([(cx, 6 * S), (cx + 4 * S, 14 * S), (cx + 4 * S, 42 * S), (cx - 4 * S, 42 * S), (cx - 4 * S, 14 * S)],
              fill=(214, 212, 200, 255), outline=(90, 86, 80, 255))
    d.line([(cx, 10 * S), (cx, 41 * S)], fill=(255, 246, 214, 255), width=S)
    d.rectangle([cx - 12 * S, 42 * S, cx + 12 * S, 46 * S], fill=(176, 138, 70, 255), outline=(80, 60, 30, 255))
    d.rectangle([cx - 2 * S, 46 * S, cx + 2 * S, 56 * S], fill=(92, 70, 52, 255))
    d.ellipse([cx - 4 * S, 55 * S, cx + 4 * S, 61 * S], fill=(176, 138, 70, 255))
    blade = blade.rotate(-35, resample=Image.BICUBIC, center=(n / 2, n / 2))
    im.alpha_composite(blade)
    return im.resize((64, 64), Image.LANCZOS)


def _sword(teal):
    n = 64 * S
    im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    im.alpha_composite(glow(n, (n / 2, n / 2), 20 * S, (90, 235, 215, 150) if teal else (255, 235, 170, 140)))
    blade = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(blade)
    cx = n / 2
    edge = (150, 255, 235, 255) if teal else (255, 246, 214, 255)
    d.polygon([(cx, 6 * S), (cx + 4 * S, 14 * S), (cx + 4 * S, 42 * S), (cx - 4 * S, 42 * S), (cx - 4 * S, 14 * S)],
              fill=(200, 210, 210, 255), outline=(70, 90, 90, 255))
    d.line([(cx, 10 * S), (cx, 41 * S)], fill=edge, width=S)
    d.rectangle([cx - 12 * S, 42 * S, cx + 12 * S, 46 * S], fill=(120, 120, 126, 255), outline=(50, 50, 56, 255))
    d.rectangle([cx - 2 * S, 46 * S, cx + 2 * S, 56 * S], fill=(70, 60, 54, 255))
    d.ellipse([cx - 4 * S, 55 * S, cx + 4 * S, 61 * S], fill=(120, 120, 126, 255))
    if teal:  # cacos de cristal em volta do fio
        for (x, y) in [(cx + 9 * S, 18 * S), (cx - 10 * S, 28 * S), (cx + 8 * S, 34 * S)]:
            d.polygon([(x, y - 3 * S), (x + 2 * S, y), (x, y + 3 * S), (x - 2 * S, y)], fill=(120, 245, 225, 255))
    im.alpha_composite(blade.rotate(-35, resample=Image.BICUBIC, center=(n / 2, n / 2)))
    return im.resize((64, 64), Image.LANCZOS)


def _pot(body, seal, label):
    n = 64 * S
    im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    im.alpha_composite(glow(n, (n / 2, 30 * S), 16 * S, seal[:3] + (110,)))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([18 * S, 22 * S, 46 * S, 56 * S], radius=6 * S, fill=body, outline=(40, 32, 26, 255), width=S)
    d.rectangle([20 * S, 16 * S, 44 * S, 24 * S], fill=seal, outline=(60, 48, 30, 255), width=S)
    d.ellipse([27 * S, 34 * S, 37 * S, 44 * S], fill=label)
    return im.resize((64, 64), Image.LANCZOS)


def agulhas():
    n = 64 * S
    im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    im.alpha_composite(glow(n, (n / 2, n / 2), 18 * S, (90, 235, 215, 120)))
    d = ImageDraw.Draw(im)
    for dx in (-8, 0, 8):
        x = n / 2 + dx * S
        d.polygon([(x, 8 * S), (x + 2.5 * S, 16 * S), (x + 1.5 * S, 54 * S), (x - 1.5 * S, 54 * S), (x - 2.5 * S, 16 * S)],
                  fill=(150, 240, 228, 255), outline=(40, 110, 104, 255))
    d.rectangle([n / 2 - 13 * S, 38 * S, n / 2 + 13 * S, 42 * S], fill=(110, 84, 60, 255))
    return im.resize((64, 64), Image.LANCZOS)


def agulha_projetil():
    """Sprite do projétil (96x16): agulha de cristal deitada, ponta para a direita."""
    im = Image.new("RGBA", (96 * S, 16 * S), (0, 0, 0, 0))
    im.alpha_composite(glow(96 * S, (60 * S, 8 * S), 7 * S, (90, 235, 215, 120)).crop((0, 52 * S, 96 * S, 68 * S)))
    d = ImageDraw.Draw(im)
    d.polygon([(4 * S, 8 * S), (70 * S, 5 * S), (92 * S, 8 * S), (70 * S, 11 * S)], fill=(160, 245, 232, 255),
              outline=(40, 120, 112, 255))
    d.line([(10 * S, 8 * S), (88 * S, 8 * S)], fill=(235, 255, 250, 255), width=S)
    return im.resize((96, 16), Image.LANCZOS)


def _dart(d, x, y, ang, s=1.0):
    """Dardo de eco (losango alongado) em (x, y), apontando para `ang` (radianos)."""
    c, sn = math.cos(ang), math.sin(ang)
    pts = [(14, 0), (0, 4), (-10, 0), (0, -4)]
    poly = [(x + (px * c - py * sn) * S * s, y + (px * sn + py * c) * S * s) for px, py in pts]
    d.polygon(poly, fill=(150, 245, 230, 255), outline=(40, 120, 112, 255))


def leque():
    n = 64 * S
    im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    im.alpha_composite(glow(n, (22 * S, 32 * S), 14 * S, (90, 235, 215, 140)))
    d = ImageDraw.Draw(im)
    for a in (-0.45, 0.0, 0.45):
        _dart(d, 22 * S + math.cos(a) * 22 * S, 32 * S + math.sin(a) * 22 * S, a)
    return im.resize((64, 64), Image.LANCZOS)


def errante():
    n = 64 * S
    im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    im.alpha_composite(glow(n, (44 * S, 20 * S), 12 * S, (90, 235, 215, 150)))
    d = ImageDraw.Draw(im)
    pts = [(10 + i * 2.6, 50 - 22 * math.sin(i / 13 * math.pi / 2) - i * 0.6) for i in range(14)]
    for i in range(len(pts) - 1):  # rastro curvo
        a = int(40 + 12 * i)
        d.line([(pts[i][0] * S, pts[i][1] * S), (pts[i + 1][0] * S, pts[i + 1][1] * S)], fill=(90, 235, 215, a), width=2 * S)
    _dart(d, 46 * S, 20 * S, -0.5, 1.2)
    return im.resize((64, 64), Image.LANCZOS)


def mapa():
    """Objeto: mapa enrolado pela metade (papel envelhecido, traço a tinta)."""
    n = 64 * S
    im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.polygon([(10 * S, 16 * S), (50 * S, 12 * S), (54 * S, 46 * S), (14 * S, 52 * S)], fill=(214, 198, 160, 255),
              outline=(96, 78, 52, 255))
    for x0, y0, x1, y1 in [(18, 22, 30, 26), (30, 26, 34, 38), (34, 38, 46, 36), (22, 40, 30, 44)]:
        d.line([(x0 * S, y0 * S), (x1 * S, y1 * S)], fill=(70, 56, 40, 255), width=S)
    d.ellipse([44 * S, 8 * S, 58 * S, 50 * S], fill=(186, 168, 128, 255), outline=(96, 78, 52, 255), width=S)
    d.ellipse([48 * S, 12 * S, 54 * S, 46 * S], fill=(150, 132, 96, 255))
    return im.resize((64, 64), Image.LANCZOS)


if __name__ == "__main__":
    # Os ícones da loja já têm arte de verdade (process_art.py loja). Aqui ficam os provisórios
    # de itens ainda sem arte (o mapa do Cálamo).
    objetos = os.path.join(OUT, "..", "objetos")
    os.makedirs(objetos, exist_ok=True)
    mapa().save(os.path.join(objetos, "icone_mapa.png"))
    print("ok")
