"""Vídeos da visão das Cavernas, "a última lição": trata os do dev (C1 a C6) e faz dois planos por conta própria.
Uso (na raiz): python3 tools/cutscene/grade_licao.py [c1_licao c2_esqueceu c3_prateleira c4_lapidario c5_mao c6_riscos c7_fio c8_cresce]
As regras são as de grade_videos.py (12 poses por segundo, tempo refeito, uma luz só). Aqui, além disso:
- C1 para antes de a mão velha reaparecer do nada (5,8 s do original)
- C2 e C4: o movimento era de borracha. Ficaram só as poses boas, paradas, com pincel por cima, e a luz mostra e esconde.
  Em C2 tudo se apaga antes de a lâmina tocar a mesa; em C4 só os cortes acendem a cena
- C5: a luz anda com os dedos; os riscos a mais ficam para trás, no escuro
- c7_fio é o fio de luz cortado; c8_cresce é a pintura do cristal, que se acende do meio para fora
Saída: assets/cutscenes/visao/video/*.ogv. Direção: tools/cutscene/direct_visao_cavernas.gd."""
import subprocess
import sys
from multiprocessing import Pool

import numpy as np
from PIL import Image, ImageDraw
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


# --- desenhos parados: poucas poses escolhidas do vídeo, que a luz mostra e esconde (sem o movimento de borracha da IA)
_stills: dict = {}


def brush(a: np.ndarray, r: int = 4) -> np.ndarray:
    """Pincel (filtro de Kuwahara): cada ponto pega a média do canto mais liso em volta. Some o traço fino digital."""
    n = 2 * r + 1
    lum = a.mean(-1)
    mean = ndimage.uniform_filter(a, (r + 1, r + 1, 1))
    m1, m2 = ndimage.uniform_filter(lum, r + 1), ndimage.uniform_filter(lum * lum, r + 1)
    var = m2 - m1 * m1
    h = n // 4 + 1
    best, out = None, None
    for dy, dx in ((-h, -h), (-h, h), (h, -h), (h, h)):
        v = np.roll(var, (dy, dx), (0, 1))
        m = np.roll(mean, (dy, dx), (0, 1))
        if best is None:
            best, out = v, m
        else:
            pick = v < best
            best, out = np.where(pick, v, best), np.where(pick[..., None], m, out)
    return out


