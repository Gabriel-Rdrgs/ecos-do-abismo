"""Vídeos da visão das Ruínas, "a corrida do Veloz": trata os do dev (R1 a R4) e faz dois planos por conta própria.
Uso (na raiz): python3 tools/cutscene/grade_veloz.py [r1_costas r2_pes r3_punho r4_palma r5_abre r6_vale]
As regras são as de grade_videos.py (12 poses por segundo, tempo refeito, uma luz só). Aqui, além disso:
- raios de desenho animado (R1, R3): apagados ou pulados no escuro; a luz entre os dedos é nossa
- R2 é cortado bem baixo, só os pés, e acelera até o fim
- r5_abre é a palma da abertura de trás para a frente: lá a mão guarda, aqui ela dá
- r6_vale é o vale da visão antiga desabando em pedaços atrás de um ponto de luz
Saída: assets/cutscenes/visao/video/*.ogv. Direção: tools/cutscene/direct_visao_ruinas.gd."""
import subprocess
import sys
from multiprocessing import Pool
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage
from scipy.spatial import cKDTree

from grade_videos import COLD, FPS, H, SRC, TEAL, W, X, Y, bloom, paint, pose, ramp, spot

OUT = Path("assets/cutscenes/visao/video")
CROPS = {"r2_pes": "crop=1300:731:380:349,"}
SOURCES = {"r5_abre": "v1_palma", "r6_vale": ""}
PALM = (720, 427) # onde o eco fica na palma


def load(name: str) -> np.ndarray:
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", str(SRC / f"{name}.mp4"), "-an", "-vf", f"{CROPS.get(name, '')}scale={W}:{H}:flags=lanczos",
                          "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.uint8).reshape(-1, H, W, 3)


def tealness(p: np.ndarray) -> np.ndarray:
    return np.clip(np.minimum(p[..., 1], p[..., 2]) - p[..., 0], 0, 1)[..., None]


def orb(cx: float, cy: float, r: float, k: float) -> np.ndarray:
    d2 = ((X - cx) ** 2 + (Y - cy) ** 2)[..., None]
    return (np.exp(-d2 / r ** 2) * np.array([0.75, 1.1, 1.05]) + np.exp(-d2 / (r * 3.4) ** 2) * np.array([0.03, 0.22, 0.21])) * k


def r1_costas(clip, t):
    src = min(t * 0.95, 6.35) # depois disso ele desliza sem andar
    p = pose(clip, src, 1 if src < 4.7 else 0) # virando, a mediana deixaria fantasma
    if 2.3 < src < 4.0: # os raios que saem da mão: volta o que havia ali antes deles
        clean = pose(clip, 2.3, 1)
        extra = np.clip((tealness(p) - tealness(clean)) * 9 - 0.25, 0, 1)
        extra = np.asarray(ndimage.gaussian_filter(ndimage.grey_dilation(extra[..., 0], size=(9, 9)), 2))[..., None]
        p = p * (1 - extra) + clean * extra
    flare = 1 + 0.10 * np.sin(t * 5.0) + 0.05 * np.sin(t * 13.0)
    light = spot(834, 142, 980, 760, 1.3)
    out = paint(p, (0.95, 0.88, 0.82), 1.25, 1.75, 0.45) * (0.05 + 0.95 * light) * flare
    return out + tealness(p) * spot(700, 470, 260, 260, 0.8) * np.array([0.2, 1.0, 0.95]) * (1 - ramp(src, 3.3, 4.0)) * 2.4


def r2_pes(clip, t):
    src = 1.5 + t + 0.055 * t * t # cada passo um pouco mais rápido
    p = pose(clip, src, 0)
    near = spot(560 + 40 * t, 520, 900, 560, 1.1)
    out = paint(p, (0.62, 0.70, 0.86), 1.55, 1.5, 0.25) * (0.05 + near)
    fire = np.clip(p[..., 0] - 1.35 * p[..., 1] - 0.03, 0, 1)[..., None] * np.array([3.0, 1.1, 0.35], np.float32)
    dark = np.clip(1.25 - spot(-60, 420, 300 + 95 * t, 900, 0.8) * 1.6, 0, 1) # o escuro vem chegando por trás
    return out * dark + fire * 0.7


