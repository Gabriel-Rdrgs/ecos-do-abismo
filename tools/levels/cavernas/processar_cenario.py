"""Recorta a arte de cenário das Cavernas (prompts D1–D10 e T4 de docs/05_ai_handoffs/prompts_arte_cavernas_falta.md).

Entrada: assets/source/cavernas/*.jpg (fundo magenta liso).
Saída: assets/sprites/world/cavernas/*.png, sempre com o DOBRO do tamanho de jogo (o jogo desenha com escala 0.5,
como o `deco()` do level_builder). A linha de chão que a IA desenha embaixo de cada objeto é apagada: a base do
PNG é o chão.

  Decorações (D1–D4, 4 por folha, mesma escala para todas: DECO_SCALE px de jogo por px da folha):
    cristal_pequeno/medio/grande/pendurado, mina_carrinho/escora/minerio/lanterna,
    lab_bancada/frascos/lente/cuba, cripta_caixao/caixao_quebrado/vaso/atril
  Cristal que fala (D5): cristal_que_fala_calado / _falando (mesmo enquadramento, para trocar um pelo outro)
  Pilar (D6): pilar_inteiro / pilar_rachado / pilar_quebrado (mesmo enquadramento)
  Portão (D7): portao_fechado / portao_desfazendo (mesmo enquadramento)
  Túmulo (D8–D10): tumulo_coberto / tumulo_aberto / tumulo_vazio — enquadramento comum: o caixão tem
    TOMB_W px de jogo, a borda esquerda dele fica a TOMB_LEFT px da esquerda do PNG (em px de jogo) e a base é o chão
  Travas (T4): trava_cristal (bloco 2x3), trava_espelho e trava_gelo (faixas 4x1)
  Bloco de gelo do K8 (cavernas_bloco_gelo.png, 8x6): trava_gelo_bloco

Uso: python3 tools/levels/cavernas/processar_cenario.py
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "art"))
from process_art import TEAL, MAGENTA, key_color  # noqa: E402

SRC = ROOT / "assets" / "source" / "cavernas"
OUT = ROOT / "assets" / "sprites" / "world" / "cavernas"
DECO_SCALE = 0.24  # px de jogo por px das folhas de decoração (célula de 500 px)
TOMB_W = 104.0     # largura do caixão no jogo (a laje do twin_blades_tomb.gd)
TOMB_LEFT = 64.0   # margem à esquerda do caixão no PNG, em px de jogo
TOMB_BOX = (TOMB_LEFT + TOMB_W + 76.0, 112.0)  # tamanho do PNG do túmulo, em px de jogo


def _key(name: str) -> np.ndarray:
    return key_color(SRC / name, TEAL, MAGENTA, solid_core=True)


def _erase_ground(rgba: np.ndarray, x0: int, x1: int) -> int:
    """Apaga a linha de chão desenhada entre x0 e x1 (e tudo abaixo dela). Devolve o y do chão (topo da linha);
    sem linha, a base do desenho."""
    a = rgba[:, x0:x1, 3] > 40
    ys = np.nonzero(a.any(axis=1))[0]
    bottom = int(ys.max()) + 1
    # a linha passa por colunas vazias (sem desenho acima dela): olha as colunas sem nada até 60 px da base
    empty = ~a[:bottom - 60].any(axis=0)
    if empty.sum() < 20:
        return bottom
    frac = a[:, empty].mean(axis=1)
    rows = [y for y in range(bottom - 60, bottom) if frac[y] > 0.4]
    if not rows:
        return bottom
    ground = rows[0] - 2  # a borda antisserrilhada da linha começa um pouco antes
    rgba[ground:, x0:x1, 3] = 0
    # sobra da linha (1–2 px de borda) nas colunas onde não há desenho logo acima
    above = (rgba[:ground - 8, x0:x1, 3] > 40).any(axis=0)
    rgba[ground - 8:ground, x0:x1, 3] *= above[None, :]
    return ground


def _crop(rgba: np.ndarray, x0: int, x1: int, y1: int, keep_top: int | None = None) -> np.ndarray:
    """Recorte de x0..x1 até y1, apertado no desenho (o topo, se keep_top for dado, fica fixo)."""
    part = rgba[:y1, x0:x1]
    ys, xs = np.nonzero(part[..., 3] > 8)
    top = ys.min() if keep_top is None else keep_top
    return part[top:, xs.min():xs.max() + 1]


def _save(rgba: np.ndarray, name: str, scale: float) -> None:
    """Salva com o dobro de `scale` (px de jogo por px da fonte)."""
    im = Image.fromarray(rgba)
    w = max(1, round(im.size[0] * scale * 2))
    h = max(1, round(im.size[1] * scale * 2))
    OUT.mkdir(parents=True, exist_ok=True)
    im.resize((w, h), Image.LANCZOS).save(OUT / f"{name}.png", optimize=True)
    print(f"{name}.png  {w}x{h}  (jogo {w / 2:.0f}x{h / 2:.0f})")


def decor_sheet(src: str, names: list, hanging: tuple = ()) -> None:
    rgba = _key(src)
    cell = rgba.shape[1] // 4
    for i, name in enumerate(names):
        x0, x1 = i * cell, (i + 1) * cell
        if i in hanging:  # pendurado: encosta no topo, sem chão
            ys = np.nonzero((rgba[:, x0:x1, 3] > 40).any(axis=1))[0]
            _save(_crop(rgba, x0, x1, int(ys.max()) + 1), name, DECO_SCALE)
        else:
            ground = _erase_ground(rgba, x0, x1)
            _save(_crop(rgba, x0, x1, ground), name, DECO_SCALE)


def frames_same_box(src: str, names: list, scale: float, ground_line: bool = True) -> None:
    """Quadros lado a lado com o mesmo enquadramento (topo, base e largura comuns)."""
    rgba = _key(src)
    cell = rgba.shape[1] // len(names)
    grounds = [(_erase_ground(rgba, i * cell, (i + 1) * cell) if ground_line else rgba.shape[0]) for i in range(len(names))]
    y1 = min(grounds)
    ys = np.nonzero((rgba[:y1, :, 3] > 8).any(axis=1))[0]
    top = int(ys.min())
    left, right = cell, 0
    for i in range(len(names)):
        xs = np.nonzero((rgba[top:y1, i * cell:(i + 1) * cell, 3] > 8).any(axis=0))[0]
        center = i * cell + cell // 2
        left = min(left, center - (i * cell + int(xs.min())))
        right = max(right, i * cell + int(xs.max()) - center)
    half = max(left, right) + 1
    for i, name in enumerate(names):
        center = i * cell + cell // 2
        part = rgba[top:y1, max(center - half, 0):center + half]
        _save(part, name, scale)


def _box_columns(rgba: np.ndarray, ground: int) -> tuple[int, int]:
    """Laterais do caixão: colunas cinzentas (pedra, pouca saturação) na faixa logo acima do chão."""
    band = rgba[ground - 60:ground - 20]
    rgb = band[..., :3].astype(int)
    grey = (band[..., 3] > 200) & (rgb.max(axis=2) - rgb.min(axis=2) < 22)
    cols = grey.sum(axis=0)
    xs = np.nonzero(cols > 0.5 * cols.max())[0]
    return int(xs.min()), int(xs.max())


def tomb(src: str, name: str, box: tuple | None = None) -> tuple:
    rgba = _key(src)
    ground = _erase_ground(rgba, 0, rgba.shape[1])
    bx0, bx1 = box if box is not None else _box_columns(rgba, ground)
    s = TOMB_W / (bx1 - bx0)  # px de jogo por px da fonte
    x0 = round(bx0 - TOMB_LEFT / s)
    w, h = round(TOMB_BOX[0] / s), round(TOMB_BOX[1] / s)
    canvas = np.zeros((h, w, 4), np.uint8)
    sx0, sy0 = max(x0, 0), max(ground - h, 0)
    part = rgba[sy0:ground, sx0:min(x0 + w, rgba.shape[1])]
    canvas[h - part.shape[0]:, sx0 - x0:sx0 - x0 + part.shape[1]] = part
    print(f"  {name}: caixão x {bx0}..{bx1} da fonte, escala {s:.4f}")
    _save(canvas, name, s)
    return bx0, bx1


def travas() -> None:
    rgba = _key("cavernas_travas_01.jpg")
    lab, _ = ndimage.label(rgba[..., 3] > 40, structure=np.ones((3, 3)))
    boxes = [b for b in ndimage.find_objects(lab) if (b[0].stop - b[0].start) * (b[1].stop - b[1].start) > 20000]
    # coluna lisa (já feita em processar_parede_lisa.py), cristal 2x3, espelho 4x1 (em cima), gelo 4x1 (embaixo)
    boxes.sort(key=lambda b: (b[1].start, b[0].start))
    lisa, cristal, espelho, gelo = boxes
    for b, name, game_w in ((cristal, "trava_cristal", 64), (espelho, "trava_espelho", 128), (gelo, "trava_gelo", 128)):
        part = rgba[b[0].start + 6:b[0].stop - 6, b[1].start + 6:b[1].stop - 6].copy()
        _save(part, name, game_w / part.shape[1])


def ice_block() -> None:
    """Bloco de gelo do K8 (8 x 6 células), uma peça só. A rocha que a IA pôs nos lados (começa mais abaixo
    que o topo do gelo) fica de fora: a largura é a das colunas que já têm gelo logo abaixo do topo."""
    src = SRC / "cavernas_bloco_gelo.png"
    if not src.exists():
        return
    rgba = key_color(src, TEAL, MAGENTA, solid_core=True)
    a = rgba[..., 3] > 128
    top = int(np.nonzero(a.any(axis=1))[0].min())
    xs = np.nonzero(a[top + 12])[0]
    ys = np.nonzero(a[:, xs.min():xs.max() + 1].any(axis=1))[0]
    part = rgba[top + 4:ys.max() - 2, xs.min() + 12:xs.max() - 11].copy()  # sem a franja escura das bordas
    part[..., 3] = 255
    _save(part, "trava_gelo_bloco", 256 / part.shape[1])


def main() -> None:
    decor_sheet("cavernas_deco_cristais.jpg", ["cristal_pequeno", "cristal_medio", "cristal_grande", "cristal_pendurado"], (3,))
    decor_sheet("cavernas_deco_mina.jpg", ["mina_carrinho", "mina_escora", "mina_minerio", "mina_lanterna"], (3,))
    decor_sheet("cavernas_deco_laboratorio.jpg", ["lab_bancada", "lab_frascos", "lab_lente", "lab_cuba"])
    decor_sheet("cavernas_deco_criptas.jpg", ["cripta_caixao", "cripta_caixao_quebrado", "cripta_vaso", "cripta_atril"])
    frames_same_box("cavernas_cristal_que_fala.jpg", ["cristal_que_fala_calado", "cristal_que_fala_falando"], 0.115)
    frames_same_box("cavernas_pilar.jpg", ["pilar_inteiro", "pilar_rachado", "pilar_quebrado"], 0.2)
    frames_same_box("cavernas_portao_de_cristal.jpg", ["portao_fechado", "portao_desfazendo"], 0.1, ground_line=False)
    tomb("tumulo_coberto.jpg", "tumulo_coberto")
    # o vazio tem o mesmo enquadramento do aberto (a tampa caída atrapalharia achar as laterais do caixão)
    tomb("tumulo_vazio.jpg", "tumulo_vazio", tomb("tumulo_aberto.jpg", "tumulo_aberto"))
    travas()
    ice_block()


if __name__ == "__main__":
    main()
