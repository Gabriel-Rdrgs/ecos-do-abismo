"""Ícones e projéteis do Pântano, a partir das artes do dev (assets/source/pantano/).

Uso (na raiz do repositório):
    python3 tools/levels/pantano/processar_itens.py

- I4 `licao_decorada.png` (fundo preto) -> assets/ui/memorias/icone_licao_decorada.png (64x64, como os outros ícones
  de Memória). O fundo preto sai pelo brilho: tudo que é quase preto e encosta na borda vira transparente (o preto de
  dentro do desenho fica).
- E1 `pantano_projeteis.png` (4 células de 500 px, magenta) -> assets/sprites/enemy/pantano_projetil_<nome>.png, em 2x
  do jogo: esporo pequeno, esporo grande, esporo teal e a página em chamas (a da Primeira da Turma).
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "art"))
import process_art as pa  # noqa: E402

SRC = ROOT / "assets" / "source" / "pantano"
ICONS = ROOT / "assets" / "ui" / "memorias"
ENEMY = ROOT / "assets" / "sprites" / "enemy"

# ícone: arquivo de origem -> nome de saída
ICON_FILES = {"licao_decorada.png": "icone_licao_decorada.png"}
# E1: nome de cada célula e o tamanho no jogo (px do lado maior)
PROJECTILES = [("esporo", 14), ("esporo_grande", 22), ("esporo_teal", 16), ("pagina", 30)]


def off_black(path: Path) -> np.ndarray:
    """Tira o fundo preto: o preto ligado à borda some; a borda do desenho fica macia."""
    rgb = np.asarray(Image.open(path).convert("RGB")).astype(np.float32)
    bright = rgb.max(axis=2)
    dark = bright < 22
    labels, _ = ndimage.label(dark)
    edge = set(np.unique(np.concatenate([labels[0], labels[-1], labels[:, 0], labels[:, -1]]))) - {0}
    bg = np.isin(labels, list(edge))
    soft = ndimage.gaussian_filter((~bg).astype(np.float32), 1.5)
    alpha = np.clip(soft * 1.6 - 0.3, 0, 1) * 255
    return np.dstack([rgb, alpha]).astype(np.uint8)


def icons() -> None:
    for src, out in ICON_FILES.items():
        a = pa.crop_alpha(off_black(SRC / src), 4)
        side = max(a.shape[:2])
        sq = np.zeros((side, side, 4), np.uint8)
        y0, x0 = (side - a.shape[0]) // 2, (side - a.shape[1]) // 2
        sq[y0:y0 + a.shape[0], x0:x0 + a.shape[1]] = a
        pa._save_rgba(np.asarray(Image.fromarray(sq).resize((64, 64), Image.LANCZOS)), ICONS / out)


def projectiles() -> None:
    rgba = pa.key_color(SRC / "pantano_projeteis.png", pa.TEAL, pa.MAGENTA)
    cell = rgba.shape[1] // len(PROJECTILES)
    for i, (name, size) in enumerate(PROJECTILES):
        a = pa.crop_alpha(rgba[:, i * cell:(i + 1) * cell], 2)
        k = 2.0 * size / max(a.shape[:2])
        im = Image.fromarray(a).resize((max(1, round(a.shape[1] * k)), max(1, round(a.shape[0] * k))), Image.LANCZOS)
        pa._save_rgba(np.asarray(im), ENEMY / f"pantano_projetil_{name}.png")


if __name__ == "__main__":
    icons()
    projectiles()
