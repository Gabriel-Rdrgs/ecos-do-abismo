"""Trata os vídeos gerados por IA da abertura para que pareçam pintura animada à mão, e grava os .ogv do jogo.
Uso (na raiz): python3 tools/cutscene/grade_videos.py [v1_palma v2_rosto v3_estatua v4_vagante v5_ritual v6_queda]
Entrada: assets/source/cutscenes/video/*.mp4   Saída: assets/cutscenes/abertura/video/*.ogv

O que denuncia a IA e o que se faz:
- movimento liso demais     -> 12 poses por segundo (animação "em dois"), com o tempo refeito (acelera, segura, para)
- pedrinhas, faíscas, neve  -> mediana no tempo: o que passa voando some, o que se move devagar fica
- luz igual em tudo         -> cada plano é reiluminado: quase tudo preto, uma luz só, com hora para acender e apagar
- textura "digital"         -> mediana leve no espaço, cor quase toda retirada, sombras fechadas, luz que vaza de leve
- detalhes que mudam        -> a runa do Vagante fica travada num quadro só; o brilho dela é nosso
"""
import subprocess
import sys
from multiprocessing import Pool
from pathlib import Path

import numpy as np
from scipy import ndimage

SRC = Path("assets/source/cutscenes/video")
OUT = Path("assets/cutscenes/abertura/video")
W, H, FPS, SRC_FPS = 1280, 720, 12, 24
Y, X = np.mgrid[0:H, 0:W].astype(np.float32)


def load(name: str) -> np.ndarray:
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", str(SRC / f"{name}.mp4"), "-an", "-vf", f"scale={W}:{H}:flags=lanczos",
                          "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.uint8).reshape(-1, H, W, 3)


def spot(cx, cy, rx, ry, power=1.5):
    return (np.clip(1 - np.sqrt(((X - cx) / rx) ** 2 + ((Y - cy) / ry) ** 2), 0, 1) ** power)[..., None]


def ramp(t: float, a: float, b: float) -> float:
    k = min(max((t - a) / (b - a), 0.0), 1.0)
    return k * k * (3 - 2 * k)


def pose(clip: np.ndarray, sec: float, reach: int) -> np.ndarray:
    """A pose do vídeo em `sec`, sem o que passa voando (mediana de `reach` quadros para cada lado) e sem ruído fino."""
    i = min(max(round(sec * SRC_FPS), 0), len(clip) - 1)
    lo, hi = max(i - reach, 0), min(i + reach + 1, len(clip))
    med = np.median(clip[lo:hi:2] if reach > 3 else clip[lo:hi], axis=0).astype(np.uint8)
    return ndimage.median_filter(med, size=(3, 3, 1)).astype(np.float32) / 255


def paint(rgb: np.ndarray, tint: tuple, gain, contrast: float, sat: float) -> np.ndarray:
    lum = rgb @ np.array([0.3, 0.55, 0.15], np.float32)
    lum = lum[..., None]
    return (lum + (rgb - lum) * sat).clip(0, 1) ** contrast * np.array(tint, np.float32) * gain


def bloom(rgb: np.ndarray, amount: float) -> np.ndarray:
    small = np.clip(rgb[::4, ::4] - 0.35, 0, 1)
    soft = np.stack([ndimage.gaussian_filter(small[..., c], 9) for c in range(3)], -1)
    return rgb + np.repeat(np.repeat(soft, 4, 0), 4, 1)[:H, :W] * amount


COLD, TEAL = (0.55, 0.68, 0.92), (0.5, 1.05, 1.0)


def v1_palma(clip, t):
    # a mão espera a luz pousar (4,2 s) e só então se fecha em volta dela
    p = pose(clip, 3.9 * ramp(t, 4.3, 8.6), 6)
    k = np.clip(spot(1330, 0, 980, 800, 1.0) * 1.75, 0, 1)
    hide = 1 - k * k * (3 - 2 * k) # a esfera da pintura some sem deixar borda
    lit = ramp(t, 4.0, 5.4) * (1 + 0.07 * np.sin(t * 2.6))
    near = 0.35 * ramp(t, 1.0, 4.0) * spot(720, 300, 420, 330) # a luz chegando já toca a pele
    return (paint(p, COLD, 0.4, 1.35, 0.3) + paint(p, TEAL, 1.05, 1.5, 0.5) * (near + lit * (0.05 + spot(700, 340, 700, 520)))) * hide


def v2_rosto(clip, t):
    # ergue o olhar, a luz sobe; fecha os olhos, e ela vai embora
    p = pose(clip, 0.4 + t * 0.82, 4)
    hide = 1 - np.clip(spot(1240, 660, 560, 460) * 2.4, 0, 1) # o martelo e os pássaros de luz
    lit = ramp(t, 0.8, 2.6) * (1 - ramp(t, 5.6, 7.6)) * (1 + 0.06 * np.sin(t * 2.6))
    face = spot(930, 470, 560, 520, 1.3)
    return (paint(p, COLD, 0.34, 1.6, 0.2) * (0.1 + 0.9 * spot(860, 360, 720, 560))
            + paint(p, TEAL, 1.5, 1.7, 0.35) * lit * face) * hide


def v3_estatua(clip, t):
    # o trecho sem o risco de névoa, em meia velocidade; a estátua não se mexe, só o ar
    p = pose(clip, 5.2 + t * 0.4, 1)
    return paint(p, (0.7, 0.8, 0.98), 0.6, 1.7, 0.25) * (0.12 + 0.88 * spot(560, 330, 820, 620, 1.2))


RUNE = (725, 262, 62, 84)


