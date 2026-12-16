"""Desenha o mapa do mundo (proposta) a partir de tools/map/mapa_mundo.json.

Uso (na raiz do projeto):
    python3 tools/map/draw_world_map.py
Gera docs/01_game_design/mapa_mundo.png (visão geral) e mapa_mundo_detalhado.png (com o nome das salas).
É só um esquema de planejamento: cada retângulo é uma sala (1 unidade = 1 tela do jogo).
"""
import json
import math
import os

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DATA = os.path.join(ROOT, "tools", "map", "mapa_mundo.json")
OUT_DIR = os.path.join(ROOT, "docs", "01_game_design")
FONT_BOLD = os.path.join(ROOT, "assets", "fonts", "AlegreyaSC-Bold.ttf")
FONT_REG = os.path.join(ROOT, "assets", "fonts", "AlegreyaSC-Regular.ttf")

BG_TOP = (14, 16, 24)
BG_BOTTOM = (22, 18, 26)
MARGIN = 70
TITLE_H = 110

# cor de cada trava (habilidade, item ou condição) e o texto da legenda
GATES = {
    "D": ((120, 230, 215), "Dash"),
    "P": ((150, 210, 120), "Pulo Duplo"),
    "G": ((140, 190, 240), "Garra (parede)"),
    "I": ((240, 200, 110), "Investida do Colosso"),
    "V": ((200, 150, 200), "Véu de Cinza"),
    "Q": ((235, 140, 90), "Queda do Colosso"),
    "X": ((190, 170, 255), "Dash Aéreo"),
    "C": ((250, 245, 225), "Cálice"),
    "L": ((255, 225, 150), "Lamparina"),
    "E": ((210, 190, 160), "Chave do elevador"),
    "R": ((170, 170, 170), "Parede rachada"),
    "F": ((255, 160, 80), "Fragmentos"),
}
LINE_STYLE = {
    "principal": ((235, 210, 140), 5),
    "alternativa": ((170, 180, 190), 3),
    "atalho": ((110, 225, 210), 3),
    "segredo": ((200, 200, 210), 2),
}


def hex_rgb(value):
    value = value.lstrip("#")
    return tuple(int(value[i:i + 2], 16) for i in (0, 2, 4))


