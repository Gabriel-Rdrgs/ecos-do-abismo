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


if __name__ == "__main__":
    luz_reconfortante().save(os.path.join(OUT, "icone_luz_reconfortante.png"))
    lamina_sagrada().save(os.path.join(OUT, "icone_lamina_sagrada.png"))
    print("ok")
