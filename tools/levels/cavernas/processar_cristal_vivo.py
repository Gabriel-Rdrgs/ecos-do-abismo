#!/usr/bin/env python3
"""Arte do Cristal Vivo (chefe das Cavernas) a partir das imagens do dev (assets/source/cavernas/).

    python3 tools/levels/cavernas/processar_cristal_vivo.py

Sai em assets/sprites/enemy/, sempre a 2 px por px do jogo (o jogo desenha a 0,5):
- cavernas_cristal_vivo_corpo{,_rachado,_quebrado}.png: o corpo atrás da arena. Escala escolhida para o
  buraco do meio cair no núcleo do jogo (HurtBox a CORE_Y px acima do chão). O chão é a base da imagem.
- cavernas_cristal_vivo_nucleo_{fechado,aberto,atordoado}.png: o núcleo (disco de CORE_PX px), por cima do buraco.
- cavernas_cristal_vivo_mao_sheet.png: a mão, 2 colunas (quadros) x 4 linhas (hover, warn, slam, stuck).
  Mesma posição em todas as tiras (o gerador manteve o enquadramento). A ponta dos dedos fica em HAND_TIP da
  célula; o braço some aos poucos em cima (a imagem corta o braço reto).
Os números de encaixe (base, buraco, ponta dos dedos) ficam em CavernasCristalVivoArt (gerado aqui).
"""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "art"))
from process_art import key_color, MAGENTA, TEAL  # noqa: E402

SRC = ROOT / "assets" / "source" / "cavernas"
OUT = ROOT / "assets" / "sprites" / "enemy"
GD = ROOT / "scripts" / "enemy" / "cavernas_cristal_vivo_art.gd"

CORE_Y = 120.0      # altura do núcleo no jogo (HurtBox do chefe)
CORE_PX = 120.0     # diâmetro do disco do núcleo no jogo
HAND_W = 88.0       # largura da mão no jogo (a Hitbox tem 76)
BODIES = ["corpo", "corpo_rachado", "corpo_quebrado"]
CORES = ["fechado", "aberto", "atordoado"]
HAND_ROWS = ["hover", "warn", "slam", "stuck"]


def _alpha_box(a: np.ndarray, thr: int = 40) -> tuple[int, int, int, int]:
    ys, xs = np.nonzero(a[..., 3] > thr)
    return xs.min(), ys.min(), xs.max() + 1, ys.max() + 1


def bodies() -> dict:
    ref = key_color(SRC / "cristal_vivo_corpo.jpg", TEAL, MAGENTA, solid_core=True)
    gray = np.asarray(Image.open(SRC / "cristal_vivo_corpo.jpg").convert("L")).astype(int)
    dark = (gray < 45) & (ref[..., 3] > 40)
    lab, n = ndimage.label(dark)
    hole = lab == (np.argmax(ndimage.sum(dark, lab, range(1, n + 1))) + 1)
    hy, hx = np.nonzero(hole)
    hole_x, hole_y = hx.mean(), hy.mean()
    base = _alpha_box(ref, 120)[3]
    s = 2.0 * CORE_Y / (base - hole_y)
    for name in BODIES:
        a = key_color(SRC / f"cristal_vivo_{name}.jpg", TEAL, MAGENTA, solid_core=True)
        a[base:, :, 3] = 0  # nada abaixo do chão
        x0, y0, x1, _ = _alpha_box(a)
        crop = a[y0:base, x0:x1]
        im = Image.fromarray(crop).resize((round(crop.shape[1] * s), round(crop.shape[0] * s)), Image.LANCZOS)
        im.save(OUT / f"cavernas_cristal_vivo_{name}.png", optimize=True)
        if name == "corpo":
            meta = {"body_size": im.size, "body_hole_x": (hole_x - x0) * s}
    print("corpo:", meta)
    return meta


