"""Processa as artes geradas por IA (assets/source/) em arquivos prontos para o Godot.

Uso (na raiz do repositório):
    pip install pillow numpy scipy
    python3 tools/art/process_art.py

O que faz:
- Personagens (fundo colorido liso): remove o fundo "desmisturando" cada pixel em
  cinza + cor de destaque + cor do fundo, o que recupera a transparência das bordas
  e dos brilhos sem deixar franja rosa. Separa os quadros de cada tira, normaliza a
  escala entre animações (altura_em_pe) e monta uma folha única com os pés alinhados.
  - Player (fundo magenta, destaque teal): assets/sprites/player/ecovagante_sheet.png
  - Oco Cinzento (fundo rosa, destaque laranja): assets/sprites/enemy/oco_sheet.png
  (+ .json com as medidas de cada folha)
- Dummy de treino: sprite único, assets/sprites/enemy/dummy_treino.png
- Altar de descanso: assets/sprites/world/altar_descanso.png
- UI: teclas (assets/ui/teclas/tecla_*.png), placa de texto e logotipo (assets/ui/)
- VFX (fundo preto): alpha = brilho do pixel. Saída: assets/vfx/*.png
- Chão e fundo: só converte para PNG. Saída: assets/textures/*.png

Se uma animação nova ficar maior/menor que as outras, ajuste a "altura_em_pe"
dela em ANIMS (altura, na imagem original, que o personagem teria em pé).
"""
import json
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "assets" / "source"

STAND_PX = 192   # altura do personagem em pé na folha final
COLUMNS = 6
# (nome da linha na folha, arquivo em assets/source, quadros, altura_em_pe na imagem original
#  [, cor de destaque para o recorte: padrão TEAL; use EMBER quando a tira tem brilho âmbar])
ANIMS = [
    ("idle", "ecovagante_idle_tira.jpg", 4, 442),
    ("run", "ecovagante_run_tira.jpg", 6, 425),
    ("jump", "ecovagante_jump_tira.jpg", 4, 440),
    ("attack", "ecovagante_attack_tira.jpg", 4, 448),
    ("dash", "ecovagante_dash_tira.jpg", 3, 690),
    ("cast", "ecovagante_cast_tira.jpg", 4, 443),
    ("hurt_death", "ecovagante_hurt_death_tira.jpg", 6, 405),
    ("heal", "ecovagante_cura_tira.jpg", 4, 444, "EMBER"),
    ("rest", "ecovagante_descanso_tira.jpg", 6, 678),
]
# (arquivo, saída, quadros, escala)
VFX = [
    ("vfx_slash_tira.jpg", "vfx_slash.png", 4, 0.5),
    ("vfx_dash_tira.jpg", "vfx_dash.png", 4, 0.5),
    ("vfx_eco_dart_tira.jpg", "vfx_eco_dart.png", 6, 0.5),
    ("vfx_hit_tira.jpg", "vfx_hit.png", 3, 0.4),
    ("vfx_chama_eco_tira.jpg", "vfx_chama_eco.png", 6, 0.5),
    ("vfx_descanso_tira.jpg", "vfx_descanso.png", 4, 0.5),
    ("vfx_cura_ambar_tira.jpg", "vfx_cura_ambar.png", 6, 0.5),
    ("vfx_ancora_despertar_tira.jpg", "vfx_ancora_despertar.png", 6, 0.5),
    ("vfx_memoria_perdida_tira.jpg", "vfx_memoria_perdida.png", 6, 0.5),
    ("vfx_lanca_cristalina_tira.jpg", "vfx_lanca_cristalina.png", 4, 0.5),
]
# Teclas na ordem em que aparecem na imagem (linha de cima, depois a de baixo, da esquerda p/ direita)
KEY_NAMES = ["e", "j", "k", "a", "d", "space", "shift"]
TEXTURES = ["ruinas_chao_01", "ruinas_fundo_longe_01"]

