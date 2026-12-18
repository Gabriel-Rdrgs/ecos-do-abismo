"""Terreno das Cavernas de Cristal a partir da arte do dev (assets/source/cavernas/).

Como o T0 (a amostra do material) é a referência do visual, o terreno é montado em duas partes:
1. FORMA: as peças "dual grid" (assets/tilesets/cavernas/cavernas_dual.png + scripts/world/cavernas_dual_pieces.gd)
   guardam só a forma de cada peça, tirada do MOLDE nas células em que a pintura do T1/T2 bateu com ele
   (MIN_MATCH). Cada pixel da peça leva, nas cores: R = distância até o ar (até DCAP px do molde),
   G e B = para que lado fica o ar (a "normal": para cima = chão, dos lados = parede, para baixo = teto).
2. TEXTURA: o shader assets/shaders/cavernas_terrain.gdshader pinta cada peça com texturas da amostra T0,
   alinhadas ao MUNDO (não à peça): por isso elas atravessam vários tiles sem repetir a cada 32 px:
   - cavernas_tex_chao.png: a faixa de cima do chão (terra marrom, pedrinhas), alinhada pela linha do chão;
   - cavernas_tex_rocha.png: a encosta em camadas (estratos e veios teal), o miolo de tudo;
   - cavernas_tex_parede.png: a parede de pedra cinza da esquerda, nas faces de lado e no teto.
Também saem a prancha e a viga com escora da mina (T3), como plataforma e beiral.

Rodar da raiz do projeto: python3 tools/levels/cavernas/processar_terreno.py
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "art"))
import terrain_templates as tt  # noqa: E402
from process_art import DUAL_CELL, DUAL_MOLD_SIZE, DUAL_TEX, _resized, _save_rgba, key_magenta, make_tileable  # noqa: E402

SRC = ROOT / "assets" / "source" / "cavernas"
MOLDS = ROOT / "assets" / "source" / "moldes" / "cavernas"
OUT = ROOT / "assets" / "tilesets" / "cavernas"
PIECES_GD = ROOT / "scripts" / "world" / "cavernas_dual_pieces.gd"
MIN_MATCH = 0.85
DCAP = 96.0          # px do molde (4 por px do jogo): distância máxima guardada na peça (24 px no jogo)
MAX_VARIANTS = 24
TERRAIN = [("cavernas_terreno_01.jpg", "molde_cavernas_terreno_01.png", tt.TERRAIN_01),
           ("cavernas_terreno_02.jpg", "molde_cavernas_terreno_02.png", tt.TERRAIN_02)]
# Amostra T0 (coordenadas na imagem de 2000 px de largura). 1 px do jogo = 4 px do molde = 5,2 px da amostra:
# as texturas saem em 2 px por px do jogo (TEX_SCALE), como o resto do terreno.
SAMPLE_PX_PER_GAME = 2000 / 1536 * 4
TEX_SCALE = 2 / SAMPLE_PX_PER_GAME
FLOOR_BOX = (960, 1960)   # colunas da faixa de chão (sem a parede da esquerda)
FLOOR_DEPTH = 130         # px da amostra abaixo da linha do chão que entram na faixa
# Amostras soltas (2ª rodada, prompts 3 e 4 de prompts_arte_cavernas_refazer.md), 2000 x 2000: já repetem na
# horizontal; na vertical, o corte (y0, y1) é onde a linha de cima mais se parece com a de baixo.
# Escala: px da imagem por px do jogo (os blocos ficam do tamanho dos da amostra T0).
ROCK_SRC, ROCK_ROWS, ROCK_PX_PER_GAME = "cavernas_rocha_camadas.jpg", (16, 1560), 8.0
WALL_SRC, WALL_ROWS, WALL_PX_PER_GAME = "cavernas_rocha_parede.jpg", (24, 1992), 10.0


def _sample() -> np.ndarray:
    img = Image.open(SRC / "cavernas_material_amostra.jpg").convert("RGB")
    return np.asarray(img.resize((2000, round(img.height * 2000 / img.width)), Image.LANCZOS)).astype(np.float64)


def _scaled(a: np.ndarray) -> np.ndarray:
    h, w = a.shape[:2]
    return np.asarray(Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).resize(
        (max(1, round(w * TEX_SCALE)), max(1, round(h * TEX_SCALE))), Image.LANCZOS)).astype(np.float64)


def _opaque(a: np.ndarray) -> np.ndarray:
    return np.dstack([a, np.full(a.shape[:2], 255.0)])


def textures() -> None:
    s = _sample()
    mag = (s[..., 0] > 180) & (s[..., 2] > 180) & (s[..., 1] < 110)
    # chão: cada coluna começa na sua linha do chão (último magenta + 5: pula a franja rosada do
    # antisserrilhado), para a faixa ficar reta
    x0, x1 = FLOOR_BOX
    strip = np.zeros((FLOOR_DEPTH, x1 - x0, 3))
    for i, x in enumerate(range(x0, x1)):
        ys = np.where(mag[:900, x])[0]
        top = int(ys.max()) + 5 if ys.size else 660
        strip[:, i] = s[top:top + FLOOR_DEPTH, x]
    strip = _scaled(strip)
    _save_rgba(make_tileable(_opaque(strip).astype(np.uint8), round(strip.shape[1] * 0.2)), OUT / "cavernas_tex_chao.png")
    # estratos (miolo do chão) e rocha da parede: as amostras soltas, em 2 px por px do jogo; a emenda
    # vertical ainda é misturada numa faixa curta. O shader desloca cada fileira para a repetição não alinhar.
    _save_rgba(_loose_tile(ROCK_SRC, ROCK_ROWS, ROCK_PX_PER_GAME), OUT / "cavernas_tex_rocha.png")
    _save_rgba(_loose_tile(WALL_SRC, WALL_ROWS, WALL_PX_PER_GAME), OUT / "cavernas_tex_parede.png")


def _loose_tile(name: str, rows: tuple, px_per_game: float) -> np.ndarray:
    img = Image.open(SRC / name).convert("RGB")
    img = img.crop((0, rows[0], img.width, rows[1]))
    k = 2.0 / px_per_game
    img = img.resize((round(img.width * k), round(img.height * k)), Image.LANCZOS)
    a = _opaque(np.asarray(img).astype(np.float64)).astype(np.uint8)
    band = max(4, round(a.shape[0] * 0.06))
    a = make_tileable(np.ascontiguousarray(a.transpose(1, 0, 2)), band).transpose(1, 0, 2)
    return np.ascontiguousarray(a)


def _mold_rock(name: str) -> np.ndarray:
    m = np.asarray(Image.open(MOLDS / name).convert("RGB")).astype(int)
    return ~((m[..., 0] > 180) & (m[..., 2] > 180) & (m[..., 1] < 110))


def _piece_data(rock: np.ndarray) -> np.ndarray:
    """Forma da peça (128 px) -> RGBA de dados: R distância ao ar (só o ar DENTRO da peça: no jogo as vizinhas
    mudam), G/B a direção do ar; A a forma. Sem ar na peça: distância máxima."""
    if rock.all():
        dist = np.full(rock.shape, DCAP)
        n = np.zeros((*rock.shape, 2))
    else:
        dist = np.minimum(ndimage.distance_transform_edt(rock), DCAP)
        gy, gx = np.gradient(ndimage.gaussian_filter(dist, 2.0))
        length = np.maximum(np.hypot(gx, gy), 1e-6)
        n = np.dstack([-gx / length, -gy / length]) # aponta para o ar
        n[dist >= DCAP - 1] = 0
    rgba = np.dstack([dist / DCAP * 255, (n[..., 0] * 0.5 + 0.5) * 255, (n[..., 1] * 0.5 + 0.5) * 255,
                      rock * 255.0])
    return rgba


def pieces() -> None:
    by_mask: dict[int, list] = {}
    for src, mold, grid in TERRAIN:
        if not (SRC / src).exists():
            continue
        rock = _mold_rock(mold)
        painted = _resized(key_magenta(SRC / src), *DUAL_MOLD_SIZE)[..., 3] > 128
        g = tt.parse(grid)
        c_ = DUAL_CELL
        kept, dropped = 0, []
        rows, cols = DUAL_MOLD_SIZE[1] // c_, DUAL_MOLD_SIZE[0] // c_
        for r in range(rows):
            for c in range(cols):
                sl = (slice(r * c_, (r + 1) * c_), slice(c * c_, (c + 1) * c_))
                mask = int(tt.piece_mask(g, c, r), 2)
                if mask == 0:
                    continue
                match = float((rock[sl] == painted[sl]).mean())
                if match < MIN_MATCH:
                    dropped.append(f"({c},{r}) {mask:04b} {match:.2f}")
                    continue
                kept += 1
                above = int(tt.piece_mask(g, c, r - 1), 2) if r > 0 else -1
                group = by_mask.setdefault(mask, [])
                if len(group) < MAX_VARIANTS:
                    data = _piece_data(rock[sl])
                    group.append((above, _resized(data.astype(np.uint8), DUAL_TEX, DUAL_TEX)))
        print(f"{src}: {kept} peças; fora: {', '.join(dropped) or 'nenhuma'}")
    missing = [m for m in range(1, 16) if m not in by_mask]
    assert not missing, f"faltam combinações {missing}"
    atlas = np.zeros((16 * DUAL_TEX, MAX_VARIANTS * DUAL_TEX, 4), np.uint8)
    meta = []
    for mask, group in sorted(by_mask.items()):
        for i, (above, img) in enumerate(group):
            atlas[mask * DUAL_TEX:(mask + 1) * DUAL_TEX, i * DUAL_TEX:(i + 1) * DUAL_TEX] = img
            meta.append(f"\tVector3i({mask}, {above}, {i}),")
    _save_rgba(atlas, OUT / "cavernas_dual.png")
    PIECES_GD.write_text(
        "# GERADO por tools/levels/cavernas/processar_terreno.py: não edite à mão.\n"
        "class_name CavernasDualPieces\n\n"
        "## Peças do atlas assets/tilesets/cavernas/cavernas_dual.png: (combinação, combinação de cima no molde, coluna).\n"
        "## O atlas guarda DADOS (distância e direção do ar), não cor: quem pinta é o shader cavernas_terrain.gdshader.\n"
        f"const TEX_SIZE: int = {DUAL_TEX}\n"
        "const PIECES: Array[Vector3i] = [\n" + "\n".join(meta) + "\n]\n")


def platforms() -> None:
    plat = _resized(key_magenta(SRC / "cavernas_plataformas_01.jpg"), *DUAL_MOLD_SIZE)
    c_ = DUAL_CELL
    # prancha: topo na linha 7, colunas 4 a 7; os pontaletes (abaixo da tábua) saem
    plank = plat[7 * c_:8 * c_, 4 * c_:8 * c_].copy()
    plank[40:] = 0
    for i, name in enumerate(["esq", "meio1", "meio2", "dir"]):
        _save_rgba(_resized(plank[:, i * c_:(i + 1) * c_], DUAL_TEX, DUAL_TEX), OUT / f"cavernas_laje_{name}.png")
    # viga (linha 5, da coluna 7 até a parede da direita) e a escora embaixo: espelhadas
    beam = plat[5 * c_ - 4:5 * c_ + 40, 7 * c_:10 * c_ + 10][:, ::-1]
    _save_rgba(_resized(beam, beam.shape[1] // 2, beam.shape[0] // 2), OUT / "cavernas_beiral_viga.png")
    brace = plat[5 * c_ + 34:6 * c_ + 124, 8 * c_:10 * c_ + 10].copy()[:, ::-1]
    _save_rgba(_resized(brace, brace.shape[1] // 2, brace.shape[0] // 2), OUT / "cavernas_beiral_suporte.png")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    textures()
    pieces()
    platforms()


if __name__ == "__main__":
    main()
