"""Molde da parede lisa da Garra (todas as áreas): duas colunas de 1 x 4 tiles (128 px por tile, como os
outros moldes), cinza = parede, magenta = ar. Cada tile vira uma laje inteira, com junta nas 4 bordas: assim
qualquer laje encaixa em cima, embaixo ou do lado de qualquer outra, e a parede pode ter a altura e a largura
que a sala pedir. As 8 lajes (2 colunas x 4) são as variações que o jogo sorteia por célula.

Uso: python3 tools/levels/cavernas/molde_parede_lisa.py
Saída: assets/source/moldes/cavernas/molde_parede_lisa_01.png (e _guia.png, com os números, só para o dev)
"""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[3]
OUT = ROOT / "assets" / "source" / "moldes" / "cavernas"
TILE = 128
SIZE = (1024, 640)
COLUMNS_X = (256, 640)
TOP = 64
ROWS = 4
MAGENTA = (255, 0, 255)
GREY = (128, 128, 128)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    mold = Image.new("RGB", SIZE, MAGENTA)
    draw = ImageDraw.Draw(mold)
    for x in COLUMNS_X:
        draw.rectangle([x, TOP, x + TILE - 1, TOP + ROWS * TILE - 1], fill=GREY)
    mold.save(OUT / "molde_parede_lisa_01.png")

    guide = mold.copy()
    g = ImageDraw.Draw(guide)
    n = 1
    for x in COLUMNS_X:
        for r in range(ROWS):
            y = TOP + r * TILE
            g.rectangle([x, y, x + TILE - 1, y + TILE - 1], outline=(40, 90, 220), width=2)
            g.text((x + 8, y + 8), str(n), fill=(255, 255, 0))
            n += 1
    guide.save(OUT / "molde_parede_lisa_01_guia.png")
    print("ok:", OUT / "molde_parede_lisa_01.png")


if __name__ == "__main__":
    main()
