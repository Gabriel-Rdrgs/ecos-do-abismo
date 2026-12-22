"""Folhas dos inimigos da Vila a partir das tiras pintadas em assets/source/vila/.

Uso (na raiz do repositório):
    python3 tools/levels/vila/process_enemy_art.py            (todas)
    python3 tools/levels/vila/process_enemy_art.py partido     (só uma: partido, lanterneiro, vfx)

Saída: assets/sprites/enemy/vila_<inimigo>_sheet.png (+ .json com as medidas).
- Partido: as 9 primeiras linhas seguem a MESMA ordem da folha do Oco (oco_sheet), porque ele herda a
  cena e o EnemyBasicVisuals dela (os quadros são linha × 6 colunas). Depois: recuo, aviso segurado
  (tremor, em laço) e o segundo corte, tocados pelo VilaPartidoVisuals.
- Lanterneiro: as linhas de LANTERNEIRO, na ordem das constantes do VilaLanterneiroVisuals.
- Carrasco: as linhas de CARRASCO, na ordem das constantes do VilaCarrascoVisuals (K2–K20 dos prompts), e
  vila_carrasco_machado.png (o machado sozinho, deitado: voa na ponta da corrente).
- vfx: vila_frasco_voo.png (o frasco girando) e vila_fogo_sheet.png (quebra + chamas em laço).
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "art"))
import process_art as pa  # noqa: E402

SRC = ROOT / "assets" / "source" / "vila"
OUT = ROOT / "assets" / "sprites" / "enemy"
COLUMNS = 6
HALF_BLADE = 12.0  # meia largura da lâmina nas tiras (px), com o contorno


def _band(a: tuple, b: tuple, half: float = 13.0, extra: float = 14.0) -> list:
    """Faixa fina ao longo da lâmina (guarda → ponta, um pouco além da ponta): os pixels dela
    ficam com o quadro da espada mesmo encostando no manto do vizinho."""
    (x0, y0), (x1, y1) = a, b
    d = np.array([x1 - x0, y1 - y0], dtype=float)
    d /= np.linalg.norm(d)
    n = np.array([-d[1], d[0]]) * half
    p0 = np.array([x0, y0], dtype=float)
    p1 = np.array([x1, y1], dtype=float) + d * extra
    return [tuple(p0 + n), tuple(p1 + n), tuple(p1 - n), tuple(p0 - n)]


def _blade(tip: tuple, length: float = 230.0) -> tuple:
    """Marca para achar a lâmina pela ponta: build() mede o ângulo nos pixels claros da tira."""
    return ("blade", tip, length)


def _steel(rgba: np.ndarray, light: int = 140) -> np.ndarray:
    """Pixels de aço: claros e quase sem cor (light = brilho mínimo)."""
    rgb = rgba[..., :3].astype(int)
    return (rgba[..., 3] > 150) & (rgb.mean(axis=2) > light) & (rgb.max(axis=2) - rgb.min(axis=2) < 50)


def _fit_blade(rgba: np.ndarray, tip: tuple, length: float) -> list:
    """Testa ângulos a partir da ponta e fica com a reta que passa por mais pixels claros (aço)."""
    bright = _steel(rgba)
    tx, ty = tip
    best, best_a, best_o = -1, 0.0, 0.0
    t = np.arange(10.0, length, 2.0)
    for a in np.radians(np.arange(20.0, 55.0, 0.5)):  # a lâmina desce para a frente (direita)
        for o in np.arange(-12.0, 12.5, 2.0):  # deslocamento perpendicular (a ponta marcada é aproximada)
            xs = np.round(tx - np.cos(a) * t - np.sin(a) * o).astype(int)
            ys = np.round(ty - np.sin(a) * t + np.cos(a) * o).astype(int)
            ok = (xs >= 0) & (xs < rgba.shape[1]) & (ys >= 0) & (ys < rgba.shape[0])
            score = bright[ys[ok], xs[ok]].sum()
            if score > best:
                best, best_a, best_o = score, a, o
    sx, sy = -np.sin(best_a) * best_o, np.cos(best_a) * best_o
    start = (tx - np.cos(best_a) * length + sx, ty - np.sin(best_a) * length + sy)
    return (start, (tx + sx, ty + sy))  # linha do meio da lâmina: do cabo até a ponta


# (linha, arquivo, quadros, altura em pé na tira, chão da tira (None = mais baixo da tira),
#  âncora: "torso" = cada quadro centrado no tronco; ("tira", k) = o quadro k é centrado no tronco e os
#  outros guardam o deslocamento que têm na tira (o corpo cai/avança dentro do quadro), espadas grudadas)
PARTIDO = [
    ("walk", "partido_walk_tira.jpg", 6, 690, None, "torso", [
        (0, _blade((426, 697))), (1, _blade((743, 686))), (2, _blade((1070, 692))),
        (3, _blade((1408, 680))), (4, _blade((1756, 686)))]),
    ("windup", "partido_windup_tira.jpg", 3, 740, None, "torso", []),
    ("attack", "partido_attack_tira.jpg", 3, 740, None, ("tira", 0), [
        (0, _blade((727, 682))), (1, _blade((1408, 692)))]),
    ("recover", "partido_recover_tira.jpg", 2, 860, None, "torso", []),
    ("hurt", "partido_hurt_tira.jpg", 2, 860, None, "torso", []),
    ("death", "partido_death_tira.jpg", 5, 354, 360, ("tira", 0), []),
    ("stun", "partido_atordoado_tira.jpg", 4, 434, None, "torso", []),
    ("mercy_fall", "partido_misericordia_queda_tira.jpg", 5, 434, 471, ("tira", 0), []),
    ("mercy_getup", "partido_misericordia_levanta_tira.jpg", 4, 434, 485, ("tira", 3), []),
    ("backstep", "partido_backstep_tira.jpg", 3, 590, None, "torso", []),
    ("hold", "partido_hold_tira.jpg", 2, 740, None, "torso", []),
    ("attack2", "partido_attack2_tira.jpg", 3, 740, None, "torso", [(0, _blade((727, 682)))]),
]

# Lanterneiro Oco: curvado o tempo todo; a altura "em pé" é a dele curvado (capuz → pé).
LANTERNEIRO = [
    ("walk", "lanterneiro_walk_tira.jpg", 6, 280, None, "torso", []),
    ("throw_windup", "lanterneiro_throw_windup_tira.jpg", 3, 554, None, "torso", []),
    ("throw", "lanterneiro_throw_tira.jpg", 3, 554, None, "torso", []),
    ("swing_windup", "lanterneiro_swing_windup_tira.jpg", 2, 780, None, "torso", []),
    ("swing", "lanterneiro_swing_tira.jpg", 3, 554, None, "torso", []),
    ("recover", "lanterneiro_recover_tira.jpg", 2, 790, None, "torso", []),
    ("hurt", "lanterneiro_hurt_tira.jpg", 2, 800, None, "torso", []),
    ("death", "lanterneiro_death_tira.jpg", 5, 330, 376, ("tira", 0), []),
    ("stun", "lanterneiro_atordoado_tira.jpg", 4, 426, None, "torso", []),
    ("mercy_fall", "lanterneiro_misericordia_queda_tira.jpg", 5, 320, 379, ("tira", 0), []),
    ("mercy_getup", "lanterneiro_misericordia_levanta_tira.jpg", 4, 426, 475, ("tira", 3), []),
]

def _warm_glow(rgba: np.ndarray) -> np.ndarray:
    """O halo da lanterna se mistura com o fundo magenta e sai rosado: nos pixels meio transparentes
    com mais azul que verde (rosa/lilás), o azul cai para perto do laranja da chama."""
    out = rgba.copy()
    r, g, b, a = (rgba[..., i].astype(int) for i in range(4))
    pink = (a < 235) & (r > g + 20) & (b > g)
    out[..., 2] = np.where(pink, (g * 0.45).astype(int), b).astype(np.uint8)
    return out


def _fire_colors(rgba: np.ndarray) -> np.ndarray:
    """Efeitos do frasco: o brilho claro fica quente (_warm_glow); a fumaça escura, que o fundo
    deixou roxa, vira cinza (_despill)."""
    warm = _warm_glow(rgba)
    grey = pa._despill(rgba)
    bright = rgba[..., 0] > 170
    return np.where(bright[..., None], warm, grey)


# Efeitos do Lanterneiro (L12, uma tira com 3 fileiras): (nome, y de cima, y de baixo/chão, quadros, x máx.)
# O "y de baixo" das fileiras com chão corta o fio de chão que a IA desenhou embaixo.
VFX_ROWS = [("voo", 0, 330, 4, 1250), ("quebra", 380, 599, 5, 2000), ("fogo", 720, 945, 6, 2000)]
VFX_FIRE_SCALE = 0.505  # fogo com ~285 px na tira → ~144 px na folha (72 no jogo, um pouco mais que os 2 tiles do dano)
VFX_FLASK_SCALE = 0.22  # frasco com ~13 px de corpo no jogo


def build_vfx() -> None:
    rgba = _fire_colors(pa.key_color(SRC / "vila_frasco_vfx.jpg", pa.TEAL))
    rows = {}
    for name, y0, y1, n, xmax in VFX_ROWS:
        sub = rgba[y0:y1, :xmax].copy()
        scale = VFX_FLASK_SCALE if name == "voo" else VFX_FIRE_SCALE
        frames = []
        for crop, _x0, top in pa.split_frames_cut(sub, n):
            im = Image.fromarray(crop).resize(
                (max(1, round(crop.shape[1] * scale)), max(1, round(crop.shape[0] * scale))), Image.LANCZOS)
            frames.append((np.asarray(im), (sub.shape[0] - top) * scale))  # altura do topo acima do chão
        rows[name] = frames
    # frasco: cada quadro centrado na célula
    fl = rows.pop("voo")
    cw = max(f.shape[1] for f, _ in fl) + 4
    ch = max(f.shape[0] for f, _ in fl) + 4
    sheet = Image.new("RGBA", (cw * len(fl), ch), (0, 0, 0, 0))
    for c, (f, _) in enumerate(fl):
        sheet.alpha_composite(Image.fromarray(f), (c * cw + (cw - f.shape[1]) // 2, (ch - f.shape[0]) // 2))
    sheet.save(OUT / "vila_frasco_voo.png", optimize=True)
    print("vila_frasco_voo", sheet.size)
    # fogo: quebra (linha 0) e chamas (linha 1), centrados em x e de pé no chão (base da célula)
    every = [f for v in rows.values() for f in v]
    cw = max(f.shape[1] for f, _ in every) + 4
    ch = int(np.ceil(max(h for _, h in every))) + 4
    sheet = Image.new("RGBA", (cw * COLUMNS, ch * len(rows)), (0, 0, 0, 0))
    for r, frames in enumerate(rows.values()):
        for c, (f, h) in enumerate(frames):
            sheet.alpha_composite(Image.fromarray(f), (c * cw + (cw - f.shape[1]) // 2, r * ch + ch - int(round(h))))
    sheet.save(OUT / "vila_fogo_sheet.png", optimize=True)
    print("vila_fogo_sheet", sheet.size, "célula", cw, ch, "offset y do Sprite2D:", -ch / 2)


# (linhas, altura em pé na folha (o jogo desenha a 1/3), nome do arquivo)
# Carrasco: tiras de alturas diferentes (o gerador devolveu quadros de 400, 500, 667 e 1000 px); em todas ele
# ocupa ~92,5% da altura do quadro em pé, então a altura em pé é 0,925 x a altura da tira.
def _stand(h: int) -> int:
    return round(0.925 * h)


CARRASCO = [
    ("idle", "carrasco_parado_tira.jpg", 5, _stand(400), None, "torso", []),                 # K2
    ("walk", "carrasco_andar_tira.jpg", 5, _stand(400), None, "torso", []),                  # K3
    ("turn", "carrasco_virar_tira.jpg", 3, _stand(667), None, "torso", []),                  # K4
    ("chop_raise", "carrasco_machado_levanta_tira.jpg", 4, _stand(500), None, "torso", []),  # K5
    ("chop_hold", "carrasco_machado_segura_tira.jpg", 2, _stand(1000), None, "torso", []),   # K6
    ("chop", "carrasco_machado_golpe_tira.jpg", 4, _stand(500), None, "torso", []),          # K7
    ("pull", "carrasco_machado_arranca_tira.jpg", 3, _stand(667), None, "torso", []),        # K8
    ("sweep_windup", "carrasco_varredura_aviso_tira.jpg", 2, _stand(1000), None, "torso", []),  # K9
    ("sweep", "carrasco_varredura_tira.jpg", 4, _stand(500), None, "torso", []),             # K10
    ("hurt", "carrasco_dano_tira.jpg", 3, _stand(667), None, "torso", []),                   # K18
    ("grab", "carrasco_agarrao_estender_tira.jpg", 3, _stand(667), None, "torso", []),       # K12
    ("grab_throw", "carrasco_agarrao_jogar_tira.jpg", 4, _stand(500), None, "torso", []),    # K13
    ("chain_windup", "carrasco_corrente_aviso_tira.jpg", 4, _stand(500), None, "torso", []), # K14
    ("chain_throw", "carrasco_corrente_arremesso_tira.jpg", 3, _stand(667), None, "torso", []),  # K15
    ("phase", "carrasco_fase_tira.jpg", 5, _stand(400), None, "torso", []),                  # K17
    ("stun", "carrasco_atordoado_tira.jpg", 4, _stand(500), None, "torso", []),              # K19
    ("mercy_fall", "carrasco_misericordia_queda_tira.jpg", 5, _stand(400), None, ("tira", 0), []),
    ("mercy_getup", "carrasco_misericordia_levanta_tira.jpg", 4, _stand(500), None, ("tira", 3), []),
    ("death", "carrasco_morte_queda_tira.jpg", 5, _stand(400), None, ("tira", 0), []),       # K20
    ("ash", "carrasco_morte_cinzas_tira.jpg", 5, _stand(400), None, ("tira", 0), []),
    ("chain_pull", "carrasco_corrente_puxa_tira.jpg", 4, _stand(500), None, "torso", []),     # K16
]
# A tira "dano" (K18) chegou com o nome errado (era "recuperar"); K11 não existe: a recuperação usa o fim do golpe.


def build_carrasco_axe() -> None:
    """O machado sozinho, deitado (do 1º quadro das cinzas: o pedaço de baixo, comprido), na escala da folha."""
    rgba = pa._despill(pa.key_color(SRC / "carrasco_morte_cinzas_tira.jpg", pa.TEAL))
    crop, x0, y0 = pa.split_frames_cut(rgba, 5)[0]
    lab, num = ndimage.label(crop[..., 3] > 40, structure=np.ones((3, 3)))
    best, best_w = 0, 0
    for i, sl in enumerate(ndimage.find_objects(lab), start=1):
        w, h = sl[1].stop - sl[1].start, sl[0].stop - sl[0].start
        if w > 3 * h and w > best_w:
            best, best_w = i, w
    mask = ndimage.binary_dilation(lab == best, iterations=2)
    axe = crop.copy()
    axe[..., 3] = np.where(mask, axe[..., 3], 0)
    axe = pa.crop_alpha(axe, 0)
    s = 312 / _stand(400)
    im = Image.fromarray(axe).resize((round(axe.shape[1] * s), round(axe.shape[0] * s)), Image.LANCZOS)
    im.save(OUT / "vila_carrasco_machado.png", optimize=True)
    print("vila_carrasco_machado.png", im.size)


# Última Vigília (elite, EV2–EV19 dos prompts): em todas as tiras ele ocupa ~86% da altura do quadro em pé. O fundo é
# magenta e o acento é o laranja da lanterna (por isso a chave EMBER em vez de TEAL).
VIGILIA = [
    ("costas", "vigilia_costas_tira.jpg", 2, 855, None, "torso", []),
    ("vira", "vigilia_vira_tira.jpg", 3, 573, None, "torso", []),
    ("walk", "vigilia_walk_tira.jpg", 6, 286, None, "torso", []),
    ("windup", "vigilia_windup_tira.jpg", 3, 573, None, "torso", []),
    ("hold", "vigilia_hold_tira.jpg", 2, 860, None, "torso", []),
    ("attack", "vigilia_attack_tira.jpg", 3, 573, None, "torso", []),
    ("recover", "vigilia_recover_tira.jpg", 2, 860, None, "torso", []),
    ("lanterna_aviso", "vigilia_lanterna_aviso_tira.jpg", 3, 560, None, "torso", []),
    ("lanterna", "vigilia_lanterna_tira.jpg", 3, 573, None, "torso", []),
    ("acende", "vigilia_acende_tira.jpg", 4, 425, None, "torso", []),
    ("fogo_walk", "vigilia_fogo_walk_tira.jpg", 6, 286, None, "torso", []),
    ("fogo_windup", "vigilia_fogo_windup_tira.jpg", 3, 573, None, "torso", []),
    ("fogo_attack", "vigilia_fogo_attack_tira.jpg", 3, 573, None, "torso", []),
    ("hurt", "vigilia_hurt_tira.jpg", 2, 860, None, "torso", []),
    ("stun", "vigilia_atordoado_tira.jpg", 4, 425, None, "torso", []),
    ("mercy_fall", "vigilia_misericordia_queda_tira.jpg", 5, 405, 640, ("tira", 0), []),
    ("death", "vigilia_morte_tira.jpg", 5, 415, 368, ("tira", 0), []),
]

SHEETS = {
    "vigilia": (VIGILIA, 246, "vila_vigilia_sheet", _warm_glow, pa.EMBER),  # 82 px: uma cabeça acima do Partido
    "partido": (PARTIDO, 192, "vila_partido_sheet"),        # 64 px no jogo: a altura do player
    "lanterneiro": (LANTERNEIRO, 168, "vila_lanterneiro_sheet", _warm_glow),  # 56 px, curvado
    "carrasco": (CARRASCO, 312, "vila_carrasco_sheet"),     # 104 px no jogo (BODY_HEIGHT)
}


def _poly_mask(poly: list, w: int, h: int) -> np.ndarray:
    pm = Image.new("L", (w, h), 0)
    ImageDraw.Draw(pm).polygon(poly, fill=255)
    return np.asarray(pm) > 0


def _give_blades(rgba: np.ndarray, parts: list, claims: list) -> list:
    """A lâmina (faixa justa) vai inteira para o quadro dono da espada. No vizinho sai uma faixa um
    pouco mais larga (leva a borda da lâmina junto); onde há manto dos dois lados da lâmina, o
    pedaço escondido atrás dela é refeito misturando a cor de um lado com a do outro."""
    h, w = rgba.shape[:2]
    layers = []
    for crop, x0, y0 in parts:
        a = np.zeros((h, w), dtype=np.uint8)
        a[y0:y0 + crop.shape[0], x0:x0 + crop.shape[1]] = crop[..., 3]
        layers.append(a)
    colors = [rgba[..., :3].copy() for _ in layers]
    yy, xx = np.mgrid[0:h, 0:w]
    for f, (p0, p1) in claims:
        d = np.array(p1) - np.array(p0)
        d /= np.linalg.norm(d)
        nrm = np.array([-d[1], d[0]])
        take = _poly_mask(_band(p0, p1, HALF_BLADE, 3.0), w, h) & (rgba[..., 3] > 0)
        cut = _poly_mask(_band(p0, p1, HALF_BLADE + 4.0, 6.0), w, h)
        # distância de cada pixel à linha da lâmina (com sinal, na direção normal)
        t = (xx - p0[0]) * nrm[0] + (yy - p0[1]) * nrm[1]
        reach = HALF_BLADE + 6.0
        for g, a in enumerate(layers):
            if g == f:
                a[take] = rgba[..., 3][take]
                continue
            before = a > 200
            a[cut] = 0
            ys, xs = np.nonzero(cut)
            if ys.size == 0:
                continue
            tt = t[ys, xs]
            # lados: o mesmo ponto empurrado para fora da faixa, para cima e para baixo da lâmina
            ax_ = np.clip(np.round(xs + nrm[0] * (reach - tt)).astype(int), 0, w - 1)
            ay_ = np.clip(np.round(ys + nrm[1] * (reach - tt)).astype(int), 0, h - 1)
            bx_ = np.clip(np.round(xs - nrm[0] * (reach + tt)).astype(int), 0, w - 1)
            by_ = np.clip(np.round(ys - nrm[1] * (reach + tt)).astype(int), 0, h - 1)
            both = before[ay_, ax_] & before[by_, bx_]
            k = (tt[both] + reach) / (2 * reach)  # 0 = lado de baixo, 1 = de cima
            ca = rgba[ay_[both], ax_[both], :3].astype(float)
            cb = rgba[by_[both], bx_[both], :3].astype(float)
            colors[g][ys[both], xs[both]] = np.clip(cb + (ca - cb) * k[:, None], 0, 255).astype(np.uint8)
            a[ys[both], xs[both]] = 255
    out = []
    for g, a in enumerate(layers):
        # pontinhas que passaram do corte (bico de bota, resto de lâmina): pedaços pequenos soltos
        lab, num = ndimage.label(a > 40, structure=np.ones((3, 3)))
        sizes = np.bincount(lab.ravel(), minlength=num + 1)
        sizes[0] = 0
        small = np.isin(lab, np.nonzero((sizes > 0) & (sizes < 1500))[0])
        a[ndimage.binary_dilation(small, iterations=2)] = 0
        fr = np.dstack([colors[g], a])
        ys, xs = np.nonzero(a)
        out.append((fr[ys.min():ys.max() + 1, xs.min():xs.max() + 1], int(xs.min()), int(ys.min())))
    return out


def _torso_x(crop: np.ndarray, x0: int, bottom: float, top: int, stand: float) -> float:
    """x (na tira) do tronco: mediana dos pixels opacos na faixa do peito ao cinto."""
    ys, xs = np.nonzero(crop[..., 3] > 40)
    ys = ys + top
    band = (ys > bottom - 0.85 * stand) & (ys < bottom - 0.5 * stand)
    if not band.any():
        band = ys >= 0
    return float(np.median(xs[band])) + x0


def build(rows: list, stand_px: int, out_name: str, fix=None, accent=pa.TEAL) -> None:
    anims: dict[str, list] = {}
    for name, file, n, stand, ground, anchor, claims in rows:
        rgba = pa.key_color(SRC / file, accent)
        rgba = fix(rgba) if fix is not None else pa._despill(rgba)
        claims = [(f, _fit_blade(rgba, c[1], c[2])) for f, c in claims]
        parts = _give_blades(rgba, pa.split_frames_cut(rgba, n), claims)
        s = stand_px / stand
        floor = ground if ground is not None else max(y0 + c.shape[0] for c, _, y0 in parts)
        cell = rgba.shape[1] / n
        if anchor == "torso":
            ax = [_torso_x(c, x0, floor, y0, stand) for c, x0, y0 in parts]
        else:
            k = anchor[1]
            c, x0, y0 = parts[k]
            base = _torso_x(c, x0, floor, y0, stand) - k * cell
            ax = [base + i * cell for i in range(n)]
        frames = []
        for (crop, x0, y0), a in zip(parts, ax):
            im = Image.fromarray(crop).resize(
                (max(1, round(crop.shape[1] * s)), max(1, round(crop.shape[0] * s))), Image.LANCZOS)
            # (quadro, x do tronco no quadro, altura do topo acima do chão), em px da folha
            frames.append((np.asarray(im), (a - x0) * s, (floor - y0) * s))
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
    meta = {"cell_w": cw, "cell_h": ch, "baseline_y": base, "columns": COLUMNS, "rows": {}}
    for r, (name, frames) in enumerate(anims.items()):
        for c, (fr, ax, h) in enumerate(frames):
            sheet.alpha_composite(Image.fromarray(fr), (int(round(c * cw + half - ax)), int(round(base - h + r * ch))))
        meta["rows"][name] = {"row": r, "frames": len(frames)}
    OUT.mkdir(parents=True, exist_ok=True)
    sheet.save(OUT / (out_name + ".png"), optimize=True)
    (OUT / (out_name + ".json")).write_text(json.dumps(meta, indent=2))
    print(out_name,  sheet.size, meta["cell_w"], meta["cell_h"], "base", base,
          "offset y do Sprite2D:", ch / 2 - base)


if __name__ == "__main__":
    for key in sys.argv[1:] or list(SHEETS) + ["vfx"]:
        if key == "vfx":
            build_vfx()
        elif key == "carrasco":
            build(*SHEETS[key])
            build_carrasco_axe()
        else:
            build(*SHEETS[key])
