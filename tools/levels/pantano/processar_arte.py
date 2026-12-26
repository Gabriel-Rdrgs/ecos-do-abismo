"""Processa a arte do Pântano da Podridão (assets/source/pantano/; prompts em docs/05_ai_handoffs/prompts_arte_pantano.md).

Uso (na raiz do repositório):
    python3 tools/levels/pantano/processar_arte.py

O terreno segue o modelo das Cavernas (tools/levels/cavernas/processar_terreno.py): a FORMA vem dos moldes e a COR
vem da pintura, alinhada ao MUNDO por um shader. Assim o chão atravessa os tiles sem a grade de 32 px aparecer.
1. FORMA: assets/tilesets/pantano/pantano_dual.png + scripts/world/pantano_dual_pieces.gd. Cada peça guarda só
   dados: R = distância até o ar (até DCAP px do molde), G/B = para que lado fica o ar, A = a forma.
2. COR (assets/shaders/pantano_terrain.gdshader, material pantano_terreno_material.tres), tirada da T2 (o bloco
   comprido de cima e o bloco de baixo à esquerda), sempre medida a partir da BORDA:
   - pantano_tex_chao.png: o musgo e a turfa logo abaixo da linha do chão (x = mundo, y = profundidade);
   - pantano_tex_teto.png: a turfa logo acima da borda de baixo do bloco (x = mundo, y = profundidade);
   - pantano_tex_barranco.png: o barranco com raízes da face da direita do bloco de baixo (x = profundidade, y = mundo);
   - pantano_tex_miolo.png: o miolo escuro do bloco de baixo, repetido nos dois sentidos.
3. FRANJAS (scripts/world/pantano_fringe.gd): o que passa da borda e o shader não pode desenhar:
   - pantano_franja_capim.png: capim, musgo pendente e cogumelinhos EM CIMA da linha do chão;
   - pantano_franja_raizes.png: as raízes que pendem DEBAIXO dos tetos.
4. Plataforma e beiral (T3): o tronco caído (`-` no mapa) e a estante com mão-francesa.
5. Lodo (T4, peça 1): pantano_lodo.png, a faixa que se repete na horizontal (PantanoMud).
6. Boca da névoa (T5): pantano_boca_nevoa.png (PantanoMist).
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "art"))
import terrain_templates as tt  # noqa: E402
import process_art as pa  # noqa: E402

SRC = ROOT / "assets" / "source" / "pantano"
MOLDS = ROOT / "assets" / "source" / "moldes"
OUT = ROOT / "assets" / "tilesets" / "pantano"
SPRITES = ROOT / "assets" / "sprites" / "world" / "pantano"
PIECES_GD = ROOT / "scripts" / "world" / "pantano_dual_pieces.gd"
DCAP = 128.0          # px do molde (4 por px do jogo): distância máxima guardada na peça (32 px no jogo)
MAX_VARIANTS = 24
MOLD_GRIDS = [("molde_terreno_01.png", tt.TERRAIN_01), ("molde_terreno_02.png", tt.TERRAIN_02)]
# A T2 tem 2000 px de largura para os 1536 do molde: 5,2 px da pintura por px do jogo. As texturas saem com
# 2 texels por px do jogo, como o resto do terreno.
PAINT_PX_PER_GAME = 2000 / 1536 * 4
K = 2 / PAINT_PX_PER_GAME
# Bloco comprido de cima da T2: trechos de colunas que valem (sem as pontas arredondadas, sem a poça e o galho
# caído do meio, que repetiriam a cada poucos tiles); emendados com uma mistura curta
SLAB_SEGMENTS = [(230, 950), (1300, 1780)]
SEAM = 40             # px da pintura da mistura entre trechos
CEIL_INSET = 30       # px da pintura que a faixa do teto começa para dentro (a borda tem a franja rosada)
FLOOR_DEPTH = 34      # px do jogo de chão (musgo + turfa) abaixo da linha
GRASS_UP = 15         # px do jogo de capim acima da linha
CEIL_DEPTH = 16       # px do jogo de turfa acima da borda de baixo
ROOTS_DOWN = 20       # px do jogo de raízes abaixo da borda de baixo
OVERLAP = 3           # px do jogo que a franja entra no chão (esconde a emenda)
# Bloco de baixo à esquerda da T2: a face da direita (barranco) e o miolo escuro
WALL_ROWS = (860 + 200, 1230 + 200)  # (+ PAD)
WALL_DEPTH = 18       # px do jogo de barranco a partir da borda
CORE_BOX = (20, 930 + 200, 470, 1290 + 200)  # x0, y0, x1, y1 na T2 (+ PAD)
# T3 (mesmo molde de plataformas da Vila): a tábua da estante da esquerda e a mão-francesa embaixo dela
LEDGE_BEAM_BOX = (333, 498, 836, 556)
LEDGE_BRACKET_BOX = (333, 552, 590, 760)
# T4 (2000 px de largura, 6 células de 512 no molde): o lodo (peça 1) é a faixa de 160 px no pé da 1ª célula
MUD_BOX = (0, 405, 667, 668)
# Chapéu de cogumelo (T4, peça 2): 2 tiles de largura (64 px no jogo = 128 px em 2x)
CAP_BOX = (667, 250, 1333, 668)
# T5 (2000 x 2000): o buraco com os lábios; o topo do chão está em y 1367. 8 px da T5 por px do jogo (o musgo dela
# tem ~80 px de grosso, o da T2 ~52 com 5,2 por px).
VENT_BOX = (560, 1250, 1460, 1720)
VENT_FLOOR_Y = 1367
VENT_PX_PER_GAME = 8.0
# T4: a laje com os dois anéis (peça 4)
RINGS_BOX = (150, 680, 500, 1333)


PAD = 200  # linhas vazias em cima da T2: o capim do bloco de cima encosta na borda da imagem


def _t2() -> np.ndarray:
    t2 = _despill(pa._resized(pa.key_magenta(SRC / "pantano_terreno_02.png"), 2000, 1333).astype(np.float64))
    return np.concatenate([np.zeros((PAD, t2.shape[1], 4)), t2])


def _despill(a: np.ndarray) -> np.ndarray:
    """Some a franja rosada do recorte (o magenta misturado na borda): pixel com rosa demais fica transparente."""
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    pink = (r - g > 35) & (b - g > 25)
    out = a.copy()
    out[pink, 3] = 0
    return out


def _smooth_line(ys: np.ndarray, window: int = 41) -> np.ndarray:
    return np.round(ndimage.median_filter(ys.astype(float), size=window, mode="nearest")).astype(int)


def _scaled(a: np.ndarray) -> np.ndarray:
    h, w = a.shape[:2]
    img = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))
    return np.asarray(img.resize((max(1, round(w * K)), max(1, round(h * K))), Image.LANCZOS))


def _tile_x(a: np.ndarray) -> np.ndarray:
    return pa.make_tileable(np.ascontiguousarray(a), max(4, round(a.shape[1] * 0.15)))


def _tile_y(a: np.ndarray) -> np.ndarray:
    return np.ascontiguousarray(_tile_x(np.ascontiguousarray(a.transpose(1, 0, 2))).transpose(1, 0, 2))


def _join(segs: list) -> np.ndarray:
    """Emenda os trechos na horizontal, misturando SEAM px (em alpha pré-multiplicado)."""
    out = segs[0]
    for b in segs[1:]:
        t = (np.arange(SEAM) / SEAM)[None, :, None]
        pa_, pb = out[:, -SEAM:], b[:, :SEAM]
        aa, ab = pa_[..., 3:4] / 255, pb[..., 3:4] / 255
        alpha = aa * (1 - t) + ab * t
        rgb = (pa_[..., :3] * aa * (1 - t) + pb[..., :3] * ab * t) / np.maximum(alpha, 1e-4)
        mid = np.dstack([rgb, alpha * 255])
        out = np.concatenate([out[:, :-SEAM], mid, b[:, SEAM:]], axis=1)
    return out


def _fade_bottom(a: np.ndarray, start: float) -> np.ndarray:
    out = a.copy().astype(np.float64)
    h = out.shape[0]
    t = np.clip((np.arange(h) / (h - 1) - start) / (1.0 - start), 0, 1)
    out[..., 3] *= (1.0 - t * t * (3 - 2 * t))[:, None]
    return out.astype(np.uint8)


def _opaque(a: np.ndarray) -> np.ndarray:
    out = a.copy()
    out[..., 3] = 255
    return out


def textures() -> None:
    t2 = _t2()
    alpha = t2[..., 3] > 128
    p = PAINT_PX_PER_GAME
    fd, gu, cd, rd, ov = (round(v * p) for v in (FLOOR_DEPTH, GRASS_UP, CEIL_DEPTH, ROOTS_DOWN, OVERLAP))
    parts: dict[str, list] = {"floor": [], "grass": [], "ceil": [], "roots": []}
    for x0, x1 in SLAB_SEGMENTS:
        # linha do chão e borda de baixo do bloco comprido, coluna a coluna (o corpo: 30 px seguidos opacos)
        tops, bots = [], []
        for x in range(x0, x1):
            col = alpha[:900, x]
            y = next(y for y in range(900) if col[y:y + 30].all())
            tops.append(y)
            bots.append(next(b for b in range(y, 900) if not col[b:b + 12].any()))
        top, bot = _smooth_line(np.array(tops)), _smooth_line(np.array(bots))
        n = x1 - x0
        floor, grass = np.zeros((fd, n, 4)), np.zeros((gu + ov, n, 4))
        ceil, roots = np.zeros((cd, n, 4)), np.zeros((rd + ov, n, 4))
        for i, x in enumerate(range(x0, x1)):
            floor[:, i] = t2[top[i]:top[i] + fd, x]
            grass[:, i] = t2[top[i] - gu:top[i] + ov, x]
            b = bot[i] - CEIL_INSET
            ceil[:, i] = t2[b - cd:b, x][::-1]          # y = profundidade a partir da borda de baixo
            roots[:, i] = t2[bot[i] - ov:bot[i] + rd, x]
        # a franja fica só com o que sai da borda: dentro do bloco ela some aos poucos
        for k in range(ov):
            grass[gu + k, :, 3] *= 1.0 - (k + 1) / (ov + 1)
            roots[ov - 1 - k, :, 3] *= 1.0 - (k + 1) / (ov + 1)
        for key, a in (("floor", floor), ("grass", grass), ("ceil", ceil), ("roots", roots)):
            parts[key].append(a)
    floor, grass, ceil, roots = (_join(parts[k]) for k in ("floor", "grass", "ceil", "roots"))
    floor_tex = _tile_x(_opaque(_scaled(floor)))
    ceil_tex = _tile_x(_opaque(_scaled(ceil)))
    pa._save_rgba(floor_tex, OUT / "pantano_tex_chao.png")
    pa._save_rgba(ceil_tex, OUT / "pantano_tex_teto.png")
    # as mesmas faixas para o PantanoFringe desenhar por cima (o shader só chega a 16 px de fundo): a parte de
    # baixo some aos poucos no miolo escuro
    pa._save_rgba(_fade_bottom(floor_tex, 0.55), OUT / "pantano_faixa_chao.png")
    pa._save_rgba(_fade_bottom(ceil_tex, 0.5), OUT / "pantano_faixa_teto.png")
    pa._save_rgba(_tile_x(_scaled(grass)), OUT / "pantano_franja_capim.png")
    pa._save_rgba(_tile_x(_scaled(roots)), OUT / "pantano_franja_raizes.png")
    # Barranco: a face da direita do bloco de baixo, linha a linha (x = profundidade a partir da borda)
    r0, r1 = WALL_ROWS
    wd = round(WALL_DEPTH * p)
    edges = _smooth_line(np.array([np.where(alpha[y, :800])[0].max() for y in range(r0, r1)]))
    wall = np.zeros((r1 - r0, wd, 4))
    for i, y in enumerate(range(r0, r1)):
        wall[i] = t2[y, edges[i] - wd + 1:edges[i] + 1][::-1]
    pa._save_rgba(_tile_y(_opaque(_scaled(wall))), OUT / "pantano_tex_barranco.png")
    cx0, cy0, cx1, cy1 = CORE_BOX
    core = _opaque(_scaled(t2[cy0:cy1, cx0:cx1]))
    pa._save_rgba(_tile_y(_tile_x(core)), OUT / "pantano_tex_miolo.png")


def _mold_rock(name: str) -> np.ndarray:
    m = np.asarray(Image.open(MOLDS / name).convert("RGB").resize(pa.DUAL_MOLD_SIZE, Image.NEAREST)).astype(int)
    return ~((m[..., 0] > 180) & (m[..., 2] > 180) & (m[..., 1] < 110))


def _piece_data(rock: np.ndarray) -> np.ndarray:
    """Como nas Cavernas: R distância ao ar (só o ar DENTRO da peça), G/B a direção do ar, A a forma."""
    if rock.all():
        dist = np.full(rock.shape, DCAP)
        n = np.zeros((*rock.shape, 2))
    else:
        dist = np.minimum(ndimage.distance_transform_edt(rock), DCAP)
        gy, gx = np.gradient(ndimage.gaussian_filter(dist, 2.0))
        length = np.maximum(np.hypot(gx, gy), 1e-6)
        n = np.dstack([-gx / length, -gy / length])
        n[dist >= DCAP - 1] = 0
    return np.dstack([dist / DCAP * 255, (n[..., 0] * 0.5 + 0.5) * 255, (n[..., 1] * 0.5 + 0.5) * 255, rock * 255.0])


def pieces() -> None:
    by_mask: dict[int, list] = {}
    c_ = pa.DUAL_CELL
    rows, cols = pa.DUAL_MOLD_SIZE[1] // c_, pa.DUAL_MOLD_SIZE[0] // c_
    for mold, grid in MOLD_GRIDS:
        rock = _mold_rock(mold)
        g = tt.parse(grid)
        for r in range(rows):
            for c in range(cols):
                mask = int(tt.piece_mask(g, c, r), 2)
                if mask == 0:
                    continue
                above = int(tt.piece_mask(g, c, r - 1), 2) if r > 0 else -1
                group = by_mask.setdefault(mask, [])
                if len(group) < MAX_VARIANTS:
                    sl = (slice(r * c_, (r + 1) * c_), slice(c * c_, (c + 1) * c_))
                    data = _piece_data(rock[sl]).astype(np.uint8)
                    group.append((above, pa._resized(data, pa.DUAL_TEX, pa.DUAL_TEX)))
    missing = [m for m in range(1, 16) if m not in by_mask]
    assert not missing, f"faltam combinações {missing}"
    t = pa.DUAL_TEX
    atlas = np.zeros((16 * t, MAX_VARIANTS * t, 4), np.uint8)
    meta = []
    for mask, group in sorted(by_mask.items()):
        for i, (above, img) in enumerate(group):
            atlas[mask * t:(mask + 1) * t, i * t:(i + 1) * t] = img
            meta.append(f"\tVector3i({mask}, {above}, {i}),")
    pa._save_rgba(atlas, OUT / "pantano_dual.png")
    PIECES_GD.write_text(
        "# GERADO por tools/levels/pantano/processar_arte.py: não edite à mão.\n"
        "class_name PantanoDualPieces\n\n"
        "## Peças do atlas assets/tilesets/pantano/pantano_dual.png: (combinação, combinação de cima no molde, coluna).\n"
        "## O atlas guarda DADOS (distância e direção do ar), não cor: quem pinta é o shader pantano_terrain.gdshader.\n"
        f"const TEX_SIZE: int = {t}\n"
        "const PIECES: Array[Vector3i] = [\n" + "\n".join(meta) + "\n]\n")
    print("pantano_dual", {m: len(g) for m, g in sorted(by_mask.items())})


def platforms() -> None:
    plat = pa._resized(pa.key_magenta(SRC / "pantano_plataformas_01.png"), *pa.DUAL_MOLD_SIZE)
    x0, y0 = pa.PLAT2_FALLEN
    for i, name in enumerate(["esq", "meio1", "meio2", "dir"]):
        crop = plat[y0:y0 + pa.DUAL_CELL, x0 + i * pa.DUAL_CELL:x0 + (i + 1) * pa.DUAL_CELL]
        pa._save_rgba(pa._resized(crop, pa.DUAL_TEX, pa.DUAL_TEX), OUT / f"pantano_laje_{name}.png")
    full = pa.key_color(SRC / "pantano_plataformas_01.png", pa.TEAL, pa.MAGENTA, solid_core=True)
    for box, name in ((LEDGE_BEAM_BOX, "pantano_beiral_viga.png"), (LEDGE_BRACKET_BOX, "pantano_beiral_suporte.png")):
        crop = full[box[1]:box[3], box[0]:box[2]]
        w, h = round(crop.shape[1] * pa.SANT_TILE_SCALE), round(crop.shape[0] * pa.SANT_TILE_SCALE)
        pa._save_rgba(pa._resized(crop, w, h), OUT / name)


def hazards() -> None:
    SPRITES.mkdir(parents=True, exist_ok=True)
    t4 = pa._resized(pa.key_magenta(SRC / "pantano_especiais_01.png"), 2000, 1333)
    x0, y0, x1, y1 = MUD_BOX
    mud = t4[y0:y1, x0:x1]
    rows = np.where((mud[..., 3] > 128).mean(axis=1) > 0.9)[0]
    mud = mud[max(rows[0] - 6, 0):rows[-1] + 1]  # do brilho laranja de cima até o pé
    pa._save_rgba(_tile_x(_scaled(mud.astype(np.float64))), SPRITES / "pantano_lodo.png")
    # Boca da névoa (T5): o buraco e os lábios de fungo, na escala do musgo da T2 (o musgo da T5 saiu mais grosso);
    # as pontas somem para o capim do chão em volta continuar. O topo do chão fica a VENT_TOP px do jogo do topo.
    vent = pa.key_magenta(SRC / "pantano_boca_nevoa.png").astype(np.float64)
    x0, y0, x1, y1 = VENT_BOX
    vent = vent[y0:y1, x0:x1]
    w = vent.shape[1]
    edge = np.clip(np.minimum(np.arange(w), w - 1 - np.arange(w)) / (w * 0.22), 0, 1)
    vent[..., 3] *= (edge * edge * (3 - 2 * edge))[None, :]
    k = 2 / VENT_PX_PER_GAME
    img = Image.fromarray(np.clip(vent, 0, 255).astype(np.uint8))
    img = img.resize((round(img.width * k), round(img.height * k)), Image.LANCZOS)
    pa._save_rgba(np.asarray(img), SPRITES / "pantano_boca_nevoa.png")
    print("boca: topo do chão a", round((VENT_FLOOR_Y - y0) / VENT_PX_PER_GAME, 1), "px do topo da imagem")
    cap(t4)
    rings()


def cap(t4: np.ndarray | None = None) -> None:
    """Chapéu de cogumelo (T4, peça 2): 2 tiles de largura (128 px em 2x do jogo), com o pé na borda de baixo."""
    SPRITES.mkdir(parents=True, exist_ok=True)
    if t4 is None:
        t4 = pa._resized(pa.key_magenta(SRC / "pantano_especiais_01.png"), 2000, 1333)
    x0, y0, x1, y1 = CAP_BOX
    crop = t4[y0:y1, x0:x1]
    ys, xs = np.where(crop[..., 3] > 60)
    crop = crop[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    w = 144  # ~72 px no jogo (cobre os 2 tiles com folga de beirada)
    h = round(crop.shape[0] * w / crop.shape[1])
    pa._save_rgba(pa._resized(crop, w, h), SPRITES / "pantano_chapeu.png")


def rings() -> None:
    """Os dois anéis (T4, peça 4): só os cogumelos claros e o brilho, sem a pedra (a pedra da sala fica atrás).
    Sai com a escala que põe os centros dos anéis a 32 px um do outro (uma célula)."""
    t4 = np.asarray(Image.open(SRC / "pantano_especiais_01.png").convert("RGB")).astype(np.float64)
    x0, y0, x1, y1 = RINGS_BOX
    crop = t4[y0:y1, x0:x1]
    r, g, b = crop[..., 0], crop[..., 1], crop[..., 2]
    pale = (g > 165) & (g - r > 8) & (b > 150)
    glow = np.clip((g - np.maximum(r, 110)) / 60, 0, 1) * (g > 130)
    alpha = np.maximum(ndimage.binary_dilation(pale, iterations=2).astype(float), glow * 0.6)
    alpha = ndimage.gaussian_filter(alpha, 1.0)
    ys, xs = np.where(pale)
    mid = (ys.min() + ys.max()) / 2
    top_c = ys[ys < mid].mean(), xs[ys < mid].mean()
    bot_c = ys[ys >= mid].mean(), xs[ys >= mid].mean()
    game_per_px = 32.0 / (bot_c[0] - top_c[0])
    rgba = np.dstack([crop, alpha * 255])
    k = 2 * game_per_px
    img = Image.fromarray(np.clip(rgba, 0, 255).astype(np.uint8))
    img = img.resize((round(img.width * k), round(img.height * k)), Image.LANCZOS)
    pa._save_rgba(np.asarray(img), SPRITES / "pantano_aneis.png")
    print("anéis: centro do de baixo em", (round(bot_c[1] * game_per_px, 1), round(bot_c[0] * game_per_px, 1)),
          "px do canto (tamanho", img.width // 2, "x", img.height // 2, "px)")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    textures()
    pieces()
    platforms()
    hazards()


if __name__ == "__main__":
    main()
