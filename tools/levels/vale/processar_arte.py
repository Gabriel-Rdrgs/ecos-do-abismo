"""Processa a arte do Vale dos Colossos (assets/source/vale/, prompts em docs/05_ai_handoffs/prompts_arte_vale.md).

Uso (na raiz do repositório):
    python3 tools/levels/vale/processar_arte.py [fundo] [terreno] [pecas] [passada]     (sem nada = tudo)

Usa as funções do tools/art/process_art.py. Saídas:
- fundo: assets/sprites/world/vale/parallax/*.png (vale_backdrop.tscn, vale_foreground.tscn)
- terreno: assets/tilesets/vale/vale_*.png + scripts/world/vale_dual_pieces.gd (skin "vale")
- pecas: mão, pé, correia e decoração; passada: o gigante que corre, a pegada e a pedra que rola
Peças do mundo ficam em 2x do jogo (64 px por tile; o Sprite2D usa escala 0,5).
"""
import re
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "art"))
import process_art as pa  # noqa: E402

SRC = ROOT / "assets" / "source" / "vale"
SPRITES = ROOT / "assets" / "sprites" / "world" / "vale"
PARALLAX = SPRITES / "parallax"
TILES = ROOT / "assets" / "tilesets" / "vale"


def dry(rgba: np.ndarray) -> np.ndarray:
    """Fio de capim e raiz fina pegam o rosa do fundo (vermelho alto, azul acima do verde): volta para palha seca."""
    out = rgba.astype(np.float64)
    r, g, b = out[..., 0].copy(), out[..., 1].copy(), out[..., 2].copy()
    pink = np.clip((r - g * 1.08) / 14.0, 0, 1) * np.clip((b - g * 0.84) / 10.0, 0, 1)
    light = np.maximum(g, (r + g + b) / 3.0 * 0.92)
    for i, k in enumerate((1.12, 1.0, 0.72)):
        out[..., i] = out[..., i] * (1 - pink) + light * k * pink
    return out.clip(0, 255).astype(np.uint8)


def cut(name: str) -> np.ndarray:
    """Recorta o fundo magenta, com o miolo na cor original e sem rosa nos contornos."""
    return dry(pa._despill(pa.key_color(SRC / f"{name}.jpg", pa.TEAL, pa.MAGENTA, solid_core=True)))


def tile_skyline(rgba: np.ndarray, band: int = 300) -> np.ndarray:
    """Emenda sem costura para montanha: antes de misturar as duas pontas, sobe ou desce cada coluna até a linha do
    horizonte das duas coincidir (só misturar deixava uma montanha fantasma por cima da outra)."""
    w = rgba.shape[1]
    top = ndimage.median_filter(np.argmax(rgba[..., 3] > 128, axis=0).astype(float), 41, mode="nearest")
    out = rgba[:, : w - band].astype(np.float64)
    pre = rgba.astype(np.float64)
    pre[..., :3] *= pre[..., 3:] / 255.0
    for x in range(band):
        t = x / band
        t = t * t * (3 - 2 * t)
        goal = top[x] * t + top[w - band + x] * (1 - t)
        mixed = np.zeros((rgba.shape[0], 4))
        for col, k in ((x, t), (w - band + x, 1 - t)):
            mixed += ndimage.shift(pre[:, col], (goal - top[col], 0), order=1, mode="nearest") * k
        mixed[:, :3] /= np.maximum(mixed[:, 3:] / 255.0, 1e-3)
        out[:, x] = mixed
    return out.clip(0, 255).astype(np.uint8)


# --- Fundo ---------------------------------------------------------------------------------------------------
MIST_ROWS = (930, 1040)   # a partir daqui a camada se dissolve na névoa (a IA pintou uma faixa clara e dura embaixo)
MIST_EXTRA = 260          # linhas a mais de névoa: numa sala alta a câmera desce e a camada sobe


def _into_mist(rgba: np.ndarray, color: tuple, rows: tuple = MIST_ROWS) -> np.ndarray:
    """Do meio do rodapé para baixo, a pintura vira névoa lisa, que continua além do fim da imagem."""
    out = np.concatenate([rgba, np.repeat(rgba[-1:], MIST_EXTRA, axis=0)]).astype(np.float64)
    y = np.arange(out.shape[0])
    t = np.clip((y - rows[0]) / (rows[1] - rows[0]), 0, 1)
    t = (t * t * (3 - 2 * t))[:, None, None]
    out[..., :3] = out[..., :3] * (1 - t) + np.array(color) * t
    out[..., 3:] = out[..., 3:] * (1 - t) + 255 * t
    return out.astype(np.uint8)


