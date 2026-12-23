"""Folha da Sombra do Eco (Fase 3 das diretrizes HK): assets/sprites/enemy/sombra_sheet.png (+ .json).

Uso (na raiz do repositório):
    python3 tools/art/processar_sombra.py

Tiras do dev (prompts SB2–SB8 em docs/05_ai_handoffs/prompts_arte_sombra.md), em assets/source/sombra/:
parada (6, laço), despertar (5), flutuando (4, laço), corte (6), avanço (5), golpe (2), desfaz (8).

- As tiras vieram em escalas diferentes. Cada uma tem um quadro "neutro" (de pé na guarda ou dormindo) cuja altura
  (do topo do capuz ao fim do pano de fumaça) é conhecida em relação à da parada; daí sai a escala de cada tira
  (NEUTRAL: quadro neutro e altura relativa). A parada inteira mede STAND_PX na folha (= o Vagante em pé: 192 px,
  64 px no jogo com a escala 1/3).
- y: a linha de flutuação (o fim do pano no quadro neutro) cai na linha de base da célula; os outros quadros
  mantêm a altura relativa da tira (o balanço do laço e o corpo esticado do avanço ficam como no desenho).
- x: a mediana do corpo sem a lâmina teal no centro da célula (como as cenas de misericórdia do player).
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools" / "art"))
from process_art import MAGENTA, SRC, TEAL, _body_x, key_color, split_frames_cut  # noqa: E402

STAND_PX = 192
COLUMNS = 8
# (nome na folha, tira, quadros, quadro neutro, altura do quadro neutro em relação à da parada dormindo)
# Guarda (despertar 5, flutuando, corte 6, avanço 1, golpe 2) = 641/653 da parada.
GUARD = 641.0 / 653.0
ANIMS = [
    ("idle", "parada", 6, 0, 1.0),
    ("wake", "despertar", 5, 0, 1.0),
    ("float", "flutuando", 4, 0, GUARD),
    ("slash", "corte", 6, 5, GUARD),
    ("lunge", "avanco", 5, 0, GUARD),
    ("hurt", "golpe", 2, 1, GUARD),
    ("dissolve", "desfaz", 8, 0, 1.0),
]
PAD = 6


def _rows(crop: np.ndarray) -> tuple[int, int]:
    a = crop[..., 3] > 120
    rows = np.nonzero(a.sum(1) > 4)[0]
    return (int(rows.min()), int(rows.max())) if len(rows) else (0, crop.shape[0] - 1)


def build() -> None:
    anims = {}
    for name, strip, n, neutral, rel in ANIMS:
        rgba = key_color(SRC / "sombra" / ("sombra_%s_tira.jpg" % strip), TEAL, MAGENTA)
        parts = split_frames_cut(rgba, n)
        top, bottom = _rows(parts[neutral][0])
        y0n = parts[neutral][2]
        height = bottom - top
        ground = y0n + bottom  # fim do pano no quadro neutro (px da tira)
        s = STAND_PX * rel / height
        frames = []
        for crop, _x0, y0 in parts:
            im = Image.fromarray(crop).resize(
                (max(1, round(crop.shape[1] * s)), max(1, round(crop.shape[0] * s))), Image.LANCZOS)
            fr = np.asarray(im)
            ax = _body_x(fr) if (fr[..., 3] > 40).sum() > 200 else fr.shape[1] / 2.0
            frames.append((fr, ax, (ground - y0) * s))  # quanto o topo do quadro fica acima da linha de base
        anims[name] = frames
        print("  %-8s escala %.3f" % (name, s))
    left = max(ax for v in anims.values() for _, ax, _ in v)
    right = max(fr.shape[1] - ax for v in anims.values() for fr, ax, _ in v)
    half = int(np.ceil(max(left, right))) + PAD
    cw = 2 * half
    above = int(np.ceil(max(up for v in anims.values() for _, _, up in v))) + PAD
    below = int(np.ceil(max(fr.shape[0] - up for v in anims.values() for fr, _, up in v))) + PAD
    base = above
    ch = above + max(below, PAD)
    sheet = Image.new("RGBA", (cw * COLUMNS, ch * len(anims)), (0, 0, 0, 0))
    meta = {"cell_w": cw, "cell_h": ch, "baseline_y": base, "columns": COLUMNS, "rows": {}}
    for r, (name, frames) in enumerate(anims.items()):
        for c, (fr, ax, up) in enumerate(frames):
            sheet.alpha_composite(Image.fromarray(fr), (int(round(c * cw + half - ax)), int(round(r * ch + base - up))))
        meta["rows"][name] = {"row": r, "frames": len(frames)}
    out = ROOT / "assets" / "sprites" / "enemy"
    sheet.save(out / "sombra_sheet.png", optimize=True)
    (out / "sombra_sheet.json").write_text(json.dumps(meta, indent=2))
    print("folha da Sombra:", sheet.size, {k: v for k, v in meta.items() if k != "rows"})


if __name__ == "__main__":
    build()
