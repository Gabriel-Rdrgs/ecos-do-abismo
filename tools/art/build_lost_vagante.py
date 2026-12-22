"""Arte PROVISÓRIA dos Vagantes perdidos (Três Batidas): a tira "vila" dos Últimos Ecos em tons de pano, sem o teal.
Troque pela arte definitiva (docs/05_ai_handoffs/prompts_arte_tres_batidas.md) quando ela chegar.
Saída: assets/sprites/world/vagante_perdido.png, 3 quadros (batendo, percebe, de pé).
Uso: python3 tools/art/build_lost_vagante.py
"""
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
sheet = Image.open(ROOT / "assets/sprites/world/ultimos_ecos/vila.png").convert("RGBA")
w = sheet.width // 4
out = Image.new("RGBA", (w * 3, sheet.height))
for i, frame in enumerate([0, 2, 3]):
    a = np.asarray(sheet.crop((frame * w, 0, (frame + 1) * w, sheet.height))).astype(np.float32)
    lum = a[..., :3].mean(axis=2) / 255.0
    ramp = [0.0, 0.25, 0.55, 0.8, 1.0]
    colors = np.array([(18, 17, 20), (58, 50, 47), (124, 108, 94), (186, 170, 148), (226, 214, 192)], np.float32)
    rgb = np.dstack([np.interp(lum, ramp, colors[:, c]) for c in range(3)])
    alpha = np.where(a[..., 3] < 120, a[..., 3] * 0.35, a[..., 3])  # tira o brilho em volta
    out.paste(Image.fromarray(np.dstack([rgb, alpha]).astype(np.uint8), "RGBA"), (i * w, 0))
out.save(ROOT / "assets/sprites/world/vagante_perdido.png")
print(out.size)
