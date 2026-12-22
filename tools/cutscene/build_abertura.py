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
    ritual_stills(out)


def lit_figure(im: Image.Image, cx: float, cy: float, light: tuple, body: float) -> Image.Image:
    """Escurece a figura e acende a borda do lado de onde vem a luz (cx, cy no espaço da figura)."""
    a = np.asarray(im).astype(float)
    al = a[..., 3] / 255
    soft = np.asarray(Image.fromarray((al * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(22))).astype(float) / 255
    gy, gx = np.gradient(soft)
    y, x = np.mgrid[0:im.height, 0:im.width]
    dx, dy = cx - x, cy - y
    n = np.sqrt(dx * dx + dy * dy) + 1
    rim = np.clip(-(gx * dx + gy * dy) / n * 48, 0, 1)
    lum = a[..., :3].mean(axis=2, keepdims=True) / 255
    rgb = a[..., :3] * body + rim[..., None] * np.array(light) * (0.35 + lum) * 1.15
    return Image.fromarray(np.dstack([np.clip(rgb, 0, 255), a[..., 3]]).astype(np.uint8))


def ritual_stills(out: Path) -> None:
    """V5 e V6: os Colossos em volta do coração, em profundidade (um lado perto, o outro mais longe) e sem espelhar um lado no outro."""
    w, h, hx, hy = 1920, 1080, 1010, 400
    # as duas figuras se sobrepõem na pintura: vão sempre juntas. As de pé e as caídas têm a mesma pose de partida
    alive = Image.open(V / "visao_v2_colossos.png").convert("RGBA").crop((0, 0, 1344, 1512))
    ruined = Image.open(V / "visao_v5_colossos_caidos.png").convert("RGBA").crop((0, 0, 1344, 1512))
    box = alive.getbbox()
    vale = Image.open(V / "visao_v1_vale.png").convert("RGB").resize((w, h), Image.LANCZOS)
    y, x = np.mgrid[0:h, 0:w]
    far = np.sqrt((x - hx) ** 2 + ((y - hy) * 1.15) ** 2)
    for name, light, sky, burst in (("v5_ritual", (120, 255, 240), (0.40, 0.62, 0.70), False), ("v6_queda", (255, 225, 180), (0.62, 0.52, 0.42), True),
                                    ("v6_queda_fim", (255, 170, 110), (0.42, 0.38, 0.36), False)):
        end = name.endswith("_fim")
        pair = ruined if end else alive
        a = np.asarray(vale).astype(float) * np.array(sky) * (0.35 + 0.9 * np.exp(-(far / 620) ** 2))[..., None]
        a += np.array(light) * (np.exp(-(far / (250 if burst else 210)) ** 2) * (0.8 if burst else 0.3 if end else 0.75))[..., None]
        bg = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).convert("RGBA")
        if end: # só uma brasa onde estava o coração
            pass
        elif burst:
            crack = Image.open(V / "visao_v4_ruptura.png").convert("RGB").resize((2700, 1519), Image.LANCZOS)
            crack = np.asarray(crack.crop((1350 - hx, 759 - hy, 1350 - hx + w, 759 - hy + h))).astype(float)
            bg = Image.fromarray(np.clip(np.asarray(bg)[..., :3] + crack * 0.7, 0, 255).astype(np.uint8)).convert("RGBA")
        else:
            heart = Image.open(V / "visao_v3_eco_perfeito.png").convert("RGBA").crop((640, 130, 2050, 1330)).resize((430, 366), Image.LANCZOS)
            bg.alpha_composite(heart, (hx - 215, hy - 183))
        # (figura, espelhada, altura em px, meio, topo, quanto do corpo se vê)
        for fig, flip, tall_px, mid, top, body in ((pair, True, 870, 1590, 285, 0.34), (pair, False, 1090, 330, 95, 0.22)):
            k = tall_px / (box[3] - box[1])
            f = fig.transpose(Image.FLIP_LEFT_RIGHT) if flip else fig
            x0 = f.width - box[2] if flip else box[0]
            f = f.resize((round(f.width * k), round(f.height * k)), Image.LANCZOS)
            left = round(mid - (box[2] - box[0]) * k / 2 - x0 * k)
            top = round(top - box[1] * k)
            bg.alpha_composite(lit_figure(f, hx - left, hy - top, light, body), (max(left, 0), max(top, 0)), (max(-left, 0), max(-top, 0)))
        # névoa baixa que assenta as figuras no chão
        a = np.asarray(bg.convert("RGB")).astype(float)
        mist = np.clip((y - 760) / 320, 0, 1)[..., None] * 0.62
        a = a * (1 - mist) + np.array(sky) * 70 * mist
        Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(out / f"{name}.jpg", quality=95)


def main() -> None:
    video_stills()
    OUT.mkdir(parents=True, exist_ok=True)
    cold = (0.55, 0.68, 0.92)
    # 1. a palma: o coração da pintura some no escuro; a luz que pousa acende a mão
    a = crop(I / "intro_03_eco_perfeito.png", 850, 1010, 1000)
    hide = 1 - np.clip(spot(1255, 60, 720) * 3.2, 0, 1)
    save("palma_escura", grade(a, cold, 0.42) * hide)
    # (o rosto, a estátua e o Vagante são vídeos: tools/cutscene/grade_videos.py)
    # 3. contraluz: os vultos diante do coração
    silhouette(V / "visao_v2_colossos.png", (60, 190, 185))
    silhouette(V / "visao_v5_colossos_caidos.png", (150, 96, 60))
    a = crop(V / "visao_v1_vale.png", 1344, 756, 2688)
    save("vale_noite", grade(a, cold, 0.3, 1.7, 0.2) * (0.25 + 0.75 * spot(640, 330, 760)))
    # 4. o coração de perto
    a = crop(V / "visao_v3_eco_perfeito.png", 1344, 780, 1150)
    al = a[..., 3:] / 255
    save("coracao", grade(a, (0.62, 1.0, 0.95), 0.8, 1.7, 0.6) * al * (0.05 + 0.95 * spot(620, 350, 700)))
    # 5. o olho: a esfera rachada, com uma pupila em fenda; as pálpebras são duas folhas de sombra
    a = crop(I / "intro_03_eco_perfeito.png", 1335, 735, 900)
    ball = grade(a, (0.7, 1.0, 0.93), 0.95, 1.4, 0.7) * np.clip(spot(640, 360, 430) * 2.2, 0, 1)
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
    # 8. a brasa que sobe: o poço sem a brasa pintada (ela é animada)
    a = crop(I / "intro_09_voce.png", 1344, 756, 2688)
    x = np.linspace(0, 1, 190)[None, :, None]
    ys = slice(260, 610)
    a[ys, 545:735, :3] = a[ys, 535:545, :3].mean(axis=1, keepdims=True) * (1 - x) + a[ys, 735:745, :3].mean(axis=1, keepdims=True) * x
    save("poco", np.clip(a[..., :3] * 1.15, 0, 255) * (1 - 0.9 * np.clip(spot(640, 480, 560, 1.1) * 1.9, 0, 1)))


if __name__ == "__main__":
    main()
