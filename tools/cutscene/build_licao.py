"""Imagens de partida da visão das Cavernas, "a última lição" (docs/01_game_design/proposta_visao_cavernas.md).
Uso (na raiz): python3 tools/cutscene/build_licao.py    Saída: assets/source/cutscenes/video/c*.jpg
c_ref_* = referências para o gerador de imagens; c3, c4, c5 e c6 = quadros de partida dos vídeos.
Tudo já sai escuro e com uma luz só: o vídeo herda o clima."""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

SRC = Path("assets/source/cavernas")
OUT = Path("assets/source/cutscenes/video")
W, H = 1920, 1080
Y, X = np.mgrid[0:H, 0:W].astype(float)
TEAL = np.array([90.0, 255.0, 240.0])


def glow(cx: float, cy: float, rx: float, ry: float | None = None, power: float = 2.0) -> np.ndarray:
    return np.exp(-(np.hypot((X - cx) / rx, (Y - cy) / (ry or rx)) ** power))[..., None]


def crop(name: str, x: int, y: int, w: int) -> np.ndarray:
    im = Image.open(SRC / name).convert("RGB").crop((x, y, x + w, y + round(w * 9 / 16)))
    return np.asarray(im.resize((W, H), Image.LANCZOS)).astype(float)


def cold(a: np.ndarray, sat: float, gain: float) -> np.ndarray:
    grey = a.mean(axis=2, keepdims=True)
    return (grey + (a - grey) * sat) * np.array([0.92, 1.0, 1.05]) * gain


def cut_magenta(name: str) -> Image.Image:
    a = np.asarray(Image.open(SRC / name).convert("RGB")).astype(float)
    key = np.clip((np.minimum(a[..., 0], a[..., 2]) - a[..., 1]) / 90, 0, 1)
    alpha = 1 - ndimage.grey_dilation(key, size=(3, 3))
    spill = np.clip(np.minimum(a[..., 0], a[..., 2]) - a[..., 1], 0, 255)
    a[..., 0] -= spill
    a[..., 2] -= spill
    im = Image.fromarray(np.dstack([a, np.clip(alpha, 0, 1) * 255]).clip(0, 255).astype(np.uint8), "RGBA")
    return im.crop(im.getchannel("A").point(lambda v: 255 if v > 40 else 0).getbbox())


def save(name: str, a: np.ndarray) -> None:
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(OUT / f"{name}.jpg", quality=95)


