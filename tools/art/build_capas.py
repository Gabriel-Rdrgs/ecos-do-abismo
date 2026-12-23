#!/usr/bin/env python3
"""Tratamento das capas da tela inicial (CP1 água, CP2 cálice; prompts_capa_e_temas.md).

Parte da pintura do dev e só mexe em LUZ e COR: esfria o que é ruína, acende o que é memória, desfaz os cortes duros do gerador,
põe grão de tela. Saídas:
- assets/ui/titulo/capa_<nome>.png (1920 x 1080) e capa_<nome>_mapa.png (R = profundidade, G = luz que respira, B = água / névoa),
  lidos por title_cover.gdshader;
- assets/ui/titulo/logo.png e logo_empilhado.png (letreiro da capa: Cormorant SC, gasto e partido por uma rachadura só);
- assets/source/titulo/poster_<nome>.jpg (2560 x 1440, com o logotipo), para a loja.

Uso: python3 tools/art/build_capas.py [agua|calice|logo]
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage as nd

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "assets/source/titulo"
OUT = ROOT / "assets/ui/titulo"
W, H = 2560, 1440
GOLD = np.array([1.0, 0.74, 0.40])
PALE = np.array([1.0, 0.90, 0.70])
TEAL = np.array([0.22, 0.95, 0.88])
COLD = np.array([0.86, 0.95, 1.05])
YY, XX = np.mgrid[0:H, 0:W].astype(np.float32)


def blur(a, s):
    """Desfoque grande feito em imagem reduzida (rápido e sem diferença visível)."""
    k = max(1, int(s // 6))
    if k == 1:
        return nd.gaussian_filter(a, (s, s) + (0,) * (a.ndim - 2))
    small = nd.gaussian_filter(a[::k, ::k], (s / k, s / k) + (0,) * (a.ndim - 2))
    if a.ndim == 2:
        return np.asarray(Image.fromarray(small.astype(np.float32)).resize((W, H), Image.BICUBIC))
    return np.dstack([np.asarray(Image.fromarray(small[..., i].astype(np.float32)).resize((W, H), Image.BICUBIC)) for i in range(a.shape[2])])


def step(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


class Cover:
    """Coordenadas em px da pintura original; a tela de trabalho é 2560 x 1440."""

    def __init__(self, file):
        im = Image.open(SRC / file).convert("RGB")
        self.k = W / im.width
        im = im.resize((W, round(im.height * self.k)), Image.LANCZOS)
        a = np.asarray(im, np.float32) / 255
        a = np.pad(a, ((0, max(0, H - a.shape[0])), (0, 0), (0, 0)), "edge")[:H]
        self.a = a ** 2.2  # luz linear
        self.x, self.y = XX / self.k, YY / self.k

    def lum(self):
        return self.a @ np.array([0.21, 0.72, 0.07], np.float32)

    def poly(self, pts, soft):
        m = Image.new("L", (W, H))
        ImageDraw.Draw(m).polygon([(x * self.k, y * self.k) for x, y in pts], fill=255)
        return np.clip(blur(np.asarray(m, np.float32) / 255, soft * self.k), 0, 1)

    def spot(self, x, y, rx, ry=None):
        ry = ry or rx
        return np.exp(-(((self.x - x) / rx) ** 2 + ((self.y - y) / ry) ** 2))

    def mul(self, mask, color):
        self.a *= 1 + mask[..., None] * (np.asarray(color, np.float32) - 1)

    def add(self, mask, color, power):
        self.a += mask[..., None] * np.asarray(color, np.float32) * power

    def light(self, mask, color, power):
        """Luz que se apoia na pintura: as pinceladas claras pegam mais, os contornos a tinta continuam."""
        lum = self.lum()
        d = np.clip(lum / (blur(lum, 30) + 0.004), 0, 1.7)
        self.a += (mask * d)[..., None] * np.asarray(color, np.float32) * power

    def desat(self, mask, amount):
        g = self.lum()[..., None]
        self.a += (g - self.a) * (mask * amount)[..., None]


def fbm(seed, sx, sy, octaves=5):
    rng = np.random.default_rng(seed)
    out = np.zeros((H, W), np.float32)
    for o in range(octaves):
        n = rng.random((max(2, int(H / sy * 2 ** o)) + 3, max(2, int(W / sx * 2 ** o)) + 3)).astype(np.float32)
        out += np.asarray(Image.fromarray(n).resize((W, H), Image.BICUBIC)) * 0.5 ** o
    out -= out.min()
    return out / out.max()


def finish(c, bloom=0.16, seed=1):
    """Brilho em volta do que é claro, curva de contraste, sombras frias, grão de tela."""
    a = np.clip(c.a, 0, None)
    hot = np.clip(a - 0.42, 0, None)
    a = a + bloom * (blur(hot, 14) + blur(hot, 60) * 1.4 + blur(hot, 170) * 1.2)
    a = a / (1 + np.clip(a - 0.75, 0, None) * 0.75)  # os claros enrolam, não estouram
    a = np.clip(a, 0, 1) ** (1 / 2.2)
    a = a * a * (3 - 2 * a) * 0.38 + a * 0.62
    g = a.mean(2, keepdims=True)
    a += (1 - np.clip(g * 3.2, 0, 1)) * np.array([-0.006, 0.002, 0.014])
    rng = np.random.default_rng(seed)
    grain = nd.gaussian_filter(rng.normal(size=(H, W)).astype(np.float32), 0.9)
    weave = nd.gaussian_filter(rng.normal(size=(H, W)).astype(np.float32), (0.6, 5)) + nd.gaussian_filter(rng.normal(size=(H, W)).astype(np.float32), (5, 0.6))
    tex = grain / grain.std() * 0.010 + weave / weave.std() * 0.002
    a += (tex * (0.45 + g[..., 0]))[..., None]
    return np.clip(a, 0, 1)


def save(name, img, depth, life, flow):
    OUT.mkdir(parents=True, exist_ok=True)
    pic = Image.fromarray((img * 255 + 0.5).astype(np.uint8))
    pic.resize((1920, 1080), Image.LANCZOS).save(OUT / f"capa_{name}.png", optimize=True)
    m = Image.fromarray((np.clip(np.dstack([depth, life, flow]), 0, 1) * 255).astype(np.uint8))
    m.resize((960, 540), Image.BOX).save(OUT / f"capa_{name}_mapa.png", optimize=True)
    return pic


# ---------------------------------------------------------------- CP1: a água

PIER = [(1450, 640), (1530, 634), (1580, 632), (1760, 632), (1800, 612), (1868, 610), (1905, 560), (1912, 340), (2001, 298), (2001, 1126),
        (1880, 960), (1868, 870), (1810, 835), (1745, 870), (1690, 870), (1670, 800), (1620, 765), (1580, 830), (1520, 805), (1505, 720), (1455, 690)]
HERO = [(1600, 430), (1625, 440), (1660, 480), (1735, 575), (1712, 612), (1660, 612), (1662, 655), (1585, 658), (1585, 600), (1505, 620), (1500, 608),
        (1575, 548), (1590, 470)]
SHORE = 578.0


def agua():
    c = Cover("CP1_capa_agua.jpg")
    pier = np.maximum(c.poly(PIER, 2.5), c.poly(HERO, 2))
    below = step(SHORE - 3, SHORE + 5, c.y) * (1 - pier)
    above = (1 - step(SHORE - 6, SHORE + 2, c.y)) * (1 - pier)
    # as janelas de CIMA apagam: ali ninguém mora mais
    for x, y in ((934, 224), (949, 220), (926, 268)):
        w = np.clip(c.spot(x, y, 11, 24) * 1.6, 0, 1)
        c.desat(w, 1.0)
        c.mul(w, [0.25, 0.27, 0.3])
    # em cima: frio, sem cor, noite chegando pelos cantos
    c.desat(above, 0.5)
    c.mul(above, COLD * 0.80)
    c.mul(above * (1 - step(0, 1000, c.x)) * 0.5, [0.5, 0.56, 0.66])
    c.mul(above * (1 - step(-120, 260, c.y)) * 0.55, [0.42, 0.48, 0.58])
    # o céu fecha atrás do letreiro
    c.mul(above * np.clip(c.spot(330, 200, 430, 270) * 1.25, 0, 1) * (1 - step(640, 900, c.x)), [0.26, 0.30, 0.36])
    # um claro pálido onde devia estar a cabeça do Colosso
    lum = c.lum()
    sky = np.clip(step(0.16, 0.42, blur(lum, 3)), 0, 1) * above
    c.add(sky * c.spot(1258, 70, 250, 210), PALE, 0.26)
    c.add(sky * c.spot(1258, 58, 95, 80), PALE, 0.30)
    # raios largos saindo dali
    ang = np.arctan2(c.y - 60, c.x - 1258)
    rays = sum(np.exp(-((ang - t) / w) ** 2) for t, w in ((0.42, 0.07), (0.85, 0.05), (1.95, 0.06), (2.35, 0.08), (2.78, 0.07)))
    dist = np.hypot(c.x - 1258, c.y - 60)
    c.add(above * rays * np.exp(-dist / 420) * step(70, 190, dist) * (0.6 + 0.4 * fbm(3, 500, 500, 3)), PALE, 0.085)
    # embaixo: o mesmo lugar, vivo. O que é pedra no reflexo ganha ouro; a água, fundo de tinta
    lum = c.lum()
    stone = np.clip(step(0.012, 0.10, blur(lum, 1.2)), 0, 1) * below
    warm = stone * step(560, 700, c.x) * (1 - step(1410, 1500, c.x)) * step(SHORE + 4, 760, c.y)
    c.mul(warm, GOLD * np.array([2.35, 2.2, 1.75]))
    c.mul(below * (1 - stone), [0.52, 0.72, 0.98])
    life = np.zeros((H, W), np.float32)
    lamps = [(1246, 936, 0.62, 44), (936, 893, 0.42, 22), (989, 893, 0.42, 22), (934, 957, 0.24, 13), (990, 957, 0.24, 13),
             (751, 752, 0.62, 13), (848, 757, 0.62, 13), (925, 742, 0.5, 11), (1448, 778, 0.35, 9), (680, 806, 0.32, 8), (1040, 790, 0.4, 9),
             (580, 690, 0.25, 7), (190, 636, 0.22, 6), (108, 640, 0.22, 6), (490, 640, 0.18, 5), (34, 645, 0.18, 5)]
    for x, y, p, r in lamps:
        glow = c.spot(x, y, r * 2.6, r * 3.0) * 0.16
        c.light(below * (c.spot(x, y, r * 2.2, r * 2.6) * 0.5 + c.spot(x, y, r, r) * 0.7), GOLD, p)
        if r < 12 or r == 13 and y < 800:  # lanternas pequenas penduradas nos arcos: um ponto de fogo
            glow += c.spot(x, y, 2.2, 3.4) * 1.9
        c.add(glow * below, GOLD, p)
        life = np.maximum(life, np.clip(c.spot(x, y, r * 2.4, r * 2.8) * 0.9, 0, 1))
    c.add(below * c.spot(1246, 930, 330, 190) * (0.3 + stone), GOLD, 0.075)
    c.add(below * c.spot(965, 860, 200, 190) * (0.3 + stone), GOLD, 0.05)
    # a chama do Vagante: única cor fria viva; bate na água, nas pedras do cais e na capa
    f = c.spot(1621, 965, 26, 46)
    c.add(f, TEAL, 0.30)
    c.add(c.spot(1621, 985, 190, 80) * (1 - pier), TEAL, 0.045)
    c.mul(pier * np.clip(c.spot(1640, 900, 230, 170), 0, 1), [0.85, 1.5, 1.5])
    c.add(pier * c.spot(1640, 880, 200, 130) * step(0.01, 0.12, lum), TEAL, 0.022)
    # cais e Vagante: silhueta mais funda, com um fio de luz do céu
    c.mul(pier * step(1, 0, c.spot(1640, 900, 230, 170)) * 0.7, [0.62, 0.66, 0.76])
    hero = c.poly(HERO, 1.0)
    c.mul(hero, [0.62, 0.68, 0.78])
    # névoa na linha da água: a costura entre os dois mundos
    band = np.exp(-((c.y - SHORE + 4) / 26) ** 2) * (1 - pier)
    c.add(band * (0.25 + 0.75 * fbm(8, 900, 130, 4)), [0.72, 0.84, 0.95], 0.13)
    v = np.clip(np.hypot((c.x - 1180) / 1300, (c.y - 560) / 820), 0, 1.4)
    c.mul(step(0.55, 1.25, v), [0.30, 0.34, 0.42])
    img = finish(c, 0.11, 11)
    depth = np.clip(0.16 + 0.10 * step(300, 560, c.y) + 0.12 * c.poly([(1080, 90), (1400, 90), (1420, 575), (1080, 575)], 40)
                    + below * step(SHORE, 1125, c.y) * 0.22, 0, 1)
    depth = depth * (1 - blur(pier, 8)) + blur(pier, 8) * 0.86
    life = np.maximum(life * below, 0)
    pic = save("agua", img, depth, np.maximum(life, np.clip(c.spot(1621, 962, 24, 48) * 1.2, 0, 1)), below)
    poster(pic, "agua", "logo_empilhado", (0.178, 0.205), 0.292)


# ---------------------------------------------------------------- CP2: o cálice

CUP = [(585, 84), (601, 130), (622, 200), (646, 256), (632, 300), (646, 350), (690, 408), (704, 424), (760, 440), (803, 462), (812, 495), (806, 540), (800, 572),
       (770, 626), (906, 626), (876, 572), (870, 540), (864, 495), (880, 455), (920, 440), (972, 424), (990, 400), (1035, 345), (1047, 300), (1030, 256),
       (1060, 200), (1078, 130), (1092, 84)]


def calice():
    c = Cover("CP2_capa_calice.png")
    lum = blur(c.lum(), 1.2)
    sky_seed = lum > 0.085
    lab, _ = nd.label(sky_seed)
    air = nd.binary_fill_holes(lab == lab[int(300 * c.k), int(838 * c.k)]).astype(np.float32)
    lower = np.clip(c.poly([(545, 640), (1130, 640), (1130, 880), (1040, 941), (640, 941), (560, 820)], 4), 0, 1) * step(0.055, 0.11, lum)
    air = np.clip(blur(np.maximum(air * (c.x > 430) * (c.x < 1250), 0), 1.6), 0, 1)
    air *= 1 - c.poly([(780, 545), (870, 545), (870, 622), (780, 622)], 1) * (lum < 0.08)
    cup = c.poly(CUP, 5) * air
    rock = 1 - np.clip(air + lower, 0, 1)
    # o corte reto do gerador some; a borda da taça é uma elipse, como a boca de um copo visto de frente
    ex, ey, rx, ry = 838.0, 84.0, 254.0, 21.0
    q = np.sqrt(((c.x - ex) / rx) ** 2 + ((c.y - ey) / ry) ** 2) + (fbm(41, 130, 60, 4) - 0.5) * 0.06  # traço de pincel, não de régua
    mouth = (1 - step(0.93, 1.05, q)) * air  # o que se vê por dentro da boca: luz mais funda que a da frente
    cup = np.maximum(cup * (1 - mouth), mouth * 0.45)
    top = air * (1 - step(60, 118, c.y))
    soft = blur(c.a, 26)
    band = np.exp(-((c.y - 84) / 26) ** 2) * air
    c.a += (soft - c.a) * band[..., None]
    # fora da taça: céu frio e baixo
    out = air * (1 - cup)
    c.desat(out, 0.65)
    c.mul(out, COLD * 0.50)
    c.mul(top * (1 - cup) * 0.5, [0.5, 0.55, 0.66])
    c.desat(lower, 0.6)
    c.mul(lower, COLD * 0.55)
    # dentro: luz líquida, mais quente no fundo, com o lume no centro
    c.mul(cup, [0.86, 0.68, 0.45])
    lum0 = c.lum()
    paint = np.clip(lum0 / blur(lum0, 55), 0.5, 1.8) ** 1.25  # as nuvens pintadas voltam a aparecer dentro da luz
    c.mul(cup, np.repeat(np.clip(paint, 0.45, 1.7)[..., None], 3, 2))
    c.light(cup * c.spot(838, 225, 180, 125), PALE, 0.13)
    c.light(cup * c.spot(838, 230, 85, 66), PALE, 0.30)
    c.light(cup * c.spot(838, 420, 110, 130), GOLD, 0.07)
    wander = 838 + (fbm(31, 900, 160, 3) - 0.5) * 16
    thread = np.exp(-((c.x - wander) / (7 + 6 * fbm(33, 400, 120, 3))) ** 2) * step(250, 470, c.y)  # o fio que desce até o Vagante
    c.light(cup * thread, PALE, 0.30)
    c.light(cup * c.spot(838, 606, 70, 30), PALE, 0.26)
    # a boca do cálice: um anel de luz fino, mais forte na frente
    ring = np.exp(-((q - 1) * ry / 2.2) ** 2) * air * (0.45 + 0.55 * step(0.35, 0.6, fbm(42, 90, 50, 4)))
    c.mul(mouth, [1.15, 0.86, 0.52])
    c.light(mouth * (0.25 + 0.75 * np.exp(-((c.x - ex) / 130) ** 2)) * step(64, 104, c.y), GOLD, 0.30)
    front = 0.35 + 0.65 * step(-6, 10, c.y - ey)
    c.add(ring * front * (0.6 + 0.4 * fbm(5, 160, 160, 3)), PALE, 0.42)
    # luz que transborda para o alto
    rise = np.exp(-((c.x - 838) / (200 + (84 - c.y) * 1.3).clip(60)) ** 2) * (1 - step(20, 90, c.y)) * air
    c.add(rise * (0.4 + 0.6 * fbm(9, 240, 700, 3)), GOLD, 0.16)
    # as faces: pedra fria e funda; ouro só na beira que olha para a luz
    c.desat(rock, 0.35)
    c.mul(rock, COLD * 0.74)
    near = np.clip(blur(cup, 34) * 2.2, 0, 1) * rock
    thin = np.clip(blur(cup, 5.5) * 2.4, 0, 1) * rock
    lum = c.lum()
    detail = 0.25 + step(0.004, 0.05, lum)
    c.mul(near, [3.4, 2.35, 1.25])
    c.mul(np.clip(blur(cup, 110) * 1.6, 0, 1) * rock, [1.55, 1.22, 0.92])
    c.add(thin * detail * (1 - step(400, 560, c.y)), GOLD, 0.24)
    # a ponte e o pé do cálice recebem o fio de luz
    c.add(rock * c.spot(838, 632, 150, 16) * detail, PALE, 0.22)
    c.add(rock * c.spot(838, 665, 46, 60) * detail, GOLD, 0.035)
    # o peito do Vagante
    teal = np.clip((c.a[..., 1] - c.a[..., 0]) * 9, 0, 1) * c.spot(840, 566, 14, 14)
    c.add(teal, TEAL, 0.75)
    c.add(c.spot(840, 567, 12, 14), TEAL, 0.05)
    # névoa funda e cantos
    mist = step(640, 941, c.y) * (0.2 + 0.8 * fbm(21, 700, 260, 5) ** 1.6)
    c.add(mist * (1 - np.exp(-((c.x - 838) / 150) ** 2) * 0.75), [0.60, 0.74, 0.90], 0.045)
    v = np.clip(np.hypot((c.x - 838) / 900, (c.y - 400) / 640), 0, 1.5)
    c.mul(step(0.55, 1.2, v), [0.24, 0.28, 0.36])
    c.mul(step(780, 941, c.y) * 0.6, [0.4, 0.44, 0.52])
    img = finish(c, 0.13, 12)
    face = 1 - blur(np.clip(air + lower, 0, 1), 9)
    side = np.clip(np.abs(c.x - 838) / 838, 0, 1)
    depth = np.clip(0.12 + face * (0.30 + 0.5 * side), 0, 1)
    life = np.clip(cup * (0.35 + c.spot(838, 215, 190, 140)) + c.spot(840, 566, 14, 16), 0, 1)
    pic = save("calice", img, depth, life, np.clip(air + lower, 0, 1))
    poster(pic, "calice", "logo", (0.5, 0.878), 0.50)


# ---------------------------------------------------------------- logotipo

FONT = SRC / "CormorantSC-Medium.ttf"
FONT_BOLD = SRC / "CormorantSC-Bold.ttf"  # na água o céu é claro: a letra precisa de corpo  # licença OFL (CormorantSC_OFL.txt)


def _word(text, size, track, font=FONT):
    """Máscara de uma palavra, com espaço entre as letras."""
    ft = ImageFont.truetype(str(font), size)
    w = int(sum(ft.getlength(ch) + track for ch in text) - track)
    m = Image.new("L", (w + size, size * 2), 0)
    d, x = ImageDraw.Draw(m), size // 4
    for ch in text:
        d.text((x, size // 3), ch, font=ft, fill=255)
        x += ft.getlength(ch) + track
    return m.crop(m.getbbox())


def _stone(mask, seed, crack, solid=0.0):
    """Letra gasta: beira comida, pedra clara que vai para o ouro, uma rachadura só, com um resto de eco dentro."""
    pad = 90
    m = np.pad(np.asarray(mask, np.float32) / 255, pad)
    h, w = m.shape
    rng = np.random.default_rng(seed)

    def noise(s):
        n = nd.gaussian_filter(rng.normal(size=(h, w)).astype(np.float32), s)
        return n / n.std()

    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    # a rachadura atravessa o letreiro inteiro; o lado de baixo escorregou um pouco
    (x0, y0), (x1, y1) = [(pad + p[0] * (w - 2 * pad), pad + p[1] * (h - 2 * pad)) for p in crack]
    ln = np.hypot(x1 - x0, y1 - y0)
    jag = np.interp(np.arange(w), np.arange(0, w + 46, 46), rng.normal(size=len(np.arange(0, w + 46, 46))) * 9)
    side = ((xx - x0) * (y1 - y0) - (yy - y0) * (x1 - x0)) / ln + jag[None, :]
    low = nd.shift(m, (5, 7), order=1)
    m = np.where(side > 0, m, low)
    gap = np.clip((np.abs(side) - 2.2) / 1.6, 0, 1)
    worn = np.clip((nd.gaussian_filter(m, 1.8) + noise(3) * 0.055 + noise(11) * 0.045 - 0.42) / 0.16, 0, 1)
    alpha = worn * gap
    t = np.clip((yy - pad) / (h - 2 * pad), 0, 1)[..., None]
    top, foot = np.array([0.96, 0.94, 0.88]), np.array([0.80, 0.70, 0.50])
    foot = foot + (np.array([0.96, 0.87, 0.68]) - foot) * solid  # solid: mais clara embaixo e com sombra mais fechada
    base = top * (1 - t) + foot * t
    base = base * (1 + noise(14) * 0.05 + noise(2) * 0.025)[..., None]
    glow = np.exp(-(side / 5) ** 2) * nd.gaussian_filter(m, 7) * np.exp(-(((xx - (x0 + x1) / 2) / (w * 0.16)) ** 2))
    base = base + (np.array([0.35, 0.95, 0.88]) - base) * np.clip(glow * 1.3, 0, 0.9)[..., None]
    halo = np.clip(nd.gaussian_filter(m, 26) * 0.62 + nd.gaussian_filter(m, 7) * 0.30, 0, 0.72) * (1 + 0.25 * solid)
    halo = np.maximum(halo, np.clip(nd.gaussian_filter(m, 3.5) * 1.5, 0, 0.9) * solid)
    a = alpha + (halo + glow * 0.5).clip(0, 1) * (1 - alpha)
    back = np.array([0.02, 0.025, 0.035]) + np.array([0.10, 0.62, 0.56]) * glow[..., None]
    col = (base * alpha[..., None] + back * (a - alpha)[..., None]) / np.maximum(a, 1e-4)[..., None]
    return Image.fromarray((np.clip(np.dstack([col, a]), 0, 1) * 255).astype(np.uint8))


def logo():
    OUT.mkdir(parents=True, exist_ok=True)
    one = _stone(_word("Ecos do Abismo", 250, 30), 4, ((0.30, -0.35), (0.80, 1.35)))
    one.resize((one.width * 5 // 8, one.height * 5 // 8), Image.LANCZOS).save(OUT / "logo.png", optimize=True)
    abismo = _word("ABISMO", 270, 24, FONT_BOLD)
    ecos = _word("ECOS", 270, 40, FONT_BOLD)
    do = _word("do", 200, 14, FONT_BOLD)
    m = Image.new("L", (abismo.width, ecos.height + abismo.height + 62), 0)
    m.paste(ecos, (0, 0))
    m.paste(abismo, (0, m.height - abismo.height))
    x = m.width - do.width
    m.paste(do, (x, ecos.height - do.height - 3))
    st = _stone(m, 7, ((0.95, -0.12), (0.18, 1.10)), 1.0)
    st.resize((st.width * 5 // 8, st.height * 5 // 8), Image.LANCZOS).save(OUT / "logo_empilhado.png", optimize=True)


def poster(pic, name, logo_name, at, width):
    lg = Image.open(OUT / f"{logo_name}.png")
    lw = round(W * width)
    lg = lg.resize((lw, round(lg.height * lw / lg.width)), Image.LANCZOS)
    out = pic.convert("RGBA")
    out.alpha_composite(lg, (round(W * at[0] - lg.width / 2), round(H * at[1] - lg.height / 2)))
    out.convert("RGB").save(SRC / f"poster_{name}.jpg", quality=95, subsampling=0)


if __name__ == "__main__":
    jobs = {"logo": logo, "agua": agua, "calice": calice}
    for job in sys.argv[1:] or ["logo", "agua", "calice"]:
        jobs[job]()
