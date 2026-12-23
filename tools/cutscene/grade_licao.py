"""Vídeos da visão das Cavernas, "a última lição": trata os do dev (C1 a C6) e faz dois planos por conta própria.
Uso (na raiz): python3 tools/cutscene/grade_licao.py [c1_licao c2_esqueceu c3_prateleira c4_lapidario c5_mao c6_riscos c7_fio c8_cresce]
As regras são as de grade_videos.py (12 poses por segundo, tempo refeito, uma luz só). Aqui, além disso:
- C1 para antes de a mão velha reaparecer do nada (5,8 s do original)
- C2: a lâmina se deforma ao ser erguida (2,6 a 3,1 s); isso passa numa piscada de escuro
- C5: a luz anda com os dedos; os riscos a mais ficam para trás, no escuro
- c7_fio é o fio de luz cortado; c8_cresce é a pintura do cristal, que se acende do meio para fora
Saída: assets/cutscenes/visao/video/*.ogv. Direção: tools/cutscene/direct_visao_cavernas.gd."""
import sys
from multiprocessing import Pool

import numpy as np
from PIL import Image
from scipy import ndimage
from scipy.spatial import cKDTree

import grade_veloz as V
from grade_veloz import orb, tealness
from grade_videos import H, W, X, Y, paint, pose, ramp, spot

BEAT = 1.1 # uma batida do cristal dela (os sons em _prateleira e _cresce seguem isto)
GREY = (0.80, 0.86, 0.92)


def beat(t: float, start: float) -> float:
    return float(np.exp(-((t - start) % BEAT) / 0.28)) if t >= start else 0.0


def c1_licao(clip, t):
    p = pose(clip, min(t * 0.95, 5.75), 2)
    cut = sum(np.exp(-(t - at) / 0.22) for at in (1.1, 3.9, 5.0) if t >= at) # cada corte acende o cristal
    out = paint(p, (0.92, 0.90, 0.86), 0.95, 1.55, 0.42) * (0.03 + 0.97 * spot(640, 340, 640, 460, 1.1))
    glow = tealness(p) * np.array([0.15, 1.0, 0.95]) * spot(640, 250, 330, 330, 0.7) * (0.75 + 0.5 * cut)
    chips = np.zeros((H, W, 1))
    for n, at in enumerate((1.1, 3.9, 5.0)):
        for i in range(4):
            age = t - at
            if 0 <= age < 0.5:
                x = (590 if n == 0 else 690) + (i - 1.5) * 46 * age * 2
                chips = chips + np.exp(-((X - x) ** 2 + (Y - 262 + 60 * age * (1 + i % 2) - 420 * age * age) ** 2) / 5)[..., None] * (1 - age * 2)
    return out + glow + chips * np.array([0.5, 0.95, 0.9])


def c2_esqueceu(clip, t):
    src = np.interp(t, [0, 3.0, 3.2, 3.21, 4.9, 6.25, 8.0], [0, 2.5, 2.58, 3.35, 4.68, 5.6, 6.6])
    p = pose(clip, src, 1 if src < 4.6 else 0)
    blink = 1 - ramp(t, 2.75, 3.15) * (1 - ramp(t, 3.3, 3.8))
    fall = ramp(t, 6.2, 8.0) # depois da queda a luz desiste
    light = spot(700, 420, 700 - 160 * fall, 430 - 80 * fall, 1.0) * (1 - 0.35 * fall)
    return paint(p, GREY, 0.88, 1.6, 0.30) * (0.02 + 0.98 * light) * blink


def c3_prateleira(clip, t):
    p = pose(clip, min(t * 0.9, 7.6), 1)
    alone = ramp(t, 4.6, 7.0)
    pulse = beat(t, 4.5)
    room = paint(p, GREY, 1.0, 1.35, 0.4) * (0.10 + 0.90 * spot(640, 380, 760, 520, 1.0)) * (1 - 0.72 * alone)
    own = tealness(p) * np.array([0.25, 1.0, 0.95]) * spot(655, 385, 330, 300, 1.0) * (0.55 + 0.5 * pulse * alone)
    core = paint(p, (0.9, 1.0, 1.0), 0.3, 1.3, 0.8) * spot(655, 385, 140, 190, 0.6)
    return room + own + core