def r3_punho(clip, t):
    # o punho se fecha e a luz some; pula os raios no escuro de uma batida e volta com a pedra rachada
    k = ramp(t, 2.75, 3.15)
    p = pose(clip, min(t * 0.9, 2.45), 2) * (1 - k) + (pose(clip, 6.95 + min((t - 2.75) * 0.24, 1.0), 2) * k if k > 0 else 0)
    beat = np.exp(-((t - 3.3) % 0.9) / 0.25) if t > 3.3 else 0.0
    held = 1 - ramp(t, 1.4, 2.5)
    dip = 1 - 0.75 * ramp(t, 2.4, 2.75) * (1 - ramp(t, 3.1, 3.7))
    warm = paint(p, (1.0, 0.72, 0.52), 0.85, 1.7, 0.4) * (0.05 + spot(950, 260, 760, 620, 1.2)) # do grito, atrás dele
    flat = np.clip(((p[..., 0] - p[..., 2]) / (p[..., 0] + 0.05) - 0.36) / 0.08, 0, 1) * (X > 740)
    sky = 1 - 0.88 * ndimage.gaussian_filter(ndimage.grey_closing(flat, size=(7, 7)), 2.5)[..., None] # o fundo laranja liso
    leak = tealness(p) * spot(640, 420, 620, 460, 0.8) * np.array([0.15, 1.0, 0.95])
    return warm * sky * dip + leak * (0.9 * held + k * (0.9 + 1.5 * beat)) + orb(545, 372, 30, 0.8 * held * (1 - ramp(t, 1.7, 2.5)))


def r4_palma(clip, t):
    p = pose(clip, 0.2 + t * 0.88, 1)
    hand = spot(700, 420, 700, 430, 0.9)
    corner = 1 - 0.9 * spot(1230, 60, 520, 380, 0.5) # a sombra redonda do canto
    out = paint(p, (0.70, 0.80, 0.86), 0.85, 1.5, 0.3) * (0.08 + hand)
    glow = tealness(p) * np.array([0.16, 0.82, 0.70]) * 0.6 * (0.25 + hand)
    # a luva: só ela é marrom no quadro; ganha a cor de volta para não virar um borrão preto
    brown = np.clip((p[..., 0] - p[..., 2]) * 22 - 0.3, 0, 1) * (X > 640) * (Y > 250)
    brown = ndimage.gaussian_filter(ndimage.grey_closing(brown, size=(15, 15)), 3)[..., None]
    arm = brown * ramp(t, 1.7, 2.2) * (1 - ramp(t, 6.2, 6.6))
    return (out + glow) * corner * (1 - arm) + paint(p, (1.0, 0.92, 0.88), 1.25, 1.15, 0.7) * arm


def r5_abre(clip, t):
    # a palma da abertura ao contrário: os dedos se abrem e mostram a luz; depois a cor some e ela é só pedra
    opened = ramp(t, 0.9, 3.4)
    p = pose(clip, 3.9 * (1 - opened), 6)
    k = np.clip(spot(1330, 0, 980, 800, 1.0) * 1.75, 0, 1)
    hide = 1 - k * k * (3 - 2 * k)
    stone = ramp(t, 3.6, 5.6)
    lit = 0.35 + 0.65 * opened
    out = paint(p, (0.95 - 0.35 * stone, 0.78 - 0.08 * stone, 0.66 + 0.2 * stone), 0.75 - 0.35 * stone, 1.5, 0.45 * (1 - stone)) * (0.05 + spot(700, 400, 760, 480))
    out = out + paint(p, TEAL, 0.95, 1.5, 0.4) * spot(*PALM, 560, 420) * lit * (1 + 0.08 * np.sin(t * 3))
    return out * hide + orb(*PALM, 20, 0.95 * opened)


# ---- o vale que desaba
PATH = np.array([(760, 352), (905, 382), (912, 396), (862, 444), (930, 505), (878, 592), (610, 716), (470, 790)], float) # no quadro de 1280
PATH_AT = np.array([0.0, 1.1, 1.25, 1.75, 2.35, 3.0, 4.1, 4.6])
ARENA = (646, 318)


class Vale:
    def __init__(self) -> None:
        rng = np.random.default_rng(7)
        im = Image.open("assets/cutscenes/visao/visao_v1_vale.png").convert("RGB").resize((W, H), Image.LANCZOS)
        self.art = np.asarray(im).astype(np.float32) / 255
        pts = np.column_stack([rng.uniform(0, W, 900), 285 + (H - 285) * rng.uniform(0, 1, 900) ** 1.15])
        wob = [ndimage.gaussian_filter(rng.normal(size=(H, W)), 6) * 90 for _ in range(2)]
        self.cell = cKDTree(pts).query(np.stack([X + wob[0], Y + wob[1]], -1).reshape(-1, 2))[1].reshape(H, W)
        self.cell[Y < 285 + 12 * np.sin(X / 90)] = -1 # céu e montanhas não caem
        d = np.hypot(pts[:, 0] - ARENA[0], (pts[:, 1] - ARENA[1]) * 1.25)
        self.fall_at = 0.25 + (d / 620) ** 0.8 * 3.7 + rng.uniform(-0.12, 0.2, 900)
        fog = ndimage.gaussian_filter(rng.normal(size=(H, W)), (18, 60))
        self.fog = np.clip(0.5 + fog / fog.std() * 0.3, 0, 1).astype(np.float32)
        self.boxes = ndimage.find_objects(self.cell + 1, max_label=900)


