"""Arte PROVISÓRIA dos perigos das Cavernas (diretrizes HK, seção 8.2; Fase 4).

Recolore os cristais teal do cenário para vermelho-alaranjado (cor de perigo: não pode se confundir com os
cristais de enfeite, que são teal). Quando a arte própria chegar (prompts em docs/05_ai_handoffs/prompts_faltando.md),
troque as saídas por ela com os mesmos nomes e tamanhos.

Saídas (assets/sprites/world/cavernas/):
- cristal_cortante_tira.png: tira de cristais no chão, 2x do jogo (altura 76 = 38 px no mundo); emenda consigo
  mesma (cada tufo fica inteiro dentro de um pedaço de largura fixa). Usada por CuttingCrystals.
- cristal_que_cai_base.png: a pedra do teto de onde o cristal pende (fica no teto).
- cristal_que_cai.png: o cristal que cai (pendurado pela ponta de cima).
Rodar: python3 tools/levels/cavernas/processar_perigos.py
"""
import colorsys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
SRC = ROOT / "assets/sprites/world/cavernas"
OUT = SRC
TARGET_HUE = 14 / 360.0  # vermelho-alaranjado


def danger_tint(im: Image.Image) -> Image.Image:
    """Leva só os pixels teal (matiz 140°–210°) para o laranja; a pedra marrom fica como está."""
    im = im.convert("RGBA")
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
            if 140 / 360 <= h <= 210 / 360 and s > 0.12:
                s2 = min(1.0, s * 1.35 + 0.1)
                v2 = min(1.0, v * 0.95)
                nr, ng, nb = colorsys.hsv_to_rgb(TARGET_HUE + (h - 175 / 360) * 0.15, s2, v2)
                px[x, y] = (int(nr * 255), int(ng * 255), int(nb * 255), a)
    return im


def bbox_crop(im: Image.Image) -> Image.Image:
    return im.crop(im.getbbox())


def build_strip() -> None:
    small = bbox_crop(danger_tint(Image.open(SRC / "cristal_pequeno.png")))
    medium = bbox_crop(danger_tint(Image.open(SRC / "cristal_medio.png")))
    h = 76
    pieces = []
    for im, flip in [(small, False), (medium, False), (small, True), (medium, True), (small, False)]:
        k = h / im.height
        p = im.resize((max(1, round(im.width * k)), h), Image.LANCZOS)
        if flip:
            p = p.transpose(Image.FLIP_LEFT_RIGHT)
        pieces.append(p)
    # cada tufo num pedaço de 64 px (2x): sobra transparente vira o vão entre os tufos, e a tira emenda
    slot = 64
    strip = Image.new("RGBA", (slot * len(pieces), h), (0, 0, 0, 0))
    for i, p in enumerate(pieces):
        w = min(p.width, slot + 24)
        p = p.resize((w, h), Image.LANCZOS) if p.width > w else p
        x = i * slot + (slot - p.width) // 2
        x = max(0, min(strip.width - p.width, x))
        strip.alpha_composite(p, (x, 0))
    strip.save(OUT / "cristal_cortante_tira.png")
    print("cristal_cortante_tira.png", strip.size)


def build_falling() -> None:
    im = danger_tint(Image.open(SRC / "cristal_pendurado.png"))
    # a pedra do teto ocupa o topo: corta na primeira linha onde a pedra (pouco saturada) acaba
    px = im.load()
    cut = 0
    for y in range(im.height):
        rock = 0
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if a > 0:
                _, s, _ = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
                if s < 0.35:
                    rock += 1
        if y > 10 and rock < 6:
            cut = y
            break
    base = bbox_crop(im.crop((0, 0, im.width, cut + 4)))
    crystal = im.crop((0, cut, im.width, im.height))
    crystal = crystal.crop(crystal.getbbox())
    base.save(OUT / "cristal_que_cai_base.png")
    crystal.save(OUT / "cristal_que_cai.png")
    print("base", base.size, "cristal", crystal.size, "corte", cut)


if __name__ == "__main__":
    build_strip()
    build_falling()