# referências para as imagens C1 e C2: as mãos e a bancada do Lapidário, e as lâminas em fundo liso
save("c_ref_bancada", crop("visao_cavernas_4_o_que_nao_para.jpg", 640, 470, 1150))
blades = cut_magenta("laminas_gemeas_no_tumulo.jpg")
blades = blades.resize((1300, round(blades.height * 1300 / blades.width)), Image.LANCZOS)
bg = Image.new("RGBA", (W, H), (92, 96, 102, 255))
bg.alpha_composite(blades, ((W - blades.width) // 2, (H - blades.height) // 2))
bg.convert("RGB").save(OUT / "c_ref_laminas.jpg", quality=95)

# c3: a prateleira. Os outros cristais dormem; só o que está na mão tem luz (e não tem rosto dentro)
a = crop("visao_cavernas_2_pedra.jpg", 330, 255, 1180)
k = W / 1180
cx, cy = (978 - 330) * k, (578 - 255) * k
dim = cold(a, 0.30, 0.42) * (0.35 + 0.65 * glow(cx, cy, 1000, 700))
lit = cold(a, 0.85, 0.95)
near = glow(cx, cy, 330, 270)
a = dim * (1 - near) + lit * near
face = glow(cx - 6, cy - 6, 92, 72, 4) * 0.9
a = a * (1 - face) + (np.array([150.0, 240.0, 230.0]) * (0.75 + 0.25 * glow(cx, cy, 60))) * face
save("c3_prateleira", a + TEAL * glow(cx, cy, 360) * a.mean(axis=2, keepdims=True) / 255 * 0.5)

# c4: o Lapidário sozinho, com espaço vazio e escuro à direita, onde a mão vai procurar a dela
a = crop("visao_cavernas_4_o_que_nao_para.jpg", 470, 190, 1400)
k = W / 1400
cx, cy = (1185 - 470) * k, (690 - 190) * k
light = glow(cx, cy, 620, 560)
out = cold(a, 0.35, 0.30) * (0.30 + 0.70 * glow(cx, cy, 1000, 800)) + cold(a, 0.8, 0.75) * light
right = np.clip((X - (1330 - 470) * k) / 260, 0, 1)[..., None] * np.clip(1 - (Y - (640 - 190) * k) / 160, 0, 1)[..., None]
save("c4_lapidario", out * (1 - 0.8 * right))

# c5: a mão do Cristal Vivo sobre a rocha, vinda do alto à direita: vai descer rasgando, na direção do emblema da Garra
rock = Image.open(SRC / "cavernas_rocha_parede.jpg").convert("RGB")
rw = min(rock.width, round(rock.height * 16 / 9))
rock = np.asarray(rock.crop((0, 0, rw, round(rw * 9 / 16))).resize((W, H), Image.LANCZOS)).astype(float)
hand = cut_magenta("cristal_vivo_mao_referencia.jpg")
hand = hand.resize((round(hand.width * 1250 / hand.height), 1250), Image.LANCZOS).rotate(-38, expand=True, resample=Image.BICUBIC)
pos = (800, -390)
layer = Image.new("RGBA", (W, H))
layer.paste(hand, pos)
h = np.asarray(layer).astype(float)
m = h[..., 3:] / 255
shadow = ndimage.gaussian_filter(np.roll(m[..., 0], (46, -30), (0, 1)), 26)[..., None]
spot = (960, 470)
wall = cold(rock, 0.25, 0.55) * (0.10 + 0.90 * glow(*spot, 800, 560)) * (1 - 0.75 * shadow)
hc = cold(h[..., :3], 0.8, 0.95) * (0.18 + 0.82 * glow(*spot, 760, 620))
save("c5_mao", wall * (1 - m) + hc * m + TEAL * glow(*spot, 420) * 0.05)

# c6: a mesma rocha, séculos depois, com os três riscos da Garra acesos
emblem = np.asarray(Image.open("assets/sprites/world/cavernas/habilidade_garra.png").convert("RGB").resize((1500, 1500), Image.LANCZOS)).astype(float)
teal = np.clip((np.minimum(emblem[..., 1], emblem[..., 2]) - emblem[..., 0] - 28) / 60, 0, 1)
teal[np.hypot(*(np.mgrid[0:1500, 0:1500] - 750)) > 560] = 0
labels, _ = ndimage.label(teal > 0.35)
sizes = ndimage.sum(np.ones_like(teal), labels, range(1, labels.max() + 1))
big = np.isin(labels, np.argsort(sizes)[-3:] + 1)
teal = np.maximum(teal, ndimage.gaussian_filter(ndimage.binary_fill_holes(ndimage.binary_closing(big, iterations=4)).astype(float), 1.5)) # o miolo branco
teal *= ndimage.gaussian_filter(ndimage.binary_dilation(big, iterations=10).astype(float), 3)
gash = np.zeros((H, W))
gash[:, 150:1650] = teal[210:210 + H]
soft = ndimage.gaussian_filter(gash, 60)[..., None]
edge = ndimage.gaussian_filter(gash, 7)[..., None]
wall = cold(rock, 0.25, 0.55) * (0.07 + 0.35 * glow(900, 540, 900, 600))
base = wall * (1 - 0.85 * edge) + cold(rock, 0.3, 0.9) * (TEAL / 255) * soft * 1.5
core = np.zeros((H, W, 3))
core[:, 150:1650] = emblem[210:210 + H]
save("c6_riscos", base * (1 - gash[..., None]) + core * gash[..., None])
