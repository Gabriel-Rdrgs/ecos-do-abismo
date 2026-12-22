"""Velas dos Últimos Ecos (Praça do Santuário): a vela recortada do altar da Liriel e o degrau de pedra.
Saídas (2x do jogo): assets/sprites/world/santuario/vela_eco.png e degrau_velas.png.
Uso: python3 tools/art/build_echo_candles.py
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

DIR = Path(__file__).resolve().parents[2] / "assets/sprites/world/santuario"
# degraus de baixo para cima (largura, altura do espelho), em px de 2x
STEPS = [(376, 30), (300, 28), (180, 28)]
TREAD = 8 # a parte de cima do degrau, vista de leve

candle = Image.open(DIR / "lugar_capela.png").convert("RGBA").crop((41, 0, 62, 47))
candle.crop(candle.getbbox()).save(DIR / "vela_eco.png")

w = STEPS[0][0] + 8
h = sum(s[1] for s in STEPS) + TREAD + 4
rng = np.random.default_rng(7)
noise = Image.fromarray(rng.integers(0, 255, (h // 6 + 1, w // 9 + 1), np.uint8)).resize((w, h), Image.BICUBIC)
grain = Image.fromarray(rng.integers(0, 255, (h, w), np.uint8)).filter(ImageFilter.GaussianBlur(0.8))
shade = 1.0 + (np.asarray(noise, np.float32) / 255 - 0.5) * 0.22 + (np.asarray(grain, np.float32) / 255 - 0.5) * 0.18
im = Image.new("RGBA", (w, h))
d = ImageDraw.Draw(im)
y = h
for i, (sw, sh) in reversed(list(enumerate(STEPS))):  # de cima para baixo no desenho: o de baixo fica na frente
    base = h - sum(s[1] for s in STEPS[:i])
    x0, x1 = (w - sw) // 2, (w + sw) // 2
    top = base - sh
    d.rectangle((x0, top, x1, base - 1), fill=(150, 146, 134, 255), outline=(52, 50, 50, 255))
    d.rectangle((x0 - 3, top - TREAD + 3, x1 + 3, top + 3), fill=(196, 191, 174, 255), outline=(52, 50, 50, 255))
    d.line((x0 - 1, top + 2, x1 + 1, top + 2), fill=(118, 114, 106, 255))
    d.rectangle((x0 + 1, top + 4, x1 - 1, top + 7), fill=(112, 108, 102, 255))  # sombra da beirada
    x = x0 + int(rng.integers(40, 80))
    while x < x1 - 25:  # juntas das pedras
        d.line((x, top + 4, x + int(rng.integers(-2, 3)), base - 2), fill=(88, 85, 82, 255))
        x += int(rng.integers(55, 95))
a = np.asarray(im).astype(np.float32)
a[..., :3] = np.clip(a[..., :3] * shade[..., None] * 0.8, 0, 255)
Image.fromarray(a.astype(np.uint8), "RGBA").save(DIR / "degrau_velas.png")
print(candle.size, (w, h))
