"""Moldes das Cavernas de Cristal: o mesmo "dual grid" das Ruínas, mas com as bordas IRREGULARES de caverna.

Por que um molde novo: nas Ruínas e no Santuário a pedra é construída (blocos retos, quinas a 90 graus).
Na caverna a rocha é natural: paredes e tetos tortos, saliências, gotejos. Mas o jogo continua montando o
terreno com peças de 128 px (dual grid, ver tools/art/terrain_templates.py), então as peças precisam
ENCAIXAR umas nas outras. A regra que garante isso:

- a deformação é ZERO nas bordas de cada peça (múltiplos de 128 px no molde): ali a pedra cruza sempre no
  mesmo ponto que no molde reto, e qualquer peça encaixa com qualquer vizinha;
- dentro da peça a borda da rocha ondula: até ~22 px nas paredes e no teto (no jogo: ~5 px);
- o CHÃO (rocha embaixo, ar em cima) quase não ondula (~5 px no molde, ~1 px no jogo): é onde o pé pisa.

A grade dos moldes é a MESMA dos moldes das Ruínas (M1 e M2), então o process_art.py corta igual.
Saem também os "_guia" (grade azul + faixa amarela onde se pisa): são para o dev entender, não para a IA.

Rodar (na raiz do projeto): python3 tools/levels/cavernas/moldes_cavernas.py
Saída: assets/source/moldes/cavernas/
"""
import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "art"))
import terrain_templates as tt  # noqa: E402  (mesmas grades, CELL, cores)

OUT = ROOT / "assets" / "source" / "moldes" / "cavernas"
CELL = tt.CELL
WALL_AMP = 22.0   # px no molde: paredes e teto
FLOOR_AMP = 5.0   # px no molde: o chão onde se pisa
YELLOW = (255, 220, 0)


class Noise:
    """Ruído suave e repetível (soma de senos com fases sorteadas)."""

    def __init__(self, seed: int):
        rng = random.Random(seed)
        self.waves = [(rng.uniform(0.6, 2.4) / CELL, rng.uniform(0.6, 2.4) / CELL, rng.uniform(0, 6.28), rng.uniform(0.4, 1.0))
                      for _ in range(5)]
        self.norm = sum(w[3] for w in self.waves)

    def __call__(self, x: float, y: float) -> float:
        return sum(a * math.sin(fx * x * 6.28 + fy * y * 6.28 + ph) for fx, fy, ph, a in self.waves) / self.norm


def bump(v: float) -> float:
    """0 nas bordas da peça (múltiplos de CELL), 1 no meio dela."""
    return math.sin(math.pi * (v % CELL) / CELL) ** 2


def is_stone(grid: list[str], c: int, r: int) -> bool:
    return 0 <= r < len(grid) and 0 <= c < len(grid[0]) and grid[r][c] == "#"