# Oco Cinzento (inimigo básico). Cada tira veio numa escala diferente, por isso cada uma
# tem sua altura_em_pe e sua linha do chão (chao_y) na imagem original.
# (nome, arquivo, quadros, altura_em_pe, chao_y)
OCO_ANIMS = [
    ("walk", "oco_walk_tira.jpg", 6, 579, 734),
    ("windup", "oco_windup_tira.jpg", 3, 735, 810),
    ("attack", "oco_attack_tira.jpg", 3, 735, 810),
    ("recover", "oco_recover_tira.jpg", 2, 735, 811),
    ("hurt", "oco_hurt_tira.jpg", 2, 735, 811),
    ("death", "oco_death_tira.jpg", 5, 614, 745),
]
OCO_STAND_PX = 180  # 60 px no jogo com escala 1/3

TEAL = np.array([0.2, 0.9, 0.85])
EMBER = np.array([1.0, 0.5, 0.12])
MAGENTA = np.array([255.0, 0.0, 255.0])


def border_color(p: np.ndarray) -> np.ndarray:
    """Cor do fundo: mediana dos pixels da borda da imagem."""
    b = np.concatenate([p[:5].reshape(-1, 3), p[-5:].reshape(-1, 3), p[:, :5].reshape(-1, 3), p[:, -5:].reshape(-1, 3)])
    return np.median(b, axis=0)


def key_color(path: Path, accent: np.ndarray, bg: np.ndarray | None = None, solid_core: bool = False) -> np.ndarray:
    """Modelo por pixel: P = cinza*(1,1,1) + t*DESTAQUE + k*FUNDO/255; alpha = 1 - k/255.
    solid_core=True: pixels bem dentro do desenho (longe da borda) ficam opacos e com a cor
    original. Use em objetos com cores fora do modelo (ex.: cinza-azulado), que senão
    viram esverdeados e um pouco transparentes."""
    p = np.asarray(Image.open(path).convert("RGB")).astype(np.float64)
    bg = border_color(p) if bg is None else bg
    minv = np.linalg.inv(np.array([[1, accent[i], bg[i] / 255.0] for i in range(3)], dtype=np.float64))
    k = np.clip((p @ minv.T)[..., 2], 0, 255)
    a = 1.0 - k / 255.0
    a = np.where(a < 0.10, 0.0, a)
    a = np.clip((a - 0.10) / 0.90, 0, 1)
    fg = (p - k[..., None] * (bg / 255.0)) / np.maximum(1.0 - k / 255.0, 0.05)[..., None]
    if solid_core:
        # sem preencher buracos: o miolo de letras (o, d, A) é fundo de verdade
        core = ndimage.binary_erosion(a > 0.5, iterations=4)
        fg = np.where(core[..., None], p, fg)
        a = np.where(core, 1.0, a)
    return np.dstack([np.clip(fg, 0, 255), a * 255]).astype(np.uint8)


def key_magenta(path: Path) -> np.ndarray:
    return key_color(path, TEAL, MAGENTA)


def key_black(path: Path) -> np.ndarray:
    p = np.asarray(Image.open(path).convert("RGB")).astype(np.float64)
    a = np.clip((p.max(axis=2) - 12) / (255 - 12), 0, 1)
    fg = p / np.maximum(a, 0.05)[..., None]
    return np.dstack([np.clip(fg, 0, 255), a * 255]).astype(np.uint8)


def split_frames(rgba: np.ndarray, n: int, thr: int = 40, keep_y: bool = False) -> list:
    """Cada pedaço desenhado vai inteiro para o quadro onde está a maior parte dele.
    keep_y=True devolve (recorte, y do topo na imagem original) para alinhar pelo chão da tira."""
    mask = rgba[..., 3] > thr
    lab, num = ndimage.label(mask, structure=np.ones((3, 3)))
    w = rgba.shape[1]
    cols = mask.sum(axis=0)
    cell = w / n
    cuts = [0]
    for i in range(1, n):
        lo, hi = int(i * cell - cell * 0.35), int(i * cell + cell * 0.35)
        cuts.append(lo + int(np.argmin(cols[lo:hi])))
    cuts.append(w)
    owner = np.full(num + 1, -1, dtype=int)
    ys, xs = np.nonzero(lab)
    labs = lab[ys, xs]
    fidx = np.searchsorted(cuts, xs, side="right") - 1
    for c in range(1, num + 1):
        owner[c] = np.bincount(fidx[labs == c], minlength=n).argmax()
    frames = []
    for f in range(n):
        keep = np.isin(lab, np.nonzero(owner == f)[0])
        near = ndimage.binary_dilation(keep, iterations=6)
        fr = rgba.copy()
        fr[..., 3] = np.where(near, fr[..., 3], 0)
        ys2, xs2 = np.nonzero(fr[..., 3] > 0)
        crop = fr[ys2.min():ys2.max() + 1, xs2.min():xs2.max() + 1]
        frames.append((crop, int(ys2.min())) if keep_y else crop)
    return frames


