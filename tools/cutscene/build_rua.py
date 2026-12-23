"""Cenário em camadas da rua da Vila (intro, quadro 8), montado com as peças que o jogo já tem.
Uso (na raiz): python3 tools/cutscene/build_rua.py    Saída: assets/cutscenes/cenas/rua_*.png
As casas saem abertas numa faixa só (rua_casas) e cada fechada à parte (rua_casa_N_fechada), com a altura da tela, para
o CutscenePlayer trocá-las no tempo certo. Imprime a posição de cada uma (fração da tela), que vai para
RUA_HOUSES em direct_cutscenes.gd."""
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

V = Path("assets/sprites/world/vila")
OUT = Path("assets/cutscenes/cenas")
W, H = 1152, 648
STRIP, GROUND, SCALE = 2500, 505, 1.3
DUSK = np.array([0.5, 0.54, 0.68])


def dusk(im: Image.Image) -> Image.Image:
    """Anoitece a peça, menos a luz das janelas (laranja forte)."""
    a = np.asarray(im.convert("RGBA")).astype(float)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    warm = np.clip((r - b - 90) / 60, 0, 1) * np.clip((r - 120) / 60, 0, 1)
    warm = np.asarray(Image.fromarray((warm * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(3))) / 255.0
    k = DUSK * (1 - warm[..., None]) + np.array([1.2, 1.05, 0.9]) * warm[..., None]
    a[..., :3] = np.clip(a[..., :3] * k, 0, 255)
    return Image.fromarray(a.astype(np.uint8))


def art(name: str, scale: float = SCALE) -> Image.Image:
    im = Image.open(V / f"{name}.png").convert("RGBA")
    return dusk(im.resize((round(im.width * scale), round(im.height * scale)), Image.LANCZOS))


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    street = Image.new("RGBA", (STRIP, H))
    kinds = ["estreita", "larga", "estreita", "estreita", "larga", "estreita", "larga"]
    shut_from = 1  # a primeira já ficou para trás
    x, spots = 20, []
    for i, kind in enumerate(kinds):
        im = art(f"fachada_{kind}_aberta")
        street.alpha_composite(im, (x, GROUND - im.height + 6))
        if shut_from <= i < shut_from + 4:
            n = len(spots)
            shut = art(f"fachada_{kind}_fechada")
            tile = Image.new("RGBA", (shut.width, H))
            tile.alpha_composite(shut, (0, GROUND - shut.height + 6))
            tile.save(OUT / f"rua_casa_{n}_fechada.png", optimize=True)
            spots.append(round((x + shut.width / 2 - STRIP / 2) / W, 4))
        x += im.width + (26 if i % 2 else 70)
    for name, px in (("deco_barril", 345), ("lampiao_poste", 1000), ("deco_lenha", 1690), ("deco_carroca", 2150)):
        im = art(name, 1.1)
        street.alpha_composite(im, (px, GROUND - im.height + 6))
    # chão de pedra, escurecendo para baixo (é onde fica a legenda)
    stone = Image.open("assets/tilesets/vila/vila_parede_lisa.png").convert("RGBA")
    ground = Image.new("RGBA", (STRIP, H - GROUND))
    for gy in range(0, ground.height, stone.height):
        for gx in range(-(gy * 3 % 200), STRIP, stone.width):
            ground.paste(stone, (gx, gy))
    g = np.asarray(ground).astype(float)
    fall = np.clip(1.0 - np.arange(ground.height) / 95.0, 0.1, 1)[:, None, None]
    g[..., :3] *= DUSK * fall
    g[:5, :, :3] = np.clip(g[:5, :, :3] * 1.7, 0, 255)
    g[..., 3] = 255
    street.paste(Image.fromarray(g.astype(np.uint8)), (0, GROUND))
    street.save(OUT / "rua_casas.png", optimize=True)
    # céu e a vila ao longe
    sky = Image.open(V / "parallax/vila_ceu.png").convert("RGB").resize((1300, 860)).crop((0, 100, 1300, 800))
    s = np.asarray(sky).astype(float) * np.array([0.42, 0.47, 0.6])
    Image.fromarray(s.astype(np.uint8)).save(OUT / "rua_ceu.png", optimize=True)
    far = Image.new("RGBA", (1700, H))
    for name, k, y in (("vila_muito_longe", 0.62, -60), ("vila_meio", 0.5, 40)):
        im = Image.open(V / f"parallax/{name}.png").convert("RGBA")
        im = im.resize((1700, 1125)).crop((0, 0, 1700, 1125))
        a = np.asarray(im).astype(float)
        a[..., :3] *= DUSK * k * 1.5
        im = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))
        box = im.getchannel("A").getbbox()
        top = max(0, H - 60 - (box[3] - box[1])) if box else 0
        far.alpha_composite(im.crop((0, box[1], 1700, box[1] + H - top)), (0, top))
    far.save(OUT / "rua_longe.png", optimize=True)
    # um lampião apagado passando bem perto da câmera, fora de foco
    post = Image.open(V / "lampiao_poste.png").convert("RGBA").resize((370, 846), Image.LANCZOS)
    a = np.asarray(post).astype(float)
    a[..., :3] *= 0.12
    pad = Image.new("RGBA", (440, 880))
    pad.alpha_composite(Image.fromarray(a.astype(np.uint8)), (35, 34))
    pad.filter(ImageFilter.GaussianBlur(5)).save(OUT / "rua_frente.png", optimize=True)
    print("RUA_HOUSES =", spots)


if __name__ == "__main__":
    main()