def v4_vagante(clip, t):
    # quase silhueta; a runa bate, e ele ergue a cabeça
    p = pose(clip, 3.0 + t * 0.78, 4)
    mask = np.clip(spot(*RUNE, 1.0) * 2.2, 0, 1)
    p = p * (1 - mask) + v4_vagante.rune * mask
    beat = 0.35 + 0.65 * np.exp(-((t % 1.35) / 0.42)) * ramp(t, 0.6, 1.4) + 0.25 * ramp(t, 5.0, 7.0)
    teal = np.clip((p[..., 1:2] + p[..., 2:3]) / 2 - p[..., :1] - 0.16, 0, 1) * 3.2 * np.clip(spot(725, 262, 110, 130, 0.8) * 2, 0, 1)
    dark = 1 - np.clip(spot(1120, 640, 460, 330) * 2.6, 0, 1) # quem rasteja ao lado some na sombra
    air = 0.1 + 0.9 * spot(740, 190, 760, 470, 1.2)
    out = paint(p, (0.62, 0.76, 1.0), 0.95, 1.9, 0.2) * air * dark
    out += teal * np.array([0.25, 1.0, 0.92]) * beat
    return out + spot(725, 262, 300, 330, 2.2) * np.array([0.02, 0.12, 0.11]) * beat


def v5_ritual(clip, t):
    # só até 3,7 s: depois o gerador solta bolhas e fumaça. A batida de luz é nossa, junto com o som (1,1 em 1,1 s)
    p = pose(clip, 0.6 + t * 0.37, 1)
    beat = np.exp(-((t - 1.1) % 1.1) / 0.3) * ramp(t, 1.0, 1.2)
    glow = spot(672, 268, 640, 470, 1.4)
    out = paint(p, (0.5, 0.72, 0.88), 0.62, 2.0, 0.35) * (0.10 + 0.9 * spot(672, 330, 860, 640, 1.1))
    lum = p @ np.array([0.3, 0.55, 0.15], np.float32)
    hot = np.clip(lum - 0.5, 0, 1)[..., None] * np.array([0.6, 1.15, 1.08])
    return out + hot * (0.6 + 0.5 * beat) * (0.3 + 0.7 * glow) + paint(p, TEAL, 0.5, 1.7, 0.4) * glow * (0.25 + 0.6 * beat)


def v6_queda(clip, t):
    # o clarão morre e apaga tudo (esconde o salto do gerador em 2,0 s); no escuro sobram as mãos em brasa, que se partem
    if t < 2.0:
        p = pose(clip, t * 0.75, 1)
        burst = (1 - ramp(t, 0.5, 1.95)) ** 1.3
        near = np.clip(spot(672, 240, 60 + 1700 * burst, 60 + 1400 * burst, 2.2) * (1 + 3 * burst), 0, 1) # encolhe até um ponto, sem ficar cinza
        return paint(p, (1.0, 0.95, 0.86), 1.2, 1.35, 0.75) * near
    src = t + 0.35
    p = pose(clip, src, 1)
    ember = np.clip(p[..., 0] - 1.45 * p[..., 1] - 0.04, 0, 1)[..., None] * np.array([4.6, 1.9, 0.6], np.float32)
    wake = ramp(t, 2.2, 3.0)
    dusk = 1 - 0.75 * ramp(t, 5.4, 7.5) # o resto de luz no horizonte também morre
    sky = 1 - 0.62 * spot(672, 250, 560, 360, 0.6) # o miolo do céu mais baixo que a borda das figuras
    # os rostos viram capuz: enquanto trocam, a sombra os cobre
    big, small = ramp(src, 3.3, 3.6) * (1 - ramp(src, 4.3, 5.0)), ramp(src, 4.2, 4.5) * (1 - ramp(src, 5.3, 6.0))
    veil = np.ones((H, W, 1), np.float32)
    for cx, cy, r, k in ((140, 120, 105, big), (1112, 238, 95, big), (372, 338, 78, small), (930, 398, 70, small)):
        veil = veil * (1 - (0.86 if r > 90 else 0.7) * k * np.clip(spot(cx, cy, r, r * 1.25, 1.0) * 1.8, 0, 1))
    return paint(p, (0.98, 0.84, 0.76), 1.25, 1.35, 0.4) * wake * dusk * sky * veil + ember * ramp(t, 2.0, 2.4) * (1 - 0.5 * ramp(t, 5, 7))


SHOTS = {"v1_palma": (v1_palma, 9.0), "v2_rosto": (v2_rosto, 8.0), "v3_estatua": (v3_estatua, 6.7), "v4_vagante": (v4_vagante, 8.2), "v5_ritual": (v5_ritual, 8.2),
         "v6_queda": (v6_queda, 7.6)}


def render(name: str) -> str:
    make, dur = SHOTS[name]
    clip = load(name)
    if name == "v4_vagante":
        make.rune = pose(clip, 5.0, 4)
    OUT.mkdir(parents=True, exist_ok=True)
    dst = OUT / f"{name}.ogv"
    enc = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS),
                            "-i", "-", "-c:v", "libtheora", "-q:v", "9", "-g", "12", str(dst)], stdin=subprocess.PIPE)
    rng = np.random.default_rng(7)
    for i in range(round(dur * FPS)):
        rgb = bloom(make(clip, i / FPS), 0.5)
        rgb = rgb + rng.normal(0, 0.006, (H, W, 1)) # grão: sem ele o escuro vira faixas
        enc.stdin.write((np.clip(rgb, 0, 1) * 255).astype(np.uint8).tobytes())
    enc.stdin.close()
    enc.wait()
    return f"{dst} {dst.stat().st_size / 1e6:.1f} MB"


if __name__ == "__main__":
    names = sys.argv[1:] or list(SHOTS)
    with Pool(min(4, len(names))) as pool:
        for line in pool.imap_unordered(render, names):
            print(line, flush=True)