def remove_loose_parts(rgba: np.ndarray, below_y: int, min_px: int, max_px: int) -> np.ndarray:
    """Apaga pedaços soltos (ex.: a espada caída) que começam abaixo de below_y."""
    mask = rgba[..., 3] > 40
    lab, num = ndimage.label(mask, structure=np.ones((3, 3)))
    out = rgba.copy()
    for c in range(1, num + 1):
        ys, _ = np.nonzero(lab == c)
        if ys.min() >= below_y and min_px <= ys.size <= max_px:
            near = ndimage.binary_dilation(lab == c, iterations=6)
            out[..., 3] = np.where(near, 0, out[..., 3])
    return out


def anchor_x(fr: np.ndarray) -> float:
    """x do tronco: mediana dos pixels opacos na faixa 12%–40% da altura (capuz/ombros)."""
    ys, xs = np.nonzero(fr[..., 3] > 40)
    top, h = ys.min(), ys.max() - ys.min()
    band = (ys > top + 0.12 * h) & (ys < top + 0.40 * h)
    return float(np.median(xs[band]))


def build_player_sheet() -> None:
    anims = {}
    for name, file, n, stand_h, *accent in ANIMS:
        s = STAND_PX / stand_h
        frames = []
        rgba = key_color(SRC / file, EMBER if accent == ["EMBER"] else TEAL, MAGENTA)
        for crop in split_frames(rgba, n):
            im = Image.fromarray(crop).resize(
                (max(1, round(crop.shape[1] * s)), max(1, round(crop.shape[0] * s))), Image.LANCZOS)
            fr = np.asarray(im)
            frames.append((fr, anchor_x(fr)))
        anims[name] = frames
    left = max(ax for v in anims.values() for _, ax in v)
    right = max(fr.shape[1] - ax for v in anims.values() for fr, ax in v)
    half = int(np.ceil(max(left, right))) + 4
    cw = 2 * half
    ch = max(fr.shape[0] for v in anims.values() for fr, _ in v) + 12
    base = ch - 4
    sheet = Image.new("RGBA", (cw * COLUMNS, ch * len(anims)), (0, 0, 0, 0))
    meta = {"cell_w": cw, "cell_h": ch, "baseline_y": base, "columns": COLUMNS, "rows": {}}
    for r, (name, frames) in enumerate(anims.items()):
        for c, (fr, ax) in enumerate(frames):
            sheet.alpha_composite(Image.fromarray(fr), (int(round(c * cw + half - ax)), base - fr.shape[0] + r * ch))
        meta["rows"][name] = {"row": r, "frames": len(frames)}
    out = ROOT / "assets" / "sprites" / "player"
    sheet.save(out / "ecovagante_sheet.png", optimize=True)
    (out / "ecovagante_sheet.json").write_text(json.dumps(meta, indent=2))
    print("folha do player:", sheet.size, meta)


