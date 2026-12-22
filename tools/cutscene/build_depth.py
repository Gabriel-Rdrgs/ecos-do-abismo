"""Mapas de profundidade das pinturas de cutscene (branco = perto da câmera, preto = longe).

Uso (na raiz do repositório):
    python3 tools/cutscene/build_depth.py
Cada pintura vira uma grade de 8 × 5 casas, marcada a olho (0 = fundo, 9 = primeiro plano), suavizada: o
movimento é pequeno e uma grade macia não rasga o desenho. Pintura nova: acrescente a grade dela aqui.
Saída: assets/cutscenes/profundidade/<pintura>.png (lida pelo CutscenePlayer).
"""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

OUT = Path(__file__).resolve().parents[2] / "assets/cutscenes/profundidade"
GRIDS = {
    "intro_01_ecos": "76310357 76310357 76410467 87411478 99521589",
    "intro_02_colossos": "54421126 56632227 57743238 88874349 99985459",
    "intro_03_eco_perfeito": "53222235 86533568 85688658 86533568 74222247",
    "intro_04_oraculos": "74311369 63211247 74344347 85566558 99888899",
    "intro_05_chama_branca": "86422468 75311357 75322357 87444478 99666699",
    "intro_06_estilhacamento": "11134211 32246433 41346334 45555443 88776788",
    "intro_07_presente": "23111112 46411167 57623267 78644466 99988899",
    "intro_08_vagantes": "11111111 23622332 46643444 57775566 99887778",
    "intro_09_voce": "86421468 86421468 87434578 87434578 98655689",
    "visao_cavernas_1_bancadas": "75322345 64422235 76553445 87754667 99768889",
    "visao_cavernas_2_pedra": "75543127 75544127 65568639 65566889 65556899",
    "visao_cavernas_3_crescendo": "64334447 64345547 54456556 65556567 88778889",
    "visao_cavernas_4_o_que_nao_para": "53334334 52454223 53676335 66788757 88999989",
}


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for name, text in GRIDS.items():
        grid = np.array([[int(c) for c in row] for row in text.split()], dtype=float) / 9.0
        big = ndimage.zoom(np.pad(grid, 1, mode="edge"), 32, order=1, mode="nearest", grid_mode=True)[32:-32, 32:-32]
        smooth = ndimage.gaussian_filter(big, 14, mode="nearest")
        Image.fromarray((smooth * 255).clip(0, 255).astype(np.uint8)).save(OUT / f"{name}.png")
    print(f"{len(GRIDS)} mapas em {OUT}")


if __name__ == "__main__":
    main()
