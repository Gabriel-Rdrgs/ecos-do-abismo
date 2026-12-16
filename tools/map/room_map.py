"""Desenha o mapa sala a sala (estilo mapa de metroidvânia) como SVG.

Cada sala do mapa_mundo.json vira um polígono: o retângulo dela numa grade fina (8 partes por tela),
com teto e chão recortados em degraus (sempre os mesmos para a mesma sala, porque o sorteio usa o id
como semente). Onde duas salas têm uma porta, o contorno se abre; porta com trava ganha a cor da trava.

Usado por build_map_page.py. Também confere o mapa: salas que se sobrepõem ou portas entre salas
que não encostam param o gerador com uma mensagem.
"""
import random

SUB = 8          # partes por tela na grade fina
U = 10.0         # pixels do SVG por tela
DOOR = 4         # largura da porta (partes)
INSET = 2        # vão entre salas vizinhas (partes de cada lado); a porta vira um corredor curto

GATE_COLORS = {
    "D": "#78e6d7", "E": "#d2bea0", "P": "#96d278", "G": "#8cbef0", "C": "#faf5e1",
    "Q": "#eb8c5a", "X": "#beaaff", "I": "#f0c86e", "L": "#ffe196", "V": "#c896c8", "R": "#aaaaaa", "F": "#ffa050",
}


class MapError(Exception):
    pass


def rooms_of(data):
    rooms = {}
    for area in data["areas"]:
        for s in area["salas"]:
            rid, name, x, y, w, h, marks = s
            rooms[rid] = {"id": rid, "nome": name, "area": area["id"], "cor": area["cor"], "estado": area["estado"],
                          "x": x, "y": y, "w": w, "h": h, "marks": marks}
    return rooms


def validate(rooms, doors):
    ids = list(rooms)
    for i, a_id in enumerate(ids):
        a = rooms[a_id]
        for b_id in ids[i + 1:]:
            b = rooms[b_id]
            if a["x"] < b["x"] + b["w"] and b["x"] < a["x"] + a["w"] and a["y"] < b["y"] + b["h"] and b["y"] < a["y"] + a["h"]:
                raise MapError(f"salas {a_id} e {b_id} se sobrepõem")
    for d in doors:
        if d[0] not in rooms or d[1] not in rooms:
            raise MapError(f"porta com sala que não existe: {d}")
        if shared_edge(rooms[d[0]], rooms[d[1]]) is None:
            raise MapError(f"porta {d[0]}–{d[1]}: as salas não encostam")


def shared_edge(a, b):
    """Borda comum: ("v", x, y0, y1) para salas lado a lado, ("h", y, x0, x1) para uma em cima da outra."""
    for left, right in ((a, b), (b, a)):
        if left["x"] + left["w"] == right["x"]:
            y0, y1 = max(a["y"], b["y"]), min(a["y"] + a["h"], b["y"] + b["h"])
            if y1 - y0 >= 1:
                return ("v", right["x"], y0, y1)
    for top, bottom in ((a, b), (b, a)):
        if top["y"] + top["h"] == bottom["y"]:
            x0, x1 = max(a["x"], b["x"]), min(a["x"] + a["w"], b["x"] + b["w"])
            if x1 - x0 >= 1:
                return ("h", bottom["y"], x0, x1)
    return None


