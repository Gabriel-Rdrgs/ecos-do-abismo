#!/usr/bin/env python3
"""Folhas de sprites dos inimigos das Cavernas, a partir das tiras do dev (assets/source/cavernas/).

    python3 tools/levels/cavernas/processar_inimigos.py

Para cada inimigo sai `assets/sprites/enemy/cavernas_<id>_sheet.png` (uma linha por animação, pés na linha de
base de cada célula, corpo no centro) e o índice `scripts/enemy/cavernas_sheets.gd` (lido por
CavernasSpriteVisuals). As tiras vieram em tamanhos diferentes, mas o gerador sempre encaixa o personagem na
altura da imagem: a escala de cada tira sai da altura dela (`ratio` = altura do personagem em pé / altura da
imagem, medida na tira parada). O Prisma não segue isso e é medido pelo 1º quadro de cada tira.
A folha fica em 2 px por px do jogo (o jogo desenha a 0,5).
"""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "art"))
from process_art import anchor_x, key_color, split_frames, EMBER, MAGENTA, TEAL  # noqa: E402

SRC = ROOT / "assets" / "source" / "cavernas"
OUT = ROOT / "assets" / "sprites" / "enemy"
INDEX_GD = ROOT / "scripts" / "enemy" / "cavernas_sheets.gd"

# id: altura em pé na folha (2 px por px do jogo), modo de escala, animações (nome, quadros).
# Animações "ground_max": o chão é o ponto mais baixo da tira (destroços caídos), não o 1º quadro.
ENEMIES = {
    "golem": (140, "ratio", [("idle", 2), ("walk", 4), ("turn", 3), ("windup", 2), ("slam", 2), ("stuck", 2),
                             ("shake", 3), ("hurt", 2), ("stun", 4), ("death", 4)]),
    # 15% maior que o comum. Sem as placas (metade da vida) o jogo usa a folha do comum, aumentada igual.
    "golem_espelhado": (161, "body", [("idle", 2), ("walk", 4), ("turn", 3), ("windup", 2), ("stuck", 2), ("fileira", 3),
                                      ("shake", 3), ("hurt", 2), ("quebra", 4), ("stun", 4)]),
    "eco_retido": (132, "ratio", [("float", 4), ("windup", 2), ("fade", 3), ("hurt", 2), ("stun", 4), ("death", 4),
                                  ("cut", 3)]),
    "prisma": (144, "first", [("idle", 2), ("charge", 4), ("fire", 2), ("pulse", 3), ("hurt", 2), ("break", 4)]),
    "lapidario": (176, "ratio", [("idle", 2), ("walk", 4), ("cut_windup", 2), ("cut_a", 3), ("cut_b", 3),
                                 ("cut_final", 3), ("thrust_windup", 2), ("thrust", 3), ("exposed", 2),
                                 ("x_hold", 3), ("x_cut", 3), ("carve", 3), ("backstep", 3), ("hurt", 2),
                                 ("stun", 4), ("death", 5)]),
}
# Modo "body": altura do corpo em pé (px da tira, dos pés à crista das costas), medida em cada tira: a IA encaixou
# a pose toda na imagem e, nas de braço erguido, o corpo saiu menor.
BODY = {"golem_espelhado": {"idle": 828, "walk": 482, "turn": 641, "windup": 817, "stuck": 830, "fileira": 492,
                            "shake": 542, "hurt": 824, "quebra": 418, "stun": 420}}
GROUND_MAX = {"death", "break"}
REST = {"golem": "idle", "golem_espelhado": "idle", "eco_retido": "float", "prisma": "idle", "lapidario": "idle"}


# Tiras com lascas soltas que a IA deixou (não fazem parte do desenho): some com as partes menores que isto (px).
DROP_LOOSE = {("eco_retido", "cut"): 3000}


def _frames(eid: str, anim: str, n: int) -> tuple[list, int]:
    src = SRC / f"{eid}_{anim}_tira.jpg"
    if not src.exists():
        src = src.with_suffix(".png")
    rgba = key_color(src, TEAL, MAGENTA, solid_core=True)
    min_px = DROP_LOOSE.get((eid, anim), 0)
    if min_px:
        lab, num = ndimage.label(rgba[..., 3] > 40, structure=np.ones((3, 3)))
        sizes = ndimage.sum(np.ones(lab.shape), lab, index=np.arange(1, num + 1))
        small = np.isin(lab, np.nonzero(sizes < min_px)[0] + 1)
        rgba[small | ((lab == 0) & (rgba[..., 3] > 0) & ~ndimage.binary_dilation(lab > 0, iterations=3)), 3] = 0
    if (eid, anim) == ("golem_espelhado", "walk"):
        rgba = _fix_mirror_walk(rgba)
    return split_frames(rgba, n, keep_y=True), rgba.shape[0]


def _fix_mirror_walk(rgba: np.ndarray) -> np.ndarray:
    """A IA esqueceu a maça no quadro 3 (veio um punho): copia o antebraço do quadro 1. E a perna de trás
    dos quadros 2 e 4 veio meio transparente: fica opaca."""
    out = rgba.copy()
    out[..., 3] = np.clip(out[..., 3].astype(np.float64) * 1.9, 0, 255).astype(out.dtype)
    arm = [(296, 243), (420, 243), (499, 300), (499, 480), (395, 480), (352, 400), (338, 345), (300, 300)]
    dx, dy = 997, 2
    mask = Image.new("L", (rgba.shape[1], rgba.shape[0]), 0)
    ImageDraw.Draw(mask).polygon(arm, fill=255)
    ys, xs = np.nonzero(np.asarray(mask))
    out[ys + dy, xs + dx] = out[ys, xs]
    return out


