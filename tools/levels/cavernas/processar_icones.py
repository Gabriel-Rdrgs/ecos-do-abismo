"""Ícones das Cavernas a partir da arte do dev (fundo preto liso), em assets/source/cavernas/:
- garra_medalhao.jpg -> assets/sprites/world/cavernas/habilidade_garra.png (512) e icone_garra.png (128).
  O disco é de pedra escura: recortar pelo preto o deixaria transparente, então o recorte é a FORMA
  (tudo que não é fundo, com os buracos preenchidos), com a borda suavizada.
- fragmento_chama_2.jpg -> fragmento_chama_2.png (512): o cristal fica opaco e o brilho em volta vira
  transparência (key_black), para não ficar um quadrado preto em volta.

Rodar da raiz do projeto: python3 tools/levels/cavernas/processar_icones.py
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "art"))
from process_art import crop_alpha, key_black  # noqa: E402

SRC = ROOT / "assets" / "source" / "cavernas"
OUT = ROOT / "assets" / "sprites" / "world" / "cavernas"


def _fit(rgba: np.ndarray, size: int, margin: float = 0.04) -> Image.Image:
    img = Image.fromarray(crop_alpha(rgba, 2))
    inner = round(size * (1 - 2 * margin))
    k = inner / max(img.size)
    img = img.resize((max(1, round(img.width * k)), max(1, round(img.height * k))), Image.LANCZOS)
    out = Image.new("RGBA", (size, size))
    out.paste(img, ((size - img.width) // 2, (size - img.height) // 2), img)
    return out


def medallion() -> None:
    p = np.asarray(Image.open(SRC / "garra_medalhao.jpg").convert("RGB")).astype(np.float64)
    shape = ndimage.binary_fill_holes(p.max(axis=2) > 28)
    lab, _ = ndimage.label(shape)
    biggest = np.argmax(np.bincount(lab.ravel())[1:]) + 1
    shape = ndimage.binary_erosion(lab == biggest, iterations=2)
    alpha = ndimage.gaussian_filter(shape.astype(np.float64), 1.2)
    rgba = np.dstack([p, alpha * 255]).astype(np.uint8)
    _fit(rgba, 512).save(OUT / "habilidade_garra.png", optimize=True)
    _fit(rgba, 128).save(OUT / "icone_garra.png", optimize=True)


def fragment() -> None:
    glow = key_black(SRC / "fragmento_chama_2.jpg").astype(np.float64)
    p = np.asarray(Image.open(SRC / "fragmento_chama_2.jpg").convert("RGB")).astype(np.float64)
    body = ndimage.binary_fill_holes(p.max(axis=2) > 60)
    body = ndimage.gaussian_filter(ndimage.binary_erosion(body, iterations=2).astype(np.float64), 1.2)
    # o cristal fica opaco (a cor original); fora dele, só o brilho, transparente pelo preto
    a = np.maximum(glow[..., 3] / 255, body)
    rgb = glow[..., :3] * (1 - body[..., None]) + p * body[..., None]
    rgba = np.dstack([rgb, a * 255]).clip(0, 255).astype(np.uint8)
    _fit(rgba, 512, 0.08).save(OUT / "fragmento_chama_2.png", optimize=True)


if __name__ == "__main__":
    medallion()
    fragment()
