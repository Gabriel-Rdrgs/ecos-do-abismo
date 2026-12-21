"""Golpe de misericórdia do Vagante (espada) contra o Carrasco: acrescenta a linha "mercy_carrasco" (6 quadros) na
folha da espada (assets/sprites/player/ecovagante_sheet.png).

Uso (na raiz do repositório), DEPOIS de tools/art/process_art.py e de tools/levels/cavernas/processar_garra.py:
    python3 tools/levels/vila/processar_misericordia_carrasco.py

Tira (prompt M1 em docs/05_ai_handoffs/prompts_arte_vila.md): assets/source/vila/ecovagante_misericordia_carrasco_tira.jpg
(2000×333, 6 quadros): 1 chega perto, 2 sobe no joelho do gigante, 3 no alto agarrando o capuz, 4 crava a espada (o
impacto), 5 salta para trás puxando a espada, 6 pousa em guarda.

- Linha 21 (quadros 126–131). A linha 20 fica vazia de propósito: nas folhas do machado e das Lâminas a linha 20 é a
  "cling" (Garra). Com a cena na 21, os números dos quadros nunca se cruzam; quem não tem a linha (machado, Lâminas:
  a folha deles só vai até a 20) usa a cena do Guardião (PlayerVisuals.MERCY_FALLBACK).
- Escala: em pé o Vagante teria ~315 px nesta tira (o quadro 1 mede 253 px, na mesma postura do 1º quadro da cena do
  Guardião, que mede 81% da altura em pé). Chão da tira em y = 319: os quadros 2–5 ficam no ar, como na tira.
- x: a mediana do corpo sem a espada acesa, no centro da célula (como as outras cenas de misericórdia).
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "art"))
from process_art import COLUMNS, MAGENTA, SRC, STAND_PX, TEAL, _body_x, key_color, split_frames  # noqa: E402

import numpy as np  # noqa: E402
from PIL import Image  # noqa: E402

OUT = ROOT / "assets" / "sprites" / "player"
STRIP = "vila/ecovagante_misericordia_carrasco_tira.jpg"
ROW = 21
FRAMES = 6
STAND_H = 315.0
GROUND_Y = 319


def build() -> None:
    meta_path = OUT / "ecovagante_sheet.json"
    meta = json.loads(meta_path.read_text())
    cw, ch, base = meta["cell_w"], meta["cell_h"], meta["baseline_y"]
    old = Image.open(OUT / "ecovagante_sheet.png").convert("RGBA")
    keep = min(old.height // ch, ROW)  # tudo acima da linha 21 (a 20 fica vazia)
    sheet = Image.new("RGBA", (cw * COLUMNS, ch * (ROW + 1)), (0, 0, 0, 0))
    sheet.alpha_composite(old.crop((0, 0, cw * COLUMNS, ch * keep)), (0, 0))
    s = STAND_PX / STAND_H
    for c, (crop, top) in enumerate(split_frames(key_color(SRC / STRIP, TEAL, MAGENTA), FRAMES, keep_y=True)):
        fr = np.asarray(Image.fromarray(crop).resize(
            (round(crop.shape[1] * s), round(crop.shape[0] * s)), Image.LANCZOS))
        x = round(cw / 2 - _body_x(fr))
        y = round(base - (GROUND_Y - top) * s)
        if x < 0 or x + fr.shape[1] > cw or y < 0:
            print("  aviso: quadro %d passa da célula (x %d..%d, y %d)" % (c + 1, x, x + fr.shape[1], y))
        cell = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
        cell.alpha_composite(Image.fromarray(fr), (x, y))
        sheet.alpha_composite(cell, (c * cw, ROW * ch))
    meta["rows"]["mercy_carrasco"] = {"row": ROW, "frames": FRAMES}
    sheet.save(OUT / "ecovagante_sheet.png", optimize=True)
    meta_path.write_text(json.dumps(meta, indent=2))
    print("ecovagante_sheet: mercy_carrasco na linha %d (quadros %d–%d), folha %s"
          % (ROW, ROW * COLUMNS, ROW * COLUMNS + FRAMES - 1, sheet.size))


if __name__ == "__main__":
    build()
