#!/usr/bin/env python3
"""Imagens animadas do campo Details do itch.io (docs/04_production/itch/details/). Sem texto: servem às duas línguas.

    python3 tools/art/build_itch_details.py     # precisa do ffmpeg e das artes já preparadas em site/img

A luz passa, a cor volta e se perde de novo. Tudo termina na cor FUNDO, a mesma da caixa da página: a emenda some.
"""
import math, os, subprocess, sys, tempfile
from concurrent.futures import ProcessPoolExecutor
import numpy as np
from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../.."))
IMG = ROOT + "/site/img/"
OUT = ROOT + "/docs/04_production/itch/details/"
FUNDO = np.array([7, 9, 13], np.float32)
W = 880
LIMITE = 3_000_000  # teto citado nos guias da comunidade


def grava(nome, quadros, fps, cores=128):
    """GIF com paleta própria; se passar do limite, tenta de novo com menos cores."""
    with tempfile.TemporaryDirectory() as t:
        # o que nunca sai da cor do fundo fica transparente: a borda some em qualquer caixa
        vivo = np.max([np.abs(q - FUNDO).max(-1) for q in quadros], axis=0) > 2.5
        alfa = (vivo * 255).astype(np.uint8)
        for i, q in enumerate(quadros):
            Image.fromarray(np.dstack([np.clip(q, 0, 255).astype(np.uint8), alfa])).save("%s/%03d.png" % (t, i))
        for n in (cores, 96, 72, 56, 40):
            filtro = "split[a][b];[a]palettegen=max_colors=%d:stats_mode=full[p];[b][p]paletteuse=dither=bayer:bayer_scale=5:diff_mode=rectangle" % n
            subprocess.run(["ffmpeg", "-v", "error", "-y", "-framerate", str(fps), "-i", t + "/%03d.png", "-vf", filtro, "-loop", "0", OUT + nome], check=True)
            if os.path.getsize(OUT + nome) <= LIMITE:
                break
    print(nome, n, "cores", os.path.getsize(OUT + nome) // 1024, "KB")


def cena(nome, arte, altura, caminho, foco=.5, n=26):
    """Faixa pintada: cinza até a luz passar. `caminho(t)` dá a posição da luz (0..1) num laço fechado."""
    im = Image.open(IMG + arte).convert("RGB")
    h = round(im.height * W / im.width)
    im = im.resize((W, h), Image.LANCZOS)
    y0 = round((h - altura) * foco)
    cor = np.asarray(im.crop((0, y0, W, y0 + altura)), np.float32)
    g = (cor @ np.array([.3, .59, .11], np.float32) / 255)[..., None]
    cinza = (g * g * .42 + g * .13) * np.array([204, 230, 255], np.float32)
    yy, xx = np.mgrid[0:altura, 0:W].astype(np.float32)
    borda = np.clip(np.minimum(yy, altura - 1 - yy) / 60, 0, 1) * np.clip(np.minimum(xx, W - 1 - xx) / 70, 0, 1)
    borda = (borda * borda * (3 - 2 * borda))[..., None]
    mem = np.zeros((altura, W), np.float32)
    out = []
    for volta in range(2):  # a 1ª volta só enche a memória: a 2ª emenda no começo
        for i in range(n):
            lx, ly = caminho(i / n)
            d2 = ((xx - lx * W) ** 2 + (yy - ly * altura) ** 2) / (W * .155) ** 2
            mem = np.maximum(mem * .95, np.exp(-d2 * .8))
            if volta:
                m = mem[..., None]
                q = cinza * (1 - m) + cor * m
                q += cor * np.array([.10, .50, .44], np.float32) * np.exp(-d2 * 3)[..., None] * (1 - g * .8)
                q += np.array([120, 240, 220], np.float32) * np.exp(-d2 * 420)[..., None]
                out.append(q * borda + FUNDO * (1 - borda))
    grava(nome, out, 10)


def cola(q, im, x, y, luz=1.0):
    """Sprite com alfa sobre o quadro; `luz` 0..1 escurece e tira a cor."""
    a = np.asarray(im, np.float32)
    x, y = round(x), round(y)
    x0, x1, y0, y1 = max(x, 0), min(x + im.width, q.shape[1]), max(y, 0), min(y + im.height, q.shape[0])
    if x1 <= x0 or y1 <= y0:
        return
    a = a[y0 - y:y1 - y, x0 - x:x1 - x]
    rgb, al = a[..., :3], a[..., 3:] / 255
    g = rgb.mean(-1, keepdims=True)
    rgb = (g * (1 - luz) + rgb * luz) * (.16 + .84 * luz)
    q[y0:y1, x0:x1] = q[y0:y1, x0:x1] * (1 - al) + rgb * al


def folha(nome, w, h, linha, n, altura):
    im = Image.open(IMG + nome + ".webp").convert("RGBA")
    e = altura / h
    return [im.crop((i * w, linha * h, (i + 1) * w, (linha + 1) * h)).resize((round(w * e), altura), Image.LANCZOS) for i in range(n)]


def brilho(q, x, y, r, f=1.0):
    yy, xx = np.mgrid[0:q.shape[0], 0:q.shape[1]].astype(np.float32)
    q += np.array([95, 227, 205], np.float32) * (f * np.exp(-((xx - x) ** 2 + (yy - y) ** 2) / (r * r)))[..., None]


def chefes():
    h, n = 300, 48
    itens = [(folha("guardiao", 252, 240, 0, 5, 250), 120), (folha("carrasco", 430, 325, 0, 5, 285), 335),
             (folha("lapidario", 214, 193, 0, 2, 200), 540), ([Image.open(IMG + "cristal.webp").convert("RGBA").resize((310, 205), Image.LANCZOS)], 720)]
    out = []
    for i in range(n):
        q = np.tile(FUNDO, (h, W, 1)).astype(np.float32)
        for k, (qs, x) in enumerate(itens):
            d = abs((i / n * 4 - k - .5 + 2) % 4 - 2)
            luz = .10 + .90 * max(0, 1 - max(0, d - .28) * 1.7)
            im = qs[(i // (3 if len(qs) > 2 else 8)) % len(qs)]
            cola(q, im, x - im.width / 2, h - 14 - im.height, luz)
        out.append(q)
    grava("chefes.gif", out, 12)


def caminho():
    """Divisória: o Vagante corre e as Âncoras se acendem quando ele passa."""
    h, n = 120, 60
    corre = folha("vagante", 170, 179, 1, 6, 104)
    anc = Image.open(IMG + "ancora.webp").convert("RGBA")
    anc = anc.resize((42, round(anc.height * 42 / anc.width)), Image.LANCZOS)
    pos = [W * (k + .5) / 7 for k in range(7)]
    out = []
    for i in range(n):
        q = np.tile(FUNDO, (h, W, 1)).astype(np.float32)
        x = -70 + (W + 140) * i / (n - 8)
        fim = max(0, (i - (n - 10)) / 9)  # no fim elas se apagam juntas
        q[h - 5:h - 3] = [110, 104, 90]
        q[h - 3:] = [34, 33, 33]
        fade = np.clip(np.minimum(np.arange(W), W - 1 - np.arange(W)) / 160, 0, 1)[None, :, None]
        q[h - 5:] = q[h - 5:] * fade + FUNDO * (1 - fade)
        for p in pos:
            luz = min(1, max(0, (x - p) / 30)) * (1 - fim)
            cola(q, anc, p - 21, h - 5 - anc.height, luz)
            if luz > 0:
                brilho(q, p, h - 5 - anc.height - 1 + math.sin(i + p) * 1.2, 9, luz)
                brilho(q, p, h - 5 - anc.height, 26, luz * .22)
        im = corre[(i * 2 // 3) % 6]
        brilho(q, x, h - 50, 40, .13)
        cola(q, im, x - im.width / 2, h - 1 - im.height)
        out.append(q)
    grava("caminho.gif", out, 14, 96)


def memorias():
    nomes = ["dardo_de_eco", "leque_de_eco", "lanca_cristalina", "coracao_de_eco", "lamina_sagrada", "luz_reconfortante", "coracao_de_ambar", "olhar_faminto", "promessa_do_parry", "folego_do_colosso"]
    q = np.tile(FUNDO, (96, W, 1)).astype(np.float32)
    for k, m in enumerate(nomes):
        im = Image.open(IMG + "m_%s.webp" % m).convert("RGBA")
        cola(q, im, W * (k + .5) / len(nomes) - im.width / 2, 48 - im.height / 2)
    Image.fromarray(np.clip(q, 0, 255).astype(np.uint8)).save(OUT + "memorias.png")


T = 2 * math.pi
vai = lambda y, a=.06: (lambda t: (.5 - .56 * math.cos(T * t), y + a * math.sin(T * 2 * t)))  # de um lado ao outro e volta
TAREFAS = [
    (cena, "topo.gif", "cena_colosso.jpg", 390, vai(.42, .12), .3, 18),
    (cena, "ruinas.gif", "cena_ruinas.jpg", 300, vai(.5), .35, 22),
    (cena, "santuario.gif", "cena_santuario.jpg", 300, vai(.5), .5),
    (cena, "vila.gif", "cena_vila.jpg", 300, vai(.5), .72),
    (cena, "cavernas.gif", "cena_cavernas.jpg", 300, vai(.5), .5),
    (cena, "fim.gif", "cena_voce.jpg", 340, lambda t: (.5 + .12 * math.sin(T * t), .5 - .3 * math.cos(T * t)), .3),
    (chefes,), (caminho,), (memorias,)]


def roda(i):
    f, *a = TAREFAS[i]
    f(*a)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    with ProcessPoolExecutor(4) as ex:
        list(ex.map(roda, range(len(TAREFAS))))
