"""Planos do teste da abertura sem texto: closes recortados das pinturas da intro e da visão, em versão escura e acesa.
Uso (na raiz): python3 tools/cutscene/build_abertura.py    Saída: assets/cutscenes/abertura/*.
A direção (tempo, som, movimento) está em tools/cutscene/direct_abertura.gd."""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

I = Path("assets/cutscenes/intro")
V = Path("assets/cutscenes/visao")
OUT = Path("assets/cutscenes/abertura")
W, H = 1280, 720


def crop(path: Path, cx: float, cy: float, width: float) -> np.ndarray:
    h = width * 9 / 16
    im = Image.open(path).convert("RGBA").crop((round(cx - width / 2), round(cy - h / 2), round(cx + width / 2), round(cy + h / 2)))
    return np.asarray(im.resize((W, H), Image.LANCZOS)).astype(float)


def spot(cx: float, cy: float, r: float, squash: float = 1.0) -> np.ndarray:
    """Mancha de luz macia (0..1), em pixels do plano."""
    y, x = np.mgrid[0:H, 0:W]
    d = np.sqrt((x - cx) ** 2 + ((y - cy) / squash) ** 2) / r
    return np.clip(1 - d, 0, 1)[..., None] ** 1.5


def grade(a: np.ndarray, tint: tuple, gain, contrast: float = 1.25, sat: float = 0.35) -> np.ndarray:
    rgb = a[..., :3] / 255
    lum = rgb.mean(axis=2, keepdims=True)
    rgb = (lum + (rgb - lum) * sat) ** contrast
    return np.clip(rgb * np.array(tint) * gain * 255, 0, 255)


def save(name: str, rgb: np.ndarray, alpha: np.ndarray | None = None) -> None:
    if alpha is None:
        Image.fromarray(rgb.astype(np.uint8)).save(OUT / f"{name}.jpg", quality=92)
    else:
        a = np.dstack([rgb, np.clip(alpha, 0, 1) * 255]).astype(np.uint8)
        Image.fromarray(a).save(OUT / f"{name}.png", optimize=True)


