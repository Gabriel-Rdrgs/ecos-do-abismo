"""Processa o "Fundo de fora" do Pântano (C0–C5; prompts em docs/05_ai_handoffs/prompts_arte_pantano.md).

Uso (na raiz do repositório):
    python3 tools/levels/pantano/processar_fundo.py [--preview]

Lê assets/source/pantano/pantano_fundo_c*.jpg e grava assets/sprites/world/pantano/parallax/*.png, que o
scenes/world/pantano/pantano_backdrop.tscn (C0–C4) e o pantano_foreground.tscn (C5) usam. Mesmo caminho do Vale
(tools/levels/vale/processar_arte.py, de onde vêm o recorte, a névoa no rodapé e a emenda das pontas).
--preview: grava uma montagem das camadas na pasta de rascunho, para conferir sem abrir o Godot.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "art"))
sys.path.insert(0, str(ROOT / "tools" / "levels" / "vale"))
import process_art as pa  # noqa: E402
import processar_arte as vale  # noqa: E402

SRC = ROOT / "assets" / "source" / "pantano"
PARALLAX = ROOT / "assets" / "sprites" / "world" / "pantano" / "parallax"

# Cor da névoa em que cada camada se dissolve embaixo (tirada da névoa pintada na própria camada / no céu).
MIST_FAR = (196, 206, 200)
MIST_MID = (150, 162, 146)
MIST_NEAR = (104, 116, 100)


def cut(name: str) -> np.ndarray:
    vale.SRC = SRC
    return vale.cut(name)


def main() -> None:
    PARALLAX.mkdir(parents=True, exist_ok=True)
    sky = np.asarray(Image.open(SRC / "pantano_fundo_c0_ceu.jpg").convert("RGBA"))
    pa._save_rgba(pa.make_tileable(sky, pa.PARALLAX_BLEND), PARALLAX / "pantano_ceu.png")
    # C1 e C2: o livro de pedra. A névoa pintada embaixo já é clara: a camada só continua nela.
    far = cut("pantano_fundo_c1_muito_longe")
    gap = far[:, 1020:1440]   # entre o livro e a torre: só brejo
    far = np.concatenate([far[:, :1440], gap[:, ::-1], gap, far[:, 1440:]], axis=1)
    pa._save_rgba(vale.tile_skyline(vale._into_mist(far, MIST_FAR, (1000, 1110))), PARALLAX / "pantano_muito_longe.png")
    # C2: o livro grande aparecia duas vezes na mesma tela; a camada ganha brejo vazio (o trecho sem livro, repetido)
    book = cut("pantano_fundo_c2_livro")
    marsh = book[:, 1320:2000]
    book = np.concatenate([book, marsh[:, ::-1], marsh], axis=1)
    pa._save_rgba(vale.tile_skyline(vale._into_mist(book, MIST_FAR, (1000, 1110))), PARALLAX / "pantano_livro.png")
    # C3: arcos e colunas na água. Um pouco de névoa por cima, para ficar atrás do C4.
    mid = cut("pantano_fundo_c3_meio").astype(np.float64)
    mid[..., :3] = mid[..., :3] * 0.8 + np.array(MIST_MID) * 0.2
    pa._save_rgba(vale.tile_skyline(vale._into_mist(mid.astype(np.uint8), MIST_MID, (960, 1100))),
                  PARALLAX / "pantano_meio.png")
    # C4: troncos e raízes. Veio escura como o chão do jogo e parecia caminho: a névoa a empurra para trás.
    near = cut("pantano_fundo_c4_perto").astype(np.float64)
    near[..., :3] = near[..., :3] * 0.4 + np.array(MIST_NEAR) * 0.6
    pa._save_rgba(vale.tile_skyline(vale._into_mist(near.astype(np.uint8), MIST_NEAR, (880, 1060))),
                  PARALLAX / "pantano_perto.png")
    # C5: as três silhuetas da frente, cada uma recortada (o primeiro plano as espalha bem longe uma da outra).
    front = cut("pantano_fundo_c5_frente")
    for i, (x0, x1) in enumerate(((180, 640), (660, 1380), (1400, 1860))):
        pa._save_rgba(pa.crop_alpha(front[:, x0:x1]), PARALLAX / f"pantano_frente_{i + 1}.png")
    print("fundo do Pântano gravado em", PARALLAX.relative_to(ROOT))
    if "--preview" in sys.argv:
        preview()


def preview() -> None:
    """Monta as camadas como o jogo, numa tela de 1920 x 1080 (sem o deslocamento do parallax)."""
    canvas = Image.open(PARALLAX / "pantano_ceu.png").convert("RGBA").resize((1920, 1080))
    for name, y, k in (("pantano_muito_longe", 120, 0.9), ("pantano_livro", 220, 0.85), ("pantano_meio", 330, 0.8),
                       ("pantano_perto", 420, 0.75)):
        layer = Image.open(PARALLAX / f"{name}.png").convert("RGBA")
        layer = layer.resize((round(layer.width * k), round(layer.height * k)))
        canvas.alpha_composite(layer.crop((0, 0, min(1920, layer.width), layer.height)), (0, y))
    out = Path("/tmp/claude-0/s/918441173915/scratchpad/pantano_fundo_preview.png")
    canvas.convert("RGB").save(out)
    print("prévia:", out)


if __name__ == "__main__":
    main()
