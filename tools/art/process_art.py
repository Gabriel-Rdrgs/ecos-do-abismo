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
  - Guardião das Sombras (fundo magenta, destaque teal): assets/sprites/enemy/guardiao_sheet.png
    (+ por código: assets/vfx/guardiao_corte.png e guardiao_onda.png)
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
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "assets" / "source"

STAND_PX = 192   # altura do personagem em pé na folha final
COLUMNS = 6
# (nome da linha na folha, arquivo em assets/source, quadros, altura_em_pe na imagem original
#  [, opções: "EMBER" = recorte com destaque âmbar (padrão TEAL);
#     "AIR" = pose no ar: os quadros mantêm a altura relativa da tira original e o ÚLTIMO
#     quadro fica com os pés na linha de base (os outros podem passar dela, ex.: espada para baixo)])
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
    ("attack_up", "ecovagante_attack_up_tira.jpg", 4, 335),
    ("attack_down", "ecovagante_attack_down_tira.jpg", 3, 725, "AIR"),
    ("pogo", "ecovagante_pogo_tira.jpg", 3, 775, "AIR"),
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
    ("vfx_pogo_ressonancia_tira.jpg", "vfx_pogo_ressonancia.png", 4, 0.25),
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
    # atordoado (postura quebrada): tira de 2000x500, escala menor; quadros 1-2 tranco, 3-4 em laço
    ("stun", "oco_atordoado_tira.jpg", 4, 435, 474),
    # golpe de misericórdia: chão None = cada quadro apoiado na linha de base (o chão da tira "desce");
    # o 6º item ajusta o x de cada quadro (px da tira) para o corpo cair sem "pular" de lugar;
    # o 7º desce o quadro (px da folha): deitado, quem encostava na linha era a espada caída (mais
    # baixa no desenho por causa da perspectiva) e o corpo ficava no ar
    ("mercy_fall", "oco_misericordia_queda_tira.jpg", 5, 440, None, [0, -20, -60, -140, -150], [0, 0, 8, 17, 15]),
    ("mercy_getup", "oco_misericordia_levanta_tira.jpg", 4, 440, None, [-150, -50, 0, 0], [18, 5, 0, 0]),
]
OCO_STAND_PX = 180  # 60 px no jogo com escala 1/3
# Mariposa de Cinza (voa: sem linha de chão). Cada tira veio num tamanho diferente, então cada
# uma tem sua escala (o inseto fica do mesmo tamanho em todas) e o "centro do corpo" de cada
# quadro é achado pelo OLHO (mancha clara) + um deslocamento em px da imagem original.
# (nome, arquivo, quadros, escala, deslocamento olho → centro do corpo)
MOTH_ANIMS = [
    ("hover", "mariposa_hover_tira.jpg", 4, 0.45, (-60, 35)),
    ("windup", "mariposa_aviso_tira.jpg", 3, 0.26, (-105, 60)),
    ("dive", "mariposa_mergulho_tira.jpg", 2, 0.21, (-236, 10)),
    ("hurt_death", "mariposa_dano_morte_tira.jpg", 5, 0.43, (-63, 37)),
    ("stun", "mariposa_atordoada_tira.jpg", 4, 0.45, (-60, 35)),  # atordoada: 1-2 tranco, 3-4 em laço
    # golpe de misericórdia: leva o golpe e cai (deitada no fim) / levanta voo
    # (aqui a poeira clara confunde a busca do olho: em vez do deslocamento, um dict com o chão da tira e,
    #  por quadro, "a" = no ar (centro do desenho no centro da célula) ou "c" = no chão (o chão da tira
    #  fica MOTH_FLOOR_PX abaixo do centro: o corpo dela é um círculo de 9 px, sprite a 1/3))
    ("mercy_fall", "mariposa_misericordia_queda_tira.jpg", 5, 0.45, {"ground": 366, "modes": "aaacc"}),
    ("mercy_getup", "mariposa_misericordia_levanta_tira.jpg", 4, 0.45, {"ground": 448, "modes": "ccaa"}),
]
MOTH_FLOOR_PX = 27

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
    """Cada quadro guarda "drop": quanto o pé do recorte fica ABAIXO da linha de base
    (0 = pés na linha; só as animações "AIR" têm valores diferentes de 0)."""
    anims = {}
    for name, file, n, stand_h, *opts in ANIMS:
        s = STAND_PX / stand_h
        frames = []
        rgba = key_color(SRC / file, EMBER if "EMBER" in opts else TEAL, MAGENTA)
        parts = split_frames(rgba, n, keep_y=True)
        ref_bottom = parts[-1][1] + parts[-1][0].shape[0]
        for crop, top in parts:
            im = Image.fromarray(crop).resize(
                (max(1, round(crop.shape[1] * s)), max(1, round(crop.shape[0] * s))), Image.LANCZOS)
            fr = np.asarray(im)
            drop = round((top + crop.shape[0] - ref_bottom) * s) if "AIR" in opts else 0
            frames.append((fr, anchor_x(fr), drop))
        anims[name] = frames
    left = max(ax for v in anims.values() for _, ax, _ in v)
    right = max(fr.shape[1] - ax for v in anims.values() for fr, ax, _ in v)
    half = int(np.ceil(max(left, right))) + 4
    cw = 2 * half
    above = max(fr.shape[0] - d for v in anims.values() for fr, _, d in v)
    below = max(max(d for v in anims.values() for _, _, d in v), 0)
    base = above + 8
    ch = base + below + 4
    sheet = Image.new("RGBA", (cw * COLUMNS, ch * len(anims)), (0, 0, 0, 0))
    meta = {"cell_w": cw, "cell_h": ch, "baseline_y": base, "columns": COLUMNS, "rows": {}}
    for r, (name, frames) in enumerate(anims.items()):
        for c, (fr, ax, d) in enumerate(frames):
            sheet.alpha_composite(Image.fromarray(fr), (int(round(c * cw + half - ax)), base + d - fr.shape[0] + r * ch))
        meta["rows"][name] = {"row": r, "frames": len(frames)}
    out = ROOT / "assets" / "sprites" / "player"
    sheet.save(out / "ecovagante_sheet.png", optimize=True)
    (out / "ecovagante_sheet.json").write_text(json.dumps(meta, indent=2))
    print("folha do player:", sheet.size, meta)
    build_wake_rows()
    build_player_extra_rows()


# Despertar da sala 0 (8 quadros: cinza → redemoinho → caído → apoiado → ajoelhado → olhando a mão →
# levantando → em pé). A folha tem 6 colunas: os quadros 1–6 vão na linha "wake" e 7–8 na "wake_end",
# no FIM da folha (os números dos quadros das outras animações não mudam).
WAKE_FILE = "ecovagante_despertar_tira.png"
WAKE_FRAMES = 8


def build_wake_rows() -> None:
    """Corta a tira em 8 células iguais e mantém o enquadramento da tira (o personagem não "pula" de
    um quadro para outro): escala e posição vêm do quadro 8 (em pé) — pés na linha de base e tronco
    no meio da célula, como nas outras animações."""
    out = ROOT / "assets" / "sprites" / "player"
    meta = json.loads((out / "ecovagante_sheet.json").read_text())
    for name in ("wake", "wake_end"):
        meta["rows"].pop(name, None)
    base_rows = len(meta["rows"])
    cw, ch, base = meta["cell_w"], meta["cell_h"], meta["baseline_y"]
    old = Image.open(out / "ecovagante_sheet.png").convert("RGBA").crop((0, 0, cw * COLUMNS, ch * base_rows))
    rgba = key_color(SRC / WAKE_FILE, TEAL, MAGENTA)
    cell = rgba.shape[1] / WAKE_FRAMES
    frames = [rgba[:, round(i * cell):round((i + 1) * cell)] for i in range(WAKE_FRAMES)]
    ys, _ = np.nonzero(frames[-1][..., 3] > 40)
    s = STAND_PX / (ys.max() - ys.min())
    feet = ys.max()
    ax = anchor_x(frames[-1])
    sheet = Image.new("RGBA", (cw * COLUMNS, ch * (base_rows + 2)), (0, 0, 0, 0))
    sheet.alpha_composite(old, (0, 0))
    for i, fr in enumerate(frames):
        im = Image.fromarray(fr).resize((round(fr.shape[1] * s), round(fr.shape[0] * s)), Image.LANCZOS)
        r, c = base_rows + i // COLUMNS, i % COLUMNS
        cell_im = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
        cell_im.alpha_composite(im, (round(cw / 2 - ax * s), round(base - feet * s)))
        sheet.alpha_composite(cell_im, (c * cw, r * ch))
    meta["rows"]["wake"] = {"row": base_rows, "frames": COLUMNS}
    meta["rows"]["wake_end"] = {"row": base_rows + 1, "frames": WAKE_FRAMES - COLUMNS}
    sheet.save(out / "ecovagante_sheet.png", optimize=True)
    (out / "ecovagante_sheet.json").write_text(json.dumps(meta, indent=2))
    print("despertar na folha do player: linhas", base_rows, base_rows + 1, "escala %.3f" % s, sheet.size)


# Linhas extras no FIM da folha do player (os números dos quadros antigos não mudam). Todas as tiras
# são 2000x857, na escala do golpe pesado (PLAYER_EXTRA_STAND_H = altura "em pé" equivalente na tira).
# (nome da linha, arquivo, quadros, chão da tira ou None, ajuste x por quadro em px da tira)
#  - chão None: cada quadro com os pés na linha de base (golpe pesado, tudo no chão);
#  - chão = y do chão na tira: quadros no ar ficam no ar (os saltos das cenas de misericórdia).
# x: golpe pesado = tronco medido numa faixa fixa acima dos pés; cenas = mediana do corpo sem a espada
# acesa (a capa puxa para trás igual em todo quadro) + o ajuste à mão.
# 6º item (opcional): altura "em pé" equivalente de uma tira que veio em outra escala.
PLAYER_EXTRA_STAND_H = 430
PLAYER_EXTRA_ROWS = [
    ("attack_heavy", "ecovagante_golpe_pesado_tira.jpg", 6, None, None),
    ("mercy_oco", "ecovagante_misericordia_oco_tira.jpg", 6, 705, [0, 0, 0, 0, 0, 0]),
    ("mercy_mariposa", "ecovagante_misericordia_mariposa_tira.jpg", 6, 705, [0, 0, 0, 0, 0, 0]),
    ("mercy_guardiao", "ecovagante_misericordia_guardiao_tira.jpg", 6, 705, [0, 0, 0, 0, 0, 0]),
    # parry (2000x400, personagem menor): 1 guarda, 2-3 aparou, 4-5 errou; pés na linha de base
    ("parry", "ecovagante_parry_tira.jpg", 5, None, None, 385),
]


def _body_x(fr: np.ndarray) -> float:
    """Mediana x do corpo, sem os pixels da espada (teal forte e claro)."""
    rgb = fr[..., :3].astype(int)
    teal = (rgb[..., 2] > 140) & (rgb[..., 1] > 140) & (rgb[..., 0] < rgb[..., 2] - 40)
    ys, xs = np.nonzero((fr[..., 3] > 40) & ~teal)
    return float(np.median(xs))


def build_player_extra_rows() -> None:
    out = ROOT / "assets" / "sprites" / "player"
    meta = json.loads((out / "ecovagante_sheet.json").read_text())
    for name, *_ in PLAYER_EXTRA_ROWS:
        meta["rows"].pop(name, None)
    base_rows = len(meta["rows"])
    cw, ch, base = meta["cell_w"], meta["cell_h"], meta["baseline_y"]
    old = Image.open(out / "ecovagante_sheet.png").convert("RGBA").crop((0, 0, cw * COLUMNS, ch * base_rows))
    sheet = Image.new("RGBA", (cw * COLUMNS, ch * (base_rows + len(PLAYER_EXTRA_ROWS))), (0, 0, 0, 0))
    sheet.alpha_composite(old, (0, 0))
    for r, (name, file, n, ground, dx, *stand) in enumerate(PLAYER_EXTRA_ROWS):
        s = STAND_PX / (stand[0] if stand else PLAYER_EXTRA_STAND_H)
        row = base_rows + r
        rgba = key_color(SRC / file, TEAL, MAGENTA)
        for c, (crop, top) in enumerate(split_frames(rgba, n, keep_y=True)):
            fr = np.asarray(Image.fromarray(crop).resize(
                (round(crop.shape[1] * s), round(crop.shape[0] * s)), Image.LANCZOS))
            ys, xs = np.nonzero(fr[..., 3] > 40)
            if ground is None:
                feet = ys.max()
                band = (ys > feet - 0.88 * STAND_PX) & (ys < feet - 0.62 * STAND_PX)
                ax = float(np.median(xs[band]))
                y = base - feet
            else:
                ax = _body_x(fr) + dx[c] * s
                y = round(base - (ground - top) * s)
            x = round(cw / 2 - ax)
            if x < 0 or x + fr.shape[1] > cw or y < 0:
                print("  aviso: %s quadro %d passa da célula (x %d..%d, y %d)" % (name, c + 1, x, x + fr.shape[1], y))
            cell_im = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
            cell_im.alpha_composite(Image.fromarray(fr), (x, y))
            sheet.alpha_composite(cell_im, (c * cw, row * ch))
        meta["rows"][name] = {"row": row, "frames": n}
    sheet.save(out / "ecovagante_sheet.png", optimize=True)
    (out / "ecovagante_sheet.json").write_text(json.dumps(meta, indent=2))
    print("linhas extras do player:", [n for n, *_ in PLAYER_EXTRA_ROWS], "a partir da linha", base_rows, sheet.size)


def build_oco_sheet() -> None:
    """Folha do Oco Cinzento. Diferente do player, cada quadro fica na altura em que foi
    desenhado na tira (chao_y), assim ajoelhar/cair na morte não "pula" para o chão."""
    anims = {}
    for name, file, n, stand_h, ground_y, *dx in OCO_ANIMS:
        s = OCO_STAND_PX / stand_h
        rgba = key_color(SRC / file, EMBER)
        if name == "death":
            # espadas caídas ficam abaixo da linha dos pés e "afundariam" no chão do jogo
            rgba = remove_loose_parts(rgba, below_y=725, min_px=5000, max_px=15000)
        frames = []
        for i, (crop, top) in enumerate(split_frames(rgba, n, keep_y=True)):
            im = Image.fromarray(crop).resize(
                (max(1, round(crop.shape[1] * s)), max(1, round(crop.shape[0] * s))), Image.LANCZOS)
            fr = np.asarray(im)
            ground = top + crop.shape[0] if ground_y is None else ground_y
            dy = dx[1][i] if len(dx) > 1 else 0
            frames.append((fr, anchor_x(fr) - (dx[0][i] * s if dx else 0.0), (ground - top) * s - dy))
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