def build_oco_sheet() -> None:
    """Folha do Oco Cinzento. Diferente do player, cada quadro fica na altura em que foi
    desenhado na tira (chao_y), assim ajoelhar/cair na morte não "pula" para o chão."""
    anims = {}
    for name, file, n, stand_h, ground_y in OCO_ANIMS:
        s = OCO_STAND_PX / stand_h
        rgba = key_color(SRC / file, EMBER)
        if name == "death":
            # espadas caídas ficam abaixo da linha dos pés e "afundariam" no chão do jogo
            rgba = remove_loose_parts(rgba, below_y=725, min_px=5000, max_px=15000)
        frames = []
        for crop, top in split_frames(rgba, n, keep_y=True):
            im = Image.fromarray(crop).resize(
                (max(1, round(crop.shape[1] * s)), max(1, round(crop.shape[0] * s))), Image.LANCZOS)
            fr = np.asarray(im)
            frames.append((fr, anchor_x(fr), (ground_y - top) * s))
        anims[name] = frames
    left = max(ax for v in anims.values() for _, ax, _ in v)
    right = max(fr.shape[1] - ax for v in anims.values() for fr, ax, _ in v)
    half = int(np.ceil(max(left, right))) + 4
    cw = 2 * half
    above = max(h for v in anims.values() for _, _, h in v)
    below = max(fr.shape[0] - h for v in anims.values() for fr, _, h in v)
    base = int(np.ceil(above)) + 4
    ch = base + max(4, int(np.ceil(below)) + 4)
    sheet = Image.new("RGBA", (cw * COLUMNS, ch * len(anims)), (0, 0, 0, 0))
    meta = {"cell_w": cw, "cell_h": ch, "baseline_y": base, "columns": COLUMNS, "rows": {}, "frames": {}}
    for r, (name, frames) in enumerate(anims.items()):
        boxes = []
        for c, (fr, ax, h) in enumerate(frames):
            x0, y0 = int(round(c * cw + half - ax)), int(round(base - h + r * ch))
            sheet.alpha_composite(Image.fromarray(fr), (x0, y0))
            # caixa do desenho relativa aos pés (centro x = tronco, y = chão), em px da folha
            boxes.append([x0 - c * cw - half, y0 - r * ch - base, x0 - c * cw - half + fr.shape[1], y0 - r * ch - base + fr.shape[0]])
        meta["rows"][name] = {"row": r, "frames": len(frames)}
        meta["frames"][name] = boxes
    out = ROOT / "assets" / "sprites" / "enemy"
    out.mkdir(parents=True, exist_ok=True)
    sheet.save(out / "oco_sheet.png", optimize=True)
    (out / "oco_sheet.json").write_text(json.dumps(meta, indent=2))
    print("folha do Oco:", sheet.size, {k: v for k, v in meta.items() if k != "frames"})


def build_dummy() -> None:
    rgba = key_color(SRC / "dummy_treino_01.jpg", np.array([0.8, 0.62, 0.38]))
    ys, xs = np.nonzero(rgba[..., 3] > 0)
    im = Image.fromarray(rgba[ys.min():ys.max() + 1, xs.min():xs.max() + 1])
    s = 192 / im.size[1]  # 64 px no jogo com escala 1/3
    im = im.resize((round(im.size[0] * s), 192), Image.LANCZOS)
    im.save(ROOT / "assets" / "sprites" / "enemy" / "dummy_treino.png", optimize=True)
    print("dummy:", im.size)


def crop_alpha(rgba: np.ndarray, pad: int = 2) -> np.ndarray:
    ys, xs = np.nonzero(rgba[..., 3] > 0)
    return rgba[max(ys.min() - pad, 0):ys.max() + 1 + pad, max(xs.min() - pad, 0):xs.max() + 1 + pad]


def save_scaled(rgba: np.ndarray, path: Path, scale: float) -> Image.Image:
    im = Image.fromarray(rgba)
    im = im.resize((max(1, round(im.size[0] * scale)), max(1, round(im.size[1] * scale))), Image.LANCZOS)
    path.parent.mkdir(parents=True, exist_ok=True)
    im.save(path, optimize=True)
    return im


def build_altar() -> None:
    rgba = crop_alpha(key_color(SRC / "altar_descanso_01.jpg", TEAL, MAGENTA, solid_core=True), 0)
    im = save_scaled(rgba, ROOT / "assets" / "sprites" / "world" / "altar_descanso.png", 120 / rgba.shape[0])
    print("altar:", im.size)  # 120 px de altura -> 40 px no jogo com escala 1/3


