"""Arte dos perigos das Cavernas (diretrizes HK, seção 8.2; Fase 4), a partir das imagens do dev (P1 e P2).

Entradas (assets/source/cavernas/, fundo magenta):
- cavernas_cristais_cortantes_tira.jpg: a tira do chão; o desenho se repete a cada 1/6 da largura.
- cavernas_cristal_que_cai.jpg: à esquerda a pedra do teto, à direita o cristal que cai.
Saídas (assets/sprites/world/cavernas/, 2x do jogo):
- cristal_cortante_tira.png: UM período, 128 x 76 (2 tiles x 38 px no mundo). Começa num vão entre os tufos: um
  trecho que comece em coluna par e tenha largura par não corta nenhum cristal grande na ponta.
- cristal_que_cai_base.png: a pedra do teto (topo plano, encosta no teto).
- cristal_que_cai.png: o cristal que cai.
Rodar: python3 tools/levels/cavernas/processar_perigos.py
"""
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
SRC = ROOT / "assets/source/cavernas"
OUT = ROOT / "assets/sprites/world/cavernas"
PERIODS = 6
STRIP_SIZE = (128, 76)
BASE_WIDTH = 176
CRYSTAL_HEIGHT = 176


def key_magenta(path: Path) -> Image.Image:
    """Tira o fundo magenta (o quanto R e B passam do G) e limpa o magenta que sobra nas bordas."""
    rgb = np.asarray(Image.open(path).convert("RGB")).astype(np.float32)
    spill = np.minimum(rgb[..., 0], rgb[..., 2]) - rgb[..., 1]
    alpha = np.clip(1.0 - (spill - 25.0) / 150.0, 0.0, 1.0)
    a = np.maximum(alpha, 0.05)[..., None]
    clean = np.clip((rgb - np.array([255.0, 0.0, 255.0]) * (1.0 - a)) / a, 0, 255)
    clean[..., 2] = np.minimum(clean[..., 2], np.maximum(clean[..., 1] + 14.0, 0.0))  # nada aqui é roxo
    alpha[alpha < 0.08] = 0.0
    return Image.fromarray(np.dstack([clean, alpha * 255.0]).astype(np.uint8), "RGBA")


def scaled(im: Image.Image, size: tuple[int, int], box: tuple | None = None) -> Image.Image:
    # premultiplica (modo RGBa) para a cor do fundo não vazar na redução
    return im.convert("RGBa").resize(size, Image.LANCZOS, box=box).convert("RGBA")


def build_strip() -> None:
    im = key_magenta(SRC / "cavernas_cristais_cortantes_tira.jpg")
    alpha = np.asarray(im)[..., 3] > 128
    top = int(np.argmax(alpha.any(axis=1)))
    period = im.width / PERIODS
    height = alpha.sum(axis=0).astype(float)
    smooth = np.convolve(height, np.ones(9) / 9, "same")
    start = int(period * 0.4) + int(np.argmin(smooth[int(period * 0.4):int(period * 1.4)]))
    strip = scaled(im, STRIP_SIZE, (start, top, start + period, im.height))
    strip.save(OUT / "cristal_cortante_tira.png")
    print("tira", strip.size, "começa em", start, "período", period)


def build_falling() -> None:
    im = key_magenta(SRC / "cavernas_cristal_que_cai.jpg")
    half = im.width // 2
    for box, name, by_width in [((0, 0, half, im.height), "cristal_que_cai_base.png", True),
                                ((half, 0, im.width, im.height), "cristal_que_cai.png", False)]:
        part = im.crop(box)
        solid = part.getchannel("A").point(lambda v: 255 if v > 128 else 0)
        part = part.crop(solid.getbbox())
        k = BASE_WIDTH / part.width if by_width else CRYSTAL_HEIGHT / part.height
        part = scaled(part, (round(part.width * k), round(part.height * k)))
        part.save(OUT / name)
        print(name, part.size)


if __name__ == "__main__":
    build_strip()
    build_falling()
