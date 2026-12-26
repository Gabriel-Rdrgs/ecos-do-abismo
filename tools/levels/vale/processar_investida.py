"""Pose do Vagante na Investida (VL10): a linha "charge" (5 quadros) no fim da folha da espada, linha 22.
1–2 carregando (laço), 3–4 correndo (laço), 5 freando.

Uso (na raiz do repositório), DEPOIS de qualquer script que remonte a folha da espada:
    python3 tools/levels/vale/processar_investida.py

O machado e as Lâminas não têm a tira ainda: com eles a Investida usa a pose do dash. Quando chegarem, basta pôr a tira em
SHEETS: a linha é a mesma (22) nas três folhas, e o PlayerVisuals passa a usá-la sozinho (acerte `sheet_rows` da arma para 23).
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
ROW = 22
SHEETS = [
    ("ecovagante_sheet", "ecovagante_investida_tira.jpg", 325.0, 378),
    ("ecovagante_machado_sheet", "ecovagante_machado_investida_tira.jpg", 358.0, 638),
    ("ecovagante_laminas_sheet", "ecovagante_laminas_investida_tira.jpg", 332.0, 770),
]


def build(sheet_name: str, strip: str, stand_h: float, ground: int) -> None:
    meta_path = OUT / (sheet_name + ".json")
    meta = json.loads(meta_path.read_text())
    cw, ch, base = meta["cell_w"], meta["cell_h"], meta["baseline_y"]
    old = Image.open(OUT / (sheet_name + ".png")).convert("RGBA")
    sheet = Image.new("RGBA", (cw * COLUMNS, ch * (ROW + 1)), (0, 0, 0, 0))
    sheet.alpha_composite(old.crop((0, 0, cw * COLUMNS, min(old.height, ch * ROW))), (0, 0))
    s = STAND_PX / stand_h
    for c, (crop, top) in enumerate(split_frames(key_color(SRC / strip, TEAL, MAGENTA), 5, keep_y=True)):
        fr = np.asarray(Image.fromarray(crop).resize((round(crop.shape[1] * s), round(crop.shape[0] * s)), Image.LANCZOS))
        x = round(cw / 2 - _body_x(fr))
        y = round(base - (ground - top) * s)
        if x < 0 or x + fr.shape[1] > cw or y < 0:
            print("  aviso: %s quadro %d passa da célula (x %d..%d de %d)" % (sheet_name, c + 1, x, x + fr.shape[1], cw))
        cell = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
        cell.paste(Image.fromarray(fr), (x, y))
        sheet.paste(cell, (c * cw, ROW * ch))
    meta["rows"]["charge"] = {"row": ROW, "frames": 5}
    sheet.save(OUT / (sheet_name + ".png"), optimize=True)
    meta_path.write_text(json.dumps(meta, indent=2))
    print("%s: charge na linha %d, folha %s" % (sheet_name, ROW, sheet.size))


if __name__ == "__main__":
    for name, file, stand_h, ground in SHEETS:
        build(name, file, stand_h, ground)