def fundo() -> None:
    sky = np.asarray(Image.open(SRC / "vale_fundo_c0_ceu.jpg").convert("RGBA"))
    pa._save_rgba(pa.make_tileable(sky, pa.PARALLAX_BLEND), PARALLAX / "vale_ceu.png")
    for src, out, mist in (("vale_fundo_c1_muito_longe", "vale_muito_longe", (186, 196, 200)),
                           ("vale_fundo_c2_colossos", "vale_colossos", (172, 184, 187)),
                           ("vale_fundo_c3_meio", "vale_meio", (160, 172, 174))):
        pa._save_rgba(tile_skyline(_into_mist(cut(src), mist)), PARALLAX / f"{out}.png")
    # C4: a pintura veio escura como o primeiro plano e o dedo parecia obstáculo: a névoa a empurra para trás
    near, mist = cut("vale_fundo_c4_perto").astype(np.float64), np.array((160, 172, 174))
    near[..., :3] = near[..., :3] * 0.34 + mist * 0.62
    near = _into_mist(near.astype(np.uint8), tuple(mist), (1000, 1115))
    pa._save_rgba(tile_skyline(near), PARALLAX / "vale_perto.png")
    # C5: só o que desce da borda de cima (regra do dev, 16/12: nada na frente do personagem)
    front = cut("vale_fundo_c5_frente")
    pa._save_rgba(pa.crop_alpha(front[:720, 730:1240]), PARALLAX / "vale_frente_manto.png")


# --- Terreno (mesmos moldes da Vila e do Santuário) ------------------------------------------------------------
FINGER = (512, 768)       # laje de baixo do molde: aqui, o dedo deitado (canto em px do molde)
LEDGE_BEAM = (515, 566, 840, 627)
LEDGE_BRACKET = [(522, 622), (836, 622), (826, 668), (640, 712), (582, 782), (536, 803), (522, 796)]


def _gold_only_on_edges(png: Path, pieces_gd: Path) -> None:
    """O friso de ouro desce pelas paredes. Nas peças de chão, teto e miolo ele aparecia cortado, em pedaços soltos:
    essas saem. Nas paredes ficam só as que o têm, para a linha ser contínua."""
    atlas = np.asarray(Image.open(png).convert("RGBA"))
    text, t = pieces_gd.read_text(), pa.DUAL_TEX
    groups: dict[int, list] = {}
    for mask, above, col in (tuple(map(int, m)) for m in re.findall(r"Vector3i\((\d+), (-?\d+), (\d+)\)", text)):
        cell = atlas[mask * t:(mask + 1) * t, col * t:(col + 1) * t]
        hsv = np.asarray(Image.fromarray(cell[..., :3]).convert("HSV")).astype(int)
        gold = (hsv[..., 0] > 18) & (hsv[..., 0] < 36) & (hsv[..., 1] > 95) & (hsv[..., 2] > 105) & (cell[..., 3] > 200)
        groups.setdefault(mask, []).append((above, cell, int(gold.any(axis=1).sum()) > t * 0.4))
    new, meta = np.zeros_like(atlas), []
    for mask, group in sorted(groups.items()):
        want = {3: False, 12: False, 15: False, 5: True, 10: True}.get(mask)
        chosen = [g for g in group if want is None or g[2] == want] or group
        for i, (above, cell, _) in enumerate(chosen):
            new[mask * t:(mask + 1) * t, i * t:(i + 1) * t] = cell
            meta.append(f"\tVector3i({mask}, {above}, {i}),")
        print("combinação", mask, len(group), "->", len(chosen))
    pa._save_rgba(dry(pa._despill(new)), png)
    pieces_gd.write_text(text[:text.index("const PIECES")] + "const PIECES: Array[Vector3i] = [\n" + "\n".join(meta) + "\n]\n")


