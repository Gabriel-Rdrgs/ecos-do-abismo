"""Pose do Vagante agarrado na parede (Garra): acrescenta a linha "cling" (3 quadros) no fim das três folhas do
player (espada, machado, Lâminas).

Uso (na raiz do repositório), DEPOIS de qualquer script que remonte uma dessas folhas
(tools/art/process_art.py, tools/levels/vila/process_axe_art.py, processar_laminas_player.py):
    python3 tools/levels/cavernas/processar_garra.py

Tiras (prompts G1–G3 em docs/05_ai_handoffs/prompts_arte_garra.md): assets/source/ecovagante_garra_tira.jpg (espada),
ecovagante_machado_garra_tira.jpg e ecovagante_laminas_garra_tira.jpg. 3 quadros: 1 = agarrou; 2–3 = escorregando.

- A linha "cling" fica no fim de cada folha (espada: linha 19; machado e Lâminas: linha 20, depois de attack_2).
  Se a folha já tem "cling", ela é substituída (rodar de novo não acrescenta outra).
- Escala: em pé o personagem teria ~400 px na tira de 512 → 521 px nesta tira (2000×667).
- x: o ponto mais à esquerda do desenho (as garras) fica WALL_PX à esquerda do centro da célula, que é a borda
  do corpo de colisão do player (10 px de jogo × 3, escala 0,333). A parede fica atrás dele; virado (flip_h),
  ela vai para o outro lado junto.
- O que passar da borda direita da célula (a ponta da espada, até ~13 px) é cortado.
- y: no ar, como os quadros de pulo: o pé mais baixo dos 3 quadros na linha de base, a altura relativa mantida.
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "art"))
from process_art import COLUMNS, MAGENTA, SRC, STAND_PX, TEAL, key_color, split_frames  # noqa: E402

import numpy as np  # noqa: E402
from PIL import Image  # noqa: E402

OUT = ROOT / "assets" / "sprites" / "player"
STAND_H = 521.0
WALL_PX = 32  # 10 px de jogo (meia largura da colisão) ÷ 0,333 + as pontas das garras cravadas
SHEETS = [
    ("ecovagante_sheet", "ecovagante_garra_tira.jpg"),
    ("ecovagante_machado_sheet", "ecovagante_machado_garra_tira.jpg"),
    ("ecovagante_laminas_sheet", "ecovagante_laminas_garra_tira.jpg"),
]


def _body_bottom(fr: np.ndarray) -> int:
    """y mais baixo do corpo (sem os pixels teal fortes da arma e das garras)."""
    rgb = fr[..., :3].astype(int)
    teal = (rgb[..., 2] > 140) & (rgb[..., 1] > 140) & (rgb[..., 0] < rgb[..., 2] - 40)
    ys, _ = np.nonzero((fr[..., 3] > 40) & ~teal)
    return int(ys.max())


def build(sheet_name: str, strip: str) -> None:
    meta_path = OUT / (sheet_name + ".json")
    meta = json.loads(meta_path.read_text())
    cw, ch, base = meta["cell_w"], meta["cell_h"], meta["baseline_y"]
    old = Image.open(OUT / (sheet_name + ".png")).convert("RGBA")
    if "cling" in meta["rows"]:
        row = meta["rows"]["cling"]["row"]
    else:
        row = max(r["row"] for r in meta["rows"].values()) + 1
    # mantém as linhas que vêm depois da "cling" (ex.: mercy_carrasco na 21 da espada); só a linha dela é refeita
    sheet = Image.new("RGBA", (cw * COLUMNS, ch * max(row + 1, old.height // ch)), (0, 0, 0, 0))
    sheet.alpha_composite(old.crop((0, 0, cw * COLUMNS, ch * row)), (0, 0))
    if old.height // ch > row + 1:
        sheet.alpha_composite(old.crop((0, ch * (row + 1), cw * COLUMNS, old.height)), (0, ch * (row + 1)))

    s = STAND_PX / STAND_H
    parts = split_frames(key_color(SRC / strip, TEAL, MAGENTA), 3, keep_y=True)
    frames = []
    for crop, top in parts:
        fr = np.asarray(Image.fromarray(crop).resize(
            (round(crop.shape[1] * s), round(crop.shape[0] * s)), Image.LANCZOS))
        frames.append((fr, top * s))
    lowest = max(top + _body_bottom(fr) for fr, top in frames)
    for c, (fr, top) in enumerate(frames):
        xs = np.nonzero((fr[..., 3] > 40).any(axis=0))[0]
        x = int(round(c * cw + cw / 2 - WALL_PX - xs.min()))
        y = int(round(row * ch + base - (lowest - top)))
        if x < c * cw or y < row * ch:
            print("  aviso: %s quadro %d passa da célula" % (sheet_name, c + 1))
        # a ponta da arma pode passar da borda direita: corta na célula (não invade o quadro vizinho)
        cell = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
        cell.alpha_composite(Image.fromarray(fr), (x - c * cw, y - row * ch))
        sheet.alpha_composite(cell, (c * cw, row * ch))
    meta["rows"]["cling"] = {"row": row, "frames": 3}
    sheet.save(OUT / (sheet_name + ".png"), optimize=True)
    meta_path.write_text(json.dumps(meta, indent=2))
    print("%s: cling na linha %d (quadros %d–%d), folha %s" % (sheet_name, row, row * COLUMNS, row * COLUMNS + 2,
                                                                  sheet.size))


if __name__ == "__main__":
    for name, strip in SHEETS:
        build(name, strip)
