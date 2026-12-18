#!/usr/bin/env python3
"""Lâminas Gêmeas deitadas no túmulo (arte A3 do dev) -> assets/sprites/world/cavernas/laminas_gemeas_no_tumulo.png.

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
