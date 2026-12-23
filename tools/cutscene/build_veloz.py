"""Imagens de partida da visão das Ruínas, "a corrida do Veloz" (docs/01_game_design/proposta_visao_ruinas.md).
Uso (na raiz): python3 tools/cutscene/build_veloz.py    Saída: assets/source/cutscenes/video/r*.jpg
r_ref_colosso = referência para o gerador de imagens; r3, r4 e r4_fim = quadros de partida (e de fim) dos vídeos."""
import subprocess
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

from build_abertura import V, lit_figure

OUT = Path("assets/source/cutscenes/video")
W, H = 1920, 1080
Y, X = np.mgrid[0:H, 0:W].astype(float)


def glow(cx: float, cy: float, r: float, power: float = 2.0) -> np.ndarray:
    return np.exp(-((np.sqrt((X - cx) ** 2 + (Y - cy) ** 2) / r) ** power))[..., None]


def save(name: str, a: np.ndarray) -> None:
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(OUT / f"{name}.jpg", quality=95)


figs = Image.open(V / "visao_v2_colossos.png").convert("RGBA")

# referência: os Colossos inteiros, em fundo liso
ref = figs.crop((60, 130, 1300, 1512)) # os dois se sobrepõem na pintura: vão juntos
bg = Image.new("RGBA", (1400, 1420), (92, 96, 102, 255))
bg.alpha_composite(ref, (80, 38))
bg.convert("RGB").save(OUT / "r_ref_colosso.jpg", quality=95)

# r3: a mão com o eco contra o peito; atrás dele, a luz quente do grito
x0, y0, w = 235, 330, 590
part = figs.crop((x0, y0, x0 + w, y0 + round(w * 9 / 16))).resize((W, H), Image.LANCZOS)
back = np.array([26, 24, 26]) + np.array([255, 150, 80]) * glow(1750, 200, 700) * 0.55
im = Image.fromarray(np.clip(back, 0, 255).astype(np.uint8)).convert("RGBA")
im.alpha_composite(lit_figure(part, 2300, -200, (255, 170, 100), 0.5))
hand = (800, 560) # onde o eco está, na palma
a = np.asarray(im.convert("RGB")).astype(float)
lum = a.mean(axis=2, keepdims=True) / 255
a = a + np.array([90, 255, 240]) * (glow(*hand, 330) * (0.25 + lum) * 0.9 + glow(*hand, 48) * 0.9)
save("r3_punho", a)

# r4: a palma da abertura sem o coração, com um eco pequeno pousado; r4_fim: a mesma palma, vazia e apagada
raw = subprocess.run(["ffmpeg", "-v", "error", "-ss", "0.05", "-i", str(OUT / "v1_palma.mp4"), "-frames:v", "1", "-f", "rawvideo", "-pix_fmt", "rgb24",
                      "-s", f"{W}x{H}", "-"], capture_output=True, check=True).stdout
palm = np.frombuffer(raw, np.uint8).reshape(H, W, 3).astype(float)
d = np.sqrt((X - 1752) ** 2 + (Y - 144) ** 2)
hide = np.clip((470 - d) / 110, 0, 1)[..., None]
# o buraco do coração recebe o fundo em volta, borrado (sem contar os dedos nem o próprio coração)
ok = ((palm.mean(axis=2) < 60) & (d > 470)).astype(float)
soft = [ndimage.gaussian_filter(palm[..., c] * ok, 210) / (ndimage.gaussian_filter(ok, 210) + 1e-6) for c in range(3)]
palm = palm * (1 - hide) + np.stack(soft, -1) * hide
grey = palm.mean(axis=2, keepdims=True)
cold = (grey + (palm - grey) * 0.35) * np.array([0.50, 0.55, 0.60])
save("r4_palma_fim", cold)
spot = (1080, 640)
lum = cold.mean(axis=2, keepdims=True) / 255
save("r4_palma", cold + np.array([90, 255, 240]) * (glow(*spot, 420) * lum * 1.6 + glow(*spot, 34) * 1.0 + glow(*spot, 110) * 0.35))