def _soften_into_rock(png: Path) -> None:
    """Cantos e paredes: o lado que encosta em mais pedra fica transparente aos poucos. Por baixo, o jogo desenha o
    miolo da tira (RuinTerrainArt), e a emenda entre as duas pinturas some. A beirada da pedra não muda."""
    atlas, t = np.asarray(Image.open(png).convert("RGBA")).copy(), pa.DUAL_TEX
    y, x = np.mgrid[0:t, 0:t]
    border = np.clip(np.minimum.reduce([x, y, t - 1 - x, t - 1 - y]) / 18.0, 0, 1)
    for mask in set(range(1, 15)) - {3, 12}:
        solid = np.zeros((t, t), bool)
        for bit, (qy, qx) in {8: (0, 0), 4: (0, 1), 2: (1, 0), 1: (1, 1)}.items():
            if mask & bit:
                solid[qy * t // 2:(qy + 1) * t // 2, qx * t // 2:(qx + 1) * t // 2] = True
        inner = np.clip((ndimage.distance_transform_edt(solid) - 9) / 9.0, 0, 1)
        atlas[mask * t:(mask + 1) * t, :, 3] = (atlas[mask * t:(mask + 1) * t, :, 3]
                                                * np.tile(1 - (1 - border) * inner, (1, atlas.shape[1] // t)))
    pa._save_rgba(atlas, png)


def terreno() -> None:
    pa._build_dual([SRC / "vale_terreno_01.jpg", SRC / "vale_terreno_02.jpg"], TILES / "vale_dual.png",
                   ROOT / "scripts" / "world" / "vale_dual_pieces.gd", "ValeDualPieces")
    _gold_only_on_edges(TILES / "vale_dual.png", ROOT / "scripts" / "world" / "vale_dual_pieces.gd")
    _soften_into_rock(TILES / "vale_dual.png")
    # Tira contínua, na ordem da pintura (RuinTerrainArt): a laje comprida do T2, sem as pontas com friso, emendada em 7
    # colunas. Linhas: chão, miolo 1, miolo 2, miolo 3 (as rachaduras se apagam), pedra lisa do fundo, teto.
    slab = pa._resized(cut("vale_terreno_02"), *pa.DUAL_MOLD_SIZE)
    c = pa.DUAL_CELL
    slab = pa.make_tileable(slab[0:4 * c, 2 * c:10 * c], c).astype(np.float64)
    deep = slab[2 * c:3 * c][::-1]                      # continua o miolo 2 sem costura...
    smooth = ndimage.gaussian_filter(slab[c:3 * c], (60, 60, 0), mode=("nearest", "wrap", "nearest")).mean(axis=0, keepdims=True)
    fade = np.clip(np.arange(c) / (c * 0.55), 0, 1)[:, None, None]
    deep = deep * (1 - fade) + smooth * fade            # ...e vira pedra lisa
    strip = np.concatenate([slab[:3 * c], deep, np.repeat(smooth, c, axis=0), slab[3 * c:]])
    pa._save_rgba(pa._resized(strip.clip(0, 255).astype(np.uint8), 7 * pa.DUAL_TEX, 6 * pa.DUAL_TEX), TILES / "vale_tira.png")
    full = cut("vale_plataformas_01")
    plat = pa._resized(full, *pa.DUAL_MOLD_SIZE)
    for i, name in enumerate(["esq", "meio1", "meio2", "dir"]):
        x, y, c = FINGER[0] + i * pa.DUAL_CELL, FINGER[1], pa.DUAL_CELL
        pa._save_rgba(pa._resized(plat[y:y + c, x:x + c], pa.DUAL_TEX, pa.DUAL_TEX), TILES / f"vale_laje_{name}.png")

    def save(crop: np.ndarray, name: str) -> None:
        w, h = (round(n * pa.SANT_TILE_SCALE) for n in (crop.shape[1], crop.shape[0]))
        pa._save_rgba(pa._resized(crop, w, h), TILES / name)

    x0, y0, x1, y1 = LEDGE_BEAM
    save(full[y0:y1, x0:x1], "vale_beiral_viga.png")
    stencil = Image.new("L", (full.shape[1], full.shape[0]))
    ImageDraw.Draw(stencil).polygon(LEDGE_BRACKET, fill=255)
    bracket = full.copy()
    bracket[..., 3] = np.minimum(bracket[..., 3], np.asarray(stencil))
    save(pa.crop_alpha(bracket, 0), "vale_beiral_suporte.png")


# --- Peças únicas ----------------------------------------------------------------------------------------------
STRAP_TOP, STRAP_H = 308, 246                     # a faixa de couro na pintura
STRAP_GAME_H = 36                                 # espessura no jogo (px)
STRAP_PIECES = {"esq": (130, 589), "meio": (687, 1313), "dir": (1412, 1950)}
DECOR = [("capim_alto", 58), ("capim_baixo", 26), ("dedo", 62), ("anel", 92),
         ("ninho", 38), ("migalhas", 34), ("marco", 62), ("sandalias", 20)]


def _broken_edge(rgba: np.ndarray, x0: int) -> np.ndarray:
    """O antebraço acaba na borda da pintura: em vez de um corte reto, pedra quebrada em lascas, com traço escuro."""
    out, h = rgba.copy(), rgba.shape[0]
    rng, ys, xs = np.random.default_rng(5), [0], [6.0]
    while ys[-1] < h:
        ys.append(ys[-1] + int(rng.integers(16, 44)))
        xs.append(float(rng.uniform(0, 7) if len(ys) % 2 else rng.uniform(9, 20)))
    edge = x0 + np.interp(np.arange(h), ys, xs)[:, None]
    d = np.arange(rgba.shape[1])[None, :] - edge
    out[..., 3] = (out[..., 3] * np.clip(d + 0.5, 0, 1)).astype(np.uint8)
    shade = np.where(d < 4, 0.28, 0.72 + 0.28 * np.clip((d - 4) / 26, 0, 1))
    out[..., :3] = (out[..., :3] * shade[..., None]).astype(np.uint8)
    return out


def pecas() -> None:
    # Mão e pé: o molde inteiro (com 1 tile de margem), 64 px por tile, para cair em cima das células
    for name, size in (("vale_mao_fechada", (1408, 448)), ("vale_mao_aberta", (1408, 448)), ("vale_pe", (1536, 832))):
        piece = pa._resized(cut(name), *size)
        if "mao" in name:
            piece = _broken_edge(piece, int(np.argmax((piece[..., 3] > 200).sum(axis=0) > 150)))
        pa._save_rgba(piece, SPRITES / f"{name}.png")
    strap = cut("vale_correia")
    scale = STRAP_GAME_H * 2 / STRAP_H
    for part, (x0, x1) in STRAP_PIECES.items():
        top = STRAP_TOP if part != "dir" else STRAP_TOP - 48   # a fivela passa um pouco da linha
        crop = strap[top:662, x0:x1]
        pa._save_rgba(pa._resized(crop, round(crop.shape[1] * scale), round(crop.shape[0] * scale)),
                      SPRITES / f"vale_correia_{part}.png")
    # Decoração: 2 linhas de 4; cada objeto é tudo o que está na célula dele
    sheet = cut("vale_decoracao")
    h, w = sheet.shape[0] // 2, sheet.shape[1] // 4
    lab, n = ndimage.label(ndimage.binary_dilation(sheet[..., 3] > 40, iterations=14))
    centers = ndimage.center_of_mass(sheet[..., 3] > 40, lab, range(1, n + 1))
    for i, (name, game_h) in enumerate(DECOR):
        own = [k + 1 for k, (cy, cx) in enumerate(centers) if int(cy // h) * 4 + int(cx // w) == i]
        piece = sheet.copy()
        piece[..., 3] = np.where(np.isin(lab, own), piece[..., 3], 0)
        piece = pa.crop_alpha(piece, 0)
        if name.startswith("capim"):               # palha pálida, não laranja
            light = piece[..., :3].mean(axis=2, keepdims=True) * np.array((1.1, 1.07, 0.9))
            piece[..., :3] = (piece[..., :3] * 0.4 + light * 0.6).clip(0, 255)
        pa._save_rgba(pa._resized(piece, round(piece.shape[1] * game_h * 2 / piece.shape[0]), game_h * 2),
                      SPRITES / f"deco_{name}.png")


# --- A Passada -------------------------------------------------------------------------------------------------
GIANT_CELL = (680, 700)
PRINT_X = [40, 706, 1371]                          # canto esquerdo de cada estado da pegada
PRINT_BOX = (70, 160, 590, 306)                    # dentro do estado: da borda do calcanhar às lascas dos dedos
PRINT_FLOOR = 203                                  # a linha do chão na pintura


def passada() -> None:
    # O gigante: os 3 quadros da 1ª tira. A 2ª veio com a mesma perna na frente: não completa o outro passo.
    frames = pa.split_frames(pa.key_magenta(SRC / "veloz_corrida_a_tira.jpg"), 3, keep_y=True)
    sheet = np.zeros((GIANT_CELL[1], GIANT_CELL[0] * 3, 4), np.uint8)
    for i, (fr, y) in enumerate(frames):
        # o tronco no mesmo x em todos: alinha pela testa/ombro (a metade da direita do corpo não muda de forma)
        solid = fr[: fr.shape[0] // 3, :, 3] > 200
        body = int(np.median(np.nonzero(solid)[1]))
        top = GIANT_CELL[1] - 12 - (752 - y)       # 752 = o chão da tira
        x = i * GIANT_CELL[0] + 370 - body
        x0 = max(x, i * GIANT_CELL[0])
        fr = fr[:, x0 - x: x0 - x + (i + 1) * GIANT_CELL[0] - x0]
        sheet[top:top + fr.shape[0], x0:x0 + fr.shape[1]] = fr[: GIANT_CELL[1] - top]
    pa._save_rgba(sheet, SPRITES / "veloz_corrida.png")

    prints = cut("vale_pegada")
    x0, y0, x1, y1 = PRINT_BOX
    w, h = x1 - x0, y1 - y0
    edge = np.clip(np.minimum(np.arange(w), w - 1 - np.arange(w)) / 60.0, 0, 1)
    foot = np.clip((h - 1 - np.arange(h)) / 48.0, 0, 1)
    strip = [prints[y0:y1, px + x0:px + x1].astype(np.float64) for px in PRINT_X]
    for s in strip:                                # as bordas somem na pedra da sala
        s[..., 3] *= edge[None, :] * foot[:, None]
    tex = np.concatenate(strip, axis=1).astype(np.uint8)
    pa._save_rgba(pa._resized(tex, 280 * 3, round(h * 280 / w)), SPRITES / "vale_pegada.png")
    print("chão da pegada: y =", round((PRINT_FLOOR - y0) * 280 / w, 1), "px da textura")

    # A pedra: o clarão laranja se mistura ao magenta; a pedra é o que tem pouca cor (e o que ela cerca)
    rgb = np.asarray(Image.open(SRC / "vale_pedra_rola.jpg").convert("RGB")).astype(np.int32)
    left = rgb[:, :660]
    stone = (left.max(axis=2) - left.min(axis=2)) < 62
    stone = ndimage.binary_opening(stone, iterations=2)
    lab, n = ndimage.label(stone)
    stone = lab == 1 + int(np.argmax(ndimage.sum(stone, lab, range(1, n + 1))))
    stone = ndimage.binary_fill_holes(ndimage.binary_closing(np.pad(stone, 40), iterations=30))[40:-40, 40:-40]
    alpha = ndimage.gaussian_filter(ndimage.binary_erosion(stone, iterations=2).astype(float), 1.2)
    ys, xs = np.nonzero(stone)
    ball = np.dstack([left, alpha * 255]).astype(np.uint8)[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    pa._save_rgba(pa._resized(ball, 112, 112), SPRITES / "pedra_rola.png")
    full = cut("vale_pedra_rola")
    lab, _ = ndimage.label(full[..., 3] > 40)
    boxes = [b for b in ndimage.find_objects(lab) if b[1].start > 660 and (b[0].stop - b[0].start) > 50]
    boxes.sort(key=lambda b: b[1].start)
    scale = 112 / ball.shape[0]
    for i, b in enumerate(boxes):
        fr = full[b].copy()
        fr[..., 3] = np.where(lab[b] == np.bincount(lab[b][lab[b] > 0]).argmax(), fr[..., 3], 0)
        pa._save_rgba(pa._resized(fr, round(fr.shape[1] * scale), round(fr.shape[0] * scale)), SPRITES / f"pedra_pedaco_{i + 1}.png")


if __name__ == "__main__":
    for step in sys.argv[1:] or ["fundo", "terreno", "pecas", "passada"]:
        {"fundo": fundo, "terreno": terreno, "pecas": pecas, "passada": passada}[step]()
