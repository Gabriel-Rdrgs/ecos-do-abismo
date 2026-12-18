"""Folha do player com o Machado de Ásper (caminho B: as MESMAS linhas da folha da espada).

Uso (na raiz do repositório):
    python3 tools/levels/vila/process_axe_art.py

Lê as tiras em assets/source/ecovagante_machado_*_tira.jpg e monta
assets/sprites/player/ecovagante_machado_sheet.png (+ .json com as medidas).

- Linha a linha igual à folha da espada (ecovagante_sheet.json): o número de cada quadro é o mesmo, então
  as animações da cena do player (idle, run, jump, ...) servem para as duas folhas sem mudar nada.
- Linha extra no fim (19): "attack_2", o 2º golpe do combo.
- A célula pode ser maior que a da espada (o machado é comprido), mas o pé fica no mesmo lugar em relação
  ao centro da célula (baseline - altura/2 = o mesmo da espada). Assim o Sprite2D usa o mesmo offset e a
  mesma escala para as duas folhas.
- O despertar (linhas 12-13) é copiado da folha da espada: o player ainda não tem o machado nessa cena.
- O ícone (A1) e o emblema (A2) saem em assets/sprites/world/vila/.

Reaproveita o recorte do fundo e a separação de quadros de tools/art/process_art.py (sem mudar aquele arquivo).
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "art"))
from process_art import (COLUMNS, EMBER, MAGENTA, SRC, STAND_PX, TEAL,  # noqa: E402
                         crop_alpha, key_color, split_frames, split_frames_cut)

import numpy as np  # noqa: E402
from PIL import Image  # noqa: E402

OUT = ROOT / "assets" / "sprites" / "player"
VILA_OUT = ROOT / "assets" / "sprites" / "world" / "vila"

# (linha da folha, arquivo (sem "ecovagante_machado_" e "_tira.jpg"), quadros da tira, quais quadros usar,
#  altura "em pé" equivalente na tira, opções)
#  opções: "EMBER" = recorte com destaque âmbar (a cura); "AIR" = no ar: os quadros mantêm a altura relativa
#  da tira (o pé mais baixo do grupo fica na linha de base); um número = o y do chão na tira (quem está
#  acima dele fica no ar).
# Movimento (AM): editadas a partir das tiras da espada, no mesmo tamanho: mesma altura em pé da espada.
# Ataques (AX): geradas do zero, em outra escala: altura estimada a partir dos quadros em pé.
ROWS = [
    ("idle", "idle", 4, None, 442, ()),
    ("run", "run", 6, None, 425, ()),
    ("jump", "jump", 4, None, 440, ()),
    ("attack", "golpe1", 5, None, 345, ()),
    ("dash", "dash", 3, None, 690, ()),
    ("cast", "cast", 4, None, 443, ()),
    # o machado caído (quadro 4) encosta no corpo que se desfaz (quadro 5): corte com a lâmina dada ao 4
    ("hurt_death", "hurt_death", 6, None, 405, ("CUT",)),
    ("heal", "cura", 4, None, 444, ("EMBER",)),
    ("rest", "descanso", 6, None, 678, ()),
    ("attack_up", "cima", 4, None, 390, ()),
    ("attack_down", "baixo_pogo", 6, [0, 1, 2], 305, ("AIR",)),
    ("pogo", "baixo_pogo", 6, [3, 4, 5], 305, ("AIR",)),
    ("wake", None, 0, None, 0, ()),
    ("wake_end", None, 0, None, 0, ()),
    ("attack_heavy", "pesado", 6, None, 305, ()),
    ("mercy_oco", "misericordia_chao", 6, None, 305, ()),
    ("mercy_mariposa", "misericordia_voadores", 6, None, 305, ()),
    # inimigo grande (Guardião, Carrasco): salta e crava no elmo. Tira 2000x857 na escala da cena da espada;
    # o número = y do chão na tira (os quadros 2-5 ficam no ar, como na da espada)
    ("mercy_guardiao", "misericordia_grande", 6, None, 430, (705,)),
    ("parry", "parry", 5, None, 345, ()),
    ("attack_2", "golpe2", 5, None, 345, ()),
]

# polígonos (px da tira) que pertencem à força a um quadro (0 = primeiro), para desenhos que se tocam
CLAIMS = {
    "hurt_death": [(3, [(1280, 600), (1345, 600), (1372, 628), (1385, 634), (1385, 710), (1280, 710)]),
                   (4, [(1340, 540), (1440, 540), (1440, 720), (1386, 720), (1386, 634), (1372, 627),
                        (1346, 599), (1340, 599)])],
}


def _body_mask(fr: np.ndarray) -> np.ndarray:
    """Pixels opacos do corpo, sem o machado (teal forte e claro)."""
    rgb = fr[..., :3].astype(int)
    teal = (rgb[..., 2] > 140) & (rgb[..., 1] > 140) & (rgb[..., 0] < rgb[..., 2] - 40)
    return (fr[..., 3] > 40) & ~teal


def _anchor(fr: np.ndarray) -> float:
    """x do tronco: mediana do corpo (sem o machado) na faixa 12%-40% da altura do corpo."""
    ys, xs = np.nonzero(_body_mask(fr))
    top, h = ys.min(), ys.max() - ys.min()
    band = (ys > top + 0.12 * h) & (ys < top + 0.40 * h)
    return float(np.median(xs[band]))


def _frames(file: str, n: int, pick, stand_h: float, opts) -> list:
    """[(quadro escalado, x do tronco, drop)]; drop = quanto o pé fica abaixo da linha de base (só AIR)."""
    s = STAND_PX / stand_h
    rgba = key_color(SRC / ("ecovagante_machado_%s_tira.jpg" % file), EMBER if "EMBER" in opts else TEAL, MAGENTA)
    if "CUT" in opts:
        parts = [(crop, y0) for crop, _x0, y0 in split_frames_cut(rgba, n, claims=CLAIMS.get(file, ()))]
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


def build_axe_sheet() -> None:
    sword_meta = json.loads((OUT / "ecovagante_sheet.json").read_text())
    scw, sch, sbase = sword_meta["cell_w"], sword_meta["cell_h"], sword_meta["baseline_y"]
    foot_below_center = sbase - sch / 2.0  # o Sprite2D usa offset fixo: o pé fica sempre aqui
    sword = Image.open(OUT / "ecovagante_sheet.png").convert("RGBA")

    rows = {}
    for name, file, n, pick, stand_h, opts in ROWS:
        if file is not None:
            rows[name] = _frames(file, n, pick, stand_h, opts)
    half = int(np.ceil(max(max(ax, fr.shape[1] - ax) for v in rows.values() for fr, ax, _ in v))) + 4
    cw = max(2 * half, scw)
    above = max(fr.shape[0] - d for v in rows.values() for fr, _, d in v)
    below = max(0, max(d for v in rows.values() for _, _, d in v))
    # baseline - ch/2 = foot_below_center  →  ch = 2 * (baseline - foot_below_center)
    base = int(np.ceil(max(above + 6, sbase, foot_below_center + below + 4)))
    ch = int(round(2 * (base - foot_below_center)))  # sword: 287 - 149.5 = 137.5 → ch inteiro
    sheet = Image.new("RGBA", (cw * COLUMNS, ch * len(ROWS)), (0, 0, 0, 0))
    meta = {"cell_w": cw, "cell_h": ch, "baseline_y": base, "columns": COLUMNS, "rows": {}}
    for r, (name, file, *_rest) in enumerate(ROWS):
        if file is None:
            # copia a linha da espada, centrada na célula nova com o pé no mesmo lugar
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
    sheet.save(OUT / "ecovagante_machado_sheet.png", optimize=True)
    (OUT / "ecovagante_machado_sheet.json").write_text(json.dumps(meta, indent=2))
    print("folha do machado:", sheet.size, "célula", cw, ch, "base", base, "(espada:", scw, sch, sbase, ")")


def build_axe_icons() -> None:
    """A1 (o machado de verdade) e A2 (o emblema espectral), recortados do magenta."""
    for src, dst, px in (("machado_asper_icone.jpg", "machado_asper_icone.png", 128),
                         ("machado_asper_emblema.jpg", "machado_asper_emblema.png", 256)):
        rgba = crop_alpha(key_color(SRC / "vila" / src, TEAL, MAGENTA, solid_core=True))
        im = Image.fromarray(rgba)
        im.thumbnail((px, px), Image.LANCZOS)
        im.save(VILA_OUT / dst, optimize=True)
        print(dst, im.size)


if __name__ == "__main__":
    build_axe_sheet()
    build_axe_icons()
