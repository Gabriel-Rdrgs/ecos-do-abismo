"""Processa a arte do Pântano da Podridão (assets/source/pantano/; prompts em docs/05_ai_handoffs/prompts_arte_pantano.md).

Uso (na raiz do repositório):
    python3 tools/levels/pantano/processar_arte.py

Usa as funções do tools/art/process_art.py (recorte do magenta, peças do terreno), como o process_vila_art.py da Vila.
Saídas:
- Terreno (skin "pantano"): assets/tilesets/pantano/pantano_*.png + scripts/world/pantano_dual_pieces.gd
  - pantano_dual.png: as peças "dual grid" cortadas da T1 e da T2 (o chão natural: turfa, raízes, musgo). A
    combinação de cada peça vem do MOLDE; a peça só entra se a pintura bater com ele (MIN_MATCH: 0,75 na T1, cujas
    ilhas pequenas saíram arredondadas e são as únicas com as diagonais 0110/1001; 0,85 na T2, cuja laje saiu fina).
  - pantano_laje_*.png: o tronco caído da T3 (a plataforma atravessável, `-` no mapa).
  - pantano_beiral_viga.png / pantano_beiral_suporte.png: a tábua de estante e a mão-francesa da T3 (o beiral).
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "art"))
import numpy as np  # noqa: E402
from PIL import Image  # noqa: E402

import process_art as pa  # noqa: E402

SRC = ROOT / "assets" / "source" / "pantano"
TILES = ROOT / "assets" / "tilesets" / "pantano"
PIECES_GD = ROOT / "scripts" / "world" / "pantano_dual_pieces.gd"
# Na T3 (2000 px de largura, mesmo molde da Vila): a tábua da estante da esquerda e a mão-francesa embaixo dela.
MOLDS = ROOT / "assets" / "source" / "moldes"
TERRAIN = [("pantano_terreno_01.png", "molde_terreno_01.png", 0.75),
           ("pantano_terreno_02.png", "molde_terreno_02.png", 0.85)]
MIN_BRIGHTNESS = 0.9  # o miolo da T1/T2 varia muito (raízes escuras): mais apertado que os 0,85 das Ruínas
LEDGE_BEAM_BOX = (333, 498, 836, 556)
LEDGE_BRACKET_BOX = (333, 552, 590, 760)


def _mold_alpha(name: str) -> np.ndarray:
    m = np.asarray(Image.open(MOLDS / name).convert("RGB").resize(pa.DUAL_MOLD_SIZE, Image.NEAREST)).astype(int)
    rock = ~((m[..., 0] > 180) & (m[..., 2] > 180) & (m[..., 1] < 110))
    return np.where(rock, 255, 0).astype(np.uint8)


def build_dual() -> None:
    """Como o pa._build_dual, com a combinação tirada do molde e a peça só quando a pintura bate com ele."""
    c_ = pa.DUAL_CELL
    cols, rows = pa.DUAL_MOLD_SIZE[0] // c_, pa.DUAL_MOLD_SIZE[1] // c_
    by_mask: dict[int, list] = {}
    for src, mold, min_match in TERRAIN:
        rgba = pa._resized(pa.key_magenta(SRC / src), *pa.DUAL_MOLD_SIZE)
        alpha = _mold_alpha(mold)
        shape = np.zeros((*alpha.shape, 4), np.uint8)
        shape[..., 3] = alpha
        masks = [[pa._dual_mask(shape[r * c_:(r + 1) * c_, c * c_:(c + 1) * c_]) for c in range(cols)]
                 for r in range(rows)]
        kept, dropped = 0, 0
        for r in range(rows):
            for c in range(cols):
                mask = masks[r][c]
                if mask == 0:
                    continue
                sl = (slice(r * c_, (r + 1) * c_), slice(c * c_, (c + 1) * c_))
                match = float(((rgba[sl][..., 3] > 128) == (alpha[sl] > 128)).mean())
                if match < min_match:
                    dropped += 1
                    continue
                group = by_mask.setdefault(mask, [])
                above = masks[r - 1][c] if r > 0 else -1
                if len(group) < pa.DUAL_MAX_VARIANTS and sum(1 for a, _ in group if a == above) < pa.DUAL_MAX_PER_ABOVE:
                    group.append((above, pa._resized(rgba[sl], pa.DUAL_TEX, pa.DUAL_TEX)))
                    kept += 1
        print(f"{src}: {kept} peças; fora: {dropped}")
    # Peça bem mais escura que a mais clara da mesma combinação vira um xadrez no chão: sai (como no pa._build_dual).
    def brightness(img: np.ndarray) -> float:
        opaque = img[..., 3] > 128
        return float(img[..., :3][opaque].mean()) if opaque.any() else 0.0
    for mask, group in by_mask.items():
        top = max(brightness(img) for _, img in group)
        by_mask[mask] = [pc for pc in group if brightness(pc[1]) >= MIN_BRIGHTNESS * top]
    missing = [m for m in range(1, 16) if m not in by_mask]
    assert not missing, f"faltam combinações {missing}"
    t = pa.DUAL_TEX
    atlas = np.zeros((16 * t, pa.DUAL_MAX_VARIANTS * t, 4), np.uint8)
    meta = []
    for mask, group in sorted(by_mask.items()):
        for i, (above, img) in enumerate(group):
            atlas[mask * t:(mask + 1) * t, i * t:(i + 1) * t] = img
            meta.append(f"\tVector3i({mask}, {above}, {i}),")
    pa._save_rgba(atlas, TILES / "pantano_dual.png")
    PIECES_GD.write_text(
        "# GERADO por tools/levels/pantano/processar_arte.py: não edite à mão.\n"
        "class_name PantanoDualPieces\n\n"
        "## Peças do atlas assets/tilesets/pantano/pantano_dual.png: (combinação, combinação de cima no molde, coluna).\n"
        "## A combinação também é a linha do atlas. Bits: cima-esq 8, cima-dir 4, baixo-esq 2, baixo-dir 1 (1 = chão).\n"
        f"const TEX_SIZE: int = {t}\n"
        "const PIECES: Array[Vector3i] = [\n" + "\n".join(meta) + "\n]\n")
    print("pantano_dual", {m: len(g) for m, g in sorted(by_mask.items())})


def build_tileset() -> None:
    TILES.mkdir(parents=True, exist_ok=True)
    build_dual()
    plat = pa._resized(pa.key_magenta(SRC / "pantano_plataformas_01.png"), *pa.DUAL_MOLD_SIZE)
    x0, y0 = pa.PLAT2_FALLEN
    for i, name in enumerate(["esq", "meio1", "meio2", "dir"]):
        crop = plat[y0:y0 + pa.DUAL_CELL, x0 + i * pa.DUAL_CELL:x0 + (i + 1) * pa.DUAL_CELL]
        pa._save_rgba(pa._resized(crop, pa.DUAL_TEX, pa.DUAL_TEX), TILES / f"pantano_laje_{name}.png")
    full = pa.key_color(SRC / "pantano_plataformas_01.png", pa.TEAL, pa.MAGENTA, solid_core=True)
    for box, name in ((LEDGE_BEAM_BOX, "pantano_beiral_viga.png"), (LEDGE_BRACKET_BOX, "pantano_beiral_suporte.png")):
        crop = full[box[1]:box[3], box[0]:box[2]]
        w, h = round(crop.shape[1] * pa.SANT_TILE_SCALE), round(crop.shape[0] * pa.SANT_TILE_SCALE)
        pa._save_rgba(pa._resized(crop, w, h), TILES / name)


if __name__ == "__main__":
    build_tileset()
