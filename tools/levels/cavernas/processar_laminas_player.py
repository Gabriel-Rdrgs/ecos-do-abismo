"""Folha do player com as Lâminas Gêmeas (caminho B: as MESMAS linhas da folha da espada, como o machado).

Uso (na raiz do repositório):
    python3 tools/levels/cavernas/processar_laminas_player.py

Lê as tiras em assets/source/ecovagante_laminas_*_tira.jpg e monta
assets/sprites/player/ecovagante_laminas_sheet.png (+ .json com as medidas), e o emblema A2
(assets/source/cavernas/laminas_gemeas_emblema.jpg → assets/sprites/world/cavernas/laminas_gemeas_emblema.png).

Mesmo método do tools/levels/vila/process_axe_art.py (cuja montagem é reaproveitada daqui sem mudar aquele
arquivo): linha a linha igual à folha da espada, linha extra "attack_2" no fim, pé no mesmo lugar em relação ao
centro da célula, despertar copiado da espada.
- Os cortes leves (LX1, LX2) têm 4 quadros (o machado tem 5): o .tres diz quais quadros usar.
- Enquanto a tira do pesado (LX3, ecovagante_laminas_pesado_tira.jpg) não existe, a linha "attack_heavy" usa
  os quadros do 1º corte (provisório). Quando ela chegar, basta rodar de novo.
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "art"))
sys.path.insert(0, str(ROOT / "tools" / "levels" / "vila"))
from process_art import (COLUMNS, EMBER, MAGENTA, SRC, STAND_PX, TEAL,  # noqa: E402
                         crop_alpha, key_color, split_frames, split_frames_cut)
from process_axe_art import _anchor  # noqa: E402

import numpy as np  # noqa: E402
from PIL import Image  # noqa: E402

OUT = ROOT / "assets" / "sprites" / "player"
CAV_OUT = ROOT / "assets" / "sprites" / "world" / "cavernas"
NAME = "laminas"
HEAVY = SRC / "ecovagante_laminas_pesado_tira.jpg"

# (linha da folha, arquivo (sem "ecovagante_laminas_" e "_tira.jpg"), quadros da tira, quais usar,
#  altura "em pé" equivalente na tira, opções) — as opções são as do process_axe_art.py.
# Movimento (LM): editadas das tiras da espada, no mesmo tamanho: a mesma altura em pé do machado.
# Ataques (LX): geradas do zero, cada uma numa escala: altura em pé medida nos quadros de guarda.
ROWS = [
    ("idle", "idle", 4, None, 442, ()),
    ("run", "run", 6, None, 425, ()),
    ("jump", "jump", 4, None, 440, ()),
    ("attack", "golpe1", 4, None, 450, ()),
    ("dash", "dash", 3, None, 690, ()),
    ("cast", "cast", 4, None, 443, ()),
    ("hurt_death", "hurt_death", 6, None, 405, ()),
    ("heal", "cura", 4, None, 444, ("EMBER",)),
    ("rest", "descanso", 6, None, 678, ()),
    ("attack_up", "cima", 4, None, 535, ()),
    ("attack_down", "baixo_pogo", 6, [0, 1, 2], 460, ("AIR",)),
    ("pogo", "baixo_pogo", 6, [3, 4, 5], 460, ("AIR",)),
    ("wake", None, 0, None, 0, ()),
    ("wake_end", None, 0, None, 0, ()),
    ("attack_heavy", "pesado", 6, None, 283, ()) if HEAVY.exists()
    else ("attack_heavy", "golpe1", 4, [0, 0, 1, 1, 2, 3], 450, ()),
    ("mercy_oco", "misericordia_chao", 6, None, 295, ()),
    ("mercy_mariposa", "misericordia_voadores", 6, None, 295, ()),
    # inimigo grande: os quadros 2-5 no ar; o número = y do chão na tira
    ("mercy_guardiao", "misericordia_grande", 6, None, 285, (323,)),
    ("parry", "parry", 5, None, 410, ()),
    ("attack_2", "golpe2", 4, None, 450, ()),
]


def _frames(file: str, n: int, pick, stand_h: float, opts) -> list:
    """[(quadro escalado, x do tronco, drop)]; drop = quanto o pé fica abaixo da linha de base."""
    s = STAND_PX / stand_h
    rgba = key_color(SRC / ("ecovagante_%s_%s_tira.jpg" % (NAME, file)), EMBER if "EMBER" in opts else TEAL, MAGENTA)
    if "CUT" in opts:
        parts = [(crop, y0) for crop, _x0, y0 in split_frames_cut(rgba, n)]
    else:
        parts = split_frames(rgba, n, keep_y=True)
    parts = [parts[i] for i in pick] if pick else parts
    ground = next((o for o in opts if isinstance(o, int)), None)
    ref_bottom = ground if ground is not None else max(top + crop.shape[0] for crop, top in parts)
    out = []
    for crop, top in parts:
        fr = np.asarray(Image.fromarray(crop).resize(
            (max(1, round(crop.shape[1] * s)), max(1, round(crop.shape[0] * s))), Image.LANCZOS))
        drop = round((top + crop.shape[0] - ref_bottom) * s) if "AIR" in opts or ground is not None else 0
        out.append((fr, _anchor(fr), drop))
    return out


def build_sheet() -> None:
    sword_meta = json.loads((OUT / "ecovagante_sheet.json").read_text())
    scw, sch, sbase = sword_meta["cell_w"], sword_meta["cell_h"], sword_meta["baseline_y"]
    foot_below_center = sbase - sch / 2.0
    sword = Image.open(OUT / "ecovagante_sheet.png").convert("RGBA")

    rows = {}
    for name, file, n, pick, stand_h, opts in ROWS:
        if file is not None:
            rows[name] = _frames(file, n, pick, stand_h, opts)
    half = int(np.ceil(max(max(ax, fr.shape[1] - ax) for v in rows.values() for fr, ax, _ in v))) + 4
    cw = max(2 * half, scw)
    above = max(fr.shape[0] - d for v in rows.values() for fr, _, d in v)
    below = max(0, max(d for v in rows.values() for _, _, d in v))
    base = int(np.ceil(max(above + 6, sbase, foot_below_center + below + 4)))
    ch = int(round(2 * (base - foot_below_center)))
    sheet = Image.new("RGBA", (cw * COLUMNS, ch * len(ROWS)), (0, 0, 0, 0))
    meta = {"cell_w": cw, "cell_h": ch, "baseline_y": base, "columns": COLUMNS, "rows": {}}
    for r, (name, file, *_rest) in enumerate(ROWS):
        if file is None:
            sr = sword_meta["rows"][name]["row"]
            for c in range(COLUMNS):
                cell = sword.crop((c * scw, sr * sch, (c + 1) * scw, (sr + 1) * sch))
                sheet.alpha_composite(cell, (c * cw + (cw - scw) // 2, r * ch + base - sbase))
            meta["rows"][name] = {"row": r, "frames": sword_meta["rows"][name]["frames"]}
            continue
        for c, (fr, ax, d) in enumerate(rows[name]):
            x = int(round(c * cw + cw / 2 - ax))
            y = base + d - fr.shape[0] + r * ch
            if x < c * cw or x + fr.shape[1] > (c + 1) * cw or y < r * ch:
                print("  aviso: %s quadro %d passa da célula" % (name, c + 1))
            sheet.alpha_composite(Image.fromarray(fr), (x, y))
        meta["rows"][name] = {"row": r, "frames": len(rows[name])}
    sheet.save(OUT / ("ecovagante_%s_sheet.png" % NAME), optimize=True)
    (OUT / ("ecovagante_%s_sheet.json" % NAME)).write_text(json.dumps(meta, indent=2))
    print("folha das lâminas:", sheet.size, "célula", cw, ch, "base", base, "(espada:", scw, sch, sbase, ")",
          "pesado:", "LX3" if HEAVY.exists() else "provisório (1º corte)")


def build_emblem() -> None:
    rgba = crop_alpha(key_color(SRC / "cavernas" / "laminas_gemeas_emblema.jpg", TEAL, MAGENTA, solid_core=True))
    im = Image.fromarray(rgba)
    im.thumbnail((256, 256), Image.LANCZOS)
    im.save(CAV_OUT / "laminas_gemeas_emblema.png", optimize=True)
    print("laminas_gemeas_emblema.png", im.size)


if __name__ == "__main__":
    build_sheet()
    build_emblem()
    # a linha "cling" (Garra) vem de outro script: remonta-la para não sumir da folha
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    from processar_garra import build as build_cling  # noqa: E402
    build_cling("ecovagante_laminas_sheet", "ecovagante_laminas_garra_tira.jpg")