def door_geometry(a, b):
    """Porta em partes da grade fina: ("v", x, y0, y1) ou ("h", y, x0, x1).
    Lado a lado: no chão do trecho comum (como num corredor). Em cima/embaixo: no meio do trecho comum."""
    kind, pos, s0, s1 = shared_edge(a, b)
    if kind == "v":
        bottom = s1 * SUB - INSET - 1
        return ("v", pos * SUB, bottom - DOOR, bottom)
    mid = (s0 + s1) * SUB // 2
    return ("h", pos * SUB, mid - DOOR // 2, mid + DOOR // 2)


def carve(room, doors_here, rng):
    """Grade de células cheias da sala, com degraus no teto e no chão e cantos cortados."""
    w, h = room["w"] * SUB, room["h"] * SUB
    cells = [[True] * w for _ in range(h)]
    x0, y0 = room["x"] * SUB, room["y"] * SUB
    keep = set()  # células que não podem sumir (portas e o caminho até elas)
    for kind, pos, s0, s1 in doors_here:
        if kind == "v":
            col = 0 if pos == x0 else w - 1
            for yy in range(s0 - y0 - 1, s1 - y0 + 1):
                for dx in range(0, 3):
                    c = col + dx if col == 0 else col - dx
                    if 0 <= yy < h:
                        keep.add((c, yy))
            # o chão embaixo da porta fica no lugar
            for yy in range(s1 - y0, h):
                for dx in range(0, 3):
                    keep.add((col + dx if col == 0 else col - dx, yy))
        else:
            row = 0 if pos == y0 else h - 1
            for xx in range(s0 - x0 - 1, s1 - x0 + 1):
                for dy in range(0, 3):
                    r = row + dy if row == 0 else row - dy
                    if 0 <= xx < w:
                        keep.add((xx, r))
    max_cut = max(1, min(3, h // 5))
    # teto e chão em degraus
    for edge in ("top", "bottom"):
        x = 0
        while x < w:
            run = rng.randint(4, 12)
            depth = rng.choice([0, 0, 1, 1, 2, max_cut])
            for xx in range(x, min(w, x + run)):
                for d in range(depth):
                    yy = d if edge == "top" else h - 1 - d
                    if (xx, yy) not in keep:
                        cells[yy][xx] = False
            x += run
    # cantos cortados
    for cx, cy in ((0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)):
        if rng.random() < 0.55:
            k = rng.randint(2, max(2, min(5, w // 4, h // 3)))
            block = [(cx + (i if cx == 0 else -i), cy + (j if cy == 0 else -j)) for i in range(k) for j in range(k)]
            if not any(c in keep for c in block):
                for bx, by in block:
                    if 0 <= bx < w and 0 <= by < h:
                        cells[by][bx] = False
    # paredes em degrau nas salas altas (poços)
    if h >= 4 * SUB and w <= 2 * SUB:
        for side in (0, 1):
            y = rng.randint(3, 8)
            while y < h - 6:
                run = rng.randint(4, 10)
                if rng.random() < 0.5:
                    for yy in range(y, min(h, y + run)):
                        xx = 0 if side == 0 else w - 1
                        if (xx, yy) not in keep:
                            cells[yy][xx] = False
                y += run + rng.randint(2, 6)
    # vão em volta da sala, menos nas portas (o corredor atravessa o vão)
    door_ring = set()
    for kind, pos, s0, s1 in doors_here:
        if kind == "v":
            cols = range(0, INSET) if pos == x0 else range(w - INSET, w)
            for c in cols:
                for yy in range(s0 - y0, s1 - y0):
                    door_ring.add((c, yy))
        else:
            rows = range(0, INSET) if pos == y0 else range(h - INSET, h)
            for r in rows:
                for xx in range(s0 - x0, s1 - x0):
                    door_ring.add((xx, r))
    for yy in range(h):
        for xx in range(w):
            if (xx < INSET or yy < INSET or xx >= w - INSET or yy >= h - INSET) and (xx, yy) not in door_ring:
                cells[yy][xx] = False
    return cells


def loops(cells, ox, oy):
    """Contornos (listas de pontos) das células cheias, em unidades da grade fina."""
    h, w = len(cells), len(cells[0])

    def full(x, y):
        return 0 <= x < w and 0 <= y < h and cells[y][x]

    edges = {}
    for y in range(h):
        for x in range(w):
            if not cells[y][x]:
                continue
            if not full(x, y - 1):
                edges.setdefault((x, y), []).append((x + 1, y))
            if not full(x + 1, y):
                edges.setdefault((x + 1, y), []).append((x + 1, y + 1))
            if not full(x, y + 1):
                edges.setdefault((x + 1, y + 1), []).append((x, y + 1))
            if not full(x - 1, y):
                edges.setdefault((x, y + 1), []).append((x, y))
    result = []
    while edges:
        start = next(iter(edges))
        pts = [start]
        cur = start
        while True:
            nxt_list = edges.get(cur)
            if not nxt_list:
                break
            nxt = nxt_list.pop()
            if not nxt_list:
                del edges[cur]
            cur = nxt
            if cur == start:
                break
            pts.append(cur)
        # tira pontos no meio de retas
        simple = []
        n = len(pts)
        for i in range(n):
            p0, p1, p2 = pts[i - 1], pts[i], pts[(i + 1) % n]
            if (p1[0] - p0[0]) * (p2[1] - p1[1]) - (p1[1] - p0[1]) * (p2[0] - p1[0]) != 0:
                simple.append((p1[0] + ox, p1[1] + oy))
        if len(simple) >= 3:
            result.append(simple)
    return result


def outline_segments(cells, ox, oy, door_cells):
    """Contorno sem os trechos das portas (para o traço; o preenchimento usa o contorno inteiro)."""
    h, w = len(cells), len(cells[0])

    def full(x, y):
        return 0 <= x < w and 0 <= y < h and cells[y][x]

    hor, ver = {}, {}
    for y in range(h):
        for x in range(w):
            if not cells[y][x]:
                continue
            gx, gy = x + ox, y + oy
            if not full(x, y - 1) and ("h", gy, gx) not in door_cells:
                hor.setdefault(gy, []).append(gx)
            if not full(x, y + 1) and ("h", gy + 1, gx) not in door_cells:
                hor.setdefault(gy + 1, []).append(gx)
            if not full(x - 1, y) and ("v", gx, gy) not in door_cells:
                ver.setdefault(gx, []).append(gy)
            if not full(x + 1, y) and ("v", gx + 1, gy) not in door_cells:
                ver.setdefault(gx + 1, []).append(gy)
    segs = []
    for y, xs in hor.items():
        xs = sorted(set(xs))
        s = xs[0]
        for i in range(1, len(xs) + 1):
            if i == len(xs) or xs[i] != xs[i - 1] + 1:
                segs.append(((s, y), (xs[i - 1] + 1, y)))
                if i < len(xs):
                    s = xs[i]
    for x, ys in ver.items():
        ys = sorted(set(ys))
        s = ys[0]
        for i in range(1, len(ys) + 1):
            if i == len(ys) or ys[i] != ys[i - 1] + 1:
                segs.append(((x, s), (x, ys[i - 1] + 1)))
                if i < len(ys):
                    s = ys[i]
    return segs


def f(v):
    return f"{v * U / SUB:.1f}".rstrip("0").rstrip(".")


def build_svg(data):
    rooms = rooms_of(data)
    doors = data["portas"]
    validate(rooms, doors)
    door_geo = []
    per_room = {rid: [] for rid in rooms}
    for d in doors:
        g = door_geometry(rooms[d[0]], rooms[d[1]])
        door_geo.append((d, g))
        per_room[d[0]].append(g)
        per_room[d[1]].append(g)
    door_cells = set()
    for _, (kind, pos, s0, s1) in door_geo:
        for s in range(s0, s1):
            door_cells.add((kind, pos, s) if kind == "v" else (kind, pos, s))
    # ("v", x, y) = aresta vertical em x cobrindo a célula y; ("h", y, x) = aresta horizontal em y cobrindo a célula x

    max_x = max(r["x"] + r["w"] for r in rooms.values())
    max_y = max(r["y"] + r["h"] for r in rooms.values())
    pad = 1.5
    vb = f"{-pad * U:.0f} {-pad * U:.0f} {(max_x + pad * 2) * U:.0f} {(max_y + pad * 2) * U:.0f}"
    defs, room_svg, door_svg = [], [], []
    for rid, room in rooms.items():
        rng = random.Random(f"ecos-{rid}")
        cells = carve(room, per_room[rid], rng)
        ox, oy = room["x"] * SUB, room["y"] * SUB
        path = " ".join("M" + " L".join(f"{f(x)} {f(y)}" for x, y in loop) + "Z" for loop in loops(cells, ox, oy))
        segs = outline_segments(cells, ox, oy, door_cells)
        stroke = " ".join(f"M{f(a[0])} {f(a[1])}L{f(b[0])} {f(b[1])}" for a, b in segs)
        dash = ""
        defs.append(f'<clipPath id="c{rid}"><path d="{path}"/></clipPath>')
        room_svg.append(
            f'<g class="room{" exp" if room["estado"] == "expansao" else ""}" data-id="{rid}" data-area="{room["area"]}" style="--c:{room["cor"]}">'
            f'<path class="fill" d="{path}"/>'
            f'<path class="glow" d="{path}" clip-path="url(#c{rid})"/>'
            f'<path class="line" d="{stroke}"{dash}/>'
            f'{marks_svg(room)}</g>')
    for d, (kind, pos, s0, s1) in door_geo:
        gate = d[3] if len(d) > 3 else ""
        kind_door = d[2]
        if gate:
            color = GATE_COLORS.get(gate[0], "#fff")
            if kind == "v":
                x, y = f(pos), f((s0 + s1) / 2)
            else:
                x, y = f((s0 + s1) / 2), f(pos)
            letters = gate if gate != "RL" else "L"
            door_svg.append(f'<g class="door" data-a="{d[0]}" data-b="{d[1]}"><circle cx="{x}" cy="{y}" r="4.2" fill="{color}" stroke="#000" stroke-width="1"/>'
                            f'<text x="{x}" y="{float(y) + 2.1:.1f}" text-anchor="middle">{letters[:2]}</text></g>')
        elif kind_door == "atalho":
            # seta pequena no sentido do atalho (de A para B)
            a, b = rooms[d[0]], rooms[d[1]]
            if kind == "v":
                x, y = pos * U / SUB, (s0 + s1) / 2 * U / SUB
                sign = 1 if a["x"] < b["x"] else -1
                pts = f"{x + sign * 3:.1f},{y:.1f} {x - sign * 2:.1f},{y - 2.6:.1f} {x - sign * 2:.1f},{y + 2.6:.1f}"
            else:
                x, y = (s0 + s1) / 2 * U / SUB, pos * U / SUB
                sign = 1 if a["y"] < b["y"] else -1
                pts = f"{x:.1f},{y + sign * 3:.1f} {x - 2.6:.1f},{y - sign * 2:.1f} {x + 2.6:.1f},{y - sign * 2:.1f}"
            door_svg.append(f'<g class="door" data-a="{d[0]}" data-b="{d[1]}"><polygon points="{pts}" fill="#6fe0d0" stroke="#000" stroke-width=".6"/></g>')
    labels = area_labels(data, rooms)
    return vb, "<defs>" + "".join(defs) + "</defs>" + "".join(room_svg) + "".join(door_svg) + labels


def marks_svg(room):
    """Ícones da sala, centralizados perto do chão."""
    marks = [m for m in room["marks"] if m in "ABbHFNTS"]
    if not marks:
        return ""
    cx = (room["x"] + room["w"] / 2) * U
    cy = (room["y"] + room["h"] / 2) * U
    step = 6.5
    start = cx - (len(marks) - 1) * step / 2
    out = []
    for i, m in enumerate(marks):
        x = start + i * step
        if m == "A":
            out.append(f'<circle class="ic" cx="{x:.1f}" cy="{cy:.1f}" r="2.4" fill="none" stroke="#7ff0e0" stroke-width="1.1"/><circle cx="{x:.1f}" cy="{cy:.1f}" r="1" fill="#aefcf2"/>')
        elif m == "B":
            out.append(f'<path d="M{x:.1f} {cy - 3:.1f}L{x + 3:.1f} {cy:.1f}L{x:.1f} {cy + 3:.1f}L{x - 3:.1f} {cy:.1f}Z" fill="#d24a44" stroke="#000" stroke-width=".6"/>')
        elif m == "b":
            out.append(f'<path d="M{x:.1f} {cy - 2:.1f}L{x + 2:.1f} {cy:.1f}L{x:.1f} {cy + 2:.1f}L{x - 2:.1f} {cy:.1f}Z" fill="#d98a6c" stroke="#000" stroke-width=".5"/>')
        elif m == "H":
            pts = []
            import math
            for k in range(10):
                ang = -math.pi / 2 + k * math.pi / 5
                r = 3 if k % 2 == 0 else 1.3
                pts.append(f"{x + math.cos(ang) * r:.1f},{cy + math.sin(ang) * r:.1f}")
            out.append(f'<polygon points="{" ".join(pts)}" fill="#f2cd6e" stroke="#000" stroke-width=".5"/>')
        elif m == "F":
            out.append(f'<path d="M{x:.1f} {cy - 3:.1f}Q{x + 2.6:.1f} {cy:.1f} {x:.1f} {cy + 2.6:.1f}Q{x - 2.6:.1f} {cy:.1f} {x:.1f} {cy - 3:.1f}Z" fill="#ffa050" stroke="#fff3e0" stroke-width=".6"/>')
        elif m == "N":
            out.append(f'<circle cx="{x:.1f}" cy="{cy:.1f}" r="1.7" fill="#efe9dc" stroke="#000" stroke-width=".5"/>')
        elif m == "T":
            out.append(f'<text class="q" x="{x:.1f}" y="{cy + 2.6:.1f}" text-anchor="middle">?</text>')
        elif m == "S":
            out.append(f'<text class="s" x="{x:.1f}" y="{cy + 3:.1f}" text-anchor="middle">*</text>')
    return "".join(out)


# posição do nome de cada área (em telas), nos espaços vazios entre as salas
LABEL_POS = {
    "vale": (15, 3.8), "vila": (48, 7), "santuario": (43, 12.9), "pantano": (32.5, 14.2), "ruinas": (42, 19.3),
    "fendas": (33.5, 27.6), "ninhal": (8.5, 27.8), "cidade": (46, 38.2), "cavernas": (68, 26), "arquivo": (80, 20.6),
    "fortaleza": (64, 4.6), "trilha": (85, 7.8), "abismo": (27, 46), "nucleo": (53.5, 53.8),
}


def area_labels(data, rooms):
    out = []
    for area in data["areas"]:
        pos = LABEL_POS.get(area["id"])
        if pos is None:
            rs = [r for r in rooms.values() if r["area"] == area["id"]]
            pos = (min(r["x"] for r in rs) + (max(r["x"] + r["w"] for r in rs) - min(r["x"] for r in rs)) / 2,
                   min(r["y"] for r in rs) - 0.7)
        out.append(f'<text class="alabel" data-area="{area["id"]}" x="{pos[0] * U:.1f}" y="{pos[1] * U:.1f}" '
                   f'text-anchor="middle" style="--c:{area["cor"]}">{area["nome"]}</text>')
    return "".join(out)