def build_ui() -> None:
    ui = ROOT / "assets" / "ui"
    # teclas: cada pedra é um pedaço grande separado; vira um arquivo por tecla
    rgba = key_color(SRC / "ui_teclas_01.jpg", TEAL, MAGENTA, solid_core=True)
    lab, num = ndimage.label(rgba[..., 3] > 40, structure=np.ones((3, 3)))
    boxes = [b for b in ndimage.find_objects(lab) if (b[0].stop - b[0].start) > 150]
    boxes.sort(key=lambda b: (round(b[0].start / 200), b[1].start))
    assert len(boxes) == len(KEY_NAMES), f"esperava {len(KEY_NAMES)} teclas, achei {len(boxes)}"
    for name, b in zip(KEY_NAMES, boxes):
        im = save_scaled(rgba[b[0], b[1]], ui / "teclas" / f"tecla_{name}.png", 0.25)
        # versão pequena (24 px) para avisos no mundo: encolher no Godot apaga as linhas da letra
        small = save_scaled(rgba[b[0], b[1]], ui / "teclas" / "pequenas" / f"tecla_{name}.png", 24 / (b[0].stop - b[0].start))
        print(f"tecla_{name}:", im.size, small.size)
    im = save_scaled(crop_alpha(key_color(SRC / "ui_placa_texto_01.jpg", TEAL, MAGENTA, solid_core=True), 0), ui / "placa_texto.png", 0.25)
    print("placa:", im.size)
    im = save_scaled(crop_alpha(key_color(SRC / "logo_ecos_do_abismo_01.jpg", TEAL, MAGENTA, solid_core=True)), ui / "logo_ecos_do_abismo.png", 0.6)
    print("logo:", im.size)


HUD_BAR_H = 24  # altura da moldura da barra na tela (a HUD desenha 1:1, janela 1152x648)
HUD_FILLS = ["vida", "stamina", "mana"]  # ordem das tiras na imagem, de cima para baixo


def build_hud() -> None:
    hud = ROOT / "assets" / "ui" / "hud"
    frame = crop_alpha(key_color(SRC / "hud_moldura_barra_01.jpg", TEAL, MAGENTA, solid_core=True), 0)
    im = save_scaled(frame, hud / "moldura_barra.png", HUD_BAR_H / frame.shape[0])
    print("moldura:", im.size)
    # tiras de preenchimento: três retângulos separados por fundo
    fills = key_color(SRC / "hud_preenchimentos_01.jpg", TEAL, MAGENTA, solid_core=True)
    lab, num = ndimage.label(fills[..., 3] > 128)
    boxes = sorted([b for b in ndimage.find_objects(lab) if (b[1].stop - b[1].start) > 1000], key=lambda b: b[0].start)
    assert len(boxes) == 3, f"esperava 3 tiras, achei {len(boxes)}"
    for name, b in zip(HUD_FILLS, boxes):
        strip = fills[b[0].start + 2:b[0].stop - 2, b[1].start + 2:b[1].stop - 2].copy()
        strip[..., 3] = 255  # o preenchimento é sempre opaco
        im = save_scaled(strip, hud / f"preenchimento_{name}.png", 14 / strip.shape[0])
        print(f"preenchimento_{name}:", im.size)
    im = save_scaled(crop_alpha(key_color(SRC / "hud_medalhao_01.jpg", TEAL, MAGENTA, solid_core=True), 0), hud / "medalhao.png", 1)
    im = im.resize((80, 80), Image.LANCZOS); im.save(hud / "medalhao.png", optimize=True)
    print("medalhao:", im.size)
    icon = crop_alpha(key_color(SRC / "hud_icone_eco_01.jpg", TEAL, MAGENTA))
    im = save_scaled(icon, hud / "icone_eco.png", 36 / icon.shape[0])
    print("icone_eco:", im.size)


def build_amber() -> None:
    """Cura (Âmbar dos Colossos): ícones cheio/gasto da Lasca e o item Veio de Âmbar."""
    rgba = key_color(SRC / "ambar_lasca_icone_01.jpg", EMBER, MAGENTA, solid_core=True)
    lab, num = ndimage.label(rgba[..., 3] > 40, structure=np.ones((3, 3)))
    boxes = sorted([b for b in ndimage.find_objects(lab) if (b[0].stop - b[0].start) > 300], key=lambda b: b[1].start)
    assert len(boxes) == 2, f"esperava 2 lascas, achei {len(boxes)}"
    hud = ROOT / "assets" / "ui" / "hud"
    for name, b in zip(["icone_ambar", "icone_ambar_gasto"], boxes):
        crop = rgba[b[0], b[1]]
        im = save_scaled(crop, hud / f"{name}.png", 30 / crop.shape[0])
        print(name, im.size)
    item = crop_alpha(key_color(SRC / "ambar_veio_item_01.jpg", EMBER, MAGENTA, solid_core=True))
    # 3x o tamanho no mundo (escala 1/3 no Godot, como os outros sprites): ~40 px no jogo
    im = save_scaled(item, ROOT / "assets" / "sprites" / "world" / "ambar_veio.png", 120 / item.shape[0])
    print("ambar_veio:", im.size)


