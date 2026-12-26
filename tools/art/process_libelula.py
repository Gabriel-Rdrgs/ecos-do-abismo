#!/usr/bin/env python3
"""Recorta as tiras da Libélula, o cuspe e a poça. Fundo magenta vira transparência.
Uso, na raiz: python3 tools/art/process_libelula.py
As tiras de aviso, mergulho e morte saíram viradas para a esquerda: o script espelha,
porque o jogo desenha a libélula virada para a direita."""
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "assets/source/pantano"
OUT_SPR = ROOT / "assets/sprites/enemy"
OUT_WORLD = ROOT / "assets/sprites/world/pantano"
CELL = (192, 112)


def key(im: Image.Image) -> Image.Image:
	arr = np.array(im.convert("RGBA"))
	rgb = arr[:, :, :3].astype(np.int16)
	border = np.concatenate([rgb[0], rgb[-1], rgb[:, 0], rgb[:, -1]])
	bg = np.median(border, axis=0)
	dist = np.abs(rgb - bg).sum(axis=2)
	arr[:, :, 3] = np.where(dist < 48, 0, 255)
	near = (dist >= 48) & (dist < 78)
	arr[:, :, 3] = np.where(near, 110, arr[:, :, 3])
	return Image.fromarray(arr)


def frames_of(im: Image.Image, expect: int) -> list[Image.Image]:
	alpha = np.array(im.getchannel("A"))
	# uma asa fina não pode juntar dois quadros: coluna quase vazia conta como vão
	dens = (alpha > 20).sum(axis=0)
	cols = dens > 8
	spans: list[tuple[int, int]] = []
	start = -1
	for x, filled in enumerate(cols):
		if filled and start < 0:
			start = x
		elif not filled and start >= 0:
			spans.append((start, x))
			start = -1
	if start >= 0:
		spans.append((start, im.width))
	spans = [s for s in spans if s[1] - s[0] >= 12]
	# se ainda faltou vão, parte o trecho mais largo no ponto mais fino
	while len(spans) < expect:
		i = max(range(len(spans)), key=lambda k: spans[k][1] - spans[k][0])
		x0, x1 = spans[i]
		if x1 - x0 < 16:
			break
		cut = x0 + 8 + int(np.argmin(dens[x0 + 8:x1 - 8]))
		spans[i:i + 1] = [(x0, cut), (cut, x1)]
	if len(spans) != expect:
		w = im.width // expect
		spans = [(i * w, (i + 1) * w if i < expect - 1 else im.width) for i in range(expect)]
	out: list[Image.Image] = []
	for x0, x1 in spans:
		crop = im.crop((x0, 0, x1, im.height))
		box = crop.getbbox()
		if box is None:
			raise SystemExit("quadro vazio")
		out.append(crop.crop(box))
	return out


def fit_row(frames: list[Image.Image]) -> list[Image.Image]:
	scale = 78 / max(f.height for f in frames)
	for f in frames:
		scale = min(scale, (CELL[0] - 8) / f.width, (CELL[1] - 8) / f.height)
	row: list[Image.Image] = []
	for f in frames:
		nw, nh = max(1, int(f.width * scale)), max(1, int(f.height * scale))
		small = f.resize((nw, nh), Image.Resampling.LANCZOS)
		canvas = Image.new("RGBA", CELL, (0, 0, 0, 0))
		canvas.paste(small, ((CELL[0] - nw) // 2, (CELL[1] - nh) // 2), small)
		row.append(canvas)
	return row


def main() -> None:
	strips = [
		("voo", SRC / "pantano_libelula_voo_tira.png", 4, False),
		("aviso", SRC / "pantano_libelula_aviso_tira.png", 2, True),
		("mergulho", SRC / "pantano_libelula_mergulho_tira.png", 3, True),
		("morte", SRC / "pantano_libelula_morte_tira.png", 4, True),
	]
	sheet = Image.new("RGBA", (CELL[0] * 4, CELL[1] * 4), (0, 0, 0, 0))
	for r, (name, path, n, flip) in enumerate(strips):
		keyed = key(Image.open(path))
		pieces = frames_of(keyed, n)
		if flip:
			pieces = [p.transpose(Image.Transpose.FLIP_LEFT_RIGHT) for p in pieces]
		row = fit_row(pieces)
		for c, fr in enumerate(row):
			sheet.paste(fr, (c * CELL[0], r * CELL[1]), fr)
		print(name, n)
	sheet.save(OUT_SPR / "pantano_libelula.png")

	for src_name, dst, size in (
		("pantano_cuspe.png", OUT_SPR / "pantano_cuspe.png", (28, 22)),
		("pantano_poca.png", OUT_WORLD / "pantano_poca.png", (96, 28)),
	):
		im = key(Image.open(SRC / src_name))
		im = im.crop(im.getbbox())
		im.thumbnail(size, Image.Resampling.LANCZOS)
		canvas = Image.new("RGBA", size, (0, 0, 0, 0))
		canvas.paste(im, ((size[0] - im.width) // 2, size[1] - im.height), im)
		canvas.save(dst)
		print(dst.name, canvas.size)


if __name__ == "__main__":
	main()
