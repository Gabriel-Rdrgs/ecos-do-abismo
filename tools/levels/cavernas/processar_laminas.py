#!/usr/bin/env python3
"""Lâminas Gêmeas: deitadas no túmulo (A3) e o ícone (A1), a partir das imagens do dev em assets/source/cavernas/.

    python3 tools/levels/cavernas/processar_laminas.py

Tira o fundo magenta, recorta e reduz para WIDTH px de largura no jogo (a imagem sai a 2x; o Sprite2D usa
escala 0,5). A cena do túmulo põe a base do desenho em cima da laje.
"""
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "art"))
from process_art import key_color, MAGENTA, TEAL  # noqa: E402

WIDTH = 60  # px do jogo

a = key_color(ROOT / "assets/source/cavernas/laminas_gemeas_no_tumulo.jpg", TEAL, MAGENTA, solid_core=True)
im = Image.fromarray(a)
im = im.crop(im.getchannel("A").point(lambda v: 255 if v > 40 else 0).getbbox())
s = 2 * WIDTH / im.width
im = im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS)
out = ROOT / "assets/sprites/world/cavernas/laminas_gemeas_no_tumulo.png"
im.save(out, optimize=True)
print(out.name, im.size)

# Ícone (A1 do fluxo do machado; fundo PRETO): o que não é fundo vira opaco (o brilho fica como borda suave).
import numpy as np  # noqa: E402
from scipy import ndimage  # noqa: E402

p = np.asarray(Image.open(ROOT / "assets/source/cavernas/laminas_gemeas_icone.jpg").convert("RGB")).astype(float)
v = p.max(axis=2)
core = ndimage.binary_fill_holes(v > 60)
alpha = np.where(core, 255.0, np.clip((v - 12) / 48.0, 0, 1) * 255.0)  # o halo teal some aos poucos
rgb = np.where(core[..., None], p, p / np.maximum(alpha[..., None] / 255.0, 0.05))
icon = Image.fromarray(np.dstack([np.clip(rgb, 0, 255), alpha]).astype(np.uint8))
icon = icon.crop(icon.getchannel("A").point(lambda a: 255 if a > 20 else 0).getbbox())
icon.thumbnail((256, 256), Image.LANCZOS)
canvas = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
canvas.alpha_composite(icon, ((256 - icon.width) // 2, (256 - icon.height) // 2))
canvas.save(ROOT / "assets/sprites/world/cavernas/icone_laminas_gemeas.png", optimize=True)
print("icone_laminas_gemeas.png", icon.size)