# Ícones das memórias, da esquerda para a direita na imagem; o Coração de Âmbar brilha em âmbar.
MEMORY_ICONS = ["dardo_de_eco", "lanca_cristalina", "olhar_faminto", "folego_do_colosso", "coracao_de_ambar", "fragmento_de_memoria"]
MEMORY_ICON_EMBER = {"coracao_de_ambar"}
MEMORY_ICON_PX = 64


def build_memories() -> None:
    """Ícones das memórias (magias, relíquias, fragmento): um PNG de 64x64 por ícone."""
    teal = key_color(SRC / "memorias_icones.jpg", TEAL, MAGENTA)
    ember = key_color(SRC / "memorias_icones.jpg", EMBER, MAGENTA)
    # junta brilhos e partículas soltas ao objeto mais próximo antes de separar
    mask = ndimage.binary_dilation(teal[..., 3] > 40, iterations=10)
    lab, num = ndimage.label(mask)
    boxes = sorted(ndimage.find_objects(lab), key=lambda b: (b[0].stop - b[0].start) * (b[1].stop - b[1].start), reverse=True)
    boxes = sorted(boxes[:len(MEMORY_ICONS)], key=lambda b: b[1].start)
    out = ROOT / "assets" / "ui" / "memorias"
    out.mkdir(parents=True, exist_ok=True)
    for name, b in zip(MEMORY_ICONS, boxes):
        crop = crop_alpha((ember if name in MEMORY_ICON_EMBER else teal)[b[0], b[1]])
        s = MEMORY_ICON_PX / max(crop.shape[:2])
        im = Image.fromarray(crop).resize((max(1, round(crop.shape[1] * s)), max(1, round(crop.shape[0] * s))), Image.LANCZOS)
        icon = Image.new("RGBA", (MEMORY_ICON_PX, MEMORY_ICON_PX), (0, 0, 0, 0))
        icon.alpha_composite(im, ((MEMORY_ICON_PX - im.size[0]) // 2, (MEMORY_ICON_PX - im.size[1]) // 2))
        icon.save(out / f"icone_{name}.png", optimize=True)
        print(f"icone_{name}", icon.size)


def build_vfx() -> None:
    for file, out_name, n, s in VFX:
        im = Image.fromarray(key_black(SRC / file))
        cw = im.size[0] // n
        im = im.crop((0, 0, cw * n, im.size[1]))
        im = im.resize((round(cw * s) * n, round(im.size[1] * s)), Image.LANCZOS)
        im.save(ROOT / "assets" / "vfx" / out_name, optimize=True)
        print(out_name, im.size)


def build_textures() -> None:
    for name in TEXTURES:
        Image.open(SRC / f"{name}.jpg").convert("RGB").save(ROOT / "assets" / "textures" / f"{name}.png", optimize=True)
        print(name)


# --- Tileset das Ruínas Cinzentas ---------------------------------------------
# As imagens geradas são tiras contínuas (não uma grade de tiles). Aqui elas viram
# texturas no tamanho do jogo x2 (1 tile = 32 px no jogo = 64 px na textura).
# Quem monta as bordas no jogo é o RuinTerrainArt (scripts/world/ruin_terrain_art.gd),
# que lê as células do TileMapLayer e desenha cada quarto de tile a partir destas tiras,
# alinhado com o mundo (por isso as tiras não "cortam" pedras entre tiles vizinhos).
TILE_SRC = 125          # px na imagem original que viram 1 tile (32 px no jogo)
TILE_TEX = 64           # px na textura por tile (2x o tamanho no jogo)
EDGE_SOLID = 36         # px (na textura) da face para dentro que ficam opacos
FLOOR_TOP, CEIL_BOTTOM, WALL_FACE = 94, 405, 375     # linhas medidas nas imagens
CORNERS = [(83, 94), (792, 94), (1082, 280), (1792, 280)]  # canto sup. esq. de cada quina (TL, TR, BL, BR)
PLATFORM_TOP = 117
PLATFORM_PIECES = {"esq": (120, 245), "meio": (664, 1333), "dir": (1755, 1880)}
FILL_DARKEN = 0.42      # o miolo é bem escuro: quem chama atenção é a borda onde se pisa
FILL_DESATURATE = 0.45
TILESET_OUT = ROOT / "assets" / "tilesets" / "ruinas"


def _fade(depth: np.ndarray) -> np.ndarray:
    """Alpha pela distância (na textura) até a face: opaco perto da borda, some até o fim do tile."""
    return np.clip((TILE_TEX - depth) / (TILE_TEX - EDGE_SOLID), 0, 1)


def _resized(rgba: np.ndarray, w: int, h: int) -> np.ndarray:
    return np.asarray(Image.fromarray(rgba).resize((w, h), Image.LANCZOS))


def _save_rgba(rgba: np.ndarray, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(rgba.astype(np.uint8)).save(path, optimize=True)
    print(path.name, rgba.shape[1], "x", rgba.shape[0])


def build_tileset() -> None:
    k = TILE_TEX / TILE_SRC
    # Miolo: textura contínua, escurecida e menos saturada (2000 px -> 8 tiles)
    fill = np.asarray(Image.open(SRC / "ruinas_tile_preenchimento_01.jpg").convert("RGB")).astype(np.float64)
    gray = fill.mean(axis=2, keepdims=True)
    fill = (fill * (1 - FILL_DESATURATE) + gray * FILL_DESATURATE) * FILL_DARKEN
    fill = np.dstack([np.clip(fill, 0, 255), np.full(fill.shape[:2], 255.0)]).astype(np.uint8)
    _save_rgba(_resized(fill, 8 * TILE_TEX, 8 * TILE_TEX), TILESET_OUT / "ruinas_miolo.png")

    # Chão: 1 tile a partir da linha onde se pisa; some para dentro
    floor = key_magenta(SRC / "ruinas_tile_chao_01.jpg")[FLOOR_TOP:FLOOR_TOP + TILE_SRC]
    floor = _resized(floor, round(floor.shape[1] * k), TILE_TEX).copy()
    floor[..., 3] = floor[..., 3] * _fade(np.arange(TILE_TEX))[:, None]
    _save_rgba(floor, TILESET_OUT / "ruinas_chao.png")

    # Teto: 1 tile acima da face de baixo
    ceil = key_magenta(SRC / "ruinas_tile_teto_01.jpg")[CEIL_BOTTOM - TILE_SRC:CEIL_BOTTOM]
    ceil = _resized(ceil, round(ceil.shape[1] * k), TILE_TEX).copy()
    ceil[..., 3] = ceil[..., 3] * _fade(np.arange(TILE_TEX)[::-1])[:, None]
    _save_rgba(ceil, TILESET_OUT / "ruinas_teto.png")

    # Parede: face virada para a direita; a da esquerda é o espelho
    wall = key_magenta(SRC / "ruinas_tile_parede_01.jpg")[:, WALL_FACE - TILE_SRC:WALL_FACE]
    wall = _resized(wall, TILE_TEX, round(wall.shape[0] * k)).copy()
    wall[..., 3] = wall[..., 3] * _fade(np.arange(TILE_TEX)[::-1])[None, :]
    _save_rgba(wall, TILESET_OUT / "ruinas_parede_dir.png")
    _save_rgba(wall[:, ::-1], TILESET_OUT / "ruinas_parede_esq.png")

    # Quinas externas: TL, TR, BL, BR lado a lado; opacas perto das duas faces
    corners_src = key_magenta(SRC / "ruinas_tile_quinas_01.jpg")
    ys, xs = np.mgrid[0:TILE_TEX, 0:TILE_TEX]
    depths = [np.minimum(ys, xs), np.minimum(ys, TILE_TEX - 1 - xs),
              np.minimum(TILE_TEX - 1 - ys, xs), np.minimum(TILE_TEX - 1 - ys, TILE_TEX - 1 - xs)]
    sheet = []
    for (x0, y0), depth in zip(CORNERS, depths):
        c = _resized(corners_src[y0:y0 + TILE_SRC, x0:x0 + TILE_SRC], TILE_TEX, TILE_TEX).copy()
        c[..., 3] = c[..., 3] * _fade(depth)
        sheet.append(c)
    _save_rgba(np.concatenate(sheet, axis=1), TILESET_OUT / "ruinas_quinas.png")

    # Plataforma atravessável: ponta esquerda (1 tile), meio entre duas juntas (5 tiles), ponta direita
    plat = key_magenta(SRC / "ruinas_tile_plataforma_01.jpg")[PLATFORM_TOP:PLATFORM_TOP + TILE_SRC]
    for name, (x0, x1) in PLATFORM_PIECES.items():
        tiles = 5 if name == "meio" else 1
        _save_rgba(_resized(plat[:, x0:x1], tiles * TILE_TEX, TILE_TEX), TILESET_OUT / f"ruinas_plataforma_{name}.png")

    # Textura do TileSet (só no editor; no jogo a arte do RuinTerrainArt cobre): sólido e plataforma
    editor = np.zeros((32, 64, 4), np.uint8)
    editor[:, :32] = (70, 74, 82, 255)
    editor[1:-1, 1:31] = (52, 55, 62, 255)
    editor[:8, 32:] = (176, 150, 90, 255)
    _save_rgba(editor, TILESET_OUT / "ruinas_tiles_editor.png")


# Decoração: (nome do arquivo) na ordem da folha, linha de cima e depois a de baixo
DECOR_NAMES = ["coluna_quebrada", "coluna_caida", "entulho", "rosto_colosso",
               "corrente", "estandarte", "estela_runa", "cristais"]
DECOR_SCALE = 0.5   # na textura; no jogo o Sprite2D usa escala 0.5 (= 0,25 da imagem original)


def build_decor() -> None:
    out = ROOT / "assets" / "sprites" / "world" / "ruinas"
    rgba = key_color(SRC / "ruinas_decoracao_01.jpg", TEAL, MAGENTA, solid_core=True)
    lab, _ = ndimage.label(rgba[..., 3] > 40, structure=np.ones((3, 3)))
    sizes = ndimage.sum(np.ones(lab.shape), lab, index=np.arange(1, lab.max() + 1))
    big = [i + 1 for i, s in enumerate(sizes) if s > 3000]
    boxes = [ndimage.find_objects(lab)[i - 1] for i in big]
    boxes.sort(key=lambda b: (0 if (b[0].start + b[0].stop) / 2 < rgba.shape[0] * 0.5 else 1, b[1].start))
    assert len(boxes) == len(DECOR_NAMES), f"esperava {len(DECOR_NAMES)} objetos, achei {len(boxes)}"
    for name, b in zip(DECOR_NAMES, boxes):
        # pedrinhas soltas perto do objeto entram junto (caixa um pouco maior)
        y0, y1 = max(b[0].start - 12, 0), min(b[0].stop + 12, rgba.shape[0])
        x0, x1 = max(b[1].start - 12, 0), min(b[1].stop + 12, rgba.shape[1])
        im = save_scaled(crop_alpha(rgba[y0:y1, x0:x1], 0), out / f"deco_{name}.png", DECOR_SCALE)
        print(f"deco_{name}", im.size)
    statue = crop_alpha(key_color(SRC / "ruinas_estatua_01.jpg", TEAL, MAGENTA, solid_core=True), 0)
    im = save_scaled(statue, out / "estatua_colosso.png", 0.32)  # ~300 px de altura no jogo (escala 0.5)
    print("estatua_colosso", im.size)


if __name__ == "__main__":
    build_player_sheet()
    build_oco_sheet()
    build_dummy()
    build_altar()
    build_ui()
    build_hud()
    build_amber()
    build_memories()
    build_vfx()
    build_textures()
    build_tileset()
    build_decor()
