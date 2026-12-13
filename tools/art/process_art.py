"""Processa as artes geradas por IA (assets/source/) em arquivos prontos para o Godot.

Uso (na raiz do repositório):
    pip install pillow numpy scipy
    python3 tools/art/process_art.py

O que faz:
- Personagem (fundo magenta): remove o fundo "desmisturando" cada pixel em
  cinza + teal + magenta, o que recupera a transparência das bordas e dos brilhos
  sem deixar franja rosa. Separa os quadros de cada tira, normaliza a escala entre
  animações (ANIMS[].altura_em_pe) e monta uma folha única com os pés alinhados.
  Saída: assets/sprites/player/ecovagante_sheet.png (+ .json com as medidas).
- VFX (fundo preto): alpha = brilho do pixel. Saída: assets/vfx/*.png
- Chão e fundo: só converte para PNG. Saída: assets/textures/*.png

Se uma animação nova ficar maior/menor que as outras, ajuste a "altura_em_pe"
dela em ANIMS (altura, na imagem original, que o personagem teria em pé).
"""
import json
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "assets" / "source"

STAND_PX = 192   # altura do personagem em pé na folha final
COLUMNS = 6
# (nome da linha na folha, arquivo em assets/source, quadros, altura_em_pe na imagem original)
ANIMS = [
    ("idle", "ecovagante_idle_tira.jpg", 4, 442),
    ("run", "ecovagante_run_tira.jpg", 6, 425),
    ("jump", "ecovagante_jump_tira.jpg", 4, 440),
    ("attack", "ecovagante_attack_tira.jpg", 4, 448),
    ("dash", "ecovagante_dash_tira.jpg", 3, 690),
    ("cast", "ecovagante_cast_tira.jpg", 4, 443),
    ("hurt_death", "ecovagante_hurt_death_tira.jpg", 6, 405),
]
# (arquivo, saída, quadros, escala)
VFX = [
    ("vfx_slash_tira.jpg", "vfx_slash.png", 4, 0.5),
    ("vfx_dash_tira.jpg", "vfx_dash.png", 4, 0.5),
    ("vfx_eco_dart_tira.jpg", "vfx_eco_dart.png", 6, 0.5),
    ("vfx_hit_tira.jpg", "vfx_hit.png", 3, 0.4),
]
TEXTURES = ["ruinas_chao_01", "ruinas_fundo_longe_01"]

# Modelo por pixel: P = cinza*(1,1,1) + t*TEAL + k*(1,0,1); alpha = 1 - k/255
TEAL = np.array([0.2, 0.9, 0.85])
_MINV = np.linalg.inv(np.array([[1, TEAL[0], 1], [1, TEAL[1], 0], [1, TEAL[2], 1]], dtype=np.float64))


def key_magenta(path: Path) -> np.ndarray:
    p = np.asarray(Image.open(path).convert("RGB")).astype(np.float64)
    k = np.clip((p @ _MINV.T)[..., 2], 0, 255)
    a = 1.0 - k / 255.0
    a = np.where(a < 0.10, 0.0, a)
    a = np.clip((a - 0.10) / 0.90, 0, 1)
    fg = (p - k[..., None] * np.array([1, 0, 1])) / np.maximum(1.0 - k / 255.0, 0.05)[..., None]
    return np.dstack([np.clip(fg, 0, 255), a * 255]).astype(np.uint8)


def key_black(path: Path) -> np.ndarray:
    p = np.asarray(Image.open(path).convert("RGB")).astype(np.float64)
    a = np.clip((p.max(axis=2) - 12) / (255 - 12), 0, 1)
    fg = p / np.maximum(a, 0.05)[..., None]
    return np.dstack([np.clip(fg, 0, 255), a * 255]).astype(np.uint8)