def still(name: str, sec: float, crop: tuple, figure: tuple = ()) -> tuple:
    """(desenho, recorte da figura) do instante `sec`; `crop` = x, y, largura no vídeo de 1920; `figure` = contorno nele."""
    key = (name, sec, crop)
    if key not in _stills:
        x, y, w = crop
        raw = subprocess.run(["ffmpeg", "-v", "error", "-ss", str(sec), "-i", str(V.SRC / f"{name}.mp4"), "-frames:v", "1", "-vf",
                              f"crop={w}:{w * 9 // 16}:{x}:{y},scale={W}:{H}:flags=lanczos", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"],
                             capture_output=True, check=True).stdout
        art = brush(np.frombuffer(raw, np.uint8).reshape(H, W, 3).astype(np.float32) / 255)
        mask = np.ones((H, W, 1), np.float32)
        if figure:
            im = Image.new("L", (W, H), 0)
            ImageDraw.Draw(im).polygon([((px - x) * W / w, (py - y) * W / w) for px, py in figure], fill=255)
            mask = ndimage.gaussian_filter(np.asarray(im).astype(np.float32) / 255, 16)[..., None]
        _stills[key] = (art, mask)
    return _stills[key]


def boil(a: np.ndarray, t: float, push: tuple = (0, 0, 1, 1, 0.0, 0.0)) -> np.ndarray:
    """O traço treme de leve a cada 3 quadros, como desenho refeito à mão. push = centro, raios e empurrão de um pedaço."""
    n = int(t * 12) // 3
    rng = np.random.default_rng(100 + n % 4)
    f = rng.uniform(0, 6.28, 4)
    dx = 0.9 * np.sin(Y / 61 + f[0]) + 0.6 * np.sin(X / 47 + f[1])
    dy = 0.9 * np.sin(X / 67 + f[2]) + 0.6 * np.sin(Y / 41 + f[3])
    cx, cy, rx, ry, px, py = push
    if px or py:
        k = np.exp(-(((X - cx) / rx) ** 2 + ((Y - cy) / ry) ** 2) ** 2)
        dx, dy = dx - px * k, dy - py * k
    at = [np.clip(Y + dy, 0, H - 1), np.clip(X + dx, 0, W - 1)]
    return np.stack([ndimage.map_coordinates(a[..., c], at, order=1) for c in range(3)], -1)


C2_CROP = (470, 200, 1200)
# (até quando, pose): a mão tateia, some no escuro, a lâmina já está erguida; os dedos se abrem e tudo se apaga
C2_POSES = [(0.9, 0.0), (1.15, 0.5), (1.4, 0.8), (1.65, 1.1), (1.9, 1.4), (2.3, 1.75), (3.1, 2.3), (4.95, 3.6), (5.12, 4.75), (5.28, 4.9), (9.0, 5.0)]
C2_DARK = 5.36 # antes de a lâmina chegar à mesa: o tinido vem no escuro


def c2_esqueceu(_clip, t):
    if t >= C2_DARK + 0.17:
        return np.zeros((H, W, 3), np.float32)
    sec = next(p for until, p in C2_POSES if t < until)
    a, _ = still("c2_esqueceu", sec, C2_CROP)
    raised = t > 3.1
    tremble = 1.6 * np.sin(t * 31) * ramp(t, 3.8, 5.0) if raised else 0.0 # a mão não aguenta o peso
    a = boil(a, t, (760, 380, 330, 330, tremble, -tremble * 0.6))
    lum = a.mean(-1, keepdims=True)
    steel = np.clip((a[..., 2:3] - a[..., 0:1]) * 7, 0, 1) * np.clip(lum * 1.6, 0, 1) # só o aço puxa para o azul
    at = (720, 330, 560, 470) if raised else (690, 470, 560, 330)
    light = spot(*at, 1.1)
    skin = paint(a, (0.78, 0.84, 0.95), 1.15, 2.4, 0.22) # contraste forte: a mesa cai no preto, fica a borda da mão
    glint = 1 + 0.5 * np.exp(-((t - 3.75) / 0.22) ** 2)
    out = skin * light + paint(a, (0.75, 0.95, 1.05), 0.75, 1.6, 0.4) * steel * spot(*at, 0.7) * glint
    level = ramp(t, 0.0, 0.9) * (1 - ramp(t, 2.55, 2.95) * (1 - ramp(t, 3.2, 3.9)))
    return out * level * (1 - ramp(t, C2_DARK - 0.09, C2_DARK + 0.16))


def c3_prateleira(clip, t):
    p = pose(clip, min(t * 0.9, 7.6), 1)
    alone = ramp(t, 4.6, 7.0)
    pulse = beat(t, 4.5)
    room = paint(p, GREY, 1.0, 1.35, 0.4) * (0.10 + 0.90 * spot(640, 380, 760, 520, 1.0)) * (1 - 0.72 * alone)
    own = tealness(p) * np.array([0.25, 1.0, 0.95]) * spot(655, 385, 330, 300, 1.0) * (0.55 + 0.5 * pulse * alone)
    core = paint(p, (0.9, 1.0, 1.0), 0.3, 1.3, 0.8) * spot(655, 385, 140, 190, 0.6)
    return room + own + core


# contorno do Lapidário no vídeo de 1920: fora dele (oficina, prateleiras, mesa) quase nada recebe luz
_BODY = [(520, 170), (555, 45), (700, 25), (845, 125), (885, 265), (840, 460)]
_FRONT = [(1085, 905), (840, 915), (520, 980), (0, 1080), (0, 430), (100, 105), (295, 105)]
FIG_WORK = tuple(_BODY + [(840, 520), (940, 495), (1050, 495), (1120, 580), (1120, 680), (1065, 770)] + _FRONT)
FIG_REACH = tuple(_BODY + [(820, 470), (1080, 560), (1200, 575), (1290, 520), (1470, 530), (1540, 580), (1520, 700), (1370, 700), (1215, 655), (1120, 735)] + _FRONT)
CUTS = (0.7, 2.1, 7.9) # os cortes: só eles acendem a cena (os sons em _lapidario seguem isto)
C4_CLOSE, C4_WIDE = (530, 400, 800), (430, 190, 1200)


def c4_lapidario(_clip, t):
    # de perto, dois cortes; no escuro entre eles, nada. Depois ele procura a mão dela, fecha os dedos no vazio, e volta ao corte
    hit = sum(np.exp(-(t - at) / 0.30) for at in CUTS if t >= at)
    jab = max([1.0 if 0 <= t - at < 0.17 else 0.0 for at in CUTS])
    if t < 3.6:
        crop, (a, fig) = C4_CLOSE, still("c4_lapidario", 0.1, C4_CLOSE, FIG_WORK)
        level = 0.13 * ramp(t, 0.0, 0.6) + hit
        level *= 1 - ramp(t, 3.0, 3.6)
    elif t < 7.5:
        sec = 2.4 if t < 5.2 else 2.95 if t < 5.4 else 3.2 if t < 5.6 else 3.75
        crop, (a, fig) = C4_WIDE, still("c4_lapidario", sec, C4_WIDE, FIG_REACH)
        level = 0.95 * ramp(t, 3.7, 4.6) * (1 - 0.45 * ramp(t, 5.4, 6.6)) * (1 - ramp(t, 6.7, 7.4))
    else:
        crop, (a, fig) = C4_WIDE, still("c4_lapidario", 0.1, C4_WIDE, FIG_WORK)
        level = hit * (1 - ramp(t, 8.5, 8.9))
    k = W / crop[2]
    stone, tool = ((965 - crop[0]) * k, (690 - crop[1]) * k), ((800 - crop[0]) * k, (610 - crop[1]) * k)
    a = boil(a, t, (*tool, 95 * k, 75 * k, 5.0 * k * jab, 3.5 * k * jab))
    d2 = ((X - stone[0]) ** 2 + (Y - stone[1]) ** 2)[..., None] / k ** 2
    wide = crop is C4_WIDE
    fall = 1 / (1 + d2 / (420.0 if wide else 250.0) ** 2) ** 1.5 # a luz é a da pedra e cai depressa
    if wide: # o rosto e a mão que procura recebem mais: são eles que contam
        fall = fall + 0.55 * spot((770 - crop[0]) * k, (350 - crop[1]) * k, 210, 230, 0.8) + 0.62 * spot((1400 - crop[0]) * k, (600 - crop[1]) * k, 300, 190, 0.9)
    crystal = tealness(a) * np.exp(-d2 / 150.0 ** 2)
    flesh = paint(a, (0.80, 0.95, 0.97), 2.1, 1.9, 0.25) * (0.03 + 0.97 * fig) * fall * (1 - np.clip(crystal * 5, 0, 0.9))
    out = flesh * level + paint(a, (0.75, 1.0, 1.0), 0.75, 1.5, 0.8) * np.clip(crystal * 4, 0, 1) * (0.20 * min(level * 8, 1) + (0.42 if wide else 0.62) * min(level, 1.1))
    for at in CUTS: # as lascas que saltam da ponta
        age = t - at
        if 0 <= age < 0.5:
            for i in range(6):
                vx, vy = (-260 + 95 * i, -300 + 60 * ((i * 7) % 5))
                x, y = (935 - crop[0]) * k + vx * age * k * 0.6, (650 - crop[1]) * k + (vy * age + 900 * age * age) * k * 0.6
                out = out + np.exp(-((X - x) ** 2 + (Y - y) ** 2) / 5)[..., None] * (1 - age * 2) * np.array([0.6, 1.0, 0.95])
    return out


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


V.SOURCES.update({"c2_esqueceu": "", "c4_lapidario": "", "c7_fio": "", "c8_cresce": ""})
V.SHOTS.clear()
V.SHOTS.update({"c1_licao": (c1_licao, 6.0), "c2_esqueceu": (c2_esqueceu, 7.4), "c3_prateleira": (c3_prateleira, 9.2), "c4_lapidario": (c4_lapidario, 9.0),
                "c5_mao": (c5_mao, 4.6), "c6_riscos": (c6_riscos, 8.9), "c7_fio": (c7_fio, 2.4), "c8_cresce": (c8_cresce, 5.0)})

if __name__ == "__main__":
    with Pool(4) as pool:
        for line in pool.imap_unordered(V.make, sys.argv[1:] or list(V.SHOTS)):
            print(line)
