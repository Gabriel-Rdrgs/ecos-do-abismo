"""Arte dos Últimos Ecos, das tiras do dev (E1-E4): 4 quadros (parado, respirando, percebe, de pé virando luz).

Entradas: assets/source/ultimos_ecos/ultimo_eco_<nome>_tira.jpg (fundo magenta).
Saídas: assets/sprites/world/ultimos_ecos/<nome>.png, 4 quadros lado a lado, 3x do jogo (Sprite2D com escala 0,333);
        o chão fica GROUND_PAD px acima da borda de baixo, igual em todos os quadros.
        assets/ui/icone_ultimo_eco.png (64x64): o quadro 2 da tira "ajoelhado", até o ícone próprio (E5) chegar.
Uso: python3 tools/art/build_last_echoes.py
"""
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "assets/source/ultimos_ecos"
OUT = ROOT / "assets/sprites/world/ultimos_ecos"
NAMES = ["ajoelhado", "ruinas", "vila", "cavernas"]
FRAMES = 4
FRAME = (168, 216)
GROUND_PAD = 6


def key_magenta(path: Path) -> Image.Image:
    """Tira o magenta (o quanto R e B passam do G). O tecido fino e o brilho ficam translúcidos, em teal."""
    rgb = np.asarray(Image.open(path).convert("RGB")).astype(np.float32)
    spill = np.minimum(rgb[..., 0], rgb[..., 2]) - rgb[..., 1]
    alpha = np.clip(1.0 - (spill - 8.0) / 200.0, 0.0, 1.0)
    a = np.maximum(alpha, 0.05)[..., None]
    clean = np.clip((rgb - np.array([255.0, 0.0, 255.0]) * (1.0 - a)) / a, 0, 255)
    clean[..., 0] = np.minimum(clean[..., 0], clean[..., 1] * 0.8)  # só teal: nada puxa para o rosa
    clean[..., 2] = np.minimum(clean[..., 2], clean[..., 1] + 14.0)
    alpha = np.clip((alpha - 0.12) / 0.88, 0.0, 1.0)
    return Image.fromarray(np.dstack([np.clip(clean, 0, 255), alpha * 255.0]).astype(np.uint8), "RGBA")


def ground(frame: Image.Image) -> int:
    """Última linha com corpo de verdade (ignora as fagulhas soltas)."""
    rows = (np.asarray(frame)[..., 3] > 110).sum(axis=1)
    return int(np.nonzero(rows > 12)[0][-1]) + 1


def build(name: str) -> list[Image.Image]:
    im = key_magenta(SRC / f"ultimo_eco_{name}_tira.jpg")
    w = im.width / FRAMES
    k = FRAME[0] / w
    sheet = Image.new("RGBA", (FRAME[0] * FRAMES, FRAME[1]))
    frames = []
    for i in range(FRAMES):
        cell = im.crop((round(i * w), 0, round((i + 1) * w), im.height))
        # premultiplicado (RGBa), para a cor do fundo não vazar na redução
        small = cell.convert("RGBa").resize((FRAME[0], round(im.height * k)), Image.LANCZOS).convert("RGBA")
        top = FRAME[1] - GROUND_PAD - round(ground(cell) * k)
        out = Image.new("RGBA", FRAME)
        out.paste(small, (0, top))
        sheet.paste(out, (i * FRAME[0], 0))
        frames.append(cell)
        print(name, i, "chão", ground(cell), "topo", top)
    sheet.save(OUT / f"{name}.png")
    return frames


def build_icon(cell: Image.Image) -> None:
    solid = cell.getchannel("A").point(lambda v: 255 if v > 128 else 0)
    x0, y0, x1, y1 = solid.getbbox()
    side = max(x1 - x0, y1 - y0) + 24
    cx, cy = (x0 + x1) // 2, (y0 + y1) // 2
    box = (cx - side // 2, cy - side // 2, cx - side // 2 + side, cy - side // 2 + side)
    icon = cell.crop(box).convert("RGBa").resize((64, 64), Image.LANCZOS).convert("RGBA")
    icon.save(ROOT / "assets/ui/icone_ultimo_eco.png")


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    built = {name: build(name) for name in NAMES}
    build_icon(built["ajoelhado"][1])