def c4_lapidario(clip, t):
    p = pose(clip, min(t * 0.85, 7.6), 1)
    lost = ramp(t, 3.4, 5.0) * (1 - 0.6 * ramp(t, 7.0, 8.4)) # os dedos não acham ninguém: a luz recua
    light = spot(640, 380, 860 - 200 * lost, 560 - 110 * lost, 1.0)
    out = paint(p, (0.86, 0.90, 0.90), 1.25, 1.35, 0.45) * (0.04 + 0.96 * light) * (1 - 0.25 * lost)
    hand = np.clip((p[..., 0] - p[..., 2]) * 10, 0, 1)[..., None] * spot(880, 420, 260, 200, 0.7) * lost
    return out + tealness(p) * np.array([0.1, 0.7, 0.65]) * light * (0.6 - 0.3 * lost) + p * hand * 0.35


def c5_mao(clip, t):
    src = np.interp(t, [0, 0.35, 3.6, 4.6], [2.15, 2.45, 6.0, 6.4])
    p = pose(clip, src, 0)
    cx = np.interp(src, [2.2, 3.5, 4.5, 6.0], [760, 690, 600, 360]) # os dedos, no quadro de 1280
    near = spot(cx, 370, 470, 460, 1.0)
    out = paint(p, (0.72, 0.92, 0.95), 1.1, 1.45, 0.55) * (0.015 + near)
    out = out + tealness(p) * np.array([0.05, 0.75, 0.70]) * near
    return out * (1 - ramp(t, 3.9, 4.5))


def c6_riscos(clip, t):
    src = min(t * 0.85, 7.6)
    p = pose(clip, src, 1)
    k = ramp(src, 4.6, 5.6)
    if k < 1: # as faíscas que se soltavam do risco da esquerda: ele fica parado
        left = np.clip((455 - X) / 30, 0, 1)[..., None] * (1 - k)
        p = p * (1 - left) + pose(clip, 0.1, 1) * left
    lit = 1 - ramp(src, 4.8, 6.6)
    wall = paint(p, GREY, 1.1, 1.3, 0.35) * (0.10 + 0.90 * spot(640, 380, 720, 470, 1.0)) * (0.55 + 0.45 * lit)
    glow = tealness(p) * np.array([0.12, 1.0, 0.92]) * (0.7 + 0.12 * np.sin(t * 2.4))
    glove = np.clip((p[..., 0] - p[..., 2]) * 14, 0, 1)[..., None] * (X > 520)[..., None]
    return wall + glow + p * ndimage.gaussian_filter(glove[..., 0], 2)[..., None] * 1.5


CUT_AT = 1.45


def c7_fio(_clip, t):
    # um fio de luz esticado de um lado ao outro; treme, afina no meio; o corte; as pontas recuam e se apagam
    s = X / W
    base = 392 - 60 * s
    pull = ramp(t, 0.3, CUT_AT)
    if t < CUT_AT:
        y = base + np.sin(s * np.pi) * np.sin(t * 46) * (1.0 + 5.0 * pull)
        thin = 1 - 0.65 * pull * np.exp(-((s - 0.53) / 0.07) ** 2)
        d = np.abs(Y - y)
        line = np.exp(-(d / (1.8 * thin)) ** 2) * thin
        halo = np.exp(-d / 26) * 0.16 * thin
        power = ramp(t, 0.0, 0.5) * (0.8 + 0.3 * pull)
    else:
        age = t - CUT_AT
        gap = 1 - np.exp(-age * 5.5)
        left, right = 0.53 * (1 - gap), 0.53 + 0.47 * gap
        end = np.where(s < 0.53, left - s, s - right) # distância até a ponta solta
        curl = np.exp(-np.clip(end, 0, 1) / 0.10) * np.sin(end * 38 + age * 9) * 46 * gap + age * age * 60
        d = np.abs(Y - (base + curl))
        alive = np.clip(end / 0.004, 0, 1)
        line = np.exp(-(d / 1.7) ** 2) * alive
        halo = np.exp(-d / 22) * 0.12 * alive
        power = max(0.0, 1 - age / 0.75) ** 1.4
    out = (line[..., None] * np.array([0.8, 1.15, 1.1]) + halo[..., None] * np.array([0.2, 1.0, 0.92])) * power
    if CUT_AT <= t < CUT_AT + 0.1: # um só quadro de clarão, no ponto do corte
        out = out + orb(0.53 * W, 360, 16, 0.9)
    return out