def silhouette(path: Path, rim: tuple) -> None:
    """Figura quase preta com um fio de luz na borda (contraluz)."""
    im = Image.open(path).convert("RGBA").resize((W, H), Image.LANCZOS)
    al = np.asarray(im)[..., 3].astype(float) / 255
    inner = np.asarray(Image.fromarray((al * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(5))).astype(float) / 255
    edge = np.clip(1.0 - inner, 0, 1) * 1.8 * al
    lum = np.asarray(im)[..., :3].mean(axis=2) / 255
    rgb = (np.array([7, 9, 13]) + np.array(rim) * (edge * 0.9 + lum * 0.05)[..., None])
    save(path.stem.replace("visao_v2_", "vulto_").replace("visao_v5_", "vulto_"), np.clip(rgb, 0, 255), al)


def video_stills() -> None:
    """Quadros de partida para o gerador de vídeo: os mesmos closes, em Full HD e mais claros (o gerador se perde no
    escuro; o jogo escurece depois)."""
    out = Path("assets/source/cutscenes/video")
    out.mkdir(parents=True, exist_ok=True)
    for name, src, cx, cy, width in (
        ("v1_palma", I / "intro_03_eco_perfeito.png", 850, 1010, 1000),
        ("v2_rosto", I / "intro_02_colossos.png", 900, 330, 760),
        ("v3_estatua", I / "intro_07_presente.png", 640, 440, 900),
        ("v4_vagante", I / "intro_08_vagantes.png", 620, 715, 1150),
    ):
        im = Image.open(src).convert("RGB")
        h = width * 9 / 16
        im = im.crop((round(cx - width / 2), round(cy - h / 2), round(cx + width / 2), round(cy + h / 2)))
        im.resize((1920, 1080), Image.LANCZOS).save(out / f"{name}.jpg", quality=95)


def main() -> None:
    video_stills()
    OUT.mkdir(parents=True, exist_ok=True)
    cold, teal = (0.55, 0.68, 0.92), (0.5, 1.05, 1.0)
    # 1. a palma: o coração da pintura some no escuro; a luz que pousa acende a mão
    a = crop(I / "intro_03_eco_perfeito.png", 850, 1010, 1000)
    hide = 1 - np.clip(spot(1255, 60, 720) * 3.2, 0, 1)
    save("palma_escura", grade(a, cold, 0.42) * hide)
    save("palma_acesa", grade(a, teal, 1.25, 1.1) * hide * (0.12 + 0.88 * spot(700, 330, 720)))
    # 2. o rosto do Colosso
    a = crop(I / "intro_02_colossos.png", 900, 330, 760)
    dark = 0.12 + 0.88 * spot(640, 400, 620)
    save("rosto_escuro", grade(a, cold, 0.4) * dark)
    save("rosto_aceso", grade(a, teal, 1.2, 1.15) * spot(660, 620, 760, 1.0))
    # 3. contraluz: os vultos diante do coração
    silhouette(V / "visao_v2_colossos.png", (60, 190, 185))
    silhouette(V / "visao_v5_colossos_caidos.png", (150, 96, 60))
    a = crop(V / "visao_v1_vale.png", 1344, 756, 2688)
    save("vale_noite", grade(a, cold, 0.3, 1.7, 0.2) * (0.25 + 0.75 * spot(640, 330, 760)))
    # 4. o coração de perto
    a = crop(V / "visao_v3_eco_perfeito.png", 1344, 780, 1150)
    al = a[..., 3:] / 255
    save("coracao", np.clip(a[..., :3] * 0.85, 0, 255) * al)
    # 5. o olho: a esfera rachada, com uma pupila em fenda; as pálpebras são duas folhas de sombra
    a = crop(I / "intro_03_eco_perfeito.png", 1335, 735, 900)
    ball = grade(a, (0.75, 1.0, 0.95), 1.05, 1.0, 0.9) * np.clip(spot(640, 360, 430) * 2.2, 0, 1)
    pupil = Image.new("L", (W, H))
    ImageDraw.Draw(pupil).ellipse((596, 150, 684, 570), fill=255)
    p = np.asarray(pupil.filter(ImageFilter.GaussianBlur(9))).astype(float)[..., None] / 255
    save("olho", ball * (1 - p))
    for name, top in (("palpebra_cima", True), ("palpebra_baixo", False)):
        y, x = np.mgrid[0:H, 0:W]
        curve = 360 + (1 if top else -1) * (((x - 640) / 640) ** 2) * 150
        al = np.clip(((curve - y) if top else (y - curve)) / 26 + 1.1, 0, 1)
        save(name, np.full((H, W, 3), (4, 6, 9), float), al)
    # 6. o grito
    a = crop(V / "visao_v4_ruptura.png", 1344, 756, 2688)
    save("ruptura", np.clip(a[..., :3], 0, 255))
    # 7. o que sobrou: a estátua
    a = crop(I / "intro_07_presente.png", 640, 440, 900)
    save("estatua", grade(a, (0.72, 0.8, 0.95), 0.62, 1.2, 0.3) * (0.2 + 0.8 * spot(600, 360, 820)))
    # 8. a brasa que sobe: o poço sem a brasa pintada (ela é animada)
    a = crop(I / "intro_09_voce.png", 1344, 756, 2688)
    x = np.linspace(0, 1, 190)[None, :, None]
    ys = slice(260, 610)
    a[ys, 545:735, :3] = a[ys, 535:545, :3].mean(axis=1, keepdims=True) * (1 - x) + a[ys, 735:745, :3].mean(axis=1, keepdims=True) * x
    save("poco", np.clip(a[..., :3] * 1.15, 0, 255) * (1 - 0.9 * np.clip(spot(640, 480, 560, 1.1) * 1.9, 0, 1)))


if __name__ == "__main__":
    main()