def mix(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def font(path, size):
    return ImageFont.truetype(path, size)


def dashed_line(draw, p0, p1, color, width, dash, gap):
    length = math.dist(p0, p1)
    if length == 0:
        return
    dx, dy = (p1[0] - p0[0]) / length, (p1[1] - p0[1]) / length
    pos = 0.0
    while pos < length:
        end = min(pos + dash, length)
        draw.line([(p0[0] + dx * pos, p0[1] + dy * pos), (p0[0] + dx * end, p0[1] + dy * end)], fill=color, width=width)
        pos = end + gap


def dashed_rect(draw, box, color, width, dash=10, gap=7):
    x0, y0, x1, y1 = box
    for a, b in [((x0, y0), (x1, y0)), ((x1, y0), (x1, y1)), ((x1, y1), (x0, y1)), ((x0, y1), (x0, y0))]:
        dashed_line(draw, a, b, color, width, dash, gap)


def edge_point(box, toward):
    """Ponto na borda do retângulo na direção de `toward` (para a linha sair da parede da sala)."""
    x0, y0, x1, y1 = box
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    dx, dy = toward[0] - cx, toward[1] - cy
    if dx == 0 and dy == 0:
        return cx, cy
    sx = (x1 - x0) / 2 / abs(dx) if dx else float("inf")
    sy = (y1 - y0) / 2 / abs(dy) if dy else float("inf")
    s = min(sx, sy)
    return cx + dx * s, cy + dy * s


def star(cx, cy, r):
    pts = []
    for i in range(10):
        ang = -math.pi / 2 + i * math.pi / 5
        rr = r if i % 2 == 0 else r * 0.45
        pts.append((cx + math.cos(ang) * rr, cy + math.sin(ang) * rr))
    return pts


def draw_marks(draw, box, marks, s, small):
    """Ícones da sala, em fila no canto de cima à direita."""
    size = s * 0.52
    x = box[2] - size * 0.9
    y = box[1] + size * 0.9
    for m in marks:
        if m == "A":  # Âncora: anel teal com brilho
            draw.ellipse([x - size * 0.55, y - size * 0.55, x + size * 0.55, y + size * 0.55], outline=(120, 240, 225), width=3)
            draw.ellipse([x - size * 0.2, y - size * 0.2, x + size * 0.2, y + size * 0.2], fill=(160, 255, 240))
        elif m == "B":  # chefe: losango vermelho
            r = size * 0.7
            draw.polygon([(x, y - r), (x + r, y), (x, y + r), (x - r, y)], fill=(200, 60, 55), outline=(30, 10, 10))
            draw.line([(x - r * 0.4, y - r * 0.4), (x + r * 0.4, y + r * 0.4)], fill=(30, 10, 10), width=2)
            draw.line([(x + r * 0.4, y - r * 0.4), (x - r * 0.4, y + r * 0.4)], fill=(30, 10, 10), width=2)
        elif m == "b":  # mini-chefe: losango pequeno
            r = size * 0.45
            draw.polygon([(x, y - r), (x + r, y), (x, y + r), (x - r, y)], fill=(210, 110, 90), outline=(30, 10, 10))
        elif m == "H":  # habilidade / item-chave: estrela dourada
            draw.polygon(star(x, y, size * 0.7), fill=(245, 205, 110), outline=(60, 40, 10))
        elif m == "F":  # fragmento da Chama: chama branca-laranja
            r = size * 0.65
            draw.polygon([(x, y - r), (x + r * 0.55, y + r * 0.2), (x, y + r * 0.7), (x - r * 0.55, y + r * 0.2)], fill=(255, 170, 90), outline=(255, 240, 220))
        elif m == "N":  # NPC
            draw.ellipse([x - size * 0.35, y - size * 0.35, x + size * 0.35, y + size * 0.35], fill=(240, 235, 220), outline=(40, 40, 40))
        elif m == "T":  # tesouro visível e inalcançável (volta depois)
            draw.text((x, y), "?", font=font(FONT_BOLD, int(size * 1.5)), fill=(255, 220, 120), anchor="mm", stroke_width=2, stroke_fill=(20, 20, 20))
        elif m == "S":  # segredo
            draw.text((x, y), "*", font=font(FONT_BOLD, int(size * 1.7)), fill=(210, 200, 255), anchor="mm", stroke_width=2, stroke_fill=(20, 20, 20))
        x -= size * 1.35


def render(data, scale, detailed, out_name):
    areas = data["areas"]
    rooms = {}
    max_x = max(r[2] + r[4] for a in areas for r in a["salas"])
    max_y = max(r[3] + r[5] for a in areas for r in a["salas"])
    width = int(max_x * scale) + MARGIN * 2
    height = int(max_y * scale) + MARGIN * 2 + TITLE_H

    def to_px(x, y):
        return MARGIN + x * scale, MARGIN + TITLE_H + y * scale

    img = Image.new("RGB", (width, height), BG_TOP)
    bg = ImageDraw.Draw(img)
    for yy in range(height):
        bg.line([(0, yy), (width, yy)], fill=mix(BG_TOP, BG_BOTTOM, yy / height))

    # brilho de cada área por trás (névoa colorida)
    glow = Image.new("RGB", (width, height), (0, 0, 0))
    gdraw = ImageDraw.Draw(glow)
    for area in areas:
        color = hex_rgb(area["cor"])
        for r in area["salas"]:
            x0, y0 = to_px(r[2] - 0.6, r[3] - 0.6)
            x1, y1 = to_px(r[2] + r[4] + 0.6, r[3] + r[5] + 0.6)
            gdraw.rounded_rectangle([x0, y0, x1, y1], radius=scale, fill=mix((0, 0, 0), color, 0.28))
    glow = glow.filter(ImageFilter.GaussianBlur(scale * 0.9))
    img = ImageChops.add(img, glow)

    draw = ImageDraw.Draw(img, "RGBA")

    # salas
    for area in areas:
        color = hex_rgb(area["cor"])
        fill = mix((18, 20, 28), color, 0.42 if area["estado"] != "expansao" else 0.3)
        edge = mix(color, (255, 255, 255), 0.25)
        for r in area["salas"]:
            x0, y0 = to_px(r[2], r[3])
            x1, y1 = to_px(r[2] + r[4], r[3] + r[5])
            box = (x0, y0, x1, y1)
            rooms[r[0]] = (box, area, r)
            draw.rounded_rectangle(box, radius=max(3, scale * 0.18), fill=fill + (255,))
            # textura: faixa mais clara em cima (luz) e mais escura embaixo
            draw.rectangle([x0 + 3, y0 + 3, x1 - 3, y0 + (y1 - y0) * 0.18], fill=mix(fill, color, 0.35) + (90,))
            if area["estado"] == "expansao":
                dashed_rect(draw, box, edge, 2)
            else:
                draw.rounded_rectangle(box, radius=max(3, scale * 0.18), outline=edge + (255,), width=3 if area["estado"] == "feito" else 2)

    # ligações
    gate_font = font(FONT_BOLD, int(scale * 0.42))
    for a_id, b_id, kind, gate in data["ligacoes"]:
        box_a = rooms[a_id][0]
        box_b = rooms[b_id][0]
        ca = ((box_a[0] + box_a[2]) / 2, (box_a[1] + box_a[3]) / 2)
        cb = ((box_b[0] + box_b[2]) / 2, (box_b[1] + box_b[3]) / 2)
        p0 = edge_point(box_a, cb)
        p1 = edge_point(box_b, ca)
        color, w = LINE_STYLE[kind]
        if kind == "segredo":
            dashed_line(draw, p0, p1, color + (230,), w, 4, 6)
        elif kind == "atalho":
            dashed_line(draw, p0, p1, color + (255,), w, 12, 6)
        else:
            draw.line([p0, p1], fill=(10, 10, 14, 255), width=w + 4)
            draw.line([p0, p1], fill=color + (255,), width=w)
        # ponta de seta no atalho (só abre de A para B)
        if kind == "atalho":
            ang = math.atan2(p1[1] - p0[1], p1[0] - p0[0])
            r = scale * 0.35
            tip = p1
            draw.polygon([tip, (tip[0] - r * math.cos(ang - 0.45), tip[1] - r * math.sin(ang - 0.45)),
                          (tip[0] - r * math.cos(ang + 0.45), tip[1] - r * math.sin(ang + 0.45))], fill=color + (255,))
        # selos das travas no meio da linha
        if gate:
            mx, my = (p0[0] + p1[0]) / 2, (p0[1] + p1[1]) / 2
            n = len(gate)
            for i, g in enumerate(gate):
                gx = mx + (i - (n - 1) / 2) * scale * 0.62
                rr = scale * 0.3
                gc = GATES[g][0]
                draw.ellipse([gx - rr - 2, my - rr - 2, gx + rr + 2, my + rr + 2], fill=(10, 10, 14, 255))
                draw.ellipse([gx - rr, my - rr, gx + rr, my + rr], fill=gc + (255,))
                draw.text((gx, my + 1), g, font=gate_font, fill=(20, 20, 24), anchor="mm")

    # ícones e nomes das salas
    room_font = font(FONT_REG, max(10, int(scale * 0.3)))
    for room_id, (box, area, r) in rooms.items():
        draw_marks(draw, box, r[6], scale, not detailed)
        if detailed:
            label = r[1]
            tw = draw.textlength(label, font=room_font)
            if tw < (box[2] - box[0]) - 8 and (box[3] - box[1]) > scale * 0.7:
                draw.text(((box[0] + box[2]) / 2, box[3] - scale * 0.32), label, font=room_font, fill=(235, 232, 220), anchor="mm",
                          stroke_width=2, stroke_fill=(12, 12, 16))
            else:
                draw.text(((box[0] + box[2]) / 2, (box[1] + box[3]) / 2), room_id, font=room_font, fill=(235, 232, 220), anchor="mm",
                          stroke_width=2, stroke_fill=(12, 12, 16))

    # nomes das áreas
    area_font = font(FONT_BOLD, int(scale * 0.8))
    tag_font = font(FONT_REG, int(scale * 0.48))
    for area in areas:
        lx, ly = to_px(*area["rotulo"])
        color = mix(hex_rgb(area["cor"]), (255, 255, 255), 0.45)
        draw.text((lx, ly), area["nome"], font=area_font, fill=color, anchor="mm", stroke_width=4, stroke_fill=(8, 8, 12))
        tag = {"feito": "pronta", "nucleo": "núcleo (GDD)", "expansao": "expansão (proposta)"}[area["estado"]]
        draw.text((lx, ly + scale * 0.72), tag, font=tag_font, fill=(170, 170, 180), anchor="mm", stroke_width=3, stroke_fill=(8, 8, 12))

    # título
    title_font = font(FONT_BOLD, 64)
    sub_font = font(FONT_REG, 26)
    draw.text((width / 2, 62), "Mapa do Abismo", font=title_font, fill=(236, 226, 200), anchor="mm", stroke_width=3, stroke_fill=(8, 8, 12))
    draw.text((width / 2, 112), "proposta v1 · 1 retângulo = 1 sala · 1 unidade = 1 tela", font=sub_font, fill=(160, 160, 170), anchor="mm")

    draw_legend(draw, width, height, scale)
    os.makedirs(OUT_DIR, exist_ok=True)
    path = os.path.join(OUT_DIR, out_name)
    img.save(path)
    print("salvo:", path, img.size)


def draw_legend(draw, width, height, scale):
    f = font(FONT_REG, 22)
    fb = font(FONT_BOLD, 24)
    x0 = width - MARGIN - 560
    y0 = height - MARGIN - 600
    draw.rounded_rectangle([x0, y0, x0 + 560, y0 + 600], radius=14, fill=(10, 11, 16, 235), outline=(120, 110, 90, 255), width=2)
    y = y0 + 26
    draw.text((x0 + 20, y), "Caminhos", font=fb, fill=(236, 226, 200), anchor="lm")
    y += 34
    for kind, label in [("principal", "rota principal"), ("alternativa", "rota alternativa"), ("atalho", "atalho (abre só de um lado)"), ("segredo", "segredo")]:
        color, w = LINE_STYLE[kind]
        if kind == "segredo":
            dashed_line(draw, (x0 + 24, y), (x0 + 90, y), color + (255,), w, 4, 6)
        elif kind == "atalho":
            dashed_line(draw, (x0 + 24, y), (x0 + 90, y), color + (255,), w, 12, 6)
        else:
            draw.line([(x0 + 24, y), (x0 + 90, y)], fill=color + (255,), width=w)
        draw.text((x0 + 104, y), label, font=f, fill=(220, 220, 225), anchor="lm")
        y += 30
    y += 10
    draw.text((x0 + 20, y), "Travas", font=fb, fill=(236, 226, 200), anchor="lm")
    y += 32
    keys = list(GATES.items())
    for i, (letter, (color, label)) in enumerate(keys):
        cx = x0 + 34 + (i % 2) * 270
        cy = y + (i // 2) * 30
        draw.ellipse([cx - 11, cy - 11, cx + 11, cy + 11], fill=color + (255,))
        draw.text((cx, cy + 1), letter, font=font(FONT_BOLD, 16), fill=(20, 20, 24), anchor="mm")
        draw.text((cx + 20, cy), label, font=f, fill=(220, 220, 225), anchor="lm")
    y += (len(keys) + 1) // 2 * 30 + 14
    draw.text((x0 + 20, y), "Salas", font=fb, fill=(236, 226, 200), anchor="lm")
    y += 32
    items = [("A", "Âncora"), ("B", "chefe"), ("b", "mini-chefe"), ("H", "habilidade / item-chave"), ("F", "fragmento da Chama"),
             ("N", "personagem (NPC)"), ("T", "visível, volta depois"), ("S", "segredo")]
    for i, (m, label) in enumerate(items):
        cx = x0 + 40 + (i % 2) * 270
        cy = y + (i // 2) * 36
        draw_marks(draw, (cx - 40, cy - 14, cx + 13, cy + 30), m, 40, False)
        draw.text((cx + 22, cy), label, font=font(FONT_REG, 20), fill=(220, 220, 225), anchor="lm")


if __name__ == "__main__":
    with open(DATA, encoding="utf-8") as fh:
        data = json.load(fh)
    render(data, 26, False, "mapa_mundo.png")
    render(data, 40, True, "mapa_mundo_detalhado.png")
