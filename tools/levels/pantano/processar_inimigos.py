#!/usr/bin/env python3
"""Folhas de sprites dos inimigos do Pântano, a partir das tiras do dev (assets/source/pantano/).

    python3 tools/levels/pantano/processar_inimigos.py [--preview]

Para cada inimigo sai `assets/sprites/enemy/pantano_<id>_sheet.png` (uma linha por animação, pés na linha de
base de cada célula, corpo no centro) e o índice `scripts/enemy/pantano_sheets.gd` (lido por PantanoSpriteVisuals).
A folha fica em 2 px por px do jogo (o jogo desenha a 0,5).

Escala: o Gemini devolve as tiras em proporções fixas (2000×500, 2000×857, 2000×1000...), então a altura da
imagem não diz nada. A 1ª animação de cada inimigo (a de pé) dá a escala pela altura do 1º quadro; as outras saem da
ÁREA desenhada do 1º quadro, igualada à da pose de pé (a área quase não muda com a pose: um sapo esticado no salto
ou agachado no pouso tem o mesmo tanto de sapo). Onde isso falha, REF dá a escala relativa à mão.
--preview grava pantano_inimigos_preview.png na pasta de rascunho (todos os quadros sobre a linha do chão).
"""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "art"))
from process_art import anchor_x, key_color, split_frames, MAGENTA, TEAL  # noqa: E402

SRC = ROOT / "assets" / "source" / "pantano"
OUT = ROOT / "assets" / "sprites" / "enemy"
INDEX_GD = ROOT / "scripts" / "enemy" / "pantano_sheets.gd"

# id: tamanho de pé na folha (2 px por px do jogo; Folhas: comprimento da página), animações (nome, quadros).
ENEMIES = {
    "fungo": (92, [("idle", 4), ("windup", 2), ("spit", 3), ("close", 2), ("hurt", 2), ("stun", 4), ("death", 4)]),
    "sapo": (72, [("idle", 2), ("crouch", 2), ("jump", 3), ("land", 2), ("sac", 2), ("tongue", 3), ("stuck", 2),
                  ("offbalance", 2), ("hurt", 2), ("stun", 4), ("death", 4)]),
    "aluno": (128, [("walk", 4), ("taps", 3), ("thrust", 2), ("reread", 2), ("page", 3), ("hurt", 2), ("stun", 4),
                    ("death", 4)]),
    "folhas": (60, [("sleep", 2), ("fly", 3), ("dive", 3), ("tear", 3)]),
    "primeira": (140, [("idle", 4), ("walk", 4), ("ruler_windup", 2), ("ruler_strike", 2), ("page_throw", 3),
                       ("charge_windup", 2), ("charge", 2), ("counter", 3), ("drop_book", 3), ("trip", 2), ("hurt", 2),
                       ("stun", 4), ("death", 4)]),
}
# Correção da escala por área (multiplica), onde o 1º quadro tem bem mais ou menos corpo que a pose de pé.
REF: dict[tuple[str, str], float] = {}
# Animações em que o chão é o ponto mais baixo da tira (o corpo cai), não o pé do 1º quadro.
GROUND_MAX = {"death", "stun"}
# Quadros cortados no lodo (Sapo morrendo): o corte é a superfície, e fica na linha do chão.
OWN_GROUND = {("sapo", "death"): {2, 3}}
# Folhas: tudo no ar; o "chão" é o centro do desenho (a origem do nó fica no meio da página).
CENTERED = {"folhas"}


def _frames(eid: str, anim: str, n: int) -> list:
    rgba = key_color(SRC / f"pantano_{eid}_{anim}_tira.png", TEAL, MAGENTA, solid_core=True)
    if (eid, anim) == ("sapo", "death"):
        rgba = _cut_mud(rgba)
    return split_frames(rgba, n, keep_y=True)