# Guardião das Sombras (chefe). Todas as tiras vieram no mesmo tamanho (2000 x 857) e na mesma escala:
# o cavaleiro em pé mede GUARD_STAND_SRC px. Cada quadro é alinhado pelo pé (o ponto mais baixo do desenho).
# (nome na folha, arquivo, quadros, âncora horizontal: "feet" = pernas, "head" = elmo/ombros)
# O andar tem 8 quadros, em duas tiras (G3a, G3b) e duas linhas (a folha tem 5 colunas): walk + walk_b.
GUARD_ANIMS = [
    ("idle", "guardiao_idle_tira.jpg", 5, "feet"),
    ("walk", "guardiao_andar_a_tira.jpg", 4, "feet"),
    ("turn", "guardiao_virar_tira.jpg", 3, "feet"),
    ("sweep_windup", "guardiao_golpe_largo_aviso_tira.jpg", 5, "feet"),
    ("sweep", "guardiao_golpe_largo_golpe_tira.jpg", 4, "feet",
     [(2, [(1380, 560), (1480, 610), (1580, 680), (1580, 730), (1380, 730)])]),  # ponta da glaive do 3º quadro
    ("sweep_recover", "guardiao_golpe_largo_recupera_tira.jpg", 4, "feet"),
    ("recover", "guardiao_ascendente_recupera_tira.jpg", 3, "feet"),
    ("charge_windup", "guardiao_investida_aviso_tira.jpg", 4, "feet"),
    ("charge", "guardiao_investida_corrida_tira.jpg", 4, "feet"),
    ("charge_stop", "guardiao_investida_freada_tira.jpg", 4, "feet"),
    ("rise_windup", "guardiao_ascendente_aviso_tira.jpg", 4, "feet"),
    ("rise", "guardiao_ascendente_golpe_tira.jpg", 4, "feet"),
    ("backhand", "guardiao_reves_tira.jpg", 4, "feet"),
    ("phase_down", "guardiao_fase_queda_tira.jpg", 5, "head"),
    ("phase_up", "guardiao_fase_levanta_tira.jpg", 5, "feet"),
    ("sink", "guardiao_sombra_afunda_tira.jpg", 5, "feet"),
    ("emerge", "guardiao_sombra_emerge_tira.jpg", 5, "feet"),
    ("hurt", "guardiao_dano_tira.jpg", 3, "feet"),
    ("death_a", "guardiao_morte_a_tira.jpg", 5, "head"),
    ("death_b", "guardiao_morte_b_tira.jpg", 5, "feet"),
    ("stagger", "guardiao_atordoado_tira.jpg", 4, "feet"),  # postura quebrada: 1-2 tranco, 3-4 em laço
    ("mercy_fall", "guardiao_misericordia_queda_tira.jpg", 5, "feet"),  # golpe de misericórdia: cai de joelhos
    ("mercy_getup", "guardiao_misericordia_levanta_tira.jpg", 4, "feet"),  # levanta e retoma a glaive
    ("walk_b", "guardiao_andar_b_tira.jpg", 4, "feet"),  # 2ª metade do andar (G3b); linha nova no fim
]
GUARD_STAND_SRC = 755   # altura do cavaleiro em pé nas tiras (idle)
GUARD_STAND_PX = 192    # na folha (o jogo desenha a 0,5: 96 px = 3 tiles)
GUARD_COLUMNS = 5
# Tiras que vieram em outra escala (2000x500): altura do cavaleiro em pé nelas.
GUARD_STAND_SRC_BY_ANIM = {"stagger": 435, "mercy_fall": 340, "mercy_getup": 445, "walk_b": 446}
# Quadros que descem (px da folha) abaixo do apoio pelo pé: ajoelhado, quem encostava na linha era a
# glaive deitada (mais baixa no desenho por causa da perspectiva) e os joelhos ficavam no ar.
GUARD_DY_BY_ANIM = {"mercy_fall": [0, 0, 6, 24, 20], "mercy_getup": [21, 2, 0, 0]}