def render(grid: list[str], guide: bool, seed: int) -> Image.Image:
    rows, cols = len(grid), len(grid[0])
    w, h = (cols - 1) * CELL, (rows - 1) * CELL
    half = CELL // 2
    nx, ny = Noise(seed), Noise(seed + 7)
    im = Image.new("RGB", (w, h), tt.MAGENTA)
    px = im.load()
    for y in range(h):
        for x in range(w):
            # a borda horizontal de tile mais perto (no molde elas ficam no meio das peças: y = k*CELL + half)
            e = round((y - half) / CELL)
            tx = (x + half) // CELL
            floor_edge = (not is_stone(grid, tx, e)) and is_stone(grid, tx, e + 1)
            amp_y = FLOOR_AMP if floor_edge else WALL_AMP
            dx = WALL_AMP * bump(x) * nx(x, y)
            dy = amp_y * bump(y) * ny(x, y)
            sx, sy = x + dx, y + dy
            c, r = int((sx + half) // CELL), int((sy + half) // CELL)
            if is_stone(grid, c, r):
                px[x, y] = tt.STONE
    if guide:
        d = ImageDraw.Draw(im)
        for r in range(rows - 1):
            for c in range(cols):
                if is_stone(grid, c, r + 1) and not is_stone(grid, c, r):
                    y = r * CELL + half
                    d.rectangle([c * CELL - half, y - 3, c * CELL + half, y + 3], fill=YELLOW)
        for x in range(0, w + 1, CELL):
            d.line([x, 0, x, h], fill=tt.GRID, width=2)
        for y in range(0, h + 1, CELL):
            d.line([0, y, w, y], fill=tt.GRID, width=2)
        for r in range(rows - 1):
            for c in range(cols - 1):
                d.text((c * CELL + 6, r * CELL + 4), tt.piece_mask(grid, c, r), fill=(255, 255, 255))
    return im


def platforms() -> tuple[Image.Image, Image.Image]:
    """Plataformas da caverna (mesmo tamanho do M3 das Ruínas, 12 x 8 peças): à esquerda uma saliência de
    ROCHA presa na parede (embaixo irregular, afinando até a parede), à direita uma VIGA DE MADEIRA da mina
    presa na parede com uma escora em diagonal, e embaixo uma prancha de mina sobre dois pontaletes que
    descem até o chão (nada flutua). Topos retos: é onde se pisa (amarelo no guia)."""
    w, h = 12 * CELL, 8 * CELL
    noise = Noise(31)
    images = []
    for guide in (False, True):
        im = Image.new("RGB", (w, h), tt.MAGENTA)
        d = ImageDraw.Draw(im)
        # paredes de rocha nas pontas (borda irregular)
        for x0, x1, side in ((0, 2 * CELL, 1), (10 * CELL, w, -1)):
            pts = []
            edge = x1 if side == 1 else x0
            for y in range(0, h + 1, 8):
                pts.append((edge + side * 18 * noise(edge, y), y))
            base = x0 if side == 1 else x1
            d.polygon([(base, 0)] + pts + [(base, h)], fill=tt.STONE)
        # saliência de rocha (topo na linha 3, 3 tiles), embaixo afinando irregular até a parede
        top = 3 * CELL
        under = [(5 * CELL, top + 30)]
        for i in range(1, 13):
            x = 5 * CELL - i * (3 * CELL / 12)
            under.append((x, top + 30 + (i / 12) ** 1.4 * 150 + 14 * noise(x, top)))
        d.polygon([(2 * CELL - 40, top), (5 * CELL, top)] + under + [(2 * CELL - 40, top + 200)], fill=tt.STONE)
        # viga de madeira (topo na linha 5, 3 tiles) com escora diagonal até a parede direita
        d.rectangle([7 * CELL, 5 * CELL, 10 * CELL + 10, 5 * CELL + 34], fill=tt.STONE)
        d.polygon([(8 * CELL, 5 * CELL + 34), (8 * CELL + 30, 5 * CELL + 34), (10 * CELL + 10, 6 * CELL + 90),
                   (10 * CELL + 10, 6 * CELL + 120)], fill=tt.STONE)
        # prancha (topo na linha 7, 4 tiles) sobre dois pontaletes até o fundo do molde
        d.rectangle([4 * CELL, 7 * CELL, 8 * CELL, 7 * CELL + 30], fill=tt.STONE)
        for x in (4 * CELL + 40, 8 * CELL - 64):
            d.rectangle([x, 7 * CELL + 30, x + 24, h], fill=tt.STONE)
        if guide:
            for x0, y, x1 in ((2 * CELL, 3 * CELL, 5 * CELL), (7 * CELL, 5 * CELL, 10 * CELL), (4 * CELL, 7 * CELL, 8 * CELL)):
                d.rectangle([x0, y, x1, y + 8], fill=YELLOW)
            for x in range(0, w + 1, CELL):
                d.line([x, 0, x, h], fill=tt.GRID, width=1)
            for y in range(0, h + 1, CELL):
                d.line([0, y, w, y], fill=tt.GRID, width=1)
        images.append(im)
    return images[0], images[1]


def locks() -> tuple[Image.Image, Image.Image]:
    """As travas, cada uma numa caixa (8 x 4 peças): parede lisa (coluna 1 x 4 tiles, repete na vertical),
    cristal grosso (2 x 3 tiles), gelo negro (chão 4 x 1 tile, topo reto), teto espelhado (4 x 1 tile)."""
    w, h = 12 * CELL, 5 * CELL
    images = []
    boxes = {
        "lisa": (CELL // 2, CELL // 2, CELL // 2 + CELL, CELL // 2 + 4 * CELL),
        "cristal": (2 * CELL + CELL // 2, CELL + CELL // 2, 4 * CELL + CELL // 2, 4 * CELL + CELL // 2),
        "gelo": (6 * CELL, 3 * CELL + CELL // 2, 10 * CELL, 4 * CELL + CELL // 2),
        "espelho": (6 * CELL, CELL // 2, 10 * CELL, CELL + CELL // 2),
    }
    for guide in (False, True):
        im = Image.new("RGB", (w, h), tt.MAGENTA)
        d = ImageDraw.Draw(im)
        for name, b in boxes.items():
            d.rectangle(b, fill=tt.STONE)
        if guide:
            g = boxes["gelo"]
            d.rectangle([g[0], g[1], g[2], g[1] + 8], fill=YELLOW)
            for name, b in boxes.items():
                d.text((b[0] + 6, b[1] + 6), name, fill=(255, 255, 255))
            for x in range(0, w + 1, CELL):
                d.line([x, 0, x, h], fill=tt.GRID, width=1)
            for y in range(0, h + 1, CELL):
                d.line([0, y, w, y], fill=tt.GRID, width=1)
        images.append(im)
    return images[0], images[1]


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for name, text, seed in (("molde_cavernas_terreno_01", tt.TERRAIN_01, 11), ("molde_cavernas_terreno_02", tt.TERRAIN_02, 23)):
        grid = tt.parse(text)
        render(grid, False, seed).save(OUT / f"{name}.png")
        render(grid, True, seed).save(OUT / f"{name}_guia.png")
        print(name, "ok")
    for name, fn in (("molde_cavernas_plataformas_01", platforms), ("molde_cavernas_travas_01", locks)):
        plain, guide = fn()
        plain.save(OUT / f"{name}.png")
        guide.save(OUT / f"{name}_guia.png")
        print(name, "ok")


if __name__ == "__main__":
    main()
