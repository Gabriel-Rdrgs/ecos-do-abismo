"""Corta as 8 lajes da parede lisa da Garra (prompts P1–P4 de docs/05_ai_handoffs/prompts_arte_parede_lisa.md).

Entrada: assets/source/parede_lisa/<area>_parede_lisa_01.jpg (feito sobre o molde_parede_lisa_01.png:
duas colunas de 4 lajes, fundo magenta).
Saída: assets/tilesets/<area>/<area>_parede_lisa.png, as 8 lajes lado a lado (SLAB px cada; no jogo cada uma
vira uma célula de 32 px). Ordem: coluna da esquerda de cima para baixo, depois a da direita.

Também sai <area>_parede_lisa_riscos.png: só os três riscos de garra de cada laje (RGBA, fundo transparente),
para desenhar por cima do terreno da própria área (a parede continua sendo a rocha/alvenaria da sala).

Uso: python3 tools/levels/cavernas/processar_parede_lisa.py [area ...]   (sem área: todas as que existirem)
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[3]
SRC = ROOT / "assets" / "source" / "parede_lisa"
AREAS = ("cavernas", "ruinas", "santuario", "vila")
SLAB = 64
ROWS = 4
INSET = 3  # px da imagem cortados de cada lado da coluna (franja magenta do JPEG)


def _columns(mask: np.ndarray) -> list[tuple[int, int]]:
    """Faixas de x onde há parede (não magenta), da esquerda para a direita."""
    has = mask.any(axis=0)
    runs, start = [], None
    for x, v in enumerate(has):
        if v and start is None:
            start = x
        elif not v and start is not None:
            runs.append((start, x))
            start = None
    if start is not None:
        runs.append((start, len(has)))
    return [r for r in runs if r[1] - r[0] > 40]


def build(area: str) -> None:
    src = SRC / f"{area}_parede_lisa_01.jpg"
    if not src.exists():
        return
    im = Image.open(src).convert("RGB")
    a = np.asarray(im).astype(int)
    magenta = (a[:, :, 0] > 200) & (a[:, :, 1] < 90) & (a[:, :, 2] > 200)
    wall = ~magenta
    cols = _columns(wall)
    assert len(cols) == 2, f"{area}: esperava 2 colunas, achei {len(cols)}"
    slabs = []
    scratches = []
    for x0, x1 in cols:
        ys = np.nonzero(wall[:, x0:x1].any(axis=1))[0]
        y0, y1 = int(ys.min()), int(ys.max()) + 1
        h = (y1 - y0) / ROWS
        for r in range(ROWS):
            box = (x0 + INSET, int(y0 + r * h) + INSET, x1 - INSET, int(y0 + (r + 1) * h) - INSET)
            crop = im.crop(box)
            slabs.append(crop.resize((SLAB, SLAB), Image.LANCZOS))
            scratches.append(_scratches(crop).resize((SLAB, SLAB), Image.LANCZOS))
    sheet = Image.new("RGB", (SLAB * len(slabs), SLAB))
    for i, s in enumerate(slabs):
        sheet.paste(s, (i * SLAB, 0))
    out = ROOT / "assets" / "tilesets" / area / f"{area}_parede_lisa.png"
    out.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(out)
    print(f"{area}: {len(slabs)} lajes -> {out.relative_to(ROOT)}")
    decal = Image.new("RGBA", (SLAB * len(scratches), SLAB), (0, 0, 0, 0))
    for i, s in enumerate(scratches):
        decal.paste(s, (i * SLAB, 0))
    out = out.with_name(f"{area}_parede_lisa_riscos.png")
    decal.save(out)
    print(f"{area}: riscos -> {out.relative_to(ROOT)}")


def _scratches(crop: Image.Image) -> Image.Image:
    """Só os riscos da laje: o que é bem mais escuro que a pedra em volta, em manchas grandes (as rachaduras
    finas e a junta da borda ficam de fora), mais a borda clara que a arte desenha colada neles."""
    rgb = np.asarray(crop).astype(float)
    lum = rgb @ np.array([0.299, 0.587, 0.114])
    size = lum.shape[0]
    back = ndimage.median_filter(lum, size=max(size // 8, 9))
    dark = back - lum
    core = dark > 28
    margin = int(size * 0.1) # a moldura chanfrada da laje
    core[:margin, :] = core[-margin:, :] = False
    core[:, :margin] = core[:, -margin:] = False
    labels, n = ndimage.label(core)
    if n:
        areas = ndimage.sum(core, labels, range(1, n + 1))
        keep = [i + 1 for i, a in enumerate(areas) if a >= size * size * 0.004]
        core = np.isin(labels, keep)
    near = ndimage.binary_dilation(core, iterations=max(size // 60, 2))
    alpha = np.clip((dark - 8.0) / 28.0, 0.0, 1.0) * near
    rim = np.clip((lum - back - 6.0) / 30.0, 0.0, 0.8) * near * ~core
    out = np.zeros(lum.shape + (4,))
    out[..., :3] = rgb * 0.6 # mais escuro que na arte: no jogo o risco precisa aparecer na pedra da sala
    out[..., 3] = np.maximum(alpha, rim) * 255.0
    return Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), "RGBA")


if __name__ == "__main__":
    for area in sys.argv[1:] or AREAS:
        build(area)