def cores() -> None:
    for name in CORES:
        p = np.asarray(Image.open(SRC / f"cristal_vivo_nucleo_{name}.jpg").convert("RGB"))
        mask = ndimage.binary_fill_holes(p.max(axis=2) > 30)
        mask = ndimage.binary_opening(mask, iterations=3)
        alpha = ndimage.gaussian_filter(mask.astype(float), 1.5)
        ys, xs = np.nonzero(mask)
        cx, cy = (xs.min() + xs.max()) / 2, (ys.min() + ys.max()) / 2
        r = max(xs.max() - xs.min(), ys.max() - ys.min()) / 2 + 4
        rgba = np.dstack([p, (alpha * 255).astype(np.uint8)])
        crop = rgba[int(cy - r):int(cy + r), int(cx - r):int(cx + r)]
        side = round(CORE_PX * 2)
        Image.fromarray(crop).resize((side, side), Image.LANCZOS).save(OUT / f"cavernas_cristal_vivo_nucleo_{name}.png", optimize=True)


def hand() -> dict:
    ref = key_color(SRC / "cristal_vivo_mao_stuck_tira.jpg", TEAL, MAGENTA, solid_core=True)
    half = ref.shape[1] // 2
    x0, _, x1, tip = _alpha_box(ref[:, :half], 120)
    s = 2.0 * HAND_W / (x1 - x0)
    cx = (x0 + x1) / 2
    cw, ch = round(half * s), round(tip * s) + 24
    sheet = Image.new("RGBA", (cw * 2, ch * len(HAND_ROWS)), (0, 0, 0, 0))
    fade = np.clip(np.arange(ch) / (ch * 0.3), 0, 1)[:, None]
    for r, name in enumerate(HAND_ROWS):
        a = key_color(SRC / f"cristal_vivo_mao_{name}_tira.jpg", TEAL, MAGENTA, solid_core=True)
        for f in range(2):
            fr = a[:, f * half:(f + 1) * half]
            im = np.asarray(Image.fromarray(fr).resize((cw, round(fr.shape[0] * s)), Image.LANCZOS)).copy()
            im = im[:ch]
            pad = np.zeros((ch, cw, 4), np.uint8)
            pad[:im.shape[0]] = im
            pad[..., 3] = (pad[..., 3] * fade).astype(np.uint8)
            sheet.alpha_composite(Image.fromarray(pad), (f * cw, r * ch))
    sheet.save(OUT / "cavernas_cristal_vivo_mao_sheet.png", optimize=True)
    meta = {"hand_cell": (cw, ch), "hand_tip": (cx * s, tip * s)}
    print("mão:", meta)
    return meta


def write_gd(meta: dict) -> None:
    bw, bh = meta["body_size"]
    cw, ch = meta["hand_cell"]
    tx, ty = meta["hand_tip"]
    GD.write_text(f"""class_name CavernasCristalVivoArt
## GERADO por tools/levels/cavernas/processar_cristal_vivo.py: não edite à mão.
## Encaixe da arte do Cristal Vivo, em px da imagem (2 px por px do jogo; o jogo desenha a 0,5).

const DIR := "res://assets/sprites/enemy/cavernas_cristal_vivo_"
## Corpo: tamanho e x do buraco do núcleo; a base da imagem é o chão.
const BODY_SIZE := Vector2({bw}, {bh})
const BODY_HOLE_X := {meta["body_hole_x"]:.1f}
## Núcleo: disco de {CORE_PX:g} px no jogo, centrado na HurtBox do chefe.
const CORE_PX := {CORE_PX:g}
## Mão: célula da folha (2 colunas x linhas {HAND_ROWS}) e a ponta dos dedos dentro da célula.
const HAND_CELL := Vector2({cw}, {ch})
const HAND_TIP := Vector2({tx:.1f}, {ty:.1f})
const HAND_ROWS := {{{", ".join(f'"{n}": {i}' for i, n in enumerate(HAND_ROWS))}}}
""")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    meta = bodies()
    cores()
    meta.update(hand())
    write_gd(meta)


if __name__ == "__main__":
    main()
