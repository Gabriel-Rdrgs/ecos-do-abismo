#!/usr/bin/env python3
"""GIFs do perfil do itch.io (docs/04_production/itch/perfil/): os Ecos escrevem o nome; o olho se abre para o jogo.

    python3 tools/art/build_itch_perfil.py ["Primeira linha" "Segunda linha"]
"""
import math, os, sys
from concurrent.futures import ProcessPoolExecutor
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
import build_itch_details as base
from build_itch_details import FUNDO, IMG, ROOT, W, cola, folha, brilho, grava

base.OUT = ROOT + "/docs/04_production/itch/perfil/"
FONTE = ROOT + "/site/fontes/AlegreyaSC-Bold.ttf"
suave = lambda v: (lambda c: c * c * (3 - 2 * c))(np.clip(v, 0, 1))


def nome(l1, l2):
    h, n, rng = 340, 72, np.random.default_rng(7)
    corpo = 170
    while True:
        f = ImageFont.truetype(FONTE, corpo)
        if max(f.getlength(l1), f.getlength(l2)) <= 590:
            break
        corpo -= 2
    m = Image.new("L", (W, h))
    d = ImageDraw.Draw(m)
    d.text((560, 100), l1, 255, f, anchor="mm")
    d.text((560, 222), l2, 255, f, anchor="mm")
    a = np.asarray(m, np.float32) / 255
    halo = np.asarray(m.filter(ImageFilter.GaussianBlur(11)), np.float32) / 255
    yy, xx = np.mgrid[0:h, 0:W].astype(np.float32)
    # pedra gasta: claro em cima, veios escuros
    veio = np.asarray(Image.fromarray((rng.random((h // 5, W // 5)) * 255).astype(np.uint8)).resize((W, h), Image.BICUBIC), np.float32) / 255
    pedra = np.array([226, 220, 200], np.float32) * ((.70 + .30 * veio) * (1.06 - .22 * ((yy - 40) % 122) / 122))[..., None]
    ys, xs = np.nonzero(a > .6)
    k = rng.choice(len(xs), 1500, replace=False)
    alvo = np.stack([xs[k], ys[k]], 1).astype(np.float32)
    peito = np.array([129., 200.], np.float32)
    ordem = (alvo[:, 0] - 250) / 620  # escreve da esquerda para a direita
    atraso = np.clip(ordem, 0, 1) * .16 + rng.random(len(k)) * .07
    c1 = peito + np.stack([rng.uniform(-90, 260, len(k)), rng.uniform(-260, 90, len(k))], 1)
    c2 = peito + np.stack([rng.uniform(60, 420, len(k)), rng.uniform(-60, 230, len(k))], 1)
    parado = folha("vagante", 170, 179, 0, 4, 250)
    out = []
    for i in range(n):
        t = (i / n + .46) % 1  # o 1º quadro já mostra o nome inteiro
        ida, volta = suave((t - .02 - atraso) / .17), suave((t - .66 - atraso * .8) / .17)
        s = (ida * (1 - volta))[:, None]
        c = np.where((volta > 0)[:, None], c2, c1)
        p = (1 - s) ** 2 * peito + 2 * s * (1 - s) * c + s * s * alvo
        voa = np.clip(4 * s[:, 0] * (1 - s[:, 0]) * 1.6, 0, 1)
        forca = np.where((ida > 0) & (volta < 1), .30 + .70 * voa, 0)
        q = np.tile(FUNDO, (h, W, 1)).astype(np.float32)
        frente = np.clip((xx - 250) / 620, 0, 1)
        fx = suave((t - .20 - frente * .17) / .07) * (1 - suave((t - .64 - frente * .13) / .07))
        cheio = (a * fx)[..., None]
        q += np.array([60, 190, 170], np.float32) * (halo * fx * (.42 + .10 * math.sin(i / n * 2 * math.pi * 3)))[..., None]
        q = q * (1 - cheio) + pedra * cheio
        brilho(q, *peito, 90, .16)
        cola(q, parado[(i // 6) % 4], 6, h - 20 - 250)
        pts = np.zeros((h, W), np.float32)
        px, py = np.clip(p[:, 0], 2, W - 4).astype(int), np.clip(p[:, 1], 2, h - 4).astype(int)
        forca = forca * (1 - .85 * fx[py, px] * (voa < .2))
        for dx, dy, v in ((0, 0, 1), (1, 0, .55), (0, 1, .55), (-1, 0, .3), (0, -1, .3)):
            np.add.at(pts, (py + dy, px + dx), forca * v)
        luz = np.asarray(Image.fromarray(np.clip(pts * 150, 0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(5)), np.float32) / 255
        q += np.array([150, 255, 236], np.float32) * np.clip(pts, 0, 1)[..., None] + np.array([70, 220, 196], np.float32) * (luz * 1.5)[..., None]
        chao = suave(np.minimum(np.arange(W), W - 1 - np.arange(W)) / 200)[None, :, None]
        q[h - 21:h - 19] = q[h - 21:h - 19] * (1 - chao) + np.array([110, 104, 90], np.float32) * chao
        out.append(q)
    grava("nome.gif", out, 12)


def olho():
    h, n = 430, 60
    im = Image.open(IMG + "olho.jpg").convert("RGB").resize((760, 428), Image.LANCZOS)
    logo = Image.open(IMG + "logo.webp").convert("RGBA").resize((600, 83), Image.LANCZOS)
    yy, xx = np.mgrid[0:h, 0:W].astype(np.float32)
    cx, cy = W / 2, 160.
    out = []
    for i in range(n):
        t = (i / n + .42) % 1
        ab = float(suave((t - .06) / .16) * (1 - suave((t - .86) / .09)))
        ab *= 1 - .9 * math.exp(-((t - .60) / .018) ** 2)  # uma piscada
        olha = 26 * float(suave((t - .30) / .05) - 2 * suave((t - .46) / .05) + suave((t - .68) / .05))
        tela = Image.new("RGB", (W, h))
        tela.paste(im, (round(cx - 380 + olha), round(cy - 214)))
        iris = np.asarray(tela, np.float32) * (1.05 + .10 * math.sin(i / n * 6 * math.pi))
        arco = np.sqrt(np.clip(1 - ((xx - cx) / 330) ** 2, 0, 1)) ** 1.5
        borda = np.where(yy < cy, 142, 118) * arco * ab - np.abs(yy - cy)
        dentro = np.clip(borda / 16, 0, 1)[..., None] * min(1, ab * 4)
        q = FUNDO + iris * dentro
        fio = np.exp(-(borda / 3.2) ** 2) * (arco > .02) * arco
        q += np.array([80, 200, 180], np.float32) * (fio * (.30 + .25 * ab))[..., None]
        cola(q, logo, cx - 300, 322, .22 + .78 * ab)
        q += np.array([40, 120, 108], np.float32) * (ab * .35 * np.exp(-((xx - cx) / 330) ** 2 - ((yy - 364) / 46) ** 2))[..., None]
        out.append(q)
    grava("olho.gif", out, 12)


if __name__ == "__main__":
    a = sys.argv[1:3] if len(sys.argv) > 2 else ["Gabriel", "Rodrigues"]
    with ProcessPoolExecutor(2) as ex:
        for r in [ex.submit(nome, *a), ex.submit(olho)]:
            r.result()
