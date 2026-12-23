"""Arte dos Vagantes das Três Batidas, das tiras do dev (B1 e B2, fundo magenta).

Entradas: assets/source/vagantes/vagante_perdido_tira.jpg (batendo, punho na parede, percebe, de pé)
          assets/source/vagantes/vagantes_descansando_tira.jpg (joelhos, xícara, mais velho, jovem dormindo)
Saídas: assets/sprites/world/vagante_perdido.png e vagantes_descansando.png: 4 quadros lado a lado, 3x do jogo
        (escala 0,333), chão GROUND_PAD px acima da borda de baixo.
Uso: python3 tools/art/build_lost_vagante.py
"""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "assets/source/vagantes"
OUT = ROOT / "assets/sprites/world"
FRAME = (176, 216)
GROUND_PAD = 6
# tira: (escala, [(x0, x1) de cada figura na tira])
STRIPS = {
    "vagante_perdido": (0.234, [(20, 527), (510, 1017), (1005, 1512), (1465, 1972)]),
    "vagantes_descansando": (0.262, [(55, 500), (503, 910), (912, 1562), (1564, 1950)]),
}


def key_magenta(path: Path) -> np.ndarray:
    """Tira o magenta e a névoa rosada em volta; depois limpa o rosa e o verde que sobraram no pano e na pele."""
    rgb = np.asarray(Image.open(path).convert("RGB")).astype(np.float32)
    spill = np.maximum(np.minimum(rgb[..., 0], rgb[..., 2]) - rgb[..., 1], 0.0)
    alpha = np.clip((1.0 - spill / 255.0 - 0.5) / 0.32, 0.0, 1.0)
    rgb[..., 0] -= spill
    rgb[..., 2] -= spill
    rgb[..., 1] = np.minimum(rgb[..., 1], (rgb[..., 0] + rgb[..., 2]) * 0.5 * 1.04)
    # rosa refletido do fundo (azul acima do verde num tom quente): volta para a cor de pele
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    pink = np.clip((b - g) / 14.0 + 0.6, 0.0, 1.0) * np.clip((r - g) / 30.0 - 0.4, 0.0, 1.0)
    rgb[..., 1] = g + (np.maximum(g, r * 0.76) - g) * pink
    rgb[..., 2] = b + (r * 0.62 - b) * pink
    return np.dstack([np.clip(rgb, 0, 255), alpha * 255.0]).astype(np.uint8)


for name, (k, spans) in STRIPS.items():
    art = key_magenta(SRC / f"{name}_tira.jpg")
    sheet = Image.new("RGBA", (FRAME[0] * len(spans), FRAME[1]))
    for i, (x0, x1) in enumerate(spans):
        cell = art[:, x0:x1].copy()
        # pedaços do vizinho que entram na faixa: fica só a figura maior
        labels, n = ndimage.label(cell[..., 3] > 40)
        big = 1 + int(np.argmax(ndimage.sum(np.ones_like(labels), labels, range(1, n + 1))))
        keep = ndimage.binary_dilation(labels == big, iterations=2)
        cell[~keep] = 0
        rows = np.nonzero((cell[..., 3] > 128).sum(axis=1) > 12)[0]
        ground = int(rows[-1]) + 1
        im = Image.fromarray(cell, "RGBA").convert("RGBa")
        im = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS).convert("RGBA")
        sheet.paste(im, (i * FRAME[0] + (FRAME[0] - im.width) // 2, FRAME[1] - GROUND_PAD - round(ground * k)))
        print(name, i, "altura", round((ground - rows[0]) * k / 3), "px no jogo")
    sheet.save(OUT / f"{name}.png")
