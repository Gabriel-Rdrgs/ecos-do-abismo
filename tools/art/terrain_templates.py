"""Moldes para a IA pintar o terreno das Ruínas já com as junções resolvidas.

Ideia ("dual grid"): no jogo, cada peça de arte fica CENTRADA num canto de tile, cobrindo
um quarto de 4 tiles. Só existem 16 combinações (cada um dos 4 tiles é pedra ou ar), então
16 peças cobrem qualquer formato: chão, parede, teto, quina de fora, quina de dentro, laje fina,
diagonal. Cada peça é pintada inteira pela IA, com a junção desenhada de propósito.

O molde é um "cenário" (grade de tiles pedra/ar) recortado meio tile em cada borda:
assim cada célula de 128 px do molde é exatamente uma peça. A IA pinta pedra por cima do cinza,
mantendo o magenta. Depois, process_art.py corta as peças (mesma grade daqui).

Rodar: python3 tools/art/terrain_templates.py  ->  assets/source/moldes/
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "assets" / "source" / "moldes"
CELL = 128               # px de imagem por tile (o jogo usa 32 px: 4x)
MAGENTA = (255, 0, 255)
STONE = (128, 128, 128)
GRID = (0, 200, 255)

# M1: todas as 16 combinações (com repetições), num cenário com cara de ruína:
# chão com degraus e vale, bloco solto, escada diagonal quebrada, marquise com pilar.
TERRAIN_01 = """
.............
.......#####.
..##...#####.
..##..#.##...
.....#....#..
#...#.......#
##.........##
####.....####
#############
"""

# M2: variações das peças retas (chão, teto, paredes, miolo) e um "U" com quinas de dentro.
TERRAIN_02 = """
.............
.###########.
.###########.
.###########.
.............
.###.....###.
.###.....###.
.###.....###.
.###########.
"""


def parse(text: str) -> list[str]:
    return text.split()


def piece_mask(grid: list[str], col: int, row: int) -> str:
    """Peça (col, row) do molde: 4 bits na ordem cima-esq, cima-dir, baixo-esq, baixo-dir (1 = pedra)."""
    return "".join("1" if grid[row + dy][col + dx] == "#" else "0" for dy, dx in ((0, 0), (0, 1), (1, 0), (1, 1)))


def render(grid: list[str], guide: bool) -> Image.Image:
    rows, cols = len(grid), len(grid[0])
    # tiles do cenário, deslocados meio tile: o molde vai do centro do 1º ao centro do último tile
    w, h = (cols - 1) * CELL, (rows - 1) * CELL
    im = Image.new("RGB", (w, h), MAGENTA)
    d = ImageDraw.Draw(im)
    half = CELL // 2
    for r, line in enumerate(grid):
        for c, ch in enumerate(line):
            if ch == "#":
                x0, y0 = c * CELL - half, r * CELL - half
                d.rectangle([x0, y0, x0 + CELL - 1, y0 + CELL - 1], fill=STONE)
    if guide:
        font = ImageFont.load_default()
        for x in range(0, w + 1, CELL):
            d.line([x, 0, x, h], fill=GRID, width=2)
        for y in range(0, h + 1, CELL):
            d.line([0, y, w, y], fill=GRID, width=2)
        for r in range(rows - 1):
            for c in range(cols - 1):
                d.text((c * CELL + 6, r * CELL + 4), piece_mask(grid, c, r), fill=(255, 255, 255), font=font)
    return im


def platforms() -> tuple[Image.Image, Image.Image]:
    """M3: beirais presos na parede, laje pendurada por correntes e plataforma solta.
    Faixa amarela no guia = onde o player pisa (os 8 px de cima de um tile no jogo)."""
    w, h = 12 * CELL, 8 * CELL
    shapes = []
    # paredes nas pontas (2 tiles de largura)
    shapes.append(("rect", (0, 0, 2 * CELL, h)))
    shapes.append(("rect", (10 * CELL, 0, w, h)))
    # beiral esquerdo (3 tiles), topo na linha 3; suporte em diagonal até a parede
    shapes.append(("rect", (2 * CELL, 3 * CELL, 5 * CELL, 3 * CELL + CELL // 3)))
    shapes.append(("poly", [(2 * CELL, 3 * CELL), (3 * CELL + CELL // 2, 3 * CELL + CELL // 3), (2 * CELL, 4 * CELL + CELL // 2)]))
    # beiral direito (3 tiles), topo na linha 5
    shapes.append(("rect", (7 * CELL, 5 * CELL, 10 * CELL, 5 * CELL + CELL // 3)))
    shapes.append(("poly", [(10 * CELL, 5 * CELL), (8 * CELL + CELL // 2, 5 * CELL + CELL // 3), (10 * CELL, 6 * CELL + CELL // 2)]))
    # laje pendurada (4 tiles) com 2 correntes até o alto
    shapes.append(("rect", (4 * CELL, 1 * CELL + CELL // 2, 8 * CELL, 2 * CELL)))
    for x in (4 * CELL + CELL // 2, 8 * CELL - CELL // 2):
        shapes.append(("chain", (x - 6, 0, x + 6, 1 * CELL + CELL // 2)))
    # plataforma solta (4 tiles), topo na linha 7
    shapes.append(("rect", (4 * CELL, 7 * CELL, 8 * CELL, 7 * CELL + CELL // 2)))
    walk = [(2 * CELL, 3 * CELL, 5 * CELL), (7 * CELL, 5 * CELL, 10 * CELL), (4 * CELL, CELL + CELL // 2, 8 * CELL), (4 * CELL, 7 * CELL, 8 * CELL)]

    images = []
    for guide in (False, True):
        im = Image.new("RGB", (w, h), MAGENTA)
        d = ImageDraw.Draw(im)
        for kind, data in shapes:
            if kind == "poly":
                d.polygon(data, fill=STONE)
            elif kind == "chain":
                d.rectangle(data, fill=(90, 90, 90))
            else:
                d.rectangle(data, fill=STONE)
        if guide:
            for x0, y, x1 in walk:
                d.rectangle([x0, y, x1, y + 8], fill=(255, 220, 0))
            for x in range(0, w + 1, CELL):
                d.line([x, 0, x, h], fill=GRID, width=1)
            for y in range(0, h + 1, CELL):
                d.line([0, y, w, y], fill=GRID, width=1)
        images.append(im)
    return images[0], images[1]


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for name, text in (("molde_terreno_01", TERRAIN_01), ("molde_terreno_02", TERRAIN_02)):
        grid = parse(text)
        render(grid, False).save(OUT / f"{name}.png")
        render(grid, True).save(OUT / f"{name}_guia.png")
        masks = {piece_mask(grid, c, r) for r in range(len(grid) - 1) for c in range(len(grid[0]) - 1)}
        print(name, render(grid, False).size, f"{len(masks)} combinações")
    plain, guide = platforms()
    plain.save(OUT / "molde_plataformas_01.png")
    guide.save(OUT / "molde_plataformas_01_guia.png")
    print("molde_plataformas_01", plain.size)


if __name__ == "__main__":
    main()