def split_frames(rgba: np.ndarray, n: int, thr: int = 40) -> list:
    """Cada pedaço desenhado vai inteiro para o quadro onde está a maior parte dele."""
    mask = rgba[..., 3] > thr
    lab, num = ndimage.label(mask, structure=np.ones((3, 3)))
    w = rgba.shape[1]
    cols = mask.sum(axis=0)
    cell = w / n
    cuts = [0]
    for i in range(1, n):
        lo, hi = int(i * cell - cell * 0.35), int(i * cell + cell * 0.35)
        cuts.append(lo + int(np.argmin(cols[lo:hi])))
    cuts.append(w)
    owner = np.full(num + 1, -1, dtype=int)
    ys, xs = np.nonzero(lab)
    labs = lab[ys, xs]
    fidx = np.searchsorted(cuts, xs, side="right") - 1
    for c in range(1, num + 1):
        owner[c] = np.bincount(fidx[labs == c], minlength=n).argmax()
    frames = []
    for f in range(n):
        keep = np.isin(lab, np.nonzero(owner == f)[0])
        near = ndimage.binary_dilation(keep, iterations=6)
        fr = rgba.copy()
        fr[..., 3] = np.where(near, fr[..., 3], 0)
        ys2, xs2 = np.nonzero(fr[..., 3] > 0)
        frames.append(fr[ys2.min():ys2.max() + 1, xs2.min():xs2.max() + 1])
    return frames


def anchor_x(fr: np.ndarray) -> float:
    """x do tronco: mediana dos pixels opacos na faixa 12%–40% da altura (capuz/ombros)."""
    ys, xs = np.nonzero(fr[..., 3] > 40)
    top, h = ys.min(), ys.max() - ys.min()
    band = (ys > top + 0.12 * h) & (ys < top + 0.40 * h)
    return float(np.median(xs[band]))


def build_player_sheet() -> None:
    anims = {}
    for name, file, n, stand_h in ANIMS:
        s = STAND_PX / stand_h
        frames = []
        for crop in split_frames(key_magenta(SRC / file), n):
            im = Image.fromarray(crop).resize(
                (max(1, round(crop.shape[1] * s)), max(1, round(crop.shape[0] * s))), Image.LANCZOS)
            fr = np.asarray(im)
            frames.append((fr, anchor_x(fr)))
        anims[name] = frames
    left = max(ax for v in anims.values() for _, ax in v)
    right = max(fr.shape[1] - ax for v in anims.values() for fr, ax in v)
    half = int(np.ceil(max(left, right))) + 4
    cw = 2 * half
    ch = max(fr.shape[0] for v in anims.values() for fr, _ in v) + 12
    base = ch - 4
    sheet = Image.new("RGBA", (cw * COLUMNS, ch * len(anims)), (0, 0, 0, 0))
    meta = {"cell_w": cw, "cell_h": ch, "baseline_y": base, "columns": COLUMNS, "rows": {}}
    for r, (name, frames) in enumerate(anims.items()):
        for c, (fr, ax) in enumerate(frames):
            sheet.alpha_composite(Image.fromarray(fr), (int(round(c * cw + half - ax)), base - fr.shape[0] + r * ch))
        meta["rows"][name] = {"row": r, "frames": len(frames)}
    out = ROOT / "assets" / "sprites" / "player"
    sheet.save(out / "ecovagante_sheet.png", optimize=True)
    (out / "ecovagante_sheet.json").write_text(json.dumps(meta, indent=2))
    print("folha do player:", sheet.size, meta)


def build_vfx() -> None:
    for file, out_name, n, s in VFX:
        im = Image.fromarray(key_black(SRC / file))
        cw = im.size[0] // n
        im = im.crop((0, 0, cw * n, im.size[1]))
        im = im.resize((round(cw * s) * n, round(im.size[1] * s)), Image.LANCZOS)
        im.save(ROOT / "assets" / "vfx" / out_name, optimize=True)
        print(out_name, im.size)


def build_textures() -> None:
    for name in TEXTURES:
        Image.open(SRC / f"{name}.jpg").convert("RGB").save(ROOT / "assets" / "textures" / f"{name}.png", optimize=True)
        print(name)


if __name__ == "__main__":
    build_player_sheet()
    build_vfx()
    build_textures()
