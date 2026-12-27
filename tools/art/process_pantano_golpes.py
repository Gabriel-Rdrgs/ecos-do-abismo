#!/usr/bin/env python3
"""Recorta a raiz, o aviso, a onda do Rei e a língua do Sapo.
Fundo magenta vira transparência. Uso, na raiz:
    python3 tools/art/process_pantano_golpes.py
Os PNG saem com o dobro do tamanho do jogo (a folha dos inimigos também tem 2 px por px)."""
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "assets/source/pantano"
OUT = ROOT / "assets/sprites/enemy"

# arquivo de origem, nome no jogo, tamanho final (2x)
JOBS = (
	("pantano_rei_raiz.jpg", "pantano_rei_raiz.png", (96, 144)),
	("pantano_rei_raiz_aviso.jpg", "pantano_rei_raiz_aviso.png", (112, 36)),
	("pantano_rei_onda.jpg", "pantano_rei_onda.png", (192, 72)),
	("pantano_sapo_lingua.jpg", "pantano_sapo_lingua.png", (256, 48)),
)
# A língua é esticada no jogo: o PNG precisa ir da base até a ponta, sem folga nas laterais.
TIGHT = {"pantano_sapo_lingua.png"}


def key(im: Image.Image) -> Image.Image:
	arr = np.array(im.convert("RGBA"))
	rgb = arr[:, :, :3].astype(np.float32)
	border = np.concatenate([rgb[0], rgb[-1], rgb[:, 0], rgb[:, -1]])
	bg = np.median(border, axis=0)
	dist = np.linalg.norm(rgb - bg, axis=2)
	# Magenta: vermelho e azul altos, verde baixo. A língua é rosada, então o corte
	# olha a distância do fundo, não só a cor rosa.
	alpha = np.clip((dist - 36.0) / 42.0, 0.0, 1.0)
	arr[:, :, 3] = (alpha * 255.0).astype(np.uint8)
	# Tira o magenta que sobrou na borda, sem apagar o miolo.
	edge = (arr[:, :, 3] > 0) & (arr[:, :, 3] < 250)
	spill = edge & (rgb[:, :, 0] > rgb[:, :, 1] + 30) & (rgb[:, :, 2] > rgb[:, :, 1] + 30)
	arr[:, :, 0] = np.where(spill, np.minimum(arr[:, :, 0], arr[:, :, 1] + 28), arr[:, :, 0])
	arr[:, :, 2] = np.where(spill, np.minimum(arr[:, :, 2], arr[:, :, 1] + 28), arr[:, :, 2])
	arr[:, :, 3] = np.where(spill & (dist < 70.0), 0, arr[:, :, 3])
	return Image.fromarray(arr)


def fit(im: Image.Image, size: tuple[int, int]) -> Image.Image:
	box = im.getbbox()
	if box is None:
		raise SystemExit("imagem vazia depois do recorte")
	im = im.crop(box)
	scale = min(size[0] / im.width, size[1] / im.height)
	nw = max(1, int(round(im.width * scale)))
	nh = max(1, int(round(im.height * scale)))
	im = im.resize((nw, nh), Image.Resampling.LANCZOS)
	canvas = Image.new("RGBA", size, (0, 0, 0, 0))
	canvas.paste(im, ((size[0] - nw) // 2, size[1] - nh), im)
	return canvas


def tight(im: Image.Image, size: tuple[int, int]) -> Image.Image:
	box = im.getbbox()
	if box is None:
		raise SystemExit("imagem vazia depois do recorte")
	im = im.crop(box)
	return im.resize(size, Image.Resampling.LANCZOS)


def main() -> None:
	for src_name, dst_name, size in JOBS:
		keyed = key(Image.open(SRC / src_name))
		out = tight(keyed, size) if dst_name in TIGHT else fit(keyed, size)
		out.save(OUT / dst_name)
		alpha = np.array(out.getchannel("A"))
		print(dst_name, out.size, "opacos", int((alpha > 20).sum()))


if __name__ == "__main__":
	main()
