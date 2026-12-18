"""Processa a arte da Vila Cerrada (assets/source/vila/, prompts em docs/05_ai_handoffs/prompts_arte_vila.md).

Uso (na raiz do repositório):
    python3 tools/levels/vila/process_vila_art.py

Usa as mesmas funções do tools/art/process_art.py (recorte do magenta, emenda sem costura, peças do
terreno), sem mudar aquele arquivo. Saídas:
- Fundos em camadas: assets/sprites/world/vila/parallax/*.png
  (cenas scenes/world/vila/vila_backdrop*.tscn e vila_foreground*.tscn)
- Terreno (skin "vila"): assets/tilesets/vila/vila_*.png + scripts/world/vila_dual_pieces.gd
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "art"))
import process_art as pa  # noqa: E402

SRC = ROOT / "assets" / "source" / "vila"
PARALLAX = ROOT / "assets" / "sprites" / "world" / "vila" / "parallax"
TILES = ROOT / "assets" / "tilesets" / "vila"

# (fonte em assets/source/vila, saída). Todas vêm em magenta e repetem na horizontal: as que encostam
# nas bordas têm as pontas misturadas (PARALLAX_BLEND); as que já têm vazio nas bordas (NO_BLEND)
# ficam inteiras, senão a mistura deixa um "fantasma" (prateleira em cima de prateleira).
LAYERS = [
    ("vila_fundo_c1_muito_longe", "vila_muito_longe"),
    ("vila_fundo_c2_ponte", "vila_ponte"),
    ("vila_fundo_c3_vila", "vila_meio"),
    ("vila_fundo_c4_perto", "vila_perto"),
    ("vila_capela_c4", "capela_perto"),
    ("vila_porao_c1", "porao_arcos"),
    ("vila_porao_c2", "porao_prateleiras"),
    ("vila_porao_c3", "porao_colunas"),
    ("vila_porao_c4", "porao_pilhas"),
]
NO_BLEND = {"capela_perto", "porao_prateleiras"}
# Fundos opacos (sem magenta): só emendam.
OPAQUE = [("vila_fundo_c0_ceu", "vila_ceu"), ("vila_porao_c0", "porao_parede")]
# Silhuetas da frente (C5): só as que descem da borda de cima, para nunca tapar o personagem
# (mesma regra do Santuário, pedido do dev em 16/12). Índice = ordem da esquerda para a direita.
FRONT = [
    ("vila_fundo_c5_frente", 1, "vila_frente_lanterna"),
    ("vila_capela_c5", 1, "capela_frente_incensario"),
    ("vila_porao_c5", 0, "porao_frente_gancho"),
]


def _unlilac(rgba: np.ndarray) -> np.ndarray:
    """A névoa que a IA pintou sobre o magenta saiu lilás (vermelho E azul acima do verde, cor que não existe
    nesta paleta): vira cinza frio, com o mesmo brilho. Laranja (janela acesa) e dourado não são afetados."""
    out = rgba.astype(np.int16)
    r, g, b = out[..., 0], out[..., 1], out[..., 2]
    lilac = (r > g + 4) & (b > g + 4)
    grey = ((r + g + b) // 3)
    out[..., 0] = np.where(lilac, grey - 3, r)
    out[..., 1] = np.where(lilac, grey, g)
    out[..., 2] = np.where(lilac, grey + 4, b)
    return out.clip(0, 255).astype(np.uint8)


def build_parallax() -> None:
    for src, out in LAYERS:
        rgba = _unlilac(pa._despill(pa.key_color(SRC / f"{src}.jpg", pa.TEAL, pa.MAGENTA, solid_core=True)))
        if out not in NO_BLEND:
            rgba = pa.make_tileable(rgba, pa.PARALLAX_BLEND)
        pa._save_rgba(rgba, PARALLAX / f"{out}.png")
    for src, out in OPAQUE:
        img = np.asarray(Image.open(SRC / f"{src}.jpg").convert("RGBA"))
        pa._save_rgba(pa.make_tileable(img, pa.PARALLAX_BLEND), PARALLAX / f"{out}.png")
    for src, index, out in FRONT:
        rgba, boxes = pa._sheet_objects(SRC / f"{src}.jpg")
        # vidro de lanterna que a IA deixou rosa (o fundo vazou) vira vidro escuro, apagado
        pa._save_rgba(pa.crop_alpha(pa._despill(pa._unpink(rgba[boxes[index]]))), PARALLAX / f"{out}.png")


# T3: o mesmo molde do Santuário, então as mesmas caixas (beiral esquerdo e o suporte embaixo dele).
LEDGE_BEAM_BOX = (333, 498, 836, 556)
LEDGE_BRACKET_BOX = (333, 552, 590, 760)


PIECES_GD = ROOT / "scripts" / "world" / "vila_dual_pieces.gd"
PLASTER_LUM = 130      # mancha de reboco branco (variação do T2): repetida no jogo vira um padrão de pintas
PLASTER_MAX = 0.03     # peça com mais que 3% de pixels assim sai


def _drop_plaster() -> None:
    """Tira do atlas as peças de miolo (combinação 15) com mancha clara de reboco e reescreve o atlas e a lista de peças."""
    import re
    atlas = np.asarray(Image.open(TILES / "vila_dual.png").convert("RGBA")).copy()
    text = PIECES_GD.read_text()
    entries = [tuple(map(int, m)) for m in re.findall(r"Vector3i\((\d+), (-?\d+), (\d+)\)", text)]
    t = pa.DUAL_TEX
    kept: dict[int, list] = {}
    for mask, above, col in entries:
        cell = atlas[mask * t:(mask + 1) * t, col * t:(col + 1) * t]
        rgb = cell[..., :3].astype(np.float64).mean(axis=2)
        bright = ((rgb > PLASTER_LUM) & (cell[..., 3] > 128)).mean()
        if mask != 15 or bright <= PLASTER_MAX: # só o miolo (15); as bordas de cima são claras de propósito
            kept.setdefault(mask, []).append((above, cell.copy()))
    new = np.zeros_like(atlas)
    meta = []
    for mask, group in sorted(kept.items()):
        for i, (above, cell) in enumerate(group):
            new[mask * t:(mask + 1) * t, i * t:(i + 1) * t] = cell
            meta.append(f"\tVector3i({mask}, {above}, {i}),")
    assert all(m in kept for m in range(1, 16)), "uma combinação ficou sem peça"
    pa._save_rgba(new, TILES / "vila_dual.png")
    head = text[:text.index("const PIECES")]
    PIECES_GD.write_text(head + "const PIECES: Array[Vector3i] = [\n" + "\n".join(meta) + "\n]\n")
    print("sem reboco:", {m: len(g) for m, g in sorted(kept.items())})


def build_tileset() -> None:
    pa._build_dual([SRC / "vila_terreno_01.jpg", SRC / "vila_terreno_02.jpg"], TILES / "vila_dual.png",
                   PIECES_GD, "VilaDualPieces")
    _drop_plaster()
    plat = pa._resized(pa.key_magenta(SRC / "vila_plataformas_01.jpg"), *pa.DUAL_MOLD_SIZE)
    x0, y0 = pa.PLAT2_FALLEN
    for i, name in enumerate(["esq", "meio1", "meio2", "dir"]):
        crop = plat[y0:y0 + pa.DUAL_CELL, x0 + i * pa.DUAL_CELL:x0 + (i + 1) * pa.DUAL_CELL]
        pa._save_rgba(pa._resized(crop, pa.DUAL_TEX, pa.DUAL_TEX), TILES / f"vila_laje_{name}.png")
    full = pa.key_color(SRC / "vila_plataformas_01.jpg", pa.TEAL, pa.MAGENTA, solid_core=True)
    for box, name in ((LEDGE_BEAM_BOX, "vila_beiral_viga.png"), (LEDGE_BRACKET_BOX, "vila_beiral_suporte.png")):
        crop = full[box[1]:box[3], box[0]:box[2]]
        w, h = round(crop.shape[1] * pa.SANT_TILE_SCALE), round(crop.shape[0] * pa.SANT_TILE_SCALE)
        pa._save_rgba(pa._resized(crop, w, h), TILES / name)


if __name__ == "__main__":
    build_parallax()
    build_tileset()
