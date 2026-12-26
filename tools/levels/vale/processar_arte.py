"""Processa a arte do Vale dos Colossos (assets/source/vale/, prompts em docs/05_ai_handoffs/prompts_arte_vale.md).

Uso (na raiz do repositório):
    python3 tools/levels/vale/processar_arte.py [fundo] [terreno] [pecas] [passada] [peito] [inimigos]     (sem nada = tudo)

Usa as funções do tools/art/process_art.py. Saídas:
- fundo: assets/sprites/world/vale/parallax/*.png (vale_backdrop.tscn, vale_foreground.tscn)
- terreno: assets/tilesets/vale/vale_*.png + scripts/world/vale_dual_pieces.gd (skin "vale")
- pecas: mão, pé, correia e decoração; passada: o gigante que corre, a pegada e a pedra que rola
- peito: a sala C3 (fundo, costelas e decoração); inimigos: assets/sprites/enemy/vale_*_sheet.png, em 3x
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


# --- C3, o peito ------------------------------------------------------------------------------------------------
PEITO_DECOR = [("toco", 58), ("ombreira", 64), ("ambar", 22), ("raizes", 92), ("costelas", 58), ("gancho", 62)]


def peito() -> None:
    hall = np.asarray(Image.open(SRC / "vale_fundo_peito.jpg").convert("RGBA"))
    # a pintura inteira, com o coração, vai uma vez (o Cerco); o resto da sala repete só a metade sem ele
    pa._save_rgba(hall, PARALLAX / "vale_peito_coracao.png")
    pa._save_rgba(pa.make_tileable(hall[:, 60:1050], 150), PARALLAX / "vale_peito.png")
    for name, game_w in (("vale_costela_ponte", 560), ("vale_costelas_cerco", 104)):
        piece = pa.crop_alpha(cut(name), 0)
        pa._save_rgba(pa._resized(piece, game_w * 2, round(piece.shape[0] * game_w * 2 / piece.shape[1])), SPRITES / f"{name}.png")
    sheet = cut("vale_decoracao_peito")
    h, w = sheet.shape[0] / 2, sheet.shape[1] / 3
    lab, n = ndimage.label(ndimage.binary_dilation(sheet[..., 3] > 40, iterations=10))
    centers = ndimage.center_of_mass(sheet[..., 3] > 40, lab, range(1, n + 1))
    for i, (name, game_h) in enumerate(PEITO_DECOR):
        own = [k + 1 for k, (cy, cx) in enumerate(centers) if int(cy // h) * 3 + int(cx // w) == i]
        piece = sheet.copy()
        piece[..., 3] = np.where(np.isin(lab, own), piece[..., 3], 0)
        piece = pa.crop_alpha(piece, 0)
        pa._save_rgba(pa._resized(piece, round(piece.shape[1] * game_h * 2 / piece.shape[0]), game_h * 2), SPRITES / f"deco_peito_{name}.png")


# --- Inimigos ---------------------------------------------------------------------------------------------------
ENEMY = ROOT / "assets" / "sprites" / "enemy"
TEX = 3                                            # px da folha por px do jogo (Sprite2D em escala 1/3)


def cut_character(path: Path, light: bool) -> np.ndarray:
    """Fundo rosa ou magenta (cada tira veio com um). O rosa só é tirado do contorno: a pele dele é arroxeada."""
    if light:                                      # feito de luz: a transparência é do desenho
        return pa.key_magenta(path)
    raw = pa.key_color(path, pa.TEAL, None, solid_core=True)
    clean = dry(pa._despill(raw))
    edge = ~ndimage.binary_erosion(raw[..., 3] > 200, iterations=3)
    return np.where(edge[..., None], clean, raw)


def _sheet(name: str, cell: tuple, foot: int, rows: list, light: bool = False) -> None:
    """Folha com uma linha por tira. rows = (arquivo, quadros, px do jogo por px da pintura, x do corpo dentro do quadro
    pintado, y do chão na pintura (um só ou um por quadro; None = o ponto mais
    baixo da tira). `cell` e `foot` (y do chão) em px do jogo."""
    cw, ch = cell[0] * TEX, cell[1] * TEX
    cols = max(r[1] for r in rows)
    sheet = np.zeros((ch * len(rows), cw * cols, 4), np.uint8)
    for r, (file, n, scale, body_x, ground) in enumerate(rows):
        path = SRC / f"{name}_{file}_tira.jpg"
        art = cut_character(path if path.exists() else SRC / f"{file}_tira.jpg", light)
        if light and isinstance(ground, int) and name != "veloz_peq":
            art[ground - 3:] = 0                   # a linha do chão que veio pintada
        w = art.shape[1] / n
        lab, num = ndimage.label(art[..., 3] > 40, structure=np.ones((3, 3)))
        mass = ndimage.center_of_mass(art[..., 3] > 40, lab, range(1, num + 1))
        area = ndimage.sum(art[..., 3] > 40, lab, range(1, num + 1))
        owner = np.array([-1] + [int(c[1] // w) if a > 6 else -1 for c, a in zip(mass, area)])
        lowest = int(np.nonzero((art[..., 3] > 128).sum(axis=1) > 2)[0].max())
        grounds = [g if g is not None else lowest for g in (ground if isinstance(ground, list) else [ground] * n)]
        k = scale * TEX
        for f in range(n):
            near = ndimage.binary_dilation(owner[lab] == f, iterations=5)
            fr = art.copy()
            fr[..., 3] = np.where(near, fr[..., 3], 0)
            ys, xs = np.nonzero(fr[..., 3] > 8)
            y0, x0 = ys.min(), xs.min()
            crop = fr[y0:ys.max() + 1, x0:xs.max() + 1]
            crop = pa._resized(crop, max(1, round(crop.shape[1] * k)), max(1, round(crop.shape[0] * k)))
            if body_x == "torso":                  # cada quadro centrado no tronco dele
                px = round(cw / 2 - pa.anchor_x(crop))
            else:
                px = round(cw / 2 + (x0 - f * w - body_x) * k)
            py = round(foot * TEX + (y0 - grounds[f]) * k)
            over = (min(px, 0), min(py, 0), min(cw - px - crop.shape[1], 0), min(ch - py - crop.shape[0], 0))
            if min(over) < -1:
                print("  passou da célula:", name, file, f + 1, over)
            sx, sy = max(-px, 0), max(-py, 0)
            crop = crop[sy:sy + ch - max(py, 0), sx:sx + cw - max(px, 0)]
            at = (r * ch + max(py, 0), f * cw + max(px, 0))
            sheet[at[0]:at[0] + crop.shape[0], at[1]:at[1] + crop.shape[1]] = crop
    pa._save_rgba(sheet, ENEMY / f"vale_{name}_sheet.png")
    print("vale_%s_sheet.png" % name, sheet.shape, "linhas", len(rows), "colunas", cols)


def inimigos() -> None:
    # todas as tiras do Carniceiro têm o corpo com 88% do quadro
    b = lambda file, n: (file, n, 94.0 * n / 2000, 1000 / n, None)
    _sheet("carniceiro", (112, 84), 80, [b("parado", 4), b("andar", 6), b("mordida", 4), b("rosna", 2), b("terceira", 4),
                                         b("dano", 2), b("atordoado", 4), b("misericordia", 6), b("morte", 4)])
    s = 0.15                                       # Seguidor: 62 px em pé; as tiras vieram em tamanhos diferentes
    _sheet("seguidor", (100, 76), 72, [("parado", 4, s, 225, None), ("aviso", 3, s / 1.72, 290, None), ("corrida", 6, s / 0.66, 172, None),
                                       ("tonto", 4, s, 235, None), ("dano", 2, s / 2.0, 470, None),
                                       ("misericordia", 6, s / 0.545, 165, None), ("morte", 4, s / 0.78, 240, None)])
    # Gralha: voando, o centro do corpo fica no centro da célula; pousada, o chão fica 18 px abaixo dele
    _sheet("gralha", (72, 80), 62, [("pousada", 3, 0.077, 330, None), ("voo", 4, 0.12, 260, 435), ("mergulho", 4, 0.1, 250, 620),
                                    ("morte", 5, 0.15, 190, [550, 610, None, None, None])]) # as 2 primeiras ainda no ar
    e = 0.32                                       # Eco de Colosso: 4 tiles até a palma
    _sheet("eco_colosso", (200, 140), 136, [("gesto", 4, e, 170, 448), ("braco", 4, e * 0.632, 180, 772), ("atordoado", 4, e, 180, 448),
                                            ("morte", 5, e * 1.27, 140, 358)], light=True)


def veloz() -> None:
    """O chefe da C4 (VL1 a VL9): os membros do gigante (2x), a folha dele pequeno, o medalhão e o Fragmento VI."""
    def limbs(file: str, name: str, scale: float, cells: list, size: tuple, foot: int, fade_top: int = 0) -> None:
        # cells = (x0, x1, x do eixo, y do chão) em px da pintura; size e foot em px do jogo
        art = pa.key_magenta(SRC / file).astype(np.float64)
        if fade_top:                               # o braço veio cortado na borda de cima: some em luz
            ramp = np.clip((np.arange(art.shape[0]) - 8) / fade_top, 0, 1)
            art[..., 3] *= (ramp * ramp * (3 - 2 * ramp))[:, None]
        art = art.astype(np.uint8)
        k = scale * 2
        cw, ch = size[0] * 2, size[1] * 2
        sheet = Image.new("RGBA", (cw * len(cells), ch), (0, 0, 0, 0))
        for i, (x0, x1, axis, ground) in enumerate(cells):
            crop = pa._resized(art[:, x0:x1], round((x1 - x0) * k), round(art.shape[0] * k))
            cell = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
            cell.paste(Image.fromarray(crop), (round(cw / 2 - (axis - x0) * k), round(foot * 2 - ground * k)))
            sheet.paste(cell, (i * cw, 0))
        pa._save_rgba(np.asarray(sheet), SPRITES / name)
        print(name, sheet.size)
    limbs("veloz_chefe_pe.jpg", "veloz_pe.png", 0.233, [(0, 1020, 760, 1166), (1020, 2000, 1552, 1180)], (300, 290), 280)
    limbs("veloz_chefe_varre.jpg", "veloz_mao.png", 0.28, [(0, 960, 535, 512), (990, 2000, 1560, 510)], (320, 130), 122)
    limbs("veloz_chefe_palma.jpg", "veloz_palma.png", 0.335, [(0, 690, 420, 600), (690, 1360, 1080, 754), (1360, 2000, 1700, 745)],
          (260, 270), 260, fade_top=260)
    # ele do tamanho do Vagante: ~100 px em pé. Linhas: corrida (VL4), corrida cansada, corrida da Passada, golpes, tonto, fim
    _sheet("veloz_peq", (136, 122), 114, [
        ("corrida", 5, 0.289, "torso", None),
        ("corrida_cansado", 5, 0.289, "torso", None),
        ("veloz_corrida_a", 3, 0.146, "torso", None),
        ("golpes", 5, 0.2128, "torso", 690),
        ("tonto", 3, 0.173, "torso", [622, 632, 633]),
        ("fim", 5, 0.289, "torso", 376)], light=True)
    # o recorte do magenta puxa para o rosa o contorno laranja (agachado) e a barra dourada (mão presa): repõe a cor
    for path, x0, x1, y0, y1, color in ((ENEMY / "vale_veloz_peq_sheet.png", 0, 408, 1098, 1464, (255, 140, 45)),
            (SPRITES / "veloz_palma.png", 1040, 1560, 0, 540, (196, 160, 96))):
        art = np.asarray(Image.open(path).convert("RGBA")).copy()
        part = art[y0:y1, x0:x1]
        c = part[..., :3].astype(np.float64)
        warm = np.clip((c[..., 0] - c[..., 1] - 8) / 50, 0, 1)[..., None]
        shade = c.max(axis=2, keepdims=True) / max(color)
        part[..., :3] = (c * (1 - warm) + np.array(color) * shade * warm).clip(0, 255).astype(np.uint8)
        pa._save_rgba(art, path)
    for file, name, size in (("habilidade_investida.jpg", "habilidade_investida.png", 512), ("fragmento_chama_6.jpg", "fragmento_chama_6.png", 384)):
        art = pa.key_magenta(SRC / file) if "habilidade" in file else dry(pa._despill(pa.key_color(SRC / file, pa.TEAL, pa.MAGENTA, solid_core=True)))
        ys, xs = np.nonzero(art[..., 3] > 30)
        art = art[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
        side = max(art.shape[:2])
        square = np.zeros((side, side, 4), np.uint8)
        y, x = (side - art.shape[0]) // 2, (side - art.shape[1]) // 2
        square[y:y + art.shape[0], x:x + art.shape[1]] = art
        pa._save_rgba(pa._resized(square, size, size), SPRITES / name)


def sedento() -> None:
    """Elite O Sedento (ZS1–ZS8): folha 6x6 em 3x, poça de âmbar e retrato 512x512 dos Vestígios."""
    b = lambda file, n: (file, n, 136.0 * n / 1830.0, 1000 / n, None)
    _sheet("sedento", (160, 128), 122, [
        b("andar", 6), b("mordida", 6), b("bote", 4),
        b("lamber", 3), b("atordoado", 4), b("morte", 4),
    ])
    # Poça de âmbar (ZS7): recorte magenta preservando o brilho laranja, 192x64 (2x)
    puddle = cut_character(SRC / "sedento_poca_ambar.jpg", light=False)
    ys, xs = np.nonzero(puddle[..., 3] > 24)
    puddle = puddle[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    scale = min(184.0 / puddle.shape[1], 56.0 / puddle.shape[0])
    resized = pa._resized(puddle, max(1, round(puddle.shape[1] * scale)), max(1, round(puddle.shape[0] * scale)))
    canvas = np.zeros((64, 192, 4), np.uint8)
    px = (192 - resized.shape[1]) // 2
    py = 60 - resized.shape[0]
    canvas[py:py + resized.shape[0], px:px + resized.shape[1]] = resized
    pa._save_rgba(canvas, SPRITES / "sedento_poca_ambar.png")
    print("sedento_poca_ambar.png", canvas.shape)
    # Retrato dos Vestígios (ZS8): 512x512
    portrait = Image.open(SRC / "sedento_retrato.jpg").convert("RGB").resize((512, 512), Image.LANCZOS)
    portrait.save(ENEMY / "sedento_retrato.png", optimize=True)
    print("sedento_retrato.png", portrait.size)


def npcs_vale() -> None:
    """NPCs da C5 (Gorm ZG1–ZG2, Olho do Titã ZT1) e capa definitiva da música M6 (ZT2)."""
    # Gorm: folha 4x2 em 3x (linha 0 = idle, linha 1 = impacto), salva em assets/sprites/npc/
    npc_dir = ROOT / "assets" / "sprites" / "npc"
    npc_dir.mkdir(parents=True, exist_ok=True)
    cw, ch, foot = 112 * TEX, 108 * TEX, 104 * TEX
    sheet = np.zeros((ch * 2, cw * 4, 4), np.uint8)
    s = (80.0 / 410.0) * TEX
    for r, file in enumerate(("gorm_idle_tira.jpg", "gorm_impacto_tira.jpg")):
        art = cut_character(SRC / file, light=True)
        w = art.shape[1] / 4.0
        for f in range(4):
            x1, x2 = int(round(f * w)), int(round((f + 1) * w))
            sub = art[:, x1:x2]
            ys, xs = np.nonzero(sub[..., 3] > 8)
            y0, x0 = ys.min(), xs.min()
            crop = sub[y0:ys.max() + 1, x0:xs.max() + 1]
            crop = pa._resized(crop, max(1, round(crop.shape[1] * s)), max(1, round(crop.shape[0] * s)))
            px = round(cw / 2 - crop.shape[1] / 2)
            py = round(foot + (y0 - 489) * s)
            sx, sy = max(-px, 0), max(-py, 0)
            crop = crop[sy:sy + ch - max(py, 0), sx:sx + cw - max(px, 0)]
            at = (r * ch + max(py, 0), f * cw + max(px, 0))
            sheet[at[0]:at[0] + crop.shape[0], at[1]:at[1] + crop.shape[1]] = crop
    pa._save_rgba(sheet, npc_dir / "vale_gorm_sheet.png")
    print("vale_gorm_sheet.png", sheet.shape)

    # Olho do Titã (ZT1): 4 quadros lado a lado (fechado -> fresta -> meio aberto -> aberto)
    eye_art = cut_character(SRC / "tita_olho_tira.jpg", light=True)
    # Limpa o pequeno viajante na base do quadro 4 copiando a borda de pedra limpa do quadro 3
    fw = eye_art.shape[1] // 4
    f3 = eye_art[:, fw * 2:fw * 3]
    f4 = eye_art[:, fw * 3:fw * 4].copy()
    f4[250:, :] = f3[250:, :]
    eye_art[:, fw * 3:fw * 4] = f4
    eye_art[303:, :] = 0
    ecw, ech = 480, 304
    eye_sheet = np.zeros((ech, ecw * 4, 4), np.uint8)
    for f in range(4):
        sub = eye_art[:, f * fw:(f + 1) * fw]
        ys, xs = np.nonzero(sub[..., 3] > 8)
        y0, x0 = ys.min(), xs.min()
        crop = sub[y0:ys.max() + 1, x0:xs.max() + 1]
        px = (ecw - crop.shape[1]) // 2
        py = (ech - crop.shape[0]) // 2
        eye_sheet[py:py + crop.shape[0], f * ecw + px:f * ecw + px + crop.shape[1]] = crop
    pa._save_rgba(eye_sheet, SPRITES / "tita_olho_sheet.png")
    print("tita_olho_sheet.png", eye_sheet.shape)

    # Capa definitiva da música M6 (ZT2): 512x512 em assets/ui/extras/capas/
    cover_out = ROOT / "assets" / "ui" / "extras" / "capas" / "beneath_withered_crowns.png"
    cover = Image.open(SRC / "capa_m6_vale.jpg").convert("RGB").resize((512, 512), Image.LANCZOS)
    cover.save(cover_out, optimize=True)
    print("beneath_withered_crowns.png", cover.size)


if __name__ == "__main__":
    steps = {"fundo": fundo, "terreno": terreno, "pecas": pecas, "passada": passada,
             "peito": peito, "inimigos": inimigos, "veloz": veloz, "sedento": sedento, "npcs": npcs_vale}
    for step in sys.argv[1:] or ["fundo", "terreno", "pecas", "passada", "peito", "inimigos", "veloz", "sedento", "npcs"]:
        steps[step]()
