#!/usr/bin/env python3
"""Desenha a Vila Cerrada a partir dos mapas ASCII (tools/levels/vila/*.txt), no estilo do mapa do mundo.

Só para ver o layout antes de construir (não entra no jogo).
Uso (da raiz do projeto): python3 tools/levels/vila/render_vila.py
Saída: docs/01_game_design/layout_vila.png (a Vila inteira), layout_vila_salas.png (V1-V4 de perto) e
layout_vila_ponte.png (a V5 em duas faixas).
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[3]
MAPS = ROOT / "tools/levels/vila"
OUT = ROOT / "docs/01_game_design"
FONT = str(ROOT / "assets/fonts/AlegreyaSC-Bold.ttf")
FONT_R = str(ROOT / "assets/fonts/AlegreyaSC-Regular.ttf")

BG = (11, 12, 16)
VILA = (185, 165, 140)        # cor da área no mapa do mundo (#b9a58c)
VILA_FILL = (31, 27, 24)
SANT = (214, 196, 140)
SANT_FILL = (30, 28, 22)
BEAM = (150, 132, 108)
TEAL = (64, 214, 196)
RED = (214, 84, 70)
ORANGE = (236, 138, 56)
GOLD = (226, 190, 90)
WHITE = (232, 226, 214)
GREY = (150, 150, 150)
STONE = (58, 52, 46)
OUTDOOR = {"V1 Portões Fechados", "V2 Ruas de Lótus", "V5 Ponte Partida"}

# Sala: arquivo, nome, deslocamento (coluna, linha) no mundo, cor da borda, cor do vão.
# As portas encaixam: a altura do chão é a mesma dos dois lados; o poço da V4 fica embaixo da boca do porão da V2.
ROOMS = [
    ("01_portoes", "V1 Portões Fechados", (0, 0), VILA, VILA_FILL),
    ("02_ruas", "V2 Ruas de Lótus", (-122, 1), VILA, VILA_FILL),
    ("03_capela", "V3 Capela da Lótus", (-196, 4), VILA, VILA_FILL),
    ("04_porao", "V4 Porão do Coletor", (-168, 38), VILA, VILA_FILL),
    ("05_ponte", "V5 Ponte Partida", (-510, 3), VILA, VILA_FILL),
    ("../santuario/05_torre", "S5 Torre do Sino (Santuário)", (100, 61), SANT, SANT_FILL),
]

# Coisas que o mapa ASCII não mostra (ficam no código do gerador): (sala, coluna, linha, tipo, texto).
NOTES = [
    ("01_portoes", 92, 11, "door", "para a S5 (porta_esq)"),
    ("01_portoes", 55, 7, "gate", "portão: abre por dentro (atalho)"),
    ("01_portoes", 58, -4, "estela", "édito do Conclave"),
    ("01_portoes", 10, 9, "house", "portas fecham em onda"),
    ("01_portoes", 34, 9, "house", ""),
    ("01_portoes", 44, 9, "house", ""),
    ("01_portoes", 70, -2, "voice", "vigia no postigo (NPC)"),
    ("01_portoes", -4, 11, "doorL", "para a V2"),
    ("01_portoes", 28, -5, "far", "Ponte Partida ao fundo"),
    ("02_ruas", 117, 10, "door", ""),
    ("02_ruas", 117, 3, "lockP", "Pulo Duplo"),
    ("02_ruas", 100, 9, "voice", "voz atrás da porta"),
    ("02_ruas", 74, 15, "voice", "porta da Dália (xícara)"),
    ("02_ruas", 6, 21, "house", "casa do Coletor"),
    ("02_ruas", 15, 24, "down", "boca do porão → V4"),
    ("02_ruas", 46, 15, "house", "portas fecham"),
    ("02_ruas", -4, 22, "doorL", "para a V3"),
    ("03_capela", 34, 19, "estela", "altar apagado"),
    ("03_capela", 58, 19, "voice", "voz no confessionário"),
    ("03_capela", -4, 7, "doorL", "para a V5"),
    ("04_porao", 61, -6, "up", "poço: Sopro do Eco ↑ V2"),
    ("04_porao", 52, 19, "bossgate", "portão da arena"),
    ("04_porao", 7, 19, "bossgate", ""),
    ("04_porao", 2, 19, "stone", "pedra do machado"),
    ("04_porao", 24, 18, "key", "Chave do Elevador"),
    ("04_porao", 67, 19, "item", "Lasca de Âmbar + estela"),
    ("05_ponte", 17, 4, "lockI", "Investida (vão de 14)"),
    ("05_ponte", 26, 7, "estela", "estela da quebra"),
    ("05_ponte", 4, 7, "doorL", "Vale C1 (depois)"),
    ("05_ponte", 278, 13, "kill", "vale: KillZone"),
    ("05_ponte", 189, 6, "dash", "vão de 7 (dash)"),
    ("05_ponte", 138, 7, "label", "de pilar em pilar"),
    ("05_ponte", 66, 6, "label", "vão de 6"),
    ("05_ponte", 278, 6, "label", "vão de 5"),
    ("05_ponte", 230, 0, "label", "guarita (subir por cima)"),
    ("05_ponte", 34, 1, "cam", "câmera mostra o outro lado"),
]


def load(name):
    lines = (MAPS / f"{name}.txt").read_text().splitlines()
    c0, r0 = int(lines[0].split()[2]), int(lines[0].split()[4])
    g = {}
    for i, line in enumerate(lines[1:]):
        for j, ch in enumerate(line):
            g[(c0 + j, r0 + i)] = ch
    return g


def solid(ch):
    return ch in "#B"


def font(size, bold=True):
    return ImageFont.truetype(FONT if bold else FONT_R, size)


class Canvas:
    def __init__(self, rooms, s, pad=40, extra_top=40):
        self.s = s
        self.rooms = [(load(f), *rest) for f, *rest in rooms]
        xs, ys = [], []
        for g, _, (ox, oy), *_ in self.rooms:
            for (c, r) in g:
                xs.append(c + ox)
                ys.append(r + oy)
        self.c0, self.r0 = min(xs), min(ys)
        w = (max(xs) - self.c0 + 1) * s + 2 * pad
        h = (max(ys) - self.r0 + 1) * s + 2 * pad + extra_top
        self.pad, self.top = pad, pad + extra_top
        self.img = Image.new("RGB", (w, h), BG)
        self.d = ImageDraw.Draw(self.img)

    def xy(self, c, r):
        return (self.pad + (c - self.c0) * self.s, self.top + (r - self.r0) * self.s)

    def draw_room(self, g, name, off, edge, fill):
        ox, oy = off
        s = self.s
        lw = max(1, s // 4)
        air = {k for k, ch in g.items() if not solid(ch)}
        for (c, r) in air:
            x, y = self.xy(c + ox, r + oy)
            self.d.rectangle([x, y, x + s - 1, y + s - 1], fill=fill)
        near = set()
        for (c, r) in air:
            for dc in range(-4, 5):
                for dr in range(-4, 5):
                    if solid(g.get((c + dc, r + dr), ".")):
                        near.add((c + dc, r + dr))
        for (c, r) in near:
            x, y = self.xy(c + ox, r + oy)
            self.d.rectangle([x, y, x + s - 1, y + s - 1], fill=STONE)
        top_air = min(r for c, r in air)
        outdoor = any(name.startswith(n) for n in OUTDOOR)
        for (c, r), ch in g.items():
            x, y = self.xy(c + ox, r + oy)
            if ch == "-":
                self.d.rectangle([x, y, x + s - 1, y + max(1, s // 3)], fill=BEAM)
            if ch == "B":
                for k in range(0, s, max(2, s // 3)):
                    self.d.line([x + s // 2, y + k, x + s // 2, y + k + s // 6], fill=GOLD, width=max(1, s // 5))
        for (c, r) in air:
            x, y = self.xy(c + ox, r + oy)
            for dc, dr, seg in ((-1, 0, (x, y, x, y + s)), (1, 0, (x + s, y, x + s, y + s)),
                                (0, -1, (x, y, x + s, y)), (0, 1, (x, y + s, x + s, y + s))):
                if outdoor and dr == -1 and r == top_air:
                    continue
                if solid(g.get((c + dc, r + dr), "#")) and (c + dc, r + dr) in g:
                    self.d.line(seg, fill=edge, width=lw)
        # letras do mapa
        for (c, r), ch in g.items():
            self.mark(ch, c + ox, r + oy)

    def circle_letter(self, c, r, color, letter, scale=1.0, text=BG):
        s = self.s
        x, y = self.xy(c, r)
        cx, cy = x + s / 2, y + s / 2
        rad = max(6, s * 0.9) * scale
        self.d.ellipse([cx - rad, cy - rad, cx + rad, cy + rad], fill=color, outline=BG, width=2)
        f = font(int(rad * 1.3))
        self.d.text((cx, cy), letter, fill=text, font=f, anchor="mm")

    def mark(self, ch, c, r):
        s = self.s
        x, y = self.xy(c, r)
        cx, cy = x + s / 2, y + s / 2
        if ch == "k":
            rad = max(6, s)
            self.d.ellipse([cx - rad, cy - rad, cx + rad, cy + rad], outline=TEAL, width=max(2, s // 4))
            self.d.ellipse([cx - rad / 3, cy - rad / 3, cx + rad / 3, cy + rad / 3], fill=TEAL)
        elif ch == "v":
            self.circle_letter(c, r, RED, "P")
        elif ch == "l":
            self.circle_letter(c, r, ORANGE, "L")
        elif ch == "C":
            self.circle_letter(c, r, (170, 40, 40), "C", 1.8, WHITE)
        elif ch == "a":
            rad = max(5, s * 0.8)
            self.d.polygon([(cx, cy - rad * 1.3), (cx + rad * 0.7, cy + rad * 0.3), (cx, cy + rad),
                            (cx - rad * 0.7, cy + rad * 0.3)], fill=(240, 170, 70))
        elif ch == "r":
            self.star(cx, cy, max(6, s), GOLD)
        elif ch == "D":
            self.d.rectangle([x + s * 0.2, y - 3 * s, x + s * 0.8, y + s], fill=GOLD)
        elif ch == "p":
            self.d.ellipse([cx - s * 0.4, cy - s * 0.4, cx + s * 0.4, cy + s * 0.4], fill=WHITE)

    def star(self, cx, cy, rad, color):
        import math
        pts = []
        for i in range(10):
            a = -math.pi / 2 + i * math.pi / 5
            rr = rad if i % 2 == 0 else rad * 0.45
            pts.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
        self.d.polygon(pts, fill=color)

    def label(self, c, r, text, color=WHITE, size=None, anchor="mm"):
        x, y = self.xy(c, r)
        f = font(size or max(11, int(self.s * 1.4)), bold=False)
        self.d.text((x + self.s / 2, y + self.s / 2), text, fill=color, font=f, anchor=anchor,
                    stroke_width=3, stroke_fill=BG)

    def note(self, c, r, kind, text):
        s = self.s
        x, y = self.xy(c, r)
        cx, cy = x + s / 2, y + s / 2
        small = max(13, int(s * 1.8))
        if kind in ("door", "doorL"):
            self.d.polygon([(cx - s, cy - s), (cx + s, cy), (cx - s, cy + s)] if kind == "door" else
                           [(cx + s, cy - s), (cx - s, cy), (cx + s, cy + s)], fill=VILA)
        elif kind == "gate":
            pass
        elif kind == "estela":
            self.d.rectangle([cx - s * 0.5, cy - s, cx + s * 0.5, cy + s], fill=(120, 120, 130), outline=BG)
        elif kind == "house":
            self.d.polygon([(cx - s, cy), (cx, cy - s), (cx + s, cy)], fill=(120, 96, 80))
            self.d.rectangle([cx - s * 0.8, cy, cx + s * 0.8, cy + s * 1.2], fill=(120, 96, 80))
            self.d.rectangle([cx - s * 0.25, cy + s * 0.4, cx + s * 0.25, cy + s * 1.2], fill=BG)
        elif kind == "voice":
            self.d.ellipse([cx - s, cy - s * 0.7, cx + s, cy + s * 0.7], fill=WHITE)
            self.d.polygon([(cx - s * 0.4, cy + s * 0.5), (cx - s * 0.8, cy + s * 1.2), (cx, cy + s * 0.6)], fill=WHITE)
            self.d.text((cx, cy), "…", fill=BG, font=font(int(s * 1.2)), anchor="mm")
        elif kind in ("down", "up"):
            d = 1 if kind == "down" else -1
            self.d.polygon([(cx - s, cy), (cx + s, cy), (cx, cy + d * s * 1.4)], fill=TEAL if kind == "up" else VILA)
        elif kind == "bossgate":
            self.d.rectangle([x + s * 0.25, y - 3 * s, x + s * 0.75, y + s], fill=(170, 40, 40))
        elif kind == "stone":
            self.d.polygon([(cx - s * 1.2, cy + s), (cx - s * 0.8, cy - s * 0.2), (cx + s * 0.8, cy - s * 0.4),
                            (cx + s * 1.2, cy + s)], fill=(110, 110, 118))
            self.d.line([cx, cy - s * 0.3, cx, cy - s * 2.6], fill=TEAL, width=max(2, s // 3))
            self.d.line([cx - s * 0.6, cy - s * 2.2, cx + s * 0.6, cy - s * 2.4], fill=TEAL, width=max(2, s // 2))
        elif kind == "key":
            self.d.ellipse([cx - s * 0.9, cy - s * 0.9, cx, cy], outline=GOLD, width=max(2, s // 4))
            self.d.line([cx - s * 0.2, cy - s * 0.2, cx + s * 0.9, cy + s * 0.9], fill=GOLD, width=max(2, s // 4))
        elif kind == "item":
            self.star(cx, cy, max(6, s), (240, 170, 70))
        elif kind == "lockP":
            self.circle_letter(c, r, (110, 200, 110), "P")
        elif kind == "lockI":
            self.circle_letter(c, r, GOLD, "I")
        elif kind == "dash":
            self.circle_letter(c, r, (80, 200, 220), "D")
        elif kind == "kill":
            pass
        elif kind == "cam":
            self.d.rectangle([cx - s, cy - s * 0.6, cx + s, cy + s * 0.6], outline=WHITE, width=2)
        elif kind == "far":
            pass
        if text:
            ty = r - 1.6 if kind not in ("down", "kill", "item") else r + 2.2
            self.label(c, ty, text, WHITE if kind != "label" else GREY, small)

    def render(self, notes=True, names=True):
        for g, name, off, edge, fill in self.rooms:
            self.draw_room(g, name, off, edge, fill)
        if notes:
            offs = {f: off for f, _, off, *_ in ROOMS}
            present = {n for _, n, *_ in self.rooms}
            for room, c, r, kind, text in NOTES:
                full = next(n for f, n, *_ in ROOMS if f == room)
                if full in present:
                    ox, oy = offs[room]
                    self.note(c + ox, r + oy, kind, text)
        if names:
            for g, name, (ox, oy), edge, _ in self.rooms:
                cols = [c for (c, r), ch in g.items() if not solid(ch)]
                rows = [r for (c, r), ch in g.items() if not solid(ch)]
                c_mid = (min(cols) + max(cols)) / 2 + ox
                below = name.startswith("V4")
                r_lab = (max(rows) + oy + 5) if below else (min(rows) + oy - 8)
                self.label(c_mid, r_lab, name, edge, max(16, int(self.s * 2.4)))
        return self


def legend(img, s):
    items = [("k", "Âncora"), ("v", "Vagante Partido"), ("l", "Lanterneiro Oco"), ("C", "Carrasco"),
             ("a", "Veio de Âmbar"), ("r", "Fragmento de Memória"), ("p", "início (teste)")]
    w = 260
    h = 26 * (len(items) + 6) + 20
    leg = Canvas([], 10) if False else None
    out = Image.new("RGB", (img.width + w + 30, max(img.height, h + 40)), BG)
    out.paste(img, (0, 0))
    d = ImageDraw.Draw(out)
    x0, y0 = img.width + 10, 30
    f = font(16, bold=False)
    d.text((x0, y0 - 6), "Legenda", fill=VILA, font=font(20))
    tmp = Canvas.__new__(Canvas)
    tmp.s, tmp.pad, tmp.top, tmp.c0, tmp.r0, tmp.img, tmp.d = 10, 0, 0, 0, 0, out, d
    rows = items + [("B", "parede rachada"), ("-", "viga / beiral"), ("D", "portão de um lado só"),
                    ("P", "trava: Pulo Duplo"), ("I", "trava: Investida"), ("…", "voz atrás da porta")]
    for i, (ch, text) in enumerate(rows):
        yy = y0 + 30 + i * 26
        tmp.pad, tmp.top = x0 + 6, yy
        if ch in "kvlCarp":
            tmp.mark(ch, 0, 0)
        elif ch == "B":
            d.line([x0 + 11, yy, x0 + 11, yy + 12], fill=GOLD, width=3)
        elif ch == "-":
            d.rectangle([x0 + 2, yy + 4, x0 + 20, yy + 7], fill=BEAM)
        elif ch == "D":
            d.rectangle([x0 + 8, yy - 4, x0 + 14, yy + 14], fill=GOLD)
        elif ch == "P":
            tmp.circle_letter(0, 0, (110, 200, 110), "P")
        elif ch == "I":
            tmp.circle_letter(0, 0, GOLD, "I")
        else:
            tmp.note(0, 0, "voice", "")
        d.text((x0 + 34, yy + 5), text, fill=WHITE, font=f, anchor="lm")
    return out


def main():
    full = Canvas(ROOMS, 5).render()
    legend(full.img, 5).save(OUT / "layout_vila.png")
    near = [r for r in ROOMS if r[0] != "05_ponte"]
    legend(Canvas(near, 9).render().img, 9).save(OUT / "layout_vila_salas.png")
    ponte = load("05_ponte")
    half = 162
    parts = []
    for c_lo, c_hi in ((150, 320), (-6, 165)):
        sub = {k: v for k, v in ponte.items() if c_lo <= k[0] <= c_hi}
        cv = Canvas.__new__(Canvas)
        cv.s = 9
        cv.rooms = [(sub, "V5 Ponte Partida" + (" (1: da Capela até os pilares)" if c_lo > 0 else " (2: dos pilares até a quebra)"),
                     (0, 0), VILA, VILA_FILL)]
        xs = [c for c, r in sub]
        ys = [r for c, r in sub]
        cv.c0, cv.r0 = min(xs), min(ys)
        cv.pad, cv.top = 40, 120
        cv.img = Image.new("RGB", ((max(xs) - cv.c0 + 1) * 9 + 80, (max(ys) - cv.r0 + 1) * 9 + 160), BG)
        cv.d = ImageDraw.Draw(cv.img)
        cv.draw_room(*cv.rooms[0])
        for room, c, r, kind, text in NOTES:
            if room == "05_ponte" and c_lo <= c <= c_hi:
                cv.note(c, r, kind, text)
        cv.label((min(xs) + max(xs)) / 2, min(ys) - 11, cv.rooms[0][1], VILA, 22)
        parts.append(cv.img)
    w = max(p.width for p in parts)
    out = Image.new("RGB", (w, sum(p.height for p in parts)), BG)
    y = 0
    for p in parts:
        out.paste(p, (0, y))
        y += p.height
    out.save(OUT / "layout_vila_ponte.png")
    print("ok:", [p.name for p in OUT.glob("layout_vila*.png")])


if __name__ == "__main__":
    main()