def split_frames_cut(rgba: np.ndarray, n: int, thr: int = 40, claims: list = ()) -> list:
    """Separa n quadros de uma tira em que os desenhos quase se encostam (a glaive de um quadro
    entra na faixa do vizinho). O corpo de cada quadro é o maior pedaço que cai na sua faixa; cada
    pedaço solto (glaive, rastro, fumaça) vai para a faixa onde fica o seu centro.
    claims: [(quadro, [(x, y), ...])] — polígonos (em px da tira) cujos pixels são daquele quadro à força,
    para quando dois desenhos se tocam de verdade (ex.: a ponta da glaive no manto do vizinho). Se dois corpos estão grudados
    (um pedaço só), ele é cortado na coluna mais vazia entre eles. Devolve (recorte, x0, y0)."""
    mask = rgba[..., 3] > thr
    lab, num = ndimage.label(mask, structure=np.ones((3, 3)))
    h, w = mask.shape
    cell = w / n
    sizes = np.bincount(lab.ravel(), minlength=num + 1)
    sizes[0] = 0
    slices = ndimage.find_objects(lab)
    centers = [((sl[1].start + sl[1].stop) / 2.0 if sl else -1) for sl in slices]
    # corpo de cada faixa = maior pedaço cujo centro cai nela (ou, se nenhum, o que mais a ocupa)
    bodies = []
    for f in range(n):
        lo, hi = f * cell, (f + 1) * cell
        cand = [c for c in range(1, num + 1) if lo <= centers[c - 1] < hi and sizes[c] >= 0.2 * sizes.max()]
        if not cand:
            band = lab[:, int(lo):int(hi)]
            cnt = np.bincount(band.ravel(), minlength=num + 1)
            cnt[0] = 0
            cand = [int(cnt.argmax())]
        bodies.append(max(cand, key=lambda c: sizes[c]))
    owner = np.full(mask.shape, -1, dtype=int)
    cols = mask.sum(axis=0)
    for f, c in enumerate(bodies):
        shared = [g for g, d in enumerate(bodies) if d == c]
        if len(shared) == 1:
            owner[lab == c] = f
            continue
        if f != shared[0]:
            continue
        # corpos grudados: corta na coluna mais vazia entre os centros de faixa vizinhos
        cuts = [0]
        for g in shared[1:]:
            lo, hi = int((g - 0.35) * cell), int((g + 0.35) * cell)
            cuts.append(lo + int(np.argmin(cols[lo:hi])))
        cuts.append(w)
        sub = lab == c
        xs = np.arange(w)
        for k, g in enumerate(shared):
            owner[sub & ((xs >= cuts[k]) & (xs < cuts[k + 1]))[None, :]] = g
    # pedaços soltos (glaive caída, rastro, fumaça): para a faixa onde fica o centro deles
    for c in range(1, num + 1):
        if c in bodies or slices[c - 1] is None:
            continue
        sl = slices[c - 1]
        sub = lab[sl] == c
        owner[sl][sub] = min(n - 1, int(centers[c - 1] // cell))
    for f, poly in claims:
        pm = Image.new("L", (w, h), 0)
        ImageDraw.Draw(pm).polygon(poly, fill=255)
        owner[(np.asarray(pm) > 0) & mask] = f
    frames = []
    for f in range(n):
        keep = owner == f
        near = (ndimage.binary_dilation(keep, iterations=3) & (owner < 0)) | keep  # borda suave
        fr = rgba.copy()
        fr[..., 3] = np.where(near, fr[..., 3], 0)
        ys2, xs2 = np.nonzero(fr[..., 3] > 0)
        frames.append((fr[ys2.min():ys2.max() + 1, xs2.min():xs2.max() + 1], int(xs2.min()), int(ys2.min())))
    return frames


def _guard_anchor(fr: np.ndarray, mode: str) -> float:
    """x do eixo do corpo no quadro já reduzido. "feet": mediana dos pixels opacos na faixa das canelas
    (a glaive erguida e o manto não puxam o centro); "head": faixa do elmo e dos ombros."""
    ys, xs = np.nonzero(fr[..., 3] > 40)
    bottom = ys.max()
    if mode == "head":
        top, h = ys.min(), bottom - ys.min()
        band = (ys > top + 0.05 * h) & (ys < top + 0.30 * h)
    else:
        band = (ys > bottom - 0.22 * GUARD_STAND_PX) & (ys < bottom - 0.04 * GUARD_STAND_PX)
    return float(np.median(xs[band])) if band.any() else fr.shape[1] / 2.0


def build_guardiao_sheet() -> None:
    """Folha do Guardião das Sombras: uma linha por animação, pés na linha de base de cada célula."""
    anims = {}
    for name, file, n, mode, *claims in GUARD_ANIMS:
        s = GUARD_STAND_PX / GUARD_STAND_SRC_BY_ANIM.get(name, GUARD_STAND_SRC)
        rgba = key_color(SRC / file, TEAL, MAGENTA)
        frames = []
        for crop, _x0, _y0 in split_frames_cut(rgba, n, claims=claims[0] if claims else ()):
            im = Image.fromarray(crop).resize(
                (max(1, round(crop.shape[1] * s)), max(1, round(crop.shape[0] * s))), Image.LANCZOS)
            fr = np.asarray(im)
            frames.append((fr, _guard_anchor(fr, mode)))
        anims[name] = frames
    drop = {name: GUARD_DY_BY_ANIM.get(name, [0] * len(frames)) for name, frames in anims.items()}
    left = max(ax for v in anims.values() for _, ax in v)
    right = max(fr.shape[1] - ax for v in anims.values() for fr, ax in v)
    half = int(np.ceil(max(left, right))) + 4
    cw = 2 * half
    above = max(fr.shape[0] for v in anims.values() for fr, _ in v)
    base = above + 4
    ch = base + 4 + max(max(v) for v in drop.values())
    sheet = Image.new("RGBA", (cw * GUARD_COLUMNS, ch * len(anims)), (0, 0, 0, 0))
    meta = {"cell_w": cw, "cell_h": ch, "baseline_y": base, "columns": GUARD_COLUMNS, "rows": {}}
    for r, (name, frames) in enumerate(anims.items()):
        for c, (fr, ax) in enumerate(frames):
            sheet.alpha_composite(Image.fromarray(fr), (int(round(c * cw + half - ax)), r * ch + base - fr.shape[0] + drop[name][c]))
        meta["rows"][name] = {"row": r, "frames": len(frames)}
    out = ROOT / "assets" / "sprites" / "enemy"
    sheet.save(out / "guardiao_sheet.png", optimize=True)
    (out / "guardiao_sheet.json").write_text(json.dumps(meta, indent=2))
    print("folha do Guardião:", sheet.size, {k: v for k, v in meta.items() if k != "rows"})


def _eye_position(rgba: np.ndarray, x0: int, x1: int) -> tuple | None:
    """Centro da maior mancha clara e pouco saturada entre x0 e x1 (o olho da mariposa)."""
    part = rgba[:, x0:x1]
    rgb = part[..., :3].astype(int)
    pale = (rgb.min(axis=2) > 150) & ((rgb.max(axis=2) - rgb.min(axis=2)) < 55) & (part[..., 3] > 200)
    lab, num = ndimage.label(pale)
    if num == 0:
        return None
    sizes = ndimage.sum(pale, lab, index=np.arange(1, num + 1))
    best = int(np.argmax(sizes)) + 1
    if sizes[best - 1] < 50:
        return None
    ys, xs = np.nonzero(lab == best)
    return (x0 + xs.mean(), ys.mean())


def build_moth_sheet() -> None:
    """Folha da Mariposa: cada quadro fica com o centro do corpo no centro da célula
    (o Sprite2D centralizado gira em volta do corpo no mergulho)."""
    rows = {}
    for name, file, n, s, off in MOTH_ANIMS:
        rgba = key_color(SRC / file, EMBER, MAGENTA)
        cw = rgba.shape[1] / n
        frames = []
        last_rel = None
        for i in range(n):
            x0, x1 = int(round(i * cw)), int(round((i + 1) * cw))
            if isinstance(off, dict):
                cell = rgba[:, x0:x1]
                im = Image.fromarray(cell).resize((max(1, round(cell.shape[1] * s)), max(1, round(cell.shape[0] * s))), Image.LANCZOS)
                fr = np.asarray(im)
                ys, xs = np.nonzero(fr[..., 3] > 40)
                cx = (xs.min() + xs.max()) / 2.0
                cy = (ys.min() + ys.max()) / 2.0 if off["modes"][i] == "a" else off["ground"] * s - MOTH_FLOOR_PX
                frames.append((fr, cx, cy))
                continue
            eye = _eye_position(rgba, x0, x1)
            if eye is None:  # sem olho (fim da morte): mesmo lugar do quadro anterior
                ax, ay = x0 + last_rel[0], last_rel[1]
            else:
                ax, ay = eye[0] + off[0], eye[1] + off[1]
                last_rel = (ax - x0, ay)
            cell = rgba[:, x0:x1]
            im = Image.fromarray(cell).resize((max(1, round(cell.shape[1] * s)), max(1, round(cell.shape[0] * s))), Image.LANCZOS)
            frames.append((np.asarray(im), (ax - x0) * s, ay * s))
        rows[name] = frames
    # célula: cabe tudo em volta do centro do corpo
    def extent(fr, cx, cy):
        ys, xs = np.nonzero(fr[..., 3] > 10)
        return max(cx - xs.min(), xs.max() - cx), max(cy - ys.min(), ys.max() - cy)
    hw = int(np.ceil(max(extent(*f)[0] for v in rows.values() for f in v))) + 2
    hh = int(np.ceil(max(extent(*f)[1] for v in rows.values() for f in v))) + 2
    cw, ch = 2 * hw, 2 * hh
    sheet = Image.new("RGBA", (cw * COLUMNS, ch * len(rows)), (0, 0, 0, 0))
    meta = {"cell_w": cw, "cell_h": ch, "columns": COLUMNS, "rows": {}}
    for r, (name, frames) in enumerate(rows.items()):
        for c, (fr, cx, cy) in enumerate(frames):
            sheet.alpha_composite(Image.fromarray(fr), (int(round(c * cw + hw - cx)), int(round(r * ch + hh - cy))))
        meta["rows"][name] = {"row": r, "frames": len(frames)}
    out = ROOT / "assets" / "sprites" / "enemy"
    sheet.save(out / "mariposa_sheet.png", optimize=True)
    (out / "mariposa_sheet.json").write_text(json.dumps(meta, indent=2))
    print("folha da mariposa:", sheet.size, meta)


def build_guardiao_slash() -> None:
    """Arco do corte da glaive do Guardião (assets/vfx/guardiao_corte.png), desenhado por código.
    Quarto de elipse: a lâmina desce de trás/em cima (esquerda, o ombro) e termina varrendo rente ao
    chão na frente (direita), sem subir de novo: o arco mostra que o golpe é baixo (dá para pular). Miolo off-white envelhecido, borda de dentro teal (o eco), com riscos de rastro.
    O jogo estica/gira o mesmo arco para o golpe largo, o revés e o corte ascendente."""
    w, h = 512, 224
    cx, cy, a, b = w * 0.66, h * 0.10, w * 0.62, h * 0.66   # elipse: o arco é a metade de baixo
    ys, xs = np.mgrid[0:h, 0:w].astype(np.float32)
    nx, ny = (xs - cx) / a, (ys - cy) / b
    r = np.sqrt(nx * nx + ny * ny)
    ang = np.arctan2(ny, nx)                       # 0 = direita, pi/2 = baixo
    a0, a1 = np.radians(176.0), np.radians(62.0)   # de trás/em cima (esquerda) até rente ao chão na frente
    u = np.clip((a0 - ang) / (a0 - a1), 0.0, 1.0)  # 0 no começo do arco, 1 na ponta da frente
    inside = (ang <= a0) & (ang >= a1)
    thick = 0.26 * np.power(u, 0.55) * np.power(1.0 - u, 0.3) + 0.004  # fino atrás, grosso na frente
    d = (r - 1.0) / thick                           # -1 (dentro) .. 1 (fora) na faixa
    band = np.clip(1.0 - np.abs(d), 0.0, 1.0) * inside
    streak = 0.75 + 0.25 * np.sin(r * 140.0 + np.sin(ang * 9.0) * 2.0)   # riscos ao longo do arco
    alpha = np.clip(np.power(band, 0.6) * streak * np.power(u, 0.3) * 1.25, 0.0, 1.0)
    edge = np.clip((d + 1.0) / 2.0, 0.0, 1.0)       # 0 = borda de dentro, 1 = de fora
    bone = np.array([232, 226, 210], np.float32)
    teal = np.array([79, 184, 176], np.float32)
    mix_t = np.clip(1.0 - edge * 1.6, 0.0, 1.0)[..., None] * 0.85
    rgb = bone * (1.0 - mix_t) + teal * mix_t
    out = np.dstack([rgb, np.clip(alpha * 255.0, 0, 255)]).astype(np.uint8)
    path = ROOT / "assets" / "vfx" / "guardiao_corte.png"
    Image.fromarray(out).save(path, optimize=True)
    print(path.name, out.shape[1], "x", out.shape[0])


def build_guardiao_wave() -> None:
    """Onda de energia do golpe largo carregado do Guardião (assets/vfx/guardiao_onda.png), por código.
    Meia-lua em pé ")" que corre para a direita rente ao chão: borda da frente branco-teal forte,
    miolo teal, rastro de fiapos para trás. O jogo espelha para a esquerda."""
    w, h = 192, 256
    ys, xs = np.mgrid[0:h, 0:w].astype(np.float32)
    cy = h * 0.5
    r_out, r_in = h * 0.46, h * 0.50
    c_out, c_in = w * 0.30, w * -0.04            # o círculo de dentro mais para trás: meia-lua
    d_out = np.sqrt((xs - c_out) ** 2 + (ys - cy) ** 2)
    d_in = np.sqrt((xs - c_in) ** 2 + (ys - cy) ** 2)
    shape = np.clip((r_out - d_out) / 6.0, 0, 1) * np.clip((d_in - r_in) / 10.0 + 0.2, 0, 1)
    shape *= (xs > c_out - 4)                    # só a metade da frente
    tip = np.clip(1.0 - np.abs(ys - cy) / (h * 0.46), 0, 1) ** 0.5   # afina nas pontas
    front = np.clip(1.0 - (r_out - d_out) / 14.0, 0, 1)               # 1 na borda da frente
    trail = np.clip((c_out - xs) / (w * 0.30), 0, 1) * (xs < c_out) * np.clip(1 - np.abs(ys - cy) / (h * 0.30), 0, 1)
    wisps = trail * (0.5 + 0.5 * np.sin(ys * 0.35 + xs * 0.05)) ** 3 * np.clip(1 - (c_out - xs) / (w * 0.30), 0, 1)
    alpha = np.clip(shape * tip * (0.75 + 0.6 * front) + wisps * 0.5, 0, 1)
    white = np.array([236, 248, 240], np.float32)
    teal = np.array([79, 184, 176], np.float32)
    k = np.clip(front * shape * 1.2, 0, 1)[..., None]
    rgb = teal * (1 - k) + white * k
    out = np.dstack([rgb, alpha * 255.0]).astype(np.uint8)
    path = ROOT / "assets" / "vfx" / "guardiao_onda.png"
    Image.fromarray(out).save(path, optimize=True)
    print(path.name, w, "x", h)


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

# Ícones da loja do Santuário (um JPG por ícone em assets/source/icones_loja, fundo cinza-escuro liso).
# nome -> pasta em assets/ui.
SHOP_ICONS = {
    "sebo_de_lampadario": "consumiveis",
    "sebo_consagrado": "consumiveis",
    "agulhas_de_cristal": "consumiveis",
    "lamina_sagrada": "memorias",
    "luz_reconfortante": "memorias",
    "leque_de_eco": "memorias",
    "dardo_errante": "memorias",
    "gume_de_eco": "memorias",
    "sede_da_lamina": "memorias",
    "prece_breve": "memorias",
    "ambar_arcano": "memorias",
    "folego_arcano": "memorias",
    "coracao_de_eco": "memorias",
    "promessa_do_parry": "memorias",
    "sede_voraz": "memorias",
    "eco_transbordante": "memorias",
    # objetos dos arcos (aba Objetos do inventário)
    "cinza_do_incensario": "objetos",
    "frasco_de_cristal": "objetos",
    "frasco_com_agua": "objetos",
}
# Sprites de projétil da mesma leva: fonte -> (arquivo, largura, altura); ponta para a direita.
SHOP_VFX = {"agulha_em_voo": ("vfx_agulha_cristal.png", 96, 16)}


def key_flat_bg(path: Path, lo: float = 6.0, hi: float = 40.0) -> np.ndarray:
    """Recorte para fundo liso quase cinza (onde key_color fica instável: o fundo e o cinza
    do modelo quase coincidem). alpha cresce com a distância de cor até o fundo; a cor é
    "des-misturada" do fundo, então o brilho em volta vira semitransparente sem halo cinza.
    Só fica o que toca o objeto principal (some o ruído do JPG no fundo)."""
    p = np.asarray(Image.open(path).convert("RGB")).astype(np.float64)
    bg = border_color(p)
    d = np.linalg.norm(p - bg, axis=2)
    a = np.clip((d - lo) / (hi - lo), 0, 1)
    lab, num = ndimage.label(ndimage.binary_dilation(a > 0.05, iterations=6))
    if num > 1:
        sizes = ndimage.sum(np.ones_like(a), lab, range(1, num + 1))
        a = np.where(lab == 1 + int(np.argmax(sizes)), a, 0.0)
    fg = bg + (p - bg) / np.maximum(a, 0.05)[..., None]
    core = ndimage.binary_erosion(a > 0.95, iterations=3)
    fg = np.where(core[..., None], p, fg)
    return np.dstack([np.clip(fg, 0, 255), a * 255]).astype(np.uint8)


def build_shop_icons() -> None:
    """Ícones das memórias e consumíveis vendidos no Santuário: PNG de 64x64, objeto centrado."""
    for name, folder in SHOP_ICONS.items():
        src = SRC / "icones_loja" / f"{name}.jpg"
        if not src.exists():
            print("falta a imagem:", src.name, "(pulado)")
            continue
        crop = crop_alpha(key_flat_bg(src))
        s = MEMORY_ICON_PX / max(crop.shape[:2])
        im = Image.fromarray(crop).resize((max(1, round(crop.shape[1] * s)), max(1, round(crop.shape[0] * s))), Image.LANCZOS)
        icon = Image.new("RGBA", (MEMORY_ICON_PX, MEMORY_ICON_PX), (0, 0, 0, 0))
        icon.alpha_composite(im, ((MEMORY_ICON_PX - im.size[0]) // 2, (MEMORY_ICON_PX - im.size[1]) // 2))
        out = ROOT / "assets" / "ui" / folder / f"icone_{name}.png"
        icon.save(out, optimize=True)
        print(out.name, icon.size)
    for name, (file, w, h) in SHOP_VFX.items():
        crop = crop_alpha(key_flat_bg(SRC / "icones_loja" / f"{name}.jpg"))
        s = min(w / crop.shape[1], h / crop.shape[0])
        im = Image.fromarray(crop).resize((max(1, round(crop.shape[1] * s)), max(1, round(crop.shape[0] * s))), Image.LANCZOS)
        spr = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        spr.alpha_composite(im, ((w - im.size[0]) // 2, (h - im.size[1]) // 2))
        spr.save(ROOT / "assets" / "vfx" / file, optimize=True)
        print(file, spr.size)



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
TILESET_OUT = ROOT / "assets" / "tilesets" / "ruinas"


def _resized(rgba: np.ndarray, w: int, h: int) -> np.ndarray:
    return np.asarray(Image.fromarray(rgba).resize((w, h), Image.LANCZOS))


def _save_rgba(rgba: np.ndarray, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(rgba.astype(np.uint8)).save(path, optimize=True)
    print(path.name, rgba.shape[1], "x", rgba.shape[0])


# --- Tileset v2: peças "dual grid" pintadas pela IA sobre os moldes (tools/art/terrain_templates.py) ---
DUAL_SOURCES = ["ruinas_terreno_01.jpg", "ruinas_terreno_02.jpg"]
DUAL_MOLD_SIZE = (1536, 1024)   # tamanho do molde: 12 x 8 peças de 128 px
DUAL_CELL = 128                 # px de uma peça no molde
DUAL_TEX = 64                   # px da peça na textura (2 px de textura = 1 px no jogo)
DUAL_MAX_VARIANTS = 24          # colunas do atlas (variações por combinação)
DUAL_MAX_PER_ABOVE = 6          # no máximo 6 variações com o mesmo vizinho de cima
DUAL_MIN_BRIGHTNESS = 0.85      # peça mais escura que 85% da mais clara da mesma combinação sai (a sombra é do shader)
DUAL_PIECES_GD = ROOT / "scripts" / "world" / "ruin_dual_pieces.gd"
# Plataformas (molde_plataformas_01): laje caída, 4 tiles, topo na linha 7 do molde
PLAT2_SOURCE = "ruinas_plataformas_01.jpg"
PLAT2_FALLEN = (512, 896)       # canto sup. esq. da laje caída no molde (x, y)
PLAT2_CHAINED = (512, 0, 1024, 260)  # laje com correntes inteira (vira decoração)


def _dual_mask(piece: np.ndarray) -> int:
    """Bits cima-esq=8, cima-dir=4, baixo-esq=2, baixo-dir=1 (1 = pedra), olhando os 4 quartos da peça."""
    h = piece.shape[0] // 2
    alpha = piece[..., 3].astype(np.float64) / 255
    quarters = [alpha[:h, :h], alpha[:h, h:], alpha[h:, :h], alpha[h:, h:]]
    return sum(8 >> i for i, q in enumerate(quarters) if q.mean() > 0.5)


def build_tileset_v2() -> None:
    """Corta as pinturas M1/M2 em peças de 16 combinações e monta ruinas_dual.png + ruin_dual_pieces.gd."""
    _build_dual([SRC / n for n in DUAL_SOURCES], TILESET_OUT / "ruinas_dual.png", DUAL_PIECES_GD, "RuinDualPieces")
    _build_tileset_v2_extras()


def _build_dual(sources: list, out_png: Path, pieces_gd: Path, class_name: str) -> None:
    """Cada peça guarda também a combinação da peça de CIMA na pintura ("above"): no jogo, quando dá,
    escolhemos uma peça que tinha o mesmo vizinho de cima, para as fiadas de pedra se alinharem."""
    pieces: list[tuple[int, int, np.ndarray]] = []
    for path in sources:
        rgba = _resized(key_magenta(path), *DUAL_MOLD_SIZE)
        cols, rows = DUAL_MOLD_SIZE[0] // DUAL_CELL, DUAL_MOLD_SIZE[1] // DUAL_CELL
        masks = [[_dual_mask(rgba[r * DUAL_CELL:(r + 1) * DUAL_CELL, c * DUAL_CELL:(c + 1) * DUAL_CELL])
                  for c in range(cols)] for r in range(rows)]
        for r in range(rows):
            for c in range(cols):
                if masks[r][c] == 0:
                    continue
                above = masks[r - 1][c] if r > 0 else -1
                crop = rgba[r * DUAL_CELL:(r + 1) * DUAL_CELL, c * DUAL_CELL:(c + 1) * DUAL_CELL]
                pieces.append((masks[r][c], above, _resized(crop, DUAL_TEX, DUAL_TEX)))
    # A IA às vezes escurece o meio dos blocos por conta própria: no jogo isso vira um xadrez.
    def brightness(img: np.ndarray) -> float:
        opaque = img[..., 3] > 128
        return float(img[..., :3][opaque].mean()) if opaque.any() else 0.0
    brightest: dict[int, float] = {}
    for mask, _, img in pieces:
        brightest[mask] = max(brightest.get(mask, 0.0), brightness(img))
    pieces = [pc for pc in pieces if brightness(pc[2]) >= DUAL_MIN_BRIGHTNESS * brightest[pc[0]]]
    by_mask: dict[int, list] = {}
    for mask, above, img in pieces:
        group = by_mask.setdefault(mask, [])
        same_above = sum(1 for a, _ in group if a == above)
        if len(group) < DUAL_MAX_VARIANTS and same_above < DUAL_MAX_PER_ABOVE:
            group.append((above, img))
    missing = [m for m in range(1, 16) if m not in by_mask]
    assert not missing, f"faltam combinações {missing}"
    atlas = np.zeros((16 * DUAL_TEX, DUAL_MAX_VARIANTS * DUAL_TEX, 4), np.uint8)
    meta: list[str] = []
    for mask, group in sorted(by_mask.items()):
        for i, (above, img) in enumerate(group):
            atlas[mask * DUAL_TEX:(mask + 1) * DUAL_TEX, i * DUAL_TEX:(i + 1) * DUAL_TEX] = img
            meta.append(f"\tVector3i({mask}, {above}, {i}),")
    _save_rgba(atlas, out_png)
    rel = out_png.relative_to(ROOT).as_posix()
    pieces_gd.write_text(
        "# GERADO por tools/art/process_art.py: não edite à mão.\n"
        f"class_name {class_name}\n\n"
        f"## Peças do atlas {rel}: (combinação, combinação de cima na pintura, coluna).\n"
        "## A combinação também é a linha do atlas. Bits: cima-esq 8, cima-dir 4, baixo-esq 2, baixo-dir 1 (1 = pedra).\n"
        "## \"De cima\" = -1 quando a peça estava na primeira linha da pintura.\n"
        f"const TEX_SIZE: int = {DUAL_TEX}\n"
        "const PIECES: Array[Vector3i] = [\n" + "\n".join(meta) + "\n]\n")
    print(out_png.stem, {m: len(g) for m, g in sorted(by_mask.items())})


def _build_tileset_v2_extras() -> None:
    # Plataforma atravessável: laje caída cortada em ponta esq., 2 meios e ponta dir. (1 tile cada)
    plat = _resized(key_magenta(SRC / PLAT2_SOURCE), *DUAL_MOLD_SIZE)
    x0, y0 = PLAT2_FALLEN
    for i, name in enumerate(["esq", "meio1", "meio2", "dir"]):
        crop = plat[y0:y0 + DUAL_CELL, x0 + i * DUAL_CELL:x0 + (i + 1) * DUAL_CELL]
        _save_rgba(_resized(crop, DUAL_TEX, DUAL_TEX), TILESET_OUT / f"ruinas_laje_{name}.png")
    # Laje com correntes inteira: decoração (fica por cima de 4 tiles de plataforma, topo na linha 2 do molde)
    # Textura do TileSet (só no editor; no jogo a arte do RuinTerrainArt cobre): sólido e plataforma
    editor = np.zeros((32, 64, 4), np.uint8)
    editor[:, :32] = (70, 74, 82, 255)
    editor[1:-1, 1:31] = (52, 55, 62, 255)
    editor[:8, 32:] = (176, 150, 90, 255)
    _save_rgba(editor, TILESET_OUT / "ruinas_tiles_editor.png")
    x0, y0, x1, y1 = PLAT2_CHAINED
    chained = crop_alpha(plat[y0:y1, x0:x1], 0)
    save_scaled(chained, ROOT / "assets" / "sprites" / "world" / "ruinas" / "deco_laje_correntes.png", 0.5)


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


# --- Espinhos das Ruínas -------------------------------------------------------
# A IA entregou uma tira contínua (não 4 peças). Aqui ela vira uma textura que emenda
# consigo mesma: as pontas se misturam numa faixa de SPIKES_OVERLAP px. Textura em 2x do
# jogo (SPIKES_TEX_HEIGHT 76 = 38 px no jogo); o Spikes._draw repete a tira alinhada ao mundo.
SPIKES_SOURCE = "ruinas_espinhos_tira.jpg"
SPIKES_OVERLAP = 140
SPIKES_TEX_HEIGHT = 76


def build_spikes() -> None:
    rgba = key_color(SRC / SPIKES_SOURCE, TEAL, MAGENTA, solid_core=True).astype(np.float64)
    rows = np.where((rgba[..., 3] > 40).any(axis=1))[0]
    rgba = rgba[rows.min():]
    w, o = rgba.shape[1], SPIKES_OVERLAP
    t = np.linspace(0.0, 1.0, o)[None, :, None]
    tail, head = rgba[:, w - o:], rgba[:, :o]
    # mistura com alpha pré-multiplicado (não escurece nem clareia a emenda)
    pm_tail = np.dstack([tail[..., :3] * tail[..., 3:] / 255, tail[..., 3:]])
    pm_head = np.dstack([head[..., :3] * head[..., 3:] / 255, head[..., 3:]])
    mix = pm_tail * (1 - t) + pm_head * t
    a = mix[..., 3:]
    mix = np.dstack([mix[..., :3] * 255 / np.maximum(a, 1e-3), a])
    loop = np.concatenate([mix, rgba[:, o:w - o]], axis=1)
    scale = SPIKES_TEX_HEIGHT / loop.shape[0]
    out = _resized(np.clip(loop, 0, 255).astype(np.uint8), round(loop.shape[1] * scale), SPIKES_TEX_HEIGHT)
    _save_rgba(out, ROOT / "assets" / "sprites" / "world" / "ruinas" / "espinhos_tira.png")


# Colosso semienterrado (docs/05_ai_handoffs/arquivo/prompts_arte_colossos.md): pintado sobre o molde de 10 x 12 tiles.
# A IA não entrega no tamanho exato, então a escala vem dos próprios degraus: topo do capuz (linha 0) e topo
# do pilar da mão (linha 6) medidos na imagem. Saída a 2x (64 px por tile): 640 x 768, desenhada em 320 x 384.
# fonte -> textura; a variação "_b" é opcional (o 2º colosso usa a 1ª arte enquanto ela não existir)
COLOSSUS_SOURCES = [("colosso_enterrado.jpg", "colosso_enterrado.png"), ("colosso_enterrado_b.jpg", "colosso_enterrado_b.png")]
COLOSSUS_TILE_OUT = 64
COLOSSUS_TILES = (10, 12)
COLOSSUS_HAND_COL = 7.0   # coluna (em tiles) do meio do pilar da mão no molde


def build_colossus() -> None:
    for source, texture in COLOSSUS_SOURCES:
        for ext in (".jpg", ".png", ".jpeg"): # a IA às vezes entrega PNG
            path = SRC / (Path(source).stem + ext)
            if path.exists():
                _build_colossus_one(path, texture)
                break


def _build_colossus_one(source: Path, texture: str) -> None:
    rgba = key_color(source, TEAL, MAGENTA, solid_core=True)
    solid = rgba[..., 3] > 128
    top = int(np.nonzero(solid.any(axis=1))[0].min())                    # topo do capuz = linha 0
    w = rgba.shape[1]
    hand_x = int(w * COLOSSUS_HAND_COL / COLOSSUS_TILES[0])
    hand_top = int(np.nonzero(solid[:, hand_x])[0].min())                # topo do pilar = linha 6
    tile = (hand_top - top) / 6.0
    bottom = round(top + COLOSSUS_TILES[1] * tile)                        # chão da sala (linha 12)
    crop = rgba[top:bottom, :round(COLOSSUS_TILES[0] * tile)]
    out = _resized(crop, COLOSSUS_TILES[0] * COLOSSUS_TILE_OUT, COLOSSUS_TILES[1] * COLOSSUS_TILE_OUT).copy()
    # o pé da arte tem que encostar no chão: a pintura às vezes termina alguns px acima da linha 12;
    # estica a última linha opaca de cada coluna até embaixo (senão o colosso parece flutuar)
    h = out.shape[0]
    for x in range(out.shape[1]):
        rows = np.nonzero(out[:, x, 3] > 128)[0]
        if rows.size and rows.max() > h * 0.85 and rows.max() < h - 1:
            out[rows.max() + 1:, x] = out[rows.max(), x]
    # a pilha de entulho chega cortada reta na borda direita: desfaz em declive de pedras soltas no
    # último tile (suave no começo, para o topo do entulho continuar pisável; íngreme no fim).
    # O Colossus tira a colisão do contorno da imagem, então o declive também vale para o player.
    t = COLOSSUS_TILE_OUT
    rng = np.random.default_rng(7)
    x0 = round(COLOSSUS_TILES[0] * t - 1.0 * t)
    rubble_top = int(np.median([np.nonzero(out[:, x, 3] > 128)[0].min() for x in range(x0 - t, x0)]))
    for x in range(x0, out.shape[1]):
        k = (x - x0) / (out.shape[1] - 1 - x0)
        cut = rubble_top + int(k ** 2.2 * (h - rubble_top) + rng.integers(-4, 5) * k)
        cut = min(cut, h - 1)
        out[:cut, x, 3] = 0
        out[cut:cut + 3, x, 3] = (out[cut:cut + 3, x, 3] * 0.6).astype(np.uint8)
    print("%s: tile na imagem = %.1f px" % (source.name, tile))
    _save_rgba(out, ROOT / "assets" / "sprites" / "world" / "ruinas" / texture)


# --- Beiral de parede: plataforma atravessável presa na parede, com escora diagonal embaixo ---
# Recortado da referência do desenvolvedor (assets/source/ruinas_beiral_ref.jpg, fundo magenta).
LEDGE_SOURCE = "ruinas_beiral_ref.jpg"
LEDGE_BEAM_BOX = (340, 499, 836, 561)     # viga do beiral esquerdo (a ponta livre fica à direita)
LEDGE_BRACE_BOX = (340, 527, 580, 560)    # fiada de tijolos da viga: vira a escora inclinada
LEDGE_SCALE = 0.625                       # 2 px de textura = 1 px no jogo (viga com ~20 px de altura)


def build_ledge() -> None:
    rgba = key_color(SRC / LEDGE_SOURCE, TEAL, MAGENTA, solid_core=True)
    for box, name in ((LEDGE_BEAM_BOX, "ruinas_beiral_viga.png"), (LEDGE_BRACE_BOX, "ruinas_beiral_escora.png")):
        crop = rgba[box[1]:box[3], box[0]:box[2]]
        w, h = round(crop.shape[1] * LEDGE_SCALE), round(crop.shape[0] * LEDGE_SCALE)
        _save_rgba(_resized(crop, w, h), ROOT / "assets" / "tilesets" / "ruinas" / name)


# --- Arte de habilidade (tela "Nova habilidade"): medalhão com o Eco-Vagante no golpe da habilidade ---
ABILITY_SIZE = 512


def build_ability_art() -> None:
    """Medalhão do Dash: disco escuro com aro dourado gasto e runas, o Eco-Vagante no quadro do dash
    no meio, rastro de ecos teal atrás e riscos de velocidade. Montado a partir da folha do player."""
    from PIL import ImageDraw, ImageFilter
    import json, math
    sheet = Image.open(ROOT / "assets/sprites/player/ecovagante_sheet.png").convert("RGBA")
    meta = json.loads((ROOT / "assets/sprites/player/ecovagante_sheet.json").read_text())
    cw, ch = meta["cell_w"], meta["cell_h"]
    row = meta["rows"]["dash"]["row"]
    frame = sheet.crop((1 * cw, row * ch, 2 * cw, (row + 1) * ch))
    frame = frame.crop(frame.getbbox())
    n = ABILITY_SIZE
    c = n / 2
    img = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # halo teal atrás do disco
    halo = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    ImageDraw.Draw(halo).ellipse((26, 26, n - 26, n - 26), fill=(60, 210, 200, 150))
    img.alpha_composite(halo.filter(ImageFilter.GaussianBlur(22)))
    # disco escuro com degradê (cinza frio no meio, preto desbotado na borda)
    disc = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    dd = ImageDraw.Draw(disc)
    for i in range(60):
        r = 200 - i * 2.6
        k = i / 59
        col = (int(18 + 34 * k), int(22 + 40 * k), int(28 + 44 * k), 255)
        dd.ellipse((c - r, c - r, c + r, c + r), fill=col)
    img.alpha_composite(disc)
    # aro dourado gasto, com runas (marcas) em volta
    gold, gold_dark = (176, 146, 84, 255), (92, 72, 40, 255)
    d.ellipse((c - 214, c - 214, c + 214, c + 214), outline=gold_dark, width=14)
    d.ellipse((c - 210, c - 210, c + 210, c + 210), outline=gold, width=6)
    d.ellipse((c - 186, c - 186, c + 186, c + 186), outline=gold_dark, width=3)
    for k in range(24):
        a = k / 24 * math.tau
        r0, r1 = (190, 204) if k % 3 else (184, 206)
        d.line((c + r0 * math.cos(a), c + r0 * math.sin(a), c + r1 * math.cos(a), c + r1 * math.sin(a)),
               fill=gold, width=3 if k % 3 else 5)
    # riscos de velocidade (teal), da esquerda para a direita
    streaks = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    sd = ImageDraw.Draw(streaks)
    rng = np.random.default_rng(3)
    for _ in range(22):
        y = c + rng.uniform(-110, 110)
        x0 = c + rng.uniform(-175, -60)
        length = rng.uniform(60, 170)
        sd.line((x0, y, x0 + length, y), fill=(120, 240, 230, int(rng.uniform(70, 170))), width=int(rng.integers(2, 5)))
    img.alpha_composite(streaks.filter(ImageFilter.GaussianBlur(1.2)))
    # o Eco-Vagante no dash + ecos (cópias teal translúcidas) atrás
    target_h = 250
    fr = frame.resize((round(frame.width * target_h / frame.height), target_h), Image.LANCZOS)
    fx, fy = int(c - fr.width / 2 + 24), int(c - fr.height / 2 + 6)
    alpha = np.asarray(fr)[..., 3]
    for i, (dx, a) in enumerate(((-150, 55), (-104, 85), (-60, 125))):
        ghost = np.zeros((fr.height, fr.width, 4), np.uint8)
        ghost[..., 0], ghost[..., 1], ghost[..., 2] = 70, 220, 210
        ghost[..., 3] = (alpha.astype(np.float32) * a / 255).astype(np.uint8)
        img.alpha_composite(Image.fromarray(ghost).filter(ImageFilter.GaussianBlur(2)), (fx + dx, fy))
    glow = np.zeros((fr.height, fr.width, 4), np.uint8)
    glow[..., 0], glow[..., 1], glow[..., 2], glow[..., 3] = 140, 255, 240, alpha
    img.alpha_composite(Image.fromarray(glow).filter(ImageFilter.GaussianBlur(7)), (fx, fy))
    img.alpha_composite(fr, (fx, fy))
    # só o que fica dentro do aro (o halo pode vazar um pouco)
    mask = Image.new("L", (n, n), 0)
    ImageDraw.Draw(mask).ellipse((8, 8, n - 8, n - 8), fill=255)
    out = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    out.paste(img, (0, 0), mask)
    out_path = ROOT / "assets" / "ui" / "habilidades" / "habilidade_dash.png"
    _save_rgba(np.asarray(out), out_path)


# --- Fundo em camadas (parallax) das Ruínas --------------------------------------
# Prompts em docs/05_ai_handoffs/prompts_arte_parallax.md. C1–C3 vêm em magenta: o fundo vira
# transparente e as bordas esquerda/direita são misturadas (faixa de PARALLAX_BLEND px) para a
# camada repetir sem costura. C4 (frente) vira peças soltas. Cena: scenes/world/ruin_backdrop.tscn.
PARALLAX_OUT = ROOT / "assets" / "textures" / "parallax"
PARALLAX_LAYERS = [("fundo_c1_longe", "ruinas_longe"), ("fundo_c2_meio", "ruinas_meio"), ("fundo_c3_perto", "ruinas_perto")]
PARALLAX_BLEND = 300


def make_tileable(rgba: np.ndarray, band: int) -> np.ndarray:
    """Tira `band` px da direita e mistura com o começo: a borda direita do resultado continua
    na esquerda (mistura em alpha pré-multiplicado, para o fundo transparente não sujar a cor)."""
    f = rgba.astype(np.float64)
    a = f[..., 3:4] / 255.0
    pre = np.concatenate([f[..., :3] * a, a], axis=2)
    w = f.shape[1]
    out = pre[:, : w - band].copy()
    t = (np.arange(band) / band)[None, :, None]
    out[:, :band] = pre[:, :band] * t + pre[:, w - band:] * (1.0 - t)
    alpha = out[..., 3:4]
    rgb = out[..., :3] / np.maximum(alpha, 1e-4)
    return np.dstack([np.clip(rgb, 0, 255), alpha * 255]).astype(np.uint8)


def build_parallax() -> None:
    for src, out in PARALLAX_LAYERS:
        rgba = key_color(SRC / f"{src}.jpg", TEAL, MAGENTA, solid_core=True)
        _save_rgba(make_tileable(rgba, PARALLAX_BLEND), PARALLAX_OUT / f"{out}.png")
    build_ruins_very_far()
    sky = np.asarray(Image.open(SRC / "fundo_c0_ceu.jpg").convert("RGBA"))
    _save_rgba(make_tileable(sky, PARALLAX_BLEND), PARALLAX_OUT / "ceu.png")
    # C4: três silhuetas separadas por colunas vazias -> uma textura por peça
    front = key_color(SRC / "fundo_c4_frente.jpg", TEAL, MAGENTA, solid_core=True)
    cols = front[..., 3].max(axis=0) > 40
    labels, n = ndimage.label(cols)
    names = ["frente_coluna", "frente_corrente", "frente_cabeca"]
    for i in range(1, n + 1):
        xs = np.where(labels == i)[0]
        if xs.size < 80 or i > len(names):
            continue
        piece = front[:, xs[0]: xs[-1] + 1]
        _save_rgba(crop_alpha(piece), PARALLAX_OUT / f"{names[i - 1]}.png")


def build_ruins_very_far() -> None:
    """C1b das Ruínas (penhascos, brilho do Abismo, a torre do Santuário): veio em 1920x1080, vai para o
    tamanho das outras camadas (2000x1125) antes de emendar."""
    rgba = _despill(key_color(SRC / "fundo_c1b_muito_longe.jpg", TEAL, MAGENTA, solid_core=True))
    _save_rgba(make_tileable(_resized(rgba, 2000, 1125), PARALLAX_BLEND), PARALLAX_OUT / "ruinas_muito_longe.png")



# --- Parede falsa desmoronando (arte do desenvolvedor, assets/source/parede_falsa_quebra.jpg, fundo magenta) ---
# 6 quadros lado a lado: inteira, rachada, partindo, explodindo, ruindo, monte de entulho.
# Cada quadro é recortado numa célula de 330 px centrada no pilar (o pilar tem 182 px de largura)
# e reduzido para o pilar ficar com 64 px (2x do jogo: 32 px = 1 tile). Saída: folha de 6 quadros.
WALL_BREAK_SOURCE = "parede_falsa_quebra.jpg"
WALL_BREAK_CENTERS = [165, 498, 831, 1165, 1500, 1835]
WALL_BREAK_CELL = 330
WALL_BREAK_PILLAR = 182
WALL_BREAK_PILLAR_OUT = 64


def _key_magenta_grey(path: Path) -> np.ndarray:
    """Fundo magenta com desenho cinza (pedra, poeira): P = a*cinza + (1-a)*magenta.
    O quanto o pixel é "mais vermelho/azul que verde" dá a parte de fundo; sem tom rosa na poeira."""
    p = np.asarray(Image.open(path).convert("RGB")).astype(np.float64)
    bg = 1.0 - np.clip((np.minimum(p[..., 0], p[..., 2]) - p[..., 1]) / 255.0, 0, 1)
    a = np.clip((bg - 0.12) / 0.88, 0, 1)
    k = (1.0 - bg)[..., None] * MAGENTA
    fg = (p - k) / np.maximum(bg, 0.05)[..., None]
    fg = np.clip(fg, 0, 255)
    # o que sobrou de rosa vira cinza (média dos canais)
    fg = np.where((a < 0.95)[..., None], fg.mean(axis=2, keepdims=True).repeat(3, axis=2), fg)
    return np.dstack([fg, a * 255]).astype(np.uint8)


def _soften_box(crop: np.ndarray, top: int, ramp: float = 60.0) -> None:
    """O quadro 5 veio com a poeira dentro de um retângulo (bordas retas). Apaga devagar a poeira
    (só o translúcido; pedra opaca fica) perto das laterais da célula e do topo do retângulo."""
    h, w = crop.shape[:2]
    x = np.arange(w)[None, :]
    y = np.arange(h)[:, None]
    rx = np.clip(np.minimum(x, w - 1 - x) / ramp, 0, 1)
    ry = np.clip((y - top) / ramp, 0, 1)
    mask = np.minimum(rx, ry)
    a = crop[..., 3].astype(np.float64)
    soft = a < 0.85 * 255
    crop[..., 3] = np.where(soft, a * mask, a).astype(np.uint8)


def build_wall_break() -> None:
    rgba = _key_magenta_grey(SRC / WALL_BREAK_SOURCE)
    h = rgba.shape[0]
    f = WALL_BREAK_PILLAR_OUT / WALL_BREAK_PILLAR
    fw, fh = round(WALL_BREAK_CELL * f), round(h * f)
    sheet = np.zeros((fh, fw * len(WALL_BREAK_CENTERS), 4), dtype=np.uint8)
    for i, cx in enumerate(WALL_BREAK_CENTERS):
        x0 = max(0, cx - WALL_BREAK_CELL // 2)
        crop = np.zeros((h, WALL_BREAK_CELL, 4), dtype=np.uint8)
        part = rgba[:, x0:x0 + WALL_BREAK_CELL]
        crop[:, :part.shape[1]] = part
        if i == 4:
            _soften_box(crop, top=705)
        sheet[:, i * fw:(i + 1) * fw] = _resized(crop, fw, fh)
    _save_rgba(sheet, ROOT / "assets" / "sprites" / "world" / "ruinas" / "parede_falsa_quebra.png")


ICON_DIR = ROOT / "assets" / "ui" / "icone"
ICON_SIZES = [256, 128, 64, 48, 32, 24, 16]
ICON_SMALL = 32  # deste tamanho para baixo: só o medalhão com o cristal (o busto vira borrão)


def _glow(rgba: Image.Image, radius: float, strength: float, color: tuple | None = None) -> Image.Image:
    """Brilho: desfoca o alfa (ou a cor) e devolve uma camada para somar por cima."""
    from PIL import ImageFilter
    src = rgba if color is None else Image.new("RGBA", rgba.size, color + (0,))
    if color is not None:
        src.putalpha(rgba.getchannel("A"))
    g = src.filter(ImageFilter.GaussianBlur(radius))
    a = np.asarray(g).astype(np.float64)
    a[..., 3] = np.clip(a[..., 3] * strength, 0, 255)
    return Image.fromarray(a.astype(np.uint8), "RGBA")


def _add(base: Image.Image, light: Image.Image) -> Image.Image:
    """Soma a luz (cor × alfa) por cima, como luz; o alfa da base cresce para caber o brilho."""
    b = np.asarray(base).astype(np.float64)
    l = np.asarray(light).astype(np.float64)
    k = l[..., 3:4] / 255.0
    rgb = np.clip(b[..., :3] + l[..., :3] * k, 0, 255)
    a = np.clip(np.maximum(b[..., 3], l[..., 3]), 0, 255)
    return Image.fromarray(np.dstack([rgb, a]).astype(np.uint8), "RGBA")


def build_game_icon() -> None:
    """Ícone do jogo (.exe e janela): o medalhão rúnico da HUD com o busto do Eco-Vagante (olhos e
    runa do peito acesos) dentro, o capuz saindo do círculo e um halo teal em volta.
    Tamanhos pequenos (<= 32 px) usam só o medalhão com o cristal, que lê melhor."""
    from PIL import ImageDraw, ImageFilter
    N = 1024
    c = N / 2
    med_src = Image.fromarray(key_color(SRC / "hud_medalhao_01.jpg", TEAL, MAGENTA, solid_core=True), "RGBA")
    # medalhão: centro 511,5 e raio 434 na fonte; raio interno (dentro das runas) ~290
    scale = 448 / 434
    med = med_src.resize((round(1024 * scale), round(1024 * scale)), Image.LANCZOS)
    off = round(c - 511.5 * scale)
    r_out = 434 * scale
    r_in = 288 * scale

    def disc(r: float, blur: float = 0) -> Image.Image:
        m = Image.new("L", (N, N), 0)
        ImageDraw.Draw(m).ellipse((c - r, c - r, c + r, c + r), fill=255)
        return m.filter(ImageFilter.GaussianBlur(blur)) if blur else m

    # 1. halo teal atrás do aro
    icon = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    halo = Image.new("RGBA", (N, N), (60, 230, 210, 0))
    halo.putalpha(disc(r_out + 18, 22).point(lambda v: int(v * 0.85)))
    icon.alpha_composite(halo)
    # 2. medalhão
    layer = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    layer.alpha_composite(med, (off, off))
    icon.alpha_composite(layer)
    # 3. miolo: pedra bem escura com uma luz teal atrás da cabeça (cobre o cristal)
    yy, xx = np.mgrid[0:N, 0:N].astype(np.float64)
    d_head = np.hypot(xx - c, (yy - (c - 60)) * 0.9) / r_in
    glow = np.clip(1.0 - d_head, 0, 1) ** 1.6
    stone = np.asarray(layer).astype(np.float64)[..., :3] * 0.22
    inner = stone + glow[..., None] * np.array([40.0, 190.0, 175.0])
    inner_img = Image.fromarray(np.dstack([np.clip(inner, 0, 255), np.full((N, N), 255.0)]).astype(np.uint8), "RGBA")
    inner_img.putalpha(disc(r_in, 2))
    icon.alpha_composite(inner_img)

    # 4. busto (vista de frente da referência): cabeça e peito
    ref = Image.fromarray(key_color(SRC / "ecovagante_referencia_01.jpg", TEAL, MAGENTA), "RGBA")
    bust = ref.crop((1322 + 96, 40, 1322 + 476, 410))
    bw = 700
    bust = bust.resize((bw, round(bust.height * bw / bust.width)), Image.LANCZOS)
    bx = round(c - bw / 2 + 4)
    by = round(c - r_in - 110)  # o capuz sai acima do círculo, por cima das runas
    bl = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    bl.alpha_composite(bust, (bx, by))
    # máscara: dentro do círculo, ou acima do meio (o capuz pode passar por cima das runas e do aro)
    mask = np.asarray(disc(r_in - 2, 1.5)).astype(np.float64) / 255.0
    top = np.clip((c - 60 - yy) / 50.0, 0, 1)
    keep = np.maximum(mask, top)
    arr = np.asarray(bl).astype(np.float64)
    arr[..., 3] *= keep
    bl = Image.fromarray(arr.astype(np.uint8), "RGBA")
    # contraluz teal em volta da silhueta (dentro do círculo) e sombra para descolar o capuz do aro
    back = _glow(bl, 26, 1.4, (70, 235, 215))
    back_arr = np.asarray(back).astype(np.float64)
    back_arr[..., 3] *= np.asarray(disc(r_in, 3)).astype(np.float64) / 255.0
    icon = _add(icon, Image.fromarray(back_arr.astype(np.uint8), "RGBA"))
    shadow = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    shadow.putalpha(bl.getchannel("A").filter(ImageFilter.GaussianBlur(12)).point(lambda v: int(v * 0.85)))
    icon.alpha_composite(shadow, (0, 8))
    icon.alpha_composite(bl)
    # 5. olhos e runa do peito brilham (bloom só nos pixels teal fortes)
    b = np.asarray(bl).astype(np.float64)
    teal = (b[..., 1] > 150) & (b[..., 2] > 140) & (b[..., 0] < 150) & (b[..., 3] > 100)
    hot = np.zeros((N, N, 4))
    hot[teal] = [90, 255, 235, 255]
    hot_img = Image.fromarray(hot.astype(np.uint8), "RGBA")
    icon = _add(icon, _glow(hot_img, 8, 1.5))
    icon = _add(icon, _glow(hot_img, 30, 1.3))

    ICON_DIR.mkdir(parents=True, exist_ok=True)
    big = icon.crop(icon.getbbox())
    side = max(big.size)
    sq = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    sq.alpha_composite(big, ((side - big.width) // 2, (side - big.height) // 2))

    # versão pequena: medalhão original com o cristal e um halo curto
    small = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    halo2 = Image.new("RGBA", (N, N), (60, 230, 210, 0))
    halo2.putalpha(disc(r_out + 10, 14).point(lambda v: int(v * 0.7)))
    small.alpha_composite(halo2)
    small.alpha_composite(layer)
    small = small.crop(small.getbbox())

    images = []
    for size in ICON_SIZES:
        src = small if size <= ICON_SMALL else sq
        im = src.resize((size, size), Image.LANCZOS)
        if size <= 64:
            im = im.filter(ImageFilter.UnsharpMask(1, 60, 0))
        images.append(im)
        if size in (256, 64, 32):
            im.save(ICON_DIR / ("icone_%d.png" % size))
    images[0].save(ICON_DIR / "icone.ico", sizes=[(s, s) for s in ICON_SIZES], append_images=images[1:])
    print("icone", ICON_SIZES)


VISION_SRC = SRC / "visao"
VISION_OUT = ROOT / "assets" / "cutscenes" / "visao"
# camada: (cor de destaque do brilho, centralizar o desenho no quadro?)
VISION_LAYERS = {
    "visao_v2_colossos": (TEAL, False),
    "visao_v3_eco_perfeito": (TEAL, True),
    "visao_v5_colossos_caidos": (EMBER, False),
}


def build_vision_layers() -> None:
    """Camadas da visão (sala 9) geradas sobre magenta: recorta o fundo e salva no mesmo
    tamanho (16:9) em assets/cutscenes/visao. O Eco Perfeito é recentralizado, porque a
    cutscene o escala a partir do centro da tela."""
    for name, (accent, center) in VISION_LAYERS.items():
        src = VISION_SRC / (name + ".png")
        if not src.exists():
            continue
        rgba = key_color(src, accent, MAGENTA)
        if center:
            ys, xs = np.nonzero(rgba[..., 3] > 8)
            part = rgba[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
            out = np.zeros_like(rgba)
            y0 = (rgba.shape[0] - part.shape[0]) // 2
            x0 = (rgba.shape[1] - part.shape[1]) // 2
            out[y0:y0 + part.shape[0], x0:x0 + part.shape[1]] = part
            rgba = out
        Image.fromarray(rgba, "RGBA").save(VISION_OUT / (name + ".png"), optimize=True)
        print("visao", name)



# --- Santuário das Almas (arte do dev em assets/source/santuario/, prompts em prompts_arte_santuario*.md) ---
SANT_SRC = SRC / "santuario"
SANT_TILES = ROOT / "assets" / "tilesets" / "santuario"
SANT_SPRITES = ROOT / "assets" / "sprites" / "world" / "santuario"
SANT_PIECES_GD = ROOT / "scripts" / "world" / "santuario_dual_pieces.gd"
# Nas pinturas T1–T3 (2000 x 1333), 1 tile do molde = 128 px do molde = 166,7 px da pintura; a textura
# fica em 2x do jogo (64 px por tile): 64 / 166,7.
SANT_TILE_SCALE = 64 / (128 * 2000 / 1536)
SANT_LEDGE_BEAM_BOX = (333, 498, 836, 556)     # beiral da esquerda: a laje (ponta livre à direita)
SANT_LEDGE_BRACKET_BOX = (333, 552, 580, 754)  # o suporte de lótus embaixo dela, encostado na parede


def build_santuario_tileset() -> None:
    """Piso, parede e teto (T1, T2), lajes atravessáveis e beiral (T3) do Santuário."""
    _build_dual([SANT_SRC / "santuario_terreno_01.jpg", SANT_SRC / "santuario_terreno_02.jpg"],
                SANT_TILES / "santuario_dual.png", SANT_PIECES_GD, "SantuarioDualPieces")
    plat = _resized(key_magenta(SANT_SRC / "santuario_plataformas_01.jpg"), *DUAL_MOLD_SIZE)
    x0, y0 = PLAT2_FALLEN
    for i, name in enumerate(["esq", "meio1", "meio2", "dir"]):
        crop = plat[y0:y0 + DUAL_CELL, x0 + i * DUAL_CELL:x0 + (i + 1) * DUAL_CELL]
        _save_rgba(_resized(crop, DUAL_TEX, DUAL_TEX), SANT_TILES / f"santuario_laje_{name}.png")
    full = key_color(SANT_SRC / "santuario_plataformas_01.jpg", TEAL, MAGENTA, solid_core=True)
    for box, name in ((SANT_LEDGE_BEAM_BOX, "santuario_beiral_viga.png"),
                      (SANT_LEDGE_BRACKET_BOX, "santuario_beiral_suporte.png")):
        crop = full[box[1]:box[3], box[0]:box[2]]
        w, h = round(crop.shape[1] * SANT_TILE_SCALE), round(crop.shape[0] * SANT_TILE_SCALE)
        _save_rgba(_resized(crop, w, h), SANT_TILES / name)


def _unpink(rgba: np.ndarray, max_hole: int = 4000) -> np.ndarray:
    """Vidro de lanterna que a IA deixou magenta (o fundo vazou): vira vidro escuro e opaco (lanterna
    apagada). Pega o que sobrou rosado e os buracos pequenos fechados pelo desenho (as vidraças)."""
    rgb = rgba[..., :3].astype(np.int32)
    out = rgba.copy()
    pink = (rgb[..., 0] - rgb[..., 1] > 25) & (rgb[..., 2] - rgb[..., 1] > 25) & (rgba[..., 3] > 0)
    solid = rgba[..., 3] > 128
    holes = ndimage.binary_fill_holes(solid) & ~solid
    lab, n = ndimage.label(holes)
    if n:
        sizes = ndimage.sum(np.ones(lab.shape), lab, index=np.arange(1, n + 1))
        small = np.isin(lab, np.nonzero(sizes < max_hole)[0] + 1)
        pink |= small
    out[pink, :3] = (38, 34, 36)
    out[pink, 3] = 255
    return out


def _sheet_objects(path: Path, min_px: int = 3000) -> tuple[np.ndarray, list]:
    """Recorta a folha (fundo magenta) e devolve os objetos grandes da esquerda para a direita."""
    rgba = key_color(path, TEAL, MAGENTA, solid_core=True)
    lab, _ = ndimage.label(rgba[..., 3] > 40, structure=np.ones((3, 3)))
    sizes = ndimage.sum(np.ones(lab.shape), lab, index=np.arange(1, lab.max() + 1))
    boxes = [b for b, n in zip(ndimage.find_objects(lab), sizes) if n > min_px]
    boxes.sort(key=lambda b: b[1].start)
    return rgba, boxes


def _save_game_px(rgba: np.ndarray, name: str, game_h: float) -> None:
    """Salva com altura de 2x `game_h` (o jogo desenha a textura com metade do tamanho)."""
    rgba = crop_alpha(rgba, 0)
    h = round(game_h * 2)
    w = max(1, round(rgba.shape[1] * h / rgba.shape[0]))
    _save_rgba(_resized(rgba, w, h), SANT_SPRITES / name)


def build_santuario_props() -> None:
    # A1: elevador (só a laje; as correntes são do jogo), painel trancado e com a chave, trava
    rgba, boxes = _sheet_objects(SANT_SRC / "elevador_folha.jpg")
    assert len(boxes) == 4, f"elevador: esperava 4 objetos, achei {len(boxes)}"
    platform = rgba[boxes[0]]
    cover = (platform[..., 3] > 40).mean(axis=1)
    top = int(np.argmax(cover > 0.6))
    slab = platform[top:]
    _save_rgba(_resized(crop_alpha(slab, 0), 320, round(320 * slab.shape[0] / slab.shape[1])),
               SANT_SPRITES / "elevador_plataforma.png")
    _save_game_px(rgba[boxes[1]], "elevador_painel.png", 56)
    _save_game_px(rgba[boxes[2]], "elevador_painel_chave.png", 56)
    _save_game_px(rgba[boxes[3]], "elevador_trava.png", 48)
    # A2, A3, A5: alçapão (4 tiles de largura), sino, altar da Âncora principal
    hatch = crop_alpha(key_color(SANT_SRC / "alcapao_selado.jpg", TEAL, MAGENTA, solid_core=True), 0)
    _save_rgba(_resized(hatch, 256, round(256 * hatch.shape[0] / hatch.shape[1])), SANT_SPRITES / "alcapao.png")
    _save_game_px(key_color(SANT_SRC / "sino.jpg", TEAL, MAGENTA, solid_core=True), "sino.png", 168)
    altar = crop_alpha(key_color(SANT_SRC / "altar_ancora_principal.jpg", TEAL, MAGENTA, solid_core=True), 0)
    _save_rgba(_resized(altar, 256, round(256 * altar.shape[0] / altar.shape[1])), SANT_SPRITES / "altar_ancora_principal.png")
    # A4: lugares dos NPCs (sem a faixa de piso que a IA pôs embaixo: o chão é o da sala)
    rgba, boxes = _sheet_objects(SANT_SRC / "lugares_npcs.jpg")
    assert len(boxes) == 4, f"lugares: esperava 4 objetos, achei {len(boxes)}"
    for b, (name, h) in zip(boxes, [("capela", 60), ("leitoril", 62), ("banca", 92), ("forja", 52)]):
        obj = _unpink(rgba[b][:-26])
        _save_game_px(obj, f"lugar_{name}.png", h)


SANT_PARALLAX = [("fundo_c1_muito_longe", "santuario_muito_longe"), ("fundo_c2_vale", "santuario_vale"),
                 ("fundo_c3_santuario", "santuario_meio"), ("fundo_c4_claustro", "santuario_perto")]


def _despill(rgba: np.ndarray) -> np.ndarray:
    """Tira o rosa do fundo que a IA misturou na névoa e nos contornos: onde a cor tem mais vermelho E
    azul que verde (rosa/lilás, que não existe nesta paleta), baixa os dois até perto do verde."""
    out = rgba.astype(np.int16)
    m = np.minimum(out[..., 0], out[..., 2])
    spill = np.clip(m - out[..., 1] - 6, 0, None)
    out[..., 0] -= spill
    out[..., 2] -= spill
    return out.clip(0, 255).astype(np.uint8)


def build_santuario_parallax() -> None:
    for src, out in SANT_PARALLAX:
        rgba = key_color(SANT_SRC / f"{src}.jpg", TEAL, MAGENTA, solid_core=True)
        if src == "fundo_c4_claustro":
            rgba = _unpink(rgba)
        rgba = _despill(rgba)
        _save_rgba(make_tileable(rgba, PARALLAX_BLEND), PARALLAX_OUT / f"{out}.png")
    sky = np.asarray(Image.open(SANT_SRC / "fundo_c0_ceu_amanhecer.jpg").convert("RGBA"))
    _save_rgba(make_tileable(sky, PARALLAX_BLEND), PARALLAX_OUT / "santuario_ceu.png")
    # C5: coluna, lanterna e os dois panos (um objeto só) -> uma textura por peça
    rgba, boxes = _sheet_objects(SANT_SRC / "fundo_c5_frente.jpg")
    assert len(boxes) == 4, f"frente: esperava 4 objetos, achei {len(boxes)}"
    column, lantern, cloth_a, cloth_b = boxes
    cloths = (slice(0, max(cloth_a[0].stop, cloth_b[0].stop)), slice(cloth_a[1].start, cloth_b[1].stop))
    for b, name in ((column, "santuario_frente_coluna"), (lantern, "santuario_frente_lanterna"), (cloths, "santuario_frente_panos")):
        _save_rgba(crop_alpha(rgba[b]), PARALLAX_OUT / f"{name}.png")


# A8: folha de decoração. Ordem na folha: no chão (esquerda -> direita) e pendurados (esquerda -> direita).
SANT_DECO_FLOOR = [("deco_velas", 30), ("deco_lampiao", 92), ("deco_peregrino", 66), ("deco_bacia_lotus", 40),
                   ("deco_cajados", 56), ("deco_sino_caido", 34)]
SANT_DECO_HANGING = [("deco_estandarte", 100), ("deco_sineta", 64)]


def build_santuario_decor() -> None:
    rgba = key_color(SANT_SRC / "decoracao.jpg", TEAL, MAGENTA, solid_core=True)
    rgba = _despill(_unpink(rgba))
    # tira as linhas finas de chão/teto que a IA desenhou: só fica o que tem 9 px de altura ou mais
    solid = rgba[..., 3] > 40
    core = ndimage.binary_opening(solid, structure=np.ones((9, 1)))
    rgba[..., 3] = np.where(ndimage.binary_dilation(core, iterations=2) & solid, rgba[..., 3], 0)
    # agrupa as peças de um objeto (cajados + lápide, sino + telhas) juntando o que está a menos de 30 px
    lab, _ = ndimage.label(ndimage.binary_dilation(rgba[..., 3] > 40, iterations=15))
    sizes = ndimage.sum(rgba[..., 3] > 40, lab, index=np.arange(1, lab.max() + 1))
    boxes = [b for b, n in zip(ndimage.find_objects(lab), sizes) if n > 3000]
    hanging = sorted([b for b in boxes if b[0].start < 400], key=lambda b: b[1].start)
    floor = sorted([b for b in boxes if b[0].start >= 400], key=lambda b: b[1].start)
    assert len(floor) == len(SANT_DECO_FLOOR) and len(hanging) == len(SANT_DECO_HANGING), \
        f"decoração: esperava 6 + 2 objetos, achei {len(floor)} + {len(hanging)}"
    for box, (name, game_h) in zip(floor + hanging, SANT_DECO_FLOOR + SANT_DECO_HANGING):
        piece = rgba[box].copy()
        piece[..., 3] = np.where(lab[box] == lab[box][piece[..., 3] > 40][0], piece[..., 3], 0) # só este objeto
        _save_game_px(piece, f"{name}.png", game_h)


def build_santuario() -> None:
    build_santuario_tileset()
    build_santuario_props()
    build_santuario_parallax()
    build_santuario_decor()


# --- Mapa pintado (Gemini sobre os moldes de tools/map/build_map_molds.gd) ---
MAP_SRC = SRC / "mapa"
MAP_MOLDS = SRC / "moldes"
MAP_OUT = ROOT / "assets" / "ui" / "mapa"
MAP_LAYOUT_GD = ROOT / "scripts" / "ui" / "map_art_layout.gd"
MAP_AREAS = ["ruinas", "santuario", "vila", "cavernas", "pantano"]
MAP_ICONS = ["ancora_acesa", "ancora_apagada", "voce", "porta", "trancada", "elevador",
             "alcapao", "lapide", "destino", "nota", "segredo", "mercador"]


def _fill_holes_blur(rgb: np.ndarray, hole: np.ndarray, sigma: float) -> np.ndarray:
    """Preenche `hole` com a média borrada do que está em volta (convolução normalizada), várias vezes
    com raio crescente até cobrir tudo: vira papel liso sem o desenho das salas."""
    out = rgb.astype(np.float64)
    known = (~hole).astype(np.float64)
    todo = hole.copy()
    s = sigma
    while todo.any():
        w = ndimage.gaussian_filter(known, s)
        acc = np.dstack([ndimage.gaussian_filter(out[..., c] * known, s) for c in range(3)])
        ok = todo & (w > 1e-3)
        out[ok] = acc[ok] / w[ok][:, None]
        todo &= ~ok
        s *= 2
    return out


def _kill_pink_halo(rgba: np.ndarray) -> np.ndarray:
    """Brilho/borda meio transparente que ficou rosado (o fundo magenta misturado): some."""
    out = rgba.copy()
    rgb = out[..., :3].astype(np.int16)
    spill = np.minimum(rgb[..., 0], rgb[..., 2]) - rgb[..., 1]
    pink = (spill > 25) | ((spill > 10) & (out[..., 3] < 230))
    out[pink, 3] = 0
    return _despill(out)


def build_map_art() -> None:
    """Para cada área: `papel` (a pintura sem as salas: o fundo), `completo` (a pintura inteira, recortada
    sala a sala pelo jogo) e `tinta` (o mapa cru só com a tinta, papel transparente: o rascunho).
    Tudo no tamanho do molde, então a escala do .json do molde vale para as três. Gera também
    scripts/ui/map_art_layout.gd com essa escala, os ícones e as peças da moldura."""
    import json
    MAP_OUT.mkdir(parents=True, exist_ok=True)
    layout = {}
    for area in MAP_AREAS:
        meta = json.loads((MAP_MOLDS / f"mapa_{area}_molde.json").read_text())
        w, h = meta["size"]
        mold = np.asarray(Image.open(MAP_MOLDS / f"mapa_{area}_molde.png").convert("L"))
        full = np.asarray(Image.open(MAP_SRC / f"mapa_{area}_completo.jpg").convert("RGB").resize((w, h), Image.LANCZOS))
        raw = np.asarray(Image.open(MAP_SRC / f"mapa_{area}_cru.jpg").convert("RGB").resize((w, h), Image.LANCZOS))
        # papel: tira as salas (e a sombra/hachura em volta). A borda do buraco é irregular, a cor vem da
        # média em volta e a textura (fibra, manchas) é copiada de outro pedaço de papel vazio.
        rng = np.random.default_rng(7)
        dist = ndimage.distance_transform_edt(mold >= 250)
        wobble = ndimage.gaussian_filter(rng.normal(0, 1, (h, w)), 18) * 18 * 25
        rooms = dist < (w * 0.035 + wobble)
        low = _fill_holes_blur(ndimage.gaussian_filter(full.astype(np.float64), (20, 20, 0)), rooms, 60.0)
        detail = full.astype(np.float64) - ndimage.gaussian_filter(full.astype(np.float64), (20, 20, 0))
        detail = np.clip(detail, -18, 18)  # só a fibra e manchas leves, nada de traço
        energy = ndimage.gaussian_filter(np.abs(detail).mean(axis=2), 12)
        inner = np.zeros((h, w), bool)
        inner[int(h * 0.08):int(h * 0.92), int(w * 0.06):int(w * 0.94)] = True  # longe da borda rasgada
        plain = ~rooms & inner & (energy < np.percentile(energy[~rooms & inner], 55))
        plain = ndimage.binary_erosion(plain, iterations=6)
        fill_detail = np.zeros_like(detail)
        todo = rooms.copy()
        shifts = [(0, w // 3), (0, -w // 3), (h // 3, 0), (-h // 3, 0), (h // 3, w // 3), (-h // 3, -w // 3),
                  (h // 3, -w // 3), (-h // 3, w // 3), (0, w // 2), (0, -w // 2), (h // 2, 0), (-h // 2, 0)]
        shifts += [(int(dy), int(dx) * 2) for dy, dx in rng.integers(-h // 2, h // 2, (40, 2))]
        for dy, dx in shifts:
            src_known = np.roll(plain, (-dy, -dx), axis=(0, 1))
            ok = todo & src_known
            fill_detail[ok] = np.roll(detail, (-dy, -dx), axis=(0, 1))[ok]
            todo &= ~ok
        paper = np.where(rooms[..., None], low + fill_detail * 0.8, full.astype(np.float64))
        Image.fromarray(paper.clip(0, 255).astype(np.uint8)).save(MAP_OUT / f"mapa_{area}_papel.jpg", quality=90)
        Image.fromarray(full).save(MAP_OUT / f"mapa_{area}_completo.jpg", quality=92)
        # tinta: o quanto cada pixel é mais escuro que o papel em volta vira opacidade
        lum = raw.astype(np.float64).mean(axis=2)
        local = ndimage.maximum_filter(ndimage.median_filter(lum, 9), 25)
        local = ndimage.gaussian_filter(local, 8)
        a = np.clip((local - lum) / np.maximum(local * 0.55, 1) - 0.06, 0, 1) / 0.94
        ink = np.dstack([np.full((h, w), c) for c in (52, 38, 28)] + [a * 255]).astype(np.uint8)
        Image.fromarray(ink).save(MAP_OUT / f"mapa_{area}_tinta.png", optimize=True)
        layout[area] = (meta["px_per_tile"], meta["margin"], meta["world_top_left"], (w, h))
        print("mapa", area, w, "x", h)

    # ícones: grade 4 x 3 de células 500 x 500; o nome escrito embaixo de cada um fica de fora
    sheet = _kill_pink_halo(key_color(MAP_SRC / "mapa_icones.jpg", TEAL, MAGENTA, solid_core=True))
    cw, ch = sheet.shape[1] // 4, sheet.shape[0] // 3
    for i, name in enumerate(MAP_ICONS):
        x, y = (i % 4) * cw, (i // 4) * ch
        cell = sheet[y:y + int(ch * 0.79), x:x + cw].copy()
        lab, n = ndimage.label(cell[..., 3] > 40, structure=np.ones((3, 3)))
        if n:  # só a maior peça (e o que estiver colado nela): tira restos da letra
            sizes = ndimage.sum(np.ones(lab.shape), lab, index=np.arange(1, n + 1))
            keep = ndimage.binary_dilation(lab == int(np.argmax(sizes)) + 1, iterations=12)
            cell[~keep, 3] = 0
        icon = crop_alpha(cell, 2)
        s = 64 / max(icon.shape[:2])
        _save_rgba(_resized(icon, max(1, round(icon.shape[1] * s)), max(1, round(icon.shape[0] * s))), MAP_OUT / f"icone_{name}.png")

    # moldura: 4 cantos, a cartela do título, a rosa dos ventos e um trecho de borda
    rgba, boxes = _sheet_objects(MAP_SRC / "mapa_moldura.jpg", 20000)
    rgba = _kill_pink_halo(rgba)
    H, W = rgba.shape[:2]
    pieces = {}
    for b in boxes:
        cy, cx = (b[0].start + b[0].stop) / 2, (b[1].start + b[1].stop) / 2
        bw, bh = b[1].stop - b[1].start, b[0].stop - b[0].start
        if bw > W * 0.4:
            name = "cartela" if cy < H / 2 else "borda"
        elif abs(cx - W / 2) < W * 0.15:
            name = "rosa"
        else:
            name = "canto_" + ("c" if cy < H / 2 else "b") + ("e" if cx < W / 2 else "d")
        pieces[name] = crop_alpha(rgba[b], 2)
    for name, img in pieces.items():
        s = 0.5
        _save_rgba(_resized(img, round(img.shape[1] * s), round(img.shape[0] * s)), MAP_OUT / f"moldura_{name}.png")

    lines = ["# GERADO por tools/art/process_art.py (build_map_art). Não edite à mão.",
             "class_name MapArtLayout", "",
             "## Pintura do mapa por área: px da textura por tile, margem (px) e canto do mundo (px) que fica",
             "## no canto da margem. px da textura = margem + (mundo - canto) / 32 * px_por_tile.",
             "const AREAS := {"]
    for area, (ppt, margin, wtl, size) in layout.items():
        lines.append(f'\t"{area}": {{"ppt": {float(ppt)}, "margin": Vector2({margin[0]}, {margin[1]}), '
                     f'"world_top_left": Vector2({wtl[0]}, {wtl[1]}), "size": Vector2({size[0]}, {size[1]})}},')
    lines += ["}", "", 'const DIR := "res://assets/ui/mapa/"', ""]
    MAP_LAYOUT_GD.write_text("\n".join(lines))
    print("pecas da moldura:", sorted(pieces))


# --- Cálamo, o Cartógrafo (docs/05_ai_handoffs/prompts_arte_calamo.md) ---
CALAMO_SRC = SRC / "calamo"
NPC_SPRITES = ROOT / "assets" / "sprites" / "npc"
CALAMO_SHEET_GD = ROOT / "scripts" / "npc" / "calamo_sheet.gd"
CALAMO_STAND_PX = 124  # em pé, do chapéu à bota, na folha (2x: 62 px no jogo, um pouco menor que o Vagante)


def _strip_frames(name: str, n: int) -> list:
    rgba = _kill_pink_halo(key_color(CALAMO_SRC / name, TEAL, MAGENTA, solid_core=True))
    return [crop_alpha(f, 0) for f in split_frames(rgba, n)]


def build_calamo() -> None:
    """Três linhas numa folha só, célula e âncora (o chão) iguais para todas:
    0 desenhando (4, sentado, a mochila no chão), 1 susto (3), 2 falando (4, em pé, mochila nas costas).
    Sentado, o alinhamento é pela borda esquerda (o saco de dormir no chão não se mexe); em pé, pelas botas."""
    draw = _strip_frames("calamo_desenhando_tira.jpg", 4)
    jump = _strip_frames("calamo_susto_tira.jpg", 3)
    talk = _strip_frames("calamo_falando_tira.jpg", 4)
    s_jump = CALAMO_STAND_PX / jump[2].shape[0]               # o 3º do susto está em pé
    s_draw = s_jump * jump[0].shape[0] / draw[0].shape[0]     # o 1º do susto = sentado como no desenho
    s_talk = CALAMO_STAND_PX / float(np.median([f.shape[0] for f in talk]))

    def scaled(frames, sc):
        return [_resized(f, max(1, round(f.shape[1] * sc)), max(1, round(f.shape[0] * sc))) for f in frames]

    draw, jump, talk = scaled(draw, s_draw), scaled(jump, s_jump), scaled(talk, s_talk)
    seat_x = round(draw[0].shape[1] * 0.45)  # a âncora fica a esta distância da borda esquerda, sentado

    def boots_x(f):
        rows = f[int(f.shape[0] * 0.9):, :, 3] > 100
        xs = np.nonzero(rows.any(axis=0))[0]
        return int((xs.min() + xs.max()) / 2)

    rows = [[(f, seat_x) for f in draw], [(f, seat_x) for f in jump], [(f, boots_x(f)) for f in talk]]
    left = max(ax for r in rows for _, ax in r) + 2
    right = max(f.shape[1] - ax for r in rows for f, ax in r) + 2
    up = max(f.shape[0] for r in rows for f, _ in r) + 2
    cw, ch = left + right, up
    sheet = np.zeros((ch * 3, cw * 4, 4), np.uint8)
    for ri, r in enumerate(rows):
        for fi, (f, ax) in enumerate(r):
            x0, y0 = fi * cw + left - ax, ri * ch + up - f.shape[0]
            sheet[y0:y0 + f.shape[0], x0:x0 + f.shape[1]] = f
    _save_rgba(_depink(sheet, (0.72, 0.8, 0.8)), NPC_SPRITES / "calamo.png")  # lentes dos óculos

    # objetos: 3 folhas, o tinteiro e as 3 marcas da Lira (do mais nítido ao mais gasto)
    rgba, boxes = _sheet_objects(CALAMO_SRC / "calamo_objetos.jpg", 20000)
    rgba = _kill_pink_halo(rgba)
    top = sorted([b for b in boxes if b[0].start < rgba.shape[0] / 2], key=lambda b: b[1].start)
    bottom = sorted([b for b in boxes if b[0].start >= rgba.shape[0] / 2], key=lambda b: b[1].start)
    names = ["folha_1", "folha_2", "folha_3", "tinteiro"]
    widths = [44, 44, 40, 20]  # 2x a largura no jogo
    for b, name, w in zip(top, names, widths):
        _save_game_w(crop_alpha(rgba[b], 0), NPC_SPRITES / f"calamo_{name}.png", w)
    for i, b in enumerate(bottom):
        _save_game_w(crop_alpha(rgba[b], 0), NPC_SPRITES / f"marca_lira_{i + 1}.png", 64)

    CALAMO_SHEET_GD.parent.mkdir(parents=True, exist_ok=True)
    CALAMO_SHEET_GD.write_text("\n".join([
        "# GERADO por tools/art/process_art.py (build_calamo). Não edite à mão.",
        "class_name CalamoSheet", "",
        "## Folha assets/sprites/npc/calamo.png: 4 colunas x 3 linhas, a folha tem 2x o tamanho do jogo.",
        f"const CELL := Vector2({cw}, {ch})",
        "## Ponto da célula que fica no chão (onde o nó do Cálamo está).",
        f"const ANCHOR := Vector2({left}, {up})",
        "## nome -> [linha, quadros]",
        f'const ROWS := {{"desenhando": [0, {len(draw)}], "susto": [1, {len(jump)}], "falando": [2, {len(talk)}]}}',
        ""]))
    print("calamo: celula", cw, "x", ch)


# --- NPCs do Santuário: Liriel e Elowen (docs/05_ai_handoffs/prompts_arte_npcs_santuario.md) ---
# Três tiras por NPC: parado (loop), notou o jogador (a última pose é a 1ª da conversa), falando (loop).
NPC_ROWS = {
    "liriel": {"stand_px": 132, "tint": (1.0, 0.86, 0.6), "rows": [("rezando", 4), ("levanta", 3), ("falando", 4)]},
    "elowen": {"stand_px": 126, "rows": [("lendo", 4), ("fecha", 3), ("falando", 4)]},
}


def _body(f: np.ndarray) -> np.ndarray:
    """Máscara do maior pedaço (o corpo), sem as folhas soltas, a fumaça e o incensário no chão."""
    lab, n = ndimage.label(f[..., 3] > 100, structure=np.ones((3, 3)))
    if n == 0:
        return f[..., 3] > 100
    sizes = ndimage.sum(np.ones(lab.shape), lab, index=np.arange(1, n + 1))
    return lab == int(np.argmax(sizes)) + 1


def _head_x(f: np.ndarray) -> int:
    """x do meio da cabeça: o corpo nos 10% de cima. A cabeça fica parada entre os quadros (sem tremer)."""
    m = _body(f)
    ys = np.nonzero(m.any(axis=1))[0]
    top = m[ys.min():ys.min() + max(2, int((ys.max() - ys.min()) * 0.1))]
    xs = np.nonzero(top.any(axis=0))[0]
    return int((xs.min() + xs.max()) / 2)


def _body_h(f: np.ndarray) -> int:
    ys = np.nonzero(_body(f).any(axis=1))[0]
    return int(ys.max() - ys.min())


def _depink(rgba: np.ndarray, tint: tuple) -> np.ndarray:
    """Brilhos e vidros semitransparentes pegam o magenta do fundo (o incensário da Liriel, as lentes do
    Cálamo). O que ficou rosado vira a cor `tint` (0..1), com o mesmo brilho."""
    out = rgba.copy()
    c = out[..., :3].astype(np.float32)
    r, g, b = c[..., 0], c[..., 1], c[..., 2]
    pink = (r - g > 20) & (b - g > 4) & (out[..., 3] > 0)
    lum = (0.3 * r + 0.59 * g + 0.11 * b)[pink]
    k = lum / max(1e-3, 0.3 * tint[0] + 0.59 * tint[1] + 0.11 * tint[2])
    for i in range(3):
        out[..., i][pink] = np.clip(k * tint[i], 0, 255).astype(np.uint8)
    return out


def build_npc(name: str) -> None:
    """Folha 4 colunas x 3 linhas (2x o jogo), célula e âncora iguais. Escala: a linha "notou" termina em pé
    (o último quadro define a escala e a 1ª linha, ajoelhada ou não, segue o 1º quadro dela). As outras linhas
    em pé usam a altura mediana. Âncora x = a cabeça; o chão = embaixo do desenho."""
    spec = NPC_ROWS[name]
    src = SRC / name
    rows = []
    for anim, n in spec["rows"]:
        path = next(src.glob(f"{name}_{anim}_tira.*"))
        rgba = _kill_pink_halo(key_color(path, TEAL, MAGENTA, solid_core=True))
        if "tint" in spec:
            rgba = _depink(rgba, spec["tint"])
        rows.append([crop_alpha(f, 0) for f in split_frames(rgba, n)])
    idle, notice, talk = rows
    s_notice = spec["stand_px"] / _body_h(notice[-1])
    s_idle = s_notice * _body_h(notice[0]) / _body_h(idle[0])
    s_talk = spec["stand_px"] / float(np.median([_body_h(f) for f in talk]))

    def scaled(frames, sc):
        return [_resized(f, max(1, round(f.shape[1] * sc)), max(1, round(f.shape[0] * sc))) for f in frames]

    rows = [scaled(idle, s_idle), scaled(notice, s_notice), scaled(talk, s_talk)]
    placed = [[(f, _head_x(f)) for f in r] for r in rows]
    left = max(ax for r in placed for _, ax in r) + 2
    right = max(f.shape[1] - ax for r in placed for f, ax in r) + 2
    up = max(f.shape[0] for r in placed for f, _ in r) + 2
    cw, ch = left + right, up
    sheet = np.zeros((ch * 3, cw * 4, 4), np.uint8)
    for ri, r in enumerate(placed):
        for fi, (f, ax) in enumerate(r):
            x0, y0 = fi * cw + left - ax, ri * ch + up - f.shape[0]
            sheet[y0:y0 + f.shape[0], x0:x0 + f.shape[1]] = f
    _save_rgba(sheet, NPC_SPRITES / f"{name}.png")
    out = ROOT / "scripts" / "npc" / f"{name}_sheet.gd"
    names = [a for a, _ in spec["rows"]]
    out.write_text("\n".join([
        f"# GERADO por tools/art/process_art.py (build_npc {name}). Não edite à mão.",
        f"class_name {name.capitalize()}Sheet", "",
        f"## Folha assets/sprites/npc/{name}.png: 4 colunas x 3 linhas, a folha tem 2x o tamanho do jogo.",
        f"const CELL := Vector2({cw}, {ch})",
        "## Ponto da célula que fica no chão, embaixo da cabeça (onde o nó do NPC está).",
        f"const ANCHOR := Vector2({left}, {up})",
        "## nome -> [linha, quadros]. Ordem: parado, notou, falando.",
        "const ROWS := {" + ", ".join(f'"{a}": [{i}, {len(rows[i])}]' for i, a in enumerate(names)) + "}",
        f'const IDLE := "{names[0]}"', f'const NOTICE := "{names[1]}"', f'const TALK := "{names[2]}"',
        ""]))
    print(name, ": celula", cw, "x", ch)


def build_elowen_objects() -> None:
    """O Leitoril: atril alto (com livro), pilha de livros com vela, porta-pergaminho no chão."""
    rgba, boxes = _sheet_objects(SRC / "elowen" / "elowen_objetos.jpg", 20000)
    rgba = _kill_pink_halo(rgba)
    boxes = sorted(boxes, key=lambda b: b[1].start)
    for b, obj, w in zip(boxes, ["atril", "livros", "pergaminho"], [60, 44, 52]):
        _save_game_w(crop_alpha(rgba[b], 0), NPC_SPRITES / f"elowen_{obj}.png", w)


# --- Marta, a Afinadora (docs/05_ai_handoffs/prompts_marta.md): tiras, forja e ícones ---
MARTA_SRC = SRC / "marta"
MARTA_FORGE = ROOT / "assets" / "sprites" / "world" / "forja"
MARTA_STAND = 130  # altura em pé, 2x o jogo
# tira -> (nome da animação, x do meio dos pés em cada quadro, no original). A âncora são os pés: a cabeça se
# mexe a cada martelada.
MARTA_ROWS = [
    ("martelando", [161, 156, 144, 137, 150, 161]),
    ("levanta", [334, 333, 335]),
    ("falando", [231, 232, 231, 231]),
]


def build_marta() -> None:
    rows = []
    for anim, feet in MARTA_ROWS:
        rgba = _kill_pink_halo(key_color(MARTA_SRC / f"marta_{anim}_tira.jpg", TEAL, MAGENTA, solid_core=True))
        w = rgba.shape[1] / len(feet)
        cells = [rgba[:, round(i * w):round((i + 1) * w)] for i in range(len(feet))]
        ref = -1 if anim == "levanta" else 0  # quadro em pé que dá a escala
        k = MARTA_STAND / _body_h(cells[ref])
        row = []
        for cell, foot in zip(cells, feet):
            ys, xs = np.nonzero(cell[..., 3] > 60)
            x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
            f = cell[y0:y1, x0:x1]
            row.append((_resized(f, round((x1 - x0) * k), round((y1 - y0) * k)), round((foot - x0) * k)))
        rows.append(row)
    left = max(ax for r in rows for _, ax in r) + 2
    right = max(f.shape[1] - ax for r in rows for f, ax in r) + 2
    up = max(f.shape[0] for r in rows for f, _ in r) + 2
    cols = max(len(r) for r in rows)
    cw = left + right
    sheet = np.zeros((up * 3, cw * cols, 4), np.uint8)
    for ri, r in enumerate(rows):
        for fi, (f, ax) in enumerate(r):
            x0, y0 = fi * cw + left - ax, (ri + 1) * up - f.shape[0]
            sheet[y0:y0 + f.shape[0], x0:x0 + f.shape[1]] = f
    _save_rgba(sheet, NPC_SPRITES / "marta.png")
    (ROOT / "scripts" / "npc" / "marta_sheet.gd").write_text("\n".join([
        "# GERADO por tools/art/process_art.py (build_marta). Não edite à mão.",
        "class_name MartaSheet", "",
        f"## Folha assets/sprites/npc/marta.png: {cols} colunas x 3 linhas, a folha tem 2x o tamanho do jogo.",
        f"const COLS := {cols}",
        f"const CELL := Vector2({cw}, {up})",
        "## Ponto da célula que fica no chão, entre os pés (onde o nó do NPC está).",
        f"const ANCHOR := Vector2({left}, {up})",
        "## nome -> [linha, quadros]. Ordem: parado, notou, falando.",
        "const ROWS := {" + ", ".join(f'"{a}": [{i}, {len(f)}]' for i, (a, f) in enumerate(MARTA_ROWS)) + "}",
        'const IDLE := "martelando"', 'const NOTICE := "levanta"', 'const TALK := "falando"', ""]))
    print("marta: celula", cw, "x", up)


def build_marta_forge() -> None:
    """Peças da forja, 2x o jogo. A bigorna perde as raízes do toco (o martelo bate na altura do joelho)."""
    MARTA_FORGE.mkdir(parents=True, exist_ok=True)
    rgba, boxes = _sheet_objects(MARTA_SRC / "marta_bigorna.jpg", 20000)
    rgba = _kill_pink_halo(rgba)
    assert len(boxes) == 4, f"bigorna: esperava 4 objetos, achei {len(boxes)}"
    for b, (name, w) in zip(boxes, [("bigorna", 56), ("tina", 84), ("suporte", 74), ("caixa", 60)]):
        piece = crop_alpha(rgba[b], 0)
        if name == "bigorna":
            piece = crop_alpha(piece[:285], 0)
        _save_game_w(piece, MARTA_FORGE / f"{name}.png", w)
    rgba = _kill_pink_halo(key_color(MARTA_SRC / "marta_abrigo.jpg", TEAL, MAGENTA, solid_core=True))
    _save_game_w(crop_alpha(rgba, 0), MARTA_FORGE / "abrigo.png", 480)
    rgba = _kill_pink_halo(key_color(MARTA_SRC / "marta_oficina_mina.jpg", TEAL, MAGENTA, solid_core=True))
    k = 2000 / 1932.0  # medidas tiradas da imagem vista em 1932 px
    cut = round(640 * k)
    fire, bench = rgba[:, :cut].copy(), rgba[:, cut:].copy()
    fire[:round(1215 * k)] = 0  # fumaça e faíscas: quem faz é o jogo
    _save_game_w(crop_alpha(fire, 0), MARTA_FORGE / "brasa.png", 52)
    _save_game_w(crop_alpha(bench, 0), MARTA_FORGE / "bancada_mina.png", 104)


def build_marta_furnace() -> None:
    """MF1: a fornalha apagada e a acesa, no mesmo tamanho, viradas para a esquerda (o fole fica do lado da bigorna)."""
    rgba, boxes = _sheet_objects(MARTA_SRC / "marta_fornalha.jpg", 20000)
    rgba = _depink(_kill_pink_halo(rgba), (1.0, 0.75, 0.5))
    assert len(boxes) == 2, f"fornalha: esperava 2 objetos, achei {len(boxes)}"
    for b, name in zip(boxes, ["fornalha_apagada", "fornalha_acesa"]):
        piece = crop_alpha(rgba[b], 0)[:, ::-1]
        _save_game_w(piece, MARTA_FORGE / f"{name}.png", 196)


def build_marta_icons() -> None:
    """Os 3 ícones (96 px), com a mesma luz fraca por trás dos provisórios."""
    rgba = _kill_pink_halo(key_color(MARTA_SRC / "marta_icones.jpg", TEAL, MAGENTA, solid_core=True))
    w = rgba.shape[1] / 3
    glows = [("lasca_de_eco", (90, 230, 220)), ("lasca_pura", (255, 232, 170)), ("diapasao_de_cristal", (90, 230, 220))]
    for i, (name, glow) in enumerate(glows):
        art = crop_alpha(rgba[:, round(i * w):round((i + 1) * w)], 0)
        k = 84 / max(art.shape[:2])
        im = Image.fromarray(_resized(art, round(art.shape[1] * k), round(art.shape[0] * k)))
        icon = Image.new("RGBA", (96, 96))
        icon.alpha_composite(im, ((96 - im.size[0]) // 2, (96 - im.size[1]) // 2))
        halo = Image.new("RGBA", icon.size, glow + (0,))
        halo.putalpha(icon.getchannel("A").filter(ImageFilter.GaussianBlur(7)).point(lambda v: int(v * 0.5)))
        Image.alpha_composite(halo, icon).save(ROOT / "assets" / "ui" / "objetos" / f"icone_{name}.png", optimize=True)


def _save_game_w(rgba: np.ndarray, path: Path, w: int) -> None:
    h = max(1, round(rgba.shape[0] * w / rgba.shape[1]))
    _save_rgba(_resized(rgba, w, h), path)

if __name__ == "__main__":
    # `python3 tools/art/process_art.py santuario` refaz só a arte do Santuário
    if sys.argv[1:] == ["santuario"]:
        build_santuario()
        sys.exit(0)
    if sys.argv[1:] == ["npcs"]:
        build_npc("liriel")
        build_npc("elowen")
        build_elowen_objects()
        sys.exit(0)
    if sys.argv[1:] == ["marta"]:
        build_marta()
        build_marta_forge()
        build_marta_furnace()
        build_marta_icons()
        sys.exit(0)
    if sys.argv[1:] == ["calamo"]:
        build_calamo()
        sys.exit(0)
    if sys.argv[1:] == ["loja"]:
        build_shop_icons()
        sys.exit(0)
    if sys.argv[1:] == ["mapa"]:
        build_map_art()
        sys.exit(0)
    if sys.argv[1:] == ["ruinas_muito_longe"]:
        build_ruins_very_far()
        sys.exit(0)
    build_player_sheet()
    build_oco_sheet()
    build_moth_sheet()
    build_guardiao_sheet()
    build_guardiao_slash()
    build_guardiao_wave()
    build_dummy()
    build_altar()
    build_ui()
    build_hud()
    build_amber()
    build_memories()
    build_shop_icons()
    build_vfx()
    build_textures()
    build_tileset_v2()
    build_decor()
    build_spikes()
    build_wall_break()
    build_colossus()
    build_ledge()
    build_ability_art()
    build_parallax()
    build_vision_layers()
    build_game_icon()
    build_santuario()
