"""Terreno das Cavernas de Cristal a partir da arte do dev (assets/source/cavernas/).

Saídas (skin "cavernas" do RuinTerrainArt):
- assets/tilesets/cavernas/cavernas_dual.png + scripts/world/cavernas_dual_pieces.gd: as peças "dual grid" do T1
  (e do T2, quando existir). A IA não segue o molde à risca, então:
  * só entram as peças (células de 128 px) que batem com o molde em pelo menos MIN_MATCH;
  * a forma de cada peça é a do MOLDE (não a da pintura): as bordas entre peças vizinhas encaixam sempre;
    onde o molde é pedra e a pintura deixou magenta (contorno um pouco para dentro), a cor vem do pixel
    pintado mais próximo.
- cavernas_laje_esq/meio1/meio2/dir.png: a prancha da mina do T3 (sem os pontaletes, que ficariam soltos).
- cavernas_beiral_viga.png + cavernas_beiral_suporte.png: a viga da mina presa na parede e a escora
  embaixo dela (T3), espelhadas para a parede ficar à esquerda, como o RuinTerrainArt espera.

Rodar da raiz do projeto: python3 tools/levels/cavernas/processar_terreno.py
"""
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "art"))
import terrain_templates as tt  # noqa: E402
from process_art import (DUAL_CELL, DUAL_MOLD_SIZE, DUAL_TEX, _build_dual, _resized, _save_rgba,  # noqa: E402
                         key_magenta)

SRC = ROOT / "assets" / "source" / "cavernas"
MOLDS = ROOT / "assets" / "source" / "moldes" / "cavernas"
OUT = ROOT / "assets" / "tilesets" / "cavernas"
PIECES_GD = ROOT / "scripts" / "world" / "cavernas_dual_pieces.gd"
TMP = Path(tempfile.mkdtemp()) # pinturas limpas (fundo magenta), só para o corte
MIN_MATCH = 0.85
DEEP_FROM = 40.0 # px do molde: a partir daqui (longe do ar) a pedra começa a escurecer
DEEP_RAMP = 22.0 # ... e chega à cor do miolo em DEEP_FROM + DEEP_RAMP (meia peça)
PATCH_BOX = (1250, 744, 1506, 1000) # na amostra (2000 px de largura): a encosta em camadas, abaixo do chão
PATCH_DIM = 0.85
PATCH_CONTRAST = 0.45
TERRAIN = [("cavernas_terreno_01.jpg", "molde_cavernas_terreno_01.png", tt.TERRAIN_01),
           ("cavernas_terreno_02.jpg", "molde_cavernas_terreno_02.png", tt.TERRAIN_02)]


def _mold_rock(name: str) -> np.ndarray:
    m = np.asarray(Image.open(MOLDS / name).convert("RGB")).astype(int)
    return ~((m[..., 0] > 180) & (m[..., 2] > 180) & (m[..., 1] < 110))


