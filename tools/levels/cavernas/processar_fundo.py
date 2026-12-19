"""Fundo em 6 camadas das Cavernas de Cristal (arte do dev, 1ª rodada, 18/12).

Entrada: assets/source/cavernas/cavernas_fundo_*.jpg (prompts em docs/05_ai_handoffs/prompts_arte_cavernas_cenario.md).
Saída: assets/textures/parallax/cavernas_*.png, usadas por scenes/world/cavernas/cavernas_backdrop.tscn
(C0 a C3) e cavernas_foreground.tscn (C4).

As camadas vieram emendando só na horizontal. Em vez de refazer:
- todas viram repetíveis na horizontal (mistura das bordas, como nas Ruínas: make_tileable);
- C0 fica presa na tela (cobre tudo, não precisa repetir na vertical);
- C1b a C3 somem aos poucos em cima e embaixo (FADE): numa sala alta, a borda da imagem nunca aparece cortada;
- C2 (andaimes que parecem plataforma) sai desfocada e mais apagada, para não competir com o chão;
- C4: só a metade de cima (estalactites). As pontas de rocha de baixo passavam na frente do chão e
  pareciam espinhos (perigo), então ficaram de fora.

Rodar da raiz do projeto: python3 tools/levels/cavernas/processar_fundo.py
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "art"))
from process_art import MAGENTA, TEAL, _despill, _save_rgba, key_color, make_tileable  # noqa: E402

SRC = ROOT / "assets" / "source" / "cavernas"
OUT = ROOT / "assets" / "textures" / "parallax"
BLEND = 300 # px misturados entre a borda direita e a esquerda
FADE = 0.16 # fração da altura que some em cima e embaixo


def _fade_edges(rgba: np.ndarray, frac: float) -> np.ndarray:
    h = rgba.shape[0]
    n = int(h * frac)
    ramp = np.ones(h)
    ramp[:n] = np.linspace(0.0, 1.0, n)
    ramp[h - n:] = np.linspace(1.0, 0.0, n)
    out = rgba.copy()
    out[..., 3] = (out[..., 3].astype(np.float64) * ramp[:, None]).astype(np.uint8)
    return out


def _keyed(name: str) -> np.ndarray:
    return _despill(key_color(SRC / f"{name}.jpg", TEAL, MAGENTA, solid_core=True))


def _soften(rgba: np.ndarray, blur: float, dim: float) -> np.ndarray:
    """Desfoca (em alpha pré-multiplicado, sem halo) e escurece/desbota um pouco a cor."""
    a = rgba[..., 3:4].astype(np.float64) / 255.0
    pre = np.concatenate([rgba[..., :3] * a, a * 255.0], axis=2).astype(np.float64)
    chans = [np.asarray(Image.fromarray(pre[..., i].astype(np.uint8)).filter(ImageFilter.GaussianBlur(blur)),
                        dtype=np.float64) for i in range(4)]
    alpha = chans[3] / 255.0
    rgb = np.stack(chans[:3], axis=2) / np.maximum(alpha, 1e-3)[..., None]
    grey = rgb.mean(axis=2, keepdims=True)
    rgb = (rgb * 0.7 + grey * 0.3) * dim
    return np.dstack([np.clip(rgb, 0, 255), chans[3]]).astype(np.uint8)


def main() -> None:
    wall = np.asarray(Image.open(SRC / "cavernas_fundo_c0_parede.jpg").convert("RGBA"))
    _save_rgba(make_tileable(wall, BLEND), OUT / "cavernas_parede.png")
    for src, out in [("c1b_vazio", "cavernas_vazio"), ("c1_cristais", "cavernas_cristais"),
                     ("c2_mina", "cavernas_mina"), ("c3_rochas", "cavernas_rochas")]:
        rgba = _keyed(f"cavernas_fundo_{src}")
        if src == "c2_mina":
            rgba = _soften(rgba, 4.0, 0.8)
        _save_rgba(_fade_edges(make_tileable(rgba, BLEND), FADE), OUT / f"{out}.png")
    front = make_tileable(_keyed("cavernas_fundo_c4_frente"), BLEND)
    _save_rgba(front[: front.shape[0] // 2], OUT / "cavernas_frente_cima.png")


if __name__ == "__main__":
    main()
