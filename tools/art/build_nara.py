#!/usr/bin/env python3
"""Processa os assets da Nara (Cavernas de Cristal):
  - assets/sprites/npc/nara.png (folha 4x3, 2x o tamanho do jogo)
  - scripts/npc/nara_sheet.gd (tabela da folha, igual aos NPCs do Santuário)
  - assets/sprites/world/cavernas/cristal_voz_nara.png (cristal no chão de K3)
  - assets/ui/objetos/icone_cristal_da_nara.png (ícone 64x64 do inventário)

Uso (na raiz do projeto):
    python3 tools/art/build_nara.py
"""
from pathlib import Path
import sys
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools" / "art"))

import process_art as pa  # noqa: E402

SRC = ROOT / "assets" / "source" / "nara"
NPC_OUT = ROOT / "assets" / "sprites" / "npc" / "nara.png"
SHEET_GD = ROOT / "scripts" / "npc" / "nara_sheet.gd"
CRYSTAL_OUT = ROOT / "assets" / "sprites" / "world" / "cavernas" / "cristal_voz_nara.png"
ICON_OUT = ROOT / "assets" / "ui" / "objetos" / "icone_cristal_da_nara.png"

# Altura sentada em pixels da folha (2x o jogo -> ~59 px no jogo, igual ao nara.png anterior de 116 px).
SEATED_PX = 118.0
ROWS_SPEC = [("escutando", 4), ("ergue", 3), ("falando", 4)]


def _key(path: Path) -> np.ndarray:
    return pa._kill_pink_halo(pa.key_color(path, pa.TEAL, pa.MAGENTA, solid_core=True))


def _boulder_center_x(frame: np.ndarray) -> int:
    """Âncora horizontal pelo centro da base (pedra + botas, 20% de baixo): mantém a pedra fixa entre quadros."""
    m = frame[..., 3] > 80
    ys = np.nonzero(m.any(axis=1))[0]
    y0 = ys.max() - max(4, int((ys.max() - ys.min()) * 0.20))
    xs = np.nonzero(m[y0:ys.max() + 1].any(axis=0))[0]
    return int((xs.min() + xs.max()) / 2)


# A mão estendida do quadro 2 (índice 1) de `falando` passa ligeiramente do corte vertical entre os quadros 2 e 3.
FALANDO_CLAIMS = [
    (1, [(950, 295), (1048, 295), (1048, 355), (1030, 385), (1004, 415), (950, 415)]),
]


def build_sheet() -> None:
    raw_rows = []
    for anim, n in ROWS_SPEC:
        path = next(SRC.glob(f"nara_{anim}_tira.*"))
        rgba = _key(path)
        claims = FALANDO_CLAIMS if anim == "falando" else ()
        cuts = pa.split_frames_cut(rgba, n, claims=claims)
        frames = [pa.crop_alpha(fr, 0) for fr, _, _ in cuts]
        raw_rows.append(frames)

    # Todas as 3 tiras começam na mesma pose sentada com capuz -> escalar pelo quadro 0 de cada tira
    # evita que ergue[2] (sem capuz) distorça o tamanho da pedra ou do corpo.
    scaled_rows = []
    for frames in raw_rows:
        sc = SEATED_PX / float(frames[0].shape[0])
        scaled_rows.append([
            pa._resized(f, max(1, round(f.shape[1] * sc)), max(1, round(f.shape[0] * sc)))
            for f in frames
        ])

    placed = [[(f, _boulder_center_x(f)) for f in r] for r in scaled_rows]
    left = max(ax for r in placed for _, ax in r) + 2
    right = max(f.shape[1] - ax for r in placed for f, ax in r) + 2
    up = max(f.shape[0] for r in placed for f, _ in r) + 2
    cw, ch = left + right, up

    sheet = np.zeros((ch * 3, cw * 4, 4), np.uint8)
    for ri, r in enumerate(placed):
        for fi, (f, ax) in enumerate(r):
            x0 = fi * cw + left - ax
            y0 = ri * ch + up - f.shape[0]
            sheet[y0:y0 + f.shape[0], x0:x0 + f.shape[1]] = f

    pa._save_rgba(sheet, NPC_OUT)
    names = [a for a, _ in ROWS_SPEC]
    SHEET_GD.write_text("\n".join([
        "# GERADO por tools/art/build_nara.py. Não edite à mão.",
        "class_name NaraSheet",
        "",
        f"## Folha assets/sprites/npc/nara.png: 4 colunas x 3 linhas, a folha tem 2x o tamanho do jogo.",
        f"const CELL := Vector2({cw}, {ch})",
        "## Ponto da célula que fica no chão (meio da pedra/botas).",
        f"const ANCHOR := Vector2({left}, {up})",
        "## nome -> [linha, quadros]. Ordem: parado, notou, falando.",
        "const ROWS := {" + ", ".join(f'"{a}": [{i}, {len(scaled_rows[i])}]' for i, a in enumerate(names)) + "}",
        f'const IDLE := "{names[0]}"',
        f'const NOTICE := "{names[1]}"',
        f'const TALK := "{names[2]}"',
        "",
    ]), encoding="utf-8")
    print(f"OK folha Nara: {NPC_OUT} ({sheet.shape[1]}x{sheet.shape[0]}, cell={cw}x{ch}, anchor=({left},{up}))")


def build_crystal() -> None:
    path = next(SRC.glob("cristal_voz_nara.*"))
    rgba = pa.crop_alpha(_key(path), 2)
    target_h = 64
    sc = target_h / float(rgba.shape[0])
    out = pa._resized(rgba, max(1, round(rgba.shape[1] * sc)), target_h)
    pa._save_rgba(out, CRYSTAL_OUT)
    print(f"OK cristal K3: {CRYSTAL_OUT} ({out.shape[1]}x{out.shape[0]})")


def build_icon() -> None:
    path = next(SRC.glob("icone_cristal_da_nara.*"))
    rgba = pa.crop_alpha(_key(path), 0)
    size = 64
    inner = 56
    sc = inner / float(max(rgba.shape[0], rgba.shape[1]))
    w = max(1, round(rgba.shape[1] * sc))
    h = max(1, round(rgba.shape[0] * sc))
    resized = pa._resized(rgba, w, h)
    canvas = np.zeros((size, size, 4), np.uint8)
    x0 = (size - w) // 2
    y0 = (size - h) // 2
    canvas[y0:y0 + h, x0:x0 + w] = resized
    ICON_OUT.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(canvas, "RGBA").save(ICON_OUT)
    print(f"OK ícone inventário: {ICON_OUT} ({size}x{size})")


if __name__ == "__main__":
    build_sheet()
    build_crystal()
    build_icon()
