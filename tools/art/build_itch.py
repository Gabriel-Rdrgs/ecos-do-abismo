"""Imagens da página do itch.io: capa (630x500) e faixa do topo (960x300).

Uso (na raiz do projeto): python3 tools/art/build_itch.py
Saída: docs/04_production/itch/capa.png e faixa.png
"""
import json

import numpy as np
from PIL import Image, ImageFilter

OUT = "docs/04_production/itch/"
ART = "assets/cutscenes/intro/intro_07_presente.png"
LOGO = "assets/ui/logo_ecos_do_abismo.png"
SHEET = "assets/sprites/player/ecovagante_sheet.png"


def vagante(height: int) -> Image.Image:
    """Primeiro quadro (parado) da folha do jogador, recortado."""
    meta = json.load(open(SHEET.replace(".png", ".json")))
    fw, fh = meta["cell_w"], meta["cell_h"]
    cell = Image.open(SHEET).convert("RGBA").crop((0, 0, fw, fh))
    cell = cell.crop(cell.getchannel("A").getbbox())
    return cell.resize((round(cell.width * height / cell.height), height), Image.LANCZOS)


def grade(img: Image.Image, dark_top: float, dark_bottom: float) -> Image.Image:
    """Escurece as bordas para o logotipo e o Vagante se destacarem."""
    a = np.asarray(img.convert("RGB")).astype(float)
    h, w = a.shape[:2]
    y = np.linspace(0, 1, h)[:, None]
    x = np.linspace(-1, 1, w)[None, :]
    k = 1 - dark_top * np.clip(1 - y / 0.42, 0, 1) - dark_bottom * np.clip((y - 0.7) / 0.3, 0, 1)
    k = k * (1 - 0.35 * np.abs(x) ** 2.5)
    a = a * np.clip(k, 0, 1)[..., None] * np.array([0.80, 0.88, 0.95])
    return Image.fromarray(a.clip(0, 255).astype("uint8")).convert("RGBA")


def with_glow(base: Image.Image, top: Image.Image, pos: tuple[int, int], color, blur: int) -> None:
    glow = Image.new("RGBA", base.size, (0, 0, 0, 0))
    glow.paste(Image.new("RGBA", top.size, color), pos, top.getchannel("A"))
    glow = glow.filter(ImageFilter.GaussianBlur(blur))
    base.alpha_composite(glow)
    base.alpha_composite(top, pos)


def logo(width: int) -> Image.Image:
    l = Image.open(LOGO).convert("RGBA")
    return l.resize((width, round(l.height * width / l.width)), Image.LANCZOS)


def capa() -> None:
    art = Image.open(ART)
    w = round(1512 * 630 / 500)
    img = grade(art.crop((90, 0, 90 + w, 1512)).resize((1260, 1000), Image.LANCZOS), 0.75, 0.55)
    with_glow(img, logo(1130), (65, 70), (0, 0, 0, 255), 14)
    v = vagante(230)
    with_glow(img, v, (880, 1000 - 60 - v.height), (60, 220, 205, 120), 26)
    img.convert("RGB").resize((630, 500), Image.LANCZOS).save(OUT + "capa.png")


def faixa() -> None:
    art = Image.open(ART)
    h = round(2688 * 300 / 960)
    img = grade(art.crop((0, 60, 2688, 60 + h)).resize((1920, 600), Image.LANCZOS), 0.2, 0.6)
    img.alpha_composite(Image.new("RGBA", img.size, (5, 8, 12, 95)))
    with_glow(img, logo(1100), (410, 225), (0, 0, 0, 255), 18)
    img.convert("RGB").resize((960, 300), Image.LANCZOS).save(OUT + "faixa.png")


if __name__ == "__main__":
    capa()
    faixa()
