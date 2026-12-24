"""Processa as peças do cenário (P1–P9) e os fundos de dentro (CI1–CI4) do Pântano.

Uso (na raiz do repositório):
    python3 tools/levels/pantano/processar_pecas.py

Lê assets/source/pantano/pantano_<peça>.jpg (prompts em docs/05_ai_handoffs/prompts_arte_pantano.md) e grava:
- assets/sprites/world/pantano/pantano_<nome>.png: cada peça recortada do magenta e SEM o chão pintado embaixo (a
  peça fica em pé no nosso chão). Em 2x do jogo (64 px por tile), como as decorações das outras áreas: o
  `level_builder.deco()` usa escala 0,5. A altura no jogo de cada peça está na tabela PIECES.
- assets/sprites/world/pantano/parallax/pantano_ci<n>_<nome>.png: os fundos de dentro, emendados nas quatro bordas.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "art"))
sys.path.insert(0, str(ROOT / "tools" / "levels" / "vale"))
import process_art as pa  # noqa: E402
import processar_arte as vale  # noqa: E402

SRC = ROOT / "assets" / "source" / "pantano"
OUT = ROOT / "assets" / "sprites" / "world" / "pantano"
PARALLAX = OUT / "parallax"

# nome de saída: (arquivo de origem, caixa x0, y0, x1, y1 na origem, y1 = a linha do chão, altura no jogo em px,
#                 faixa de pé: quantos px acima do chão ficam só os pixels "de madeira" (o chão pintado sai))
PIECES = {
    # P9: o toco de 2 (lugar alto para esperar a névoa) e a floreira de pedra
    "pantano_toco": ("pantano_tocos", (0, 380, 1000, 880), 66, 0),
    "pantano_floreira": ("pantano_tocos", (1090, 380, 1910, 880), 52, 0),
    # P8: a decoração (duas linhas de quatro)
    "pantano_estante": ("pantano_deco", (80, 50, 420, 455), 86, 35),
    "pantano_carteira": ("pantano_deco", (560, 230, 940, 462), 34, 40),
    "pantano_lousa": ("pantano_deco", (1040, 90, 1460, 462), 62, 40),
    "pantano_cama": ("pantano_deco", (1545, 250, 1955, 455), 28, 35),
    "pantano_livros": ("pantano_deco", (60, 690, 480, 905), 30, 0),
    "pantano_cogumelos": ("pantano_deco", (560, 580, 960, 905), 56, 0),
    "pantano_juncos": ("pantano_deco", (1000, 600, 1500, 900), 58, 0),
    "pantano_placa": ("pantano_deco", (1620, 560, 1880, 925), 56, 0),
    # P1: a fonte da academia (água parada); P2: a estufa de vidro inteiro (a Âncora fica dentro)
    "pantano_fonte": ("pantano_fonte", (120, 590, 880, 1085), 74, 0),
    "pantano_estufa": ("pantano_estufa_inteira", (400, 60, 1600, 1388), 210, 0),
    # Para as salas que ainda não existem (M5, M8, M9): o trono, o portão da arena, o armário e a casa do canaleiro
    "pantano_trono": ("pantano_trono", (130, 120, 960, 910), 150, 0),
    "pantano_trono_rachado": ("pantano_trono", (1080, 120, 1960, 910), 150, 0),
    "pantano_portao": ("pantano_portao_arena", (100, 110, 900, 1392), 200, 0),
    "pantano_portao_aberto": ("pantano_portao_arena", (1100, 110, 1900, 1392), 200, 0),
    "pantano_armario": ("pantano_armario", (95, 75, 675, 935), 120, 0),
    "pantano_armario_aberto": ("pantano_armario", (865, 75, 1445, 935), 120, 0),
    "pantano_casa_canaleiro": ("pantano_casa_canaleiro", (110, 110, 1430, 905), 150, 0),
}
# A placa veio com letras sem sentido: o miolo vira pedra gasta (texto ilegível, como o prompt pedia).
PLAQUE_TEXT = (1655, 665, 1865, 760)
INTERIORS = {
    "pantano_fundo_ci1_estufa": "pantano_ci1_estufa",
    "pantano_fundo_ci2_torre": "pantano_ci2_torre",
    "pantano_fundo_ci3_auditorio": "pantano_ci3_auditorio",
    "pantano_fundo_ci4_canal": "pantano_ci4_canal",
}


def _keyed(name: str) -> np.ndarray:
    vale.SRC = SRC
    return vale.cut(name)


def _fountain_mask(rgba: np.ndarray, box: tuple) -> None:
    """Em volta da bacia a IA pintou o calçamento: fica só o que está dentro do cilindro da fonte."""
    x0, y0 = box[0], box[1]
    h, w = rgba.shape[:2]
    xs = np.arange(w)[None, :] + x0
    ys = np.arange(h)[:, None] + y0
    k = np.clip(1 - ((xs - 500) / 368.0) ** 2, 0, 1)
    bottom = 992 + 85 * np.sqrt(k)
    inside = (np.abs(xs - 500) <= 368) & (ys <= bottom)
    rgba[..., 3] = np.where((ys > 925) & ~inside, 0, rgba[..., 3])


def piece(out: str, src: str, box: tuple, game_h: int, foot: int, cache: dict) -> None:
    if src not in cache:
        cache[src] = _keyed(src)
    x0, y0, x1, y1 = box
    a = cache[src][y0:y1, x0:x1].copy()
    if out == "pantano_fonte":
        _fountain_mask(a, box)
    if foot:
        # a faixa do pé: o calçamento pintado em volta sai; fica a madeira (mais vermelha que azul) e o ferro escuro
        band = a[-foot:].astype(int)
        wood = (band[..., 0] - band[..., 2] > 14) | (band[..., :3].max(axis=2) < 70)
        band[..., 3] = np.where(wood, band[..., 3], 0)
        a[-foot:] = band.astype(np.uint8)
    if out == "pantano_placa":
        px0, py0, px1, py1 = (PLAQUE_TEXT[0] - x0, PLAQUE_TEXT[1] - y0, PLAQUE_TEXT[2] - x0, PLAQUE_TEXT[3] - y0)
        img = Image.fromarray(a)
        region = img.crop((px0, py0, px1, py1)).filter(ImageFilter.MedianFilter(21)).filter(ImageFilter.GaussianBlur(3))
        img.paste(region, (px0, py0))
        a = np.asarray(img).copy()
    a = pa.crop_alpha(a, 0)
    k = 2.0 * game_h / a.shape[0]
    img = Image.fromarray(a).resize((max(1, round(a.shape[1] * k)), 2 * game_h), Image.LANCZOS)
    pa._save_rgba(np.asarray(img), OUT / f"{out}.png")


def interiors() -> None:
    for src, out in INTERIORS.items():
        rgba = np.asarray(Image.open(SRC / f"{src}.jpg").convert("RGBA"))
        rgba = pa.make_tileable(rgba, pa.PARALLAX_BLEND)
        # também de cima para baixo (a Torre e o Canal são altos): mesma emenda, na imagem deitada
        rgba = np.ascontiguousarray(pa.make_tileable(np.ascontiguousarray(rgba.transpose(1, 0, 2)), 160).transpose(1, 0, 2))
        pa._save_rgba(rgba, PARALLAX / f"{out}.png")


def main() -> None:
    cache: dict = {}
    for out, (src, box, game_h, foot) in PIECES.items():
        piece(out, src, box, game_h, foot, cache)
    interiors()


if __name__ == "__main__":
    main()