VALE: Vale | None = None


def r6_vale(_clip, t):
    global VALE
    if VALE is None:
        VALE = Vale()
    v = VALE
    out = v.art.copy()
    out[v.cell >= 0] = 0
    order = np.argsort(-v.fall_at) # as que caíram há mais tempo, por baixo
    for c in order[::-1]:
        box = v.boxes[c]
        if box is None:
            continue
        age = t - v.fall_at[c]
        drop = 0 if age <= 0 else int(420 * age * age)
        fade = 1.0 if age <= 0 else max(0.0, 1 - age * 1.5)
        ys, xs = box
        y1 = min(ys.stop + drop, H)
        if fade <= 0 or ys.start + drop >= H:
            continue
        n = y1 - ys.start - drop
        m = v.cell[ys, xs][:n] == c
        out[ys.start + drop:y1, xs][m] = v.art[ys, xs][:n][m] * fade
    glare = 1 - ramp(t, 0.6, 3.6) # o grito se apaga lá atrás
    x, y = (np.interp(t, PATH_AT, PATH[:, i]) for i in (0, 1))
    near = np.interp(y, [340, 720], [0.35, 1.6])
    hole = ndimage.gaussian_filter(((v.cell >= 0) & (out.max(-1) <= 0)).astype(np.float32), 9)[..., None]
    out = out * (1 - 0.9 * ndimage.gaussian_filter(hole[..., 0], 5)[..., None] * (Y < 330)[..., None]) # o horizonte some junto
    # poeira: sobe do buraco e come a borda dele, até por cima do horizonte
    wide = ndimage.zoom(ndimage.gaussian_filter(np.roll(hole[::4, ::4, 0], -9, 0), (11, 14)), 4, order=1)[:H, :W]
    drift = v.fog[np.clip(Y * 0.8 + 70 * t, 0, H - 1).astype(int), X.astype(int)]
    wide = np.maximum(wide, ndimage.gaussian_filter(np.roll(hole[..., 0], -8, 0), 7) * 0.8 * (1 - ramp(t, 1.6, 2.6)))
    smoke = np.clip(wide * 2.6 * (0.45 + 0.75 * drift), 0, 0.96)[..., None]
    base = paint(out, COLD, 0.42, 1.7, 0.2) * (0.35 + 0.65 * spot(700, 380, 900, 560)) * (1 - 0.85 * ramp(t, 1.4, 4.0))
    base = base + paint(out, (1.0, 0.8, 0.58), 1.1, 1.4, 0.4) * spot(*ARENA, 560, 330) * glare
    base = base + spot(ARENA[0], ARENA[1] - 60, 260, 150, 1.6) * np.array([1.0, 0.86, 0.66]) * glare * 0.55
    heat = spot(ARENA[0], ARENA[1], 520, 260, 1.2) * glare
    base = base * (1 - smoke) + smoke * ((0.3 + 0.7 * drift)[..., None] * (np.array([0.62, 0.46, 0.33]) * heat * 0.6 + np.array([0.020, 0.024, 0.032])))
    base = base + paint(out, TEAL, 1.1, 1.2, 0.3) * spot(x, y, 130 * near, 80 * near, 1.2)
    for back in range(7): # rastro curto
        bx, by = (np.interp(t - back * 0.035, PATH_AT, PATH[:, i]) for i in (0, 1))
        base = base + orb(bx, by, 5.5 * near * (1 - back * 0.1), 0.55 * (1 - back / 7) if back else 1.0)
    return base * (1 - ramp(t, 4.35, 4.6))


SHOTS = {"r1_costas": (r1_costas, 7.0), "r2_pes": (r2_pes, 4.8), "r3_punho": (r3_punho, 7.2), "r4_palma": (r4_palma, 8.6),
         "r5_abre": (r5_abre, 6.6), "r6_vale": (r6_vale, 4.7)}


def make(name: str) -> str:
    shot, length = SHOTS[name]
    source = SOURCES.get(name, name)
    clip = load(source) if source else None
    out = OUT / f"{name}.ogv"
    pipe = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
                             "-c:v", "libtheora", "-q:v", "8", "-g", "12", str(out)], stdin=subprocess.PIPE)
    rng = np.random.default_rng(7)
    for i in range(round(length * FPS)):
        rgb = bloom(np.asarray(shot(clip, i / FPS), np.float32), 0.5)
        rgb = rgb + rng.normal(0, 0.006, (H, W, 1)) # grão: sem ele o escuro vira faixas
        pipe.stdin.write((np.clip(rgb, 0, 1) * 255).astype(np.uint8).tobytes())
    pipe.stdin.close()
    pipe.wait()
    return f"{out} {out.stat().st_size / 1e6:.1f} MB"


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    with Pool(4) as pool:
        for line in pool.imap_unordered(make, sys.argv[1:] or list(SHOTS)):
            print(line)