def clean_terrain(src: str, mold: str, grid: str) -> Path | None:
    """Pintura com a forma do molde nas peças boas e magenta no resto. Devolve o caminho (ou None)."""
    if not (SRC / src).exists():
        return None
    rock = _mold_rock(mold)
    painted = _resized(key_magenta(SRC / src), *DUAL_MOLD_SIZE)
    paint_rock = painted[..., 3] > 128
    # cor da pedra pintada mais próxima, para os pixels que o molde diz pedra e a pintura deixou vazio
    _, (iy, ix) = ndimage.distance_transform_edt(~paint_rock, return_indices=True)
    color = painted[iy, ix, :3]
    out = np.zeros((*rock.shape, 3), np.uint8)
    out[:] = (255, 0, 255)
    g = tt.parse(grid)
    c_ = DUAL_CELL
    kept, dropped = 0, []
    for r in range(DUAL_MOLD_SIZE[1] // c_):
        for c in range(DUAL_MOLD_SIZE[0] // c_):
            sl = (slice(r * c_, (r + 1) * c_), slice(c * c_, (c + 1) * c_))
            if not rock[sl].any():
                continue
            match = float((rock[sl] == paint_rock[sl]).mean())
            if match < MIN_MATCH:
                dropped.append(f"({c},{r}) {tt.piece_mask(g, c, r)} {match:.2f}")
                continue
            kept += 1
            out[sl][rock[sl]] = color[sl][rock[sl]]
    out = _calm(out, rock)
    print(f"{src}: {kept} peças boas; fora: {', '.join(dropped) or 'nenhuma'}")
    path = TMP / src.replace(".jpg", ".png")
    Image.fromarray(out).save(path)
    return path


def _calm(rgb: np.ndarray, rock: np.ndarray) -> np.ndarray:
    """Repetida a cada tile, a pintura vira estampa: o teal dos cristais apaga (fica um veio fraco) e o miolo
    (longe do ar) vira a rocha em camadas da amostra T0, repetida a cada tile e igual em todas as peças."""
    f = rgb.astype(np.float64)
    grey = f.mean(axis=2, keepdims=True)
    teal = np.clip(((f[..., 1] + f[..., 2]) / 2 - f[..., 0] - 25) / 60, 0, 1)[..., None]
    f = f * (1 - 0.75 * teal) + grey * 0.8 * (0.75 * teal)
    dist = ndimage.distance_transform_edt(rock)
    deep = np.clip((dist - DEEP_FROM) / DEEP_RAMP, 0, 1)[..., None]
    # miolo: a mesma textura de rocha em todas as peças, alinhada à grade de 128 px (um tile). Como cada peça
    # é exatamente um período da textura, as peças vizinhas emendam sem xadrez.
    patch = _rock_patch()
    h, w = rock.shape
    tiled = np.tile(patch, (h // DUAL_CELL + 1, w // DUAL_CELL + 1, 1))[:h, :w]
    f = f * (1 - deep) + tiled * deep
    out = rgb.copy()
    out[rock] = np.clip(f, 0, 255).astype(np.uint8)[rock]
    return out


def _rock_patch() -> np.ndarray:
    """Um pedaço da parede de rocha em camadas da amostra (T0), repetível nas duas direções, em 128 x 128."""
    img = Image.open(SRC / "cavernas_material_amostra.jpg").convert("RGB")
    k = img.width / 2000
    box = tuple(round(v * k) for v in PATCH_BOX)
    a = np.asarray(img.crop(box).resize((DUAL_CELL, DUAL_CELL), Image.LANCZOS)).astype(np.float64)
    grey = a.mean(axis=2, keepdims=True)
    teal = np.clip(((a[..., 1] + a[..., 2]) / 2 - a[..., 0] - 25) / 60, 0, 1)[..., None]
    a = a * (1 - teal) + grey * 0.8 * teal
    # mistura com a cópia deslocada de meia peça: as bordas passam a emendar
    n = DUAL_CELL
    t = np.sin(np.linspace(0, np.pi, n)) ** 2
    wgt = np.minimum.outer(t, t)[..., None]
    rolled = np.roll(a, (n // 2, n // 2), axis=(0, 1))
    a = a * wgt + rolled * (1 - wgt)
    # contraste baixo: repetida a cada tile, uma rocha marcada vira estampa de escamas
    mean = a.reshape(-1, 3).mean(axis=0)
    return (mean + (a - mean) * PATCH_CONTRAST) * PATCH_DIM


def platforms() -> None:
    plat = _resized(key_magenta(SRC / "cavernas_plataformas_01.jpg"), *DUAL_MOLD_SIZE)
    c_ = DUAL_CELL
    # prancha: topo na linha 7, colunas 4 a 7; os pontaletes (abaixo da tábua) saem
    plank = plat[7 * c_:8 * c_, 4 * c_:8 * c_].copy()
    plank[40:] = 0
    for i, name in enumerate(["esq", "meio1", "meio2", "dir"]):
        _save_rgba(_resized(plank[:, i * c_:(i + 1) * c_], DUAL_TEX, DUAL_TEX), OUT / f"cavernas_laje_{name}.png")
    # viga (linha 5, da coluna 7 até a parede da direita) e a escora embaixo: espelhadas
    beam = plat[5 * c_ - 4:5 * c_ + 40, 7 * c_:10 * c_ + 10][:, ::-1]
    _save_rgba(_resized(beam, beam.shape[1] // 2, beam.shape[0] // 2), OUT / "cavernas_beiral_viga.png")
    brace = plat[5 * c_ + 34:6 * c_ + 124, 8 * c_:10 * c_ + 10].copy()[:, ::-1]
    _save_rgba(_resized(brace, brace.shape[1] // 2, brace.shape[0] // 2), OUT / "cavernas_beiral_suporte.png")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    sources = [p for p in (clean_terrain(*t) for t in TERRAIN) if p is not None]
    _build_dual(sources, OUT / "cavernas_dual.png", PIECES_GD, "CavernasDualPieces")
    platforms()


if __name__ == "__main__":
    main()