def build(eid: str) -> dict:
    stand, mode, anims = ENEMIES[eid]
    rest_frames, rest_h = _frames(eid, REST[eid], dict(anims)[REST[eid]])
    ratio = rest_frames[0][0].shape[0] / rest_h
    out = {}
    for anim, n in anims:
        frames, img_h = _frames(eid, anim, n)
        ref = frames[0][0].shape[0] if mode == "first" else img_h * ratio
        if mode == "body":
            ref = BODY[eid][anim]
        s = stand / ref
        bottoms = [top + crop.shape[0] for crop, top in frames]
        ground = max(bottoms) if anim in GROUND_MAX else bottoms[0]
        items = []
        for crop, top in frames:
            im = Image.fromarray(crop).resize((max(1, round(crop.shape[1] * s)), max(1, round(crop.shape[0] * s))),
                                              Image.LANCZOS)
            fr = np.asarray(im)
            items.append((fr, anchor_x(fr), (ground - top) * s))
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
    sheet.save(OUT / f"cavernas_{eid}_sheet.png", optimize=True)
    print(f"{eid}: folha {sheet.size}, célula {cw}x{ch}, base {base}")
    return {"cell": (cw, ch), "base": base, "rows": rows}


def mirror_golem_extras() -> None:
    """Cristal da fileira (4 quadros), cacos das placas (6) e o retrato dos Vestígios do Golem Espelhado."""
    # cristal: o cacho cheio (quadro 3, 338 px na tira) tem 80 px no jogo; chão na linha de base (8 px da borda)
    rgba = key_color(SRC / "golem_fileira_cristal_tira.jpg", EMBER, MAGENTA, solid_core=True)
    s, cw, ch, ground = 160 / 338, 232, 208, 415
    sheet = Image.new("RGBA", (cw * 4, ch), (0, 0, 0, 0))
    step = rgba.shape[1] // 4
    for i in range(4):
        fr = Image.fromarray(rgba[:, i * step:(i + 1) * step])
        fr = fr.resize((round(fr.width * s), round(fr.height * s)), Image.LANCZOS)
        cell = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
        cell.paste(fr, ((cw - fr.width) // 2, round(ch - 24 - ground * s)))
        sheet.paste(cell, (i * cw, 0))
    sheet.save(OUT / "golem_fileira_cristal.png", optimize=True)

    rgba = key_color(SRC / "golem_espelhado_cacos.jpg", TEAL, MAGENTA, solid_core=True)
    sheet = Image.new("RGBA", (64 * 6, 64), (0, 0, 0, 0))
    w, h = rgba.shape[1] // 3, rgba.shape[0] // 2
    for i in range(6):
        part = Image.fromarray(rgba[(i // 3) * h:(i // 3 + 1) * h, (i % 3) * w:(i % 3 + 1) * w])
        part = part.crop(part.getchannel("A").point(lambda a: 255 if a > 40 else 0).getbbox())
        part = part.resize((max(1, round(part.width * 0.115)), max(1, round(part.height * 0.115))), Image.LANCZOS)
        sheet.paste(part, (i * 64 + 32 - part.width // 2, 32 - part.height // 2))
    sheet.save(OUT / "golem_espelhado_cacos.png", optimize=True)

    art = Image.fromarray(key_color(SRC / "vestigio_golem_espelhado.jpg", TEAL, MAGENTA, solid_core=True))
    art = art.crop(art.getchannel("A").point(lambda a: 255 if a > 40 else 0).getbbox())
    art.thumbnail((160, 160), Image.LANCZOS)
    out = Image.new("RGBA", (160, 160))
    out.paste(art, ((160 - art.width) // 2, 160 - art.height))
    out.save(ROOT / "assets" / "ui" / "quem_eles_foram" / "golem_espelhado.png")


def write_index(meta: dict) -> None:
    lines = [
        "class_name CavernasSheets",
        "## GERADO por tools/levels/cavernas/processar_inimigos.py: não edite à mão.",
        "## Folhas dos inimigos das Cavernas: célula (px da folha), linha de base (pés) e, por animação,",
        "## [linha, quadros]. A folha tem 2 px por px do jogo.",
        "",
        "const DATA := {",
    ]
    for eid, m in meta.items():
        rows = ", ".join(f'"{k}": [{r}, {n}]' for k, (r, n) in m["rows"].items())
        lines.append(f'\t"{eid}": {{')
        lines.append(f'\t\t"texture": "res://assets/sprites/enemy/cavernas_{eid}_sheet.png",')
        lines.append(f'\t\t"cell": Vector2({m["cell"][0]}, {m["cell"][1]}),')
        lines.append(f'\t\t"base": {m["base"]},')
        lines.append(f'\t\t"rows": {{{rows}}},')
        lines.append("\t},")
    lines.append("}")
    INDEX_GD.write_text("\n".join(lines) + "\n")


def main() -> None:
    meta = {eid: save(eid, build(eid)) for eid in ENEMIES}
    write_index(meta)
    mirror_golem_extras()


if __name__ == "__main__":
    main()