CROP = (300, 0, 1166, 487) # da pintura em 1280x720: deixa de fora a figurinha do Vagante, embaixo
CORE = ((733 - CROP[0]) * W / (CROP[2] - CROP[0]), 312 * H / (CROP[3] - CROP[1]))


class Growth:
    """A pintura dividida em lascas: cada uma surge inteira, como cristal, e não como fumaça."""
    def __init__(self) -> None:
        rng = np.random.default_rng(11)
        im = Image.open("assets/cutscenes/visao/visao_cavernas_3_crescendo.jpg").convert("RGB").resize((W, H), Image.LANCZOS)
        self.art = np.asarray(im.crop(CROP).resize((W, H), Image.LANCZOS)).astype(np.float32) / 255
        seeds = rng.uniform((0, 0), (W, H), (1500, 2))
        ang = np.arctan2(Y - CORE[1], X - CORE[0])
        tree = cKDTree(seeds)
        near, cell = tree.query(np.stack([X + 5 * np.sin(ang * 9), Y], -1), k=2, workers=1)
        cell = cell[..., 0]
        d = np.hypot((seeds[:, 0] - CORE[0]) / 1.25, seeds[:, 1] - CORE[1])
        way = np.arctan2(seeds[:, 1] - CORE[1], seeds[:, 0] - CORE[0])
        spikes = 0.80 + 0.22 * np.sin(way * 7 + 1.0) + 0.12 * np.sin(way * 13) # pontas: avança mais em algumas direções
        self.dist = (d * spikes + rng.normal(0, 12, len(d)))[cell].clip(0)
        self.seam = np.clip(1 - (near[..., 1] - near[..., 0]) / 3.0, 0, 1)[..., None]


GROWTH: Growth | None = None


def c8_cresce(_clip, t):
    global GROWTH
    if GROWTH is None:
        GROWTH = Growth()
    g = GROWTH
    # avança aos trancos, uma batida de cada vez, e cada vez mais rápido
    steps = [0.55, 1.65, 2.55, 3.25, 3.8, 4.25, 4.6]
    front = 26 + sum((66 + 30 * i) * (1 - np.exp(-(t - at) / 0.16)) for i, at in enumerate(steps) if t >= at)
    hit = sum(np.exp(-(t - at) / 0.2) for at in steps if t >= at)
    grown = np.clip((front - g.dist) / 7, 0, 1)[..., None]
    edge = (np.exp(-np.clip(front - g.dist, 0, None) / 38)[..., None] * grown) # a lasca que acabou de nascer brilha
    glow = tealness(g.art)
    crystal = paint(g.art, (0.85, 1.0, 1.0), 0.75, 1.5, 0.65) + glow * np.array([0.05, 0.4, 0.37])
    room = paint(g.art, GREY, 0.8, 1.7, 0.2) * np.clip(1 - glow * 5, 0.05, 1) # o resto só recebe a luz dele
    reach = np.exp(-np.clip(g.dist - front, 0, None) / 130)[..., None]
    out = crystal * grown * (0.75 + 0.35 * hit) + room * (1 - grown) * reach * (0.5 + 0.7 * hit)
    out = out + edge * np.array([0.25, 0.85, 0.8]) * (glow * 1.2 + 0.07 + 0.35 * g.seam) * min(hit, 1.0)
    return out


V.SOURCES.update({"c7_fio": "", "c8_cresce": ""})
V.SHOTS.clear()
V.SHOTS.update({"c1_licao": (c1_licao, 6.0), "c2_esqueceu": (c2_esqueceu, 8.0), "c3_prateleira": (c3_prateleira, 9.2), "c4_lapidario": (c4_lapidario, 8.8),
                "c5_mao": (c5_mao, 4.6), "c6_riscos": (c6_riscos, 8.9), "c7_fio": (c7_fio, 2.4), "c8_cresce": (c8_cresce, 5.0)})

if __name__ == "__main__":
    with Pool(4) as pool:
        for line in pool.imap_unordered(V.make, sys.argv[1:] or list(V.SHOTS)):
            print(line)