def _cut_mud(rgba: np.ndarray) -> np.ndarray:
    """Morte do Sapo: os quadros 3–4 vieram com uma faixa de lodo pintada embaixo. Corta na superfície do lodo
    (a linha onde a faixa marrom fica larga), deixando o sapo afundando: o lodo do jogo cobre o resto."""
    a = rgba[..., 3] > 40
    w = rgba.shape[1]
    out = rgba.copy()
    for x0 in (w // 2, 3 * w // 4):
        cols = a[:, x0:x0 + w // 4].sum(axis=1)
        wide = np.nonzero(cols > 0.85 * (w // 4))[0]
        if wide.size:
            out[wide.min():, x0:x0 + w // 4, 3] = 0
    return out


def build(eid: str) -> dict:
    stand, anims = ENEMIES[eid]
    out = {}
    area_game = 0.0
    for anim, n in anims:
        frames = _frames(eid, anim, n)
        first = frames[0][0]
        area = float((first[..., 3] > 128).sum())
        if not area_game:
            s = stand / (max(first.shape[0], first.shape[1]) if eid in CENTERED else first.shape[0])
            area_game = area * s * s
        else:
            s = np.sqrt(area_game / area) * REF.get((eid, anim), 1.0)
        bottoms = [top + crop.shape[0] for crop, top in frames]
        ground = max(bottoms) if anim in GROUND_MAX else bottoms[0]
        items = []
        for i, (crop, top) in enumerate(frames):
            if i in OWN_GROUND.get((eid, anim), set()):
                ground_i = top + crop.shape[0]
            else:
                ground_i = ground
            im = Image.fromarray(crop).resize((max(1, round(crop.shape[1] * s)), max(1, round(crop.shape[0] * s))),
                                              Image.LANCZOS)
            fr = np.asarray(im)
            if eid in CENTERED:
                ax, h = fr.shape[1] / 2.0, fr.shape[0] / 2.0
            else:
                ax, h = anchor_x(fr), (ground_i - top) * s
            items.append((fr, ax, h))
        out[anim] = items
    return out


def save(eid: str, anims: dict) -> dict:
    left = max(ax for v in anims.values() for _, ax, _ in v)
    right = max(fr.shape[1] - ax for v in anims.values() for fr, ax, _ in v)
    half = int(np.ceil(max(left, right))) + 2
    cw = 2 * half
    above = max(h for v in anims.values() for _, _, h in v)
    below = max(fr.shape[0] - h for v in anims.values() for fr, _, h in v)
    base = int(np.ceil(above)) + 2
    ch = base + max(2, int(np.ceil(below)) + 2)
    cols = max(len(v) for v in anims.values())
    sheet = Image.new("RGBA", (cw * cols, ch * len(anims)), (0, 0, 0, 0))
    rows = {}
    for r, (name, frames) in enumerate(anims.items()):
        for c, (fr, ax, h) in enumerate(frames):
            sheet.alpha_composite(Image.fromarray(fr), (int(round(c * cw + half - ax)), int(round(r * ch + base - h))))
        rows[name] = (r, len(frames))
    OUT.mkdir(parents=True, exist_ok=True)
    sheet.save(OUT / f"pantano_{eid}_sheet.png", optimize=True)
    print(f"{eid}: folha {sheet.size}, célula {cw}x{ch}, base {base}")
    return {"cell": (cw, ch), "base": base, "rows": rows, "sheet": sheet}


def preview(meta: dict, path: Path) -> None:
    """Todas as folhas, uma ao lado da outra, com a linha de base em vermelho (para conferir chão e escala)."""
    imgs = []
    for eid, m in meta.items():
        sh = m["sheet"].copy()
        bg = Image.new("RGBA", sh.size, (60, 70, 60, 255))
        bg.alpha_composite(sh)
        d = ImageDraw.Draw(bg)
        cw, ch = m["cell"]
        for r in range(len(m["rows"])):
            y = r * ch + m["base"]
            d.line([(0, y), (bg.width, y)], fill=(255, 40, 40, 255))
        for c in range(1, bg.width // cw):
            d.line([(c * cw, 0), (c * cw, bg.height)], fill=(30, 30, 30, 255))
        imgs.append(bg)
    w = sum(i.width for i in imgs) + 10 * len(imgs)
    h = max(i.height for i in imgs)
    out = Image.new("RGBA", (w, h), (20, 20, 20, 255))
    x = 0
    for i in imgs:
        out.alpha_composite(i, (x, 0))
        x += i.width + 10
    out.save(path)
    print("preview:", path)


def write_index(meta: dict) -> None:
    lines = [
        "class_name PantanoSheets",
        "## GERADO por tools/levels/pantano/processar_inimigos.py: não edite à mão.",
        "## Folhas dos inimigos do Pântano: célula (px da folha), linha de base (pés) e, por animação,",
        "## [linha, quadros]. A folha tem 2 px por px do jogo.",
        "",
        "const DATA := {",
    ]
    for eid, m in meta.items():
        rows = ", ".join(f'"{k}": [{r}, {n}]' for k, (r, n) in m["rows"].items())
        lines.append(f'\t"{eid}": {{')
        lines.append(f'\t\t"texture": "res://assets/sprites/enemy/pantano_{eid}_sheet.png",')
        lines.append(f'\t\t"cell": Vector2({m["cell"][0]}, {m["cell"][1]}),')
        lines.append(f'\t\t"base": {m["base"]},')
        lines.append(f'\t\t"rows": {{{rows}}},')
        lines.append("\t},")
    lines.append("}")
    INDEX_GD.write_text("\n".join(lines) + "\n")


def main() -> None:
    only = [a for a in sys.argv[1:] if not a.startswith("--")]
    meta = {eid: save(eid, build(eid)) for eid in ENEMIES if not only or eid in only}
    if not only:
        write_index(meta)
    if "--preview" in sys.argv:
        preview(meta, Path("/tmp/claude-0/s/918441173915/scratchpad/pantano_inimigos_preview.png"))


if __name__ == "__main__":
    main()
