"""Desenha o Vale a partir dos mapas ASCII (só para ver o layout; não entra no jogo).
Uso (raiz do projeto): python3 tools/levels/vale/render_vale.py  ->  docs/01_game_design/layout_vale.png e layout_vale_rosto.png"""
import os
from PIL import Image, ImageDraw, ImageFont
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.join(HERE, '../../..')
F = lambda n: ImageFont.truetype(os.path.join(ROOT, 'assets/fonts/AlegreyaSC-Bold.ttf'), n)
# as portas encaixam: mesma altura de chão dos dois lados; a boca da C6 fica em cima da C1
ROOMS = {'01_pe': ('C1 Pé do Colosso', 0, 0), '02_braco': ('C2 Braço Estendido', -108, -5), '03_peito': ('C3 Peito Aberto', -216, -3),
         '04_leito': ('C4 Leito do Veloz', -292, -7), '05_rosto': ('C5 Rosto de Pedra', -108, -42),
         '06_ombro': ('C6 Ombro', -48, -81), '07_mirante': ('C7 Mirante', 60, -81)}
COL = {'#': (120, 132, 118), '-': (150, 112, 62), 'L': (72, 96, 104), 'X': (70, 214, 200), 'Q': (196, 150, 92), 'B': (152, 128, 140),
       '3': (152, 128, 140), 'D': (210, 160, 60), 'Y': (210, 160, 60), '~': (236, 204, 130), 'S': (236, 204, 130), 'W': (196, 96, 70)}
MARK = {'p': ('entrada', 0), 'k': ('Âncora', 1), 'a': ('Veio de Âmbar', 1), 'r': ('Fragmento de Memória', 1), 'h': ('Último Eco', 1),
        'x': ('Lasca de Eco', 1), 'm': ('Sede da Lâmina', 1), 'I': ('Investida', 1), 'j': ('Fragmento da Chama VI', 1), 'g': ('Gralha', 2),
        'c': ('Carniceiro', 2), 's': ('Seguidor', 2), 'e': ('Eco de Colosso', 2), 'Z': ('Sedento (elite)', 2), 'V': ('Veloz (chefe)', 2),
        'G': ('Gorm', 3), 'T': ('Titã', 3), 'C': ('Cálamo', 3), 'v': ('três batidas', 3), 'z': ('Escuta', 3), 't': ('solta a costela', 3),
        '>': ('pegada', 4), '<': ('pegada', 4)}
MC = [(90, 90, 90), (150, 92, 0), (170, 44, 34), (52, 70, 150), (0, 128, 116)]
S = 9


def draw(names, out, scale=S, title=None):
    data = {}
    for n in names:
        l = open(os.path.join(HERE, n + '.txt')).read().splitlines()
        data[n] = (int(l[0].split()[-1]), l[1:])
    x0 = min(ROOMS[n][1] - 6 for n in names); x1 = max(ROOMS[n][1] - 6 + len(data[n][1][0]) for n in names)
    y0 = min(ROOMS[n][2] + data[n][0] for n in names) - 9; y1 = max(ROOMS[n][2] + data[n][0] + len(data[n][1]) for n in names) + 3
    im = Image.new('RGB', ((x1 - x0) * scale, (y1 - y0) * scale), (213, 216, 205)); d = ImageDraw.Draw(im)
    labels = []
    for n in names:
        name, ox, oy = ROOMS[n]; r0, rows = data[n]
        for i, row in enumerate(rows):
            for j, ch in enumerate(row):
                X, Y = (ox - 6 + j - x0) * scale, (oy + r0 + i - y0) * scale
                if ch in COL and ch != '-': d.rectangle([X, Y, X + scale - 1, Y + scale - 1], fill=COL[ch])
                else:
                    d.rectangle([X, Y, X + scale - 1, Y + scale - 1], fill=(243, 244, 238))
                    if ch == '-': d.rectangle([X, Y, X + scale - 1, Y + scale // 3], fill=COL['-'])
                    if ch in MARK: labels.append((X, Y, ch))
        d.text(((ox - 6 - x0) * scale, (oy + r0 - y0 - 4) * scale), name, font=F(int(scale * 3)), fill=(38, 43, 40))
    seen = []
    for X, Y, ch in labels:
        t, k = MARK[ch]
        d.ellipse([X - 2, Y - 2, X + scale + 1, Y + scale + 1], fill=MC[k])
        if ch in '<>': t = 'pegada →' if ch == '>' else '← pegada'
        if ch == 'g' and any(abs(X - a) < 6 * scale and q == 'g' for a, _, q in seen): continue
        f = F(int(scale * 1.75)); w = d.textlength(t, font=f); ty = Y - scale * 2.4
        while any(abs(X - w / 2 - a) < scale * 9 and abs(ty - b) < scale * 1.8 for a, b, _ in [(p[0] - w / 2, p[1], 0) for p in seen]): ty -= scale * 1.9
        d.text((max(2, min(im.width - w - 2, X - w / 2 + scale / 2)), ty), t, font=f, fill=MC[k]); seen.append((X, ty, ch))
    if title:
        d.text((20, 14), title, font=F(int(scale * 5)), fill=(38, 43, 40))
        y = scale * 7
        for ch, t in (('#', 'pedra'), ('L', 'pedra lisa (Garra)'), ('X', 'cristal (Investida)'), ('Q', 'piso rachado (Impacto)'), ('-', 'viga: sobe-se por baixo'),
                      ('B', 'parede falsa, dedos da mão'), ('Y', 'porta ou laje que se abre'), ('~', 'atalho depois de aberto'), ('W', 'o vale lá embaixo')):
            d.rectangle([20, y, 20 + scale * 2, y + scale * 2], fill=COL[ch]); d.text((20 + scale * 3, y - 3), t, font=F(int(scale * 2.2)), fill=(38, 43, 40)); y += scale * 3
    im.save(os.path.join(ROOT, 'docs/01_game_design', out)); print(out, im.size)


draw(list(ROOMS), 'layout_vale.png', S, 'Vale dos Colossos: as 7 salas')
