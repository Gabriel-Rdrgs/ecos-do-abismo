"""Confere, nos mapas ASCII, o que o player alcança com e sem Pulo Duplo (simulação simples da física do jogo).
Uso: python3 tools/levels/pantano/conferir_alcance.py [mapa.txt ...]
Sem argumentos: as salas do Pântano e os lugares de outras áreas que o Pulo Duplo abre.

Física (a do player.gd / player_jump.gd / player_dash.gd): corpo 20 x 56, anda 180 px/s, gravidade 980,
pulo -460 (~3,4 tiles), dash 420 px/s por 0,18 s (zera a queda; volta depois de 0,5 s), segundo pulo -460.
Conferido de novo em 23/12, depois das mudanças das diretrizes HK: os números do player são os mesmos (só entrou o
recuo no ar, que não muda o alcance). Pogo nos chapéus (O): quique de -330 (o mais baixo das armas, as Lâminas
Gêmeas; a espada é -400, o machado -470), devolve o dash e o Pulo Duplo. O lodo (W) não aceita pogo.
Não é o jogo: serve para conferir as medidas do papel. O teste de rota de verdade roda no Godot.
"""
import os
import re
import sys

T = 32.0
W_BODY, H_BODY = 20.0, 56.0
SPEED, GRAV, JUMP_V = 180.0, 980.0, -460.0
DASH_V, DASH_T, DASH_CD = 420.0, 0.18, 0.5
DT = 1.0 / 60.0
POGO_V = -330.0
SOLID = set('#BLNGXZM=~23D')
# Parede rachada: quebra com golpes. Para conferir o que tem atrás, rode com QUEBRA = True.
QUEBRA = '--quebra' in sys.argv
if QUEBRA:
    SOLID.discard('B')


class Room:
    def __init__(s, path):
        lines = open(path).read().splitlines()
        m = re.match(r'# coluna (-?\d+) linha (-?\d+)', lines[0])
        s.c0, s.r0 = int(m[1]), int(m[2])
        s.rows = [l for l in lines[1:] if l]
        s.h = len(s.rows)
        s.w = len(s.rows[0])
        s.name = os.path.basename(path)

    def ch(s, c, r):
        i, j = r - s.r0, c - s.c0
        if i < 0:
            return '.'  # acima do mapa: saída para cima
        if i >= s.h:
            return '.'  # abaixo: saída para baixo
        if j < 0 or j >= s.w:
            return '.'
        return s.rows[i][j]

    def marks(s, letters):
        out = []
        for i, l in enumerate(s.rows):
            for j, ch in enumerate(l):
                if ch in letters:
                    out.append((ch, s.c0 + j, s.r0 + i))
        return out

    def solid(s, c, r):
        return s.ch(c, r) in SOLID


def overlap_cells(x0, x1, y0, y1):
    import math
    cs = range(int(math.floor(x0 / T)), int(math.floor((x1 - 0.001) / T)) + 1)
    rs = range(int(math.floor(y0 / T)), int(math.floor((y1 - 0.001) / T)) + 1)
    return cs, rs


def sim(room, x, y, plan, double_jump):
    """plan: dict com dir0, dir1, t_switch, jump(bool), t_dj, t_dash, dash_dir. Devolve (x, y) ao pousar, 'W', 'out' ou None."""
    vx, vy = 0.0, (JUMP_V if plan['jump'] else 0.0)
    t = 0.0
    dash_left = 0.0
    dash_ready_at = 0.0
    used_dj = False
    used_dash = False
    on_floor = False
    while t < 3.0:
        d = plan['dir0'] if t < plan['t_switch'] else plan['dir1']
        if plan['t_dj'] is not None and double_jump and not used_dj and t >= plan['t_dj']:
            vy = JUMP_V; used_dj = True
        if plan['t_dash'] is not None and not used_dash and t >= plan['t_dash'] and t >= dash_ready_at:
            used_dash = True; dash_left = DASH_T; vy = 0.0
            dd = plan['dash_dir'] or d or 1
        if dash_left > 0:
            vx = dd * DASH_V; dash_left -= DT
        else:
            vx = d * SPEED
        vy += GRAV * DT
        # x
        nx = x + vx * DT
        cs, rs = overlap_cells(nx - W_BODY / 2, nx + W_BODY / 2, y - H_BODY, y)
        if any(room.solid(c, r) for c in cs for r in rs):
            nx = x
        x = nx
        # y
        ny = y + vy * DT
        cs, rs = overlap_cells(x - W_BODY / 2, x + W_BODY / 2, ny - H_BODY, ny)
        hit = False
        for c in cs:
            for r in rs:
                ch = room.ch(c, r)
                if ch in SOLID:
                    hit = True
                elif ch == '-' and vy > 0 and y <= r * T + 0.01 and ny >= r * T:
                    hit = True
        if hit:
            if vy > 0:
                ny = (int(ny // T)) * T  # pés no topo da célula
                # ajusta para o topo da linha em que bateu
                import math
                ny = math.floor((ny + 0.001) / T) * T
                y = ny
                if t > 0.03:
                    return (x, y)
                vy = 0.0
            else:
                vy = 0.0
        else:
            y = ny
        t += DT
        if vy > 0:
            # golpe para baixo: a área do golpe pega um chapéu até ~1 tile abaixo dos pés
            cs, rs = overlap_cells(x - W_BODY / 2, x + W_BODY / 2, y, y + T)
            if any(room.ch(c, r) == 'O' for c in cs for r in rs):
                vy = POGO_V; used_dash = False; dash_ready_at = 0.0
                if used_dj:
                    used_dj = False
                    if plan['t_dj'] is not None:
                        plan = dict(plan, t_dj=t + 0.3)
        cs, rs = overlap_cells(x - W_BODY / 2, x + W_BODY / 2, y - H_BODY, y)
        if vy < 0 and any(room.ch(c, r) == '|' for c in cs for r in rs):
            return 'out:sopro'  # subindo pela boca do poço: a saída de volta
        if any(room.ch(c, r) == 'W' for c in cs for r in rs):
            return 'W'
        if y - H_BODY > (room.r0 + room.h) * T:
            return 'out:baixo'
        if y < room.r0 * T:
            return 'out:cima'
        if x < room.c0 * T:
            return 'out:esq'
        if x > (room.c0 + room.w) * T:
            return 'out:dir'
    return None


def plans():
    out = []
    for d in (-1, 1):
        for t_dj in (None, 0.3, 0.5):
            for t_dash in (None, 0.2, 0.5, 0.8):
                out.append(dict(dir0=d, dir1=d, t_switch=0, jump=True, t_dj=t_dj, t_dash=t_dash, dash_dir=d))
            for ts in (0.35, 0.7):
                out.append(dict(dir0=0, dir1=d, t_switch=ts, jump=True, t_dj=t_dj, t_dash=None, dash_dir=d))
                out.append(dict(dir0=-d, dir1=d, t_switch=ts, jump=True, t_dj=t_dj, t_dash=None, dash_dir=d))
        out.append(dict(dir0=0, dir1=0, t_switch=0, jump=True, t_dj=None, t_dash=None, dash_dir=0))
    return out


WALK_OFF = []
for d in (-1, 1):
    for t_dj in (None, 0.1, 0.3, 0.5):
        for t_dash in (None, 0.05, 0.3):
            WALK_OFF.append(dict(dir0=d, dir1=d, t_switch=0, jump=False, t_dj=t_dj, t_dash=t_dash, dash_dir=d))


def standing(room, c, r):
    """Dá para ficar em pé na coluna c com os pés no topo da linha r?"""
    if not (room.solid(c, r) or room.ch(c, r) == '-'):
        return False
    for rr in (r - 1, r - 2):
        if room.solid(c, rr) or room.ch(c, rr) == 'W':
            return False
    return True


def reach(room, double_jump, dash=True):
    import math
    starts = room.marks('p')
    _, c, r = starts[0]
    # p fica na linha em que o player está; o chão é a de baixo
    fr = r + 1
    while not standing(room, c, fr) and fr < room.r0 + room.h:
        fr += 1
    seen = set()
    todo = [(c, fr)]
    exits = set()
    PL = plans() if dash else [p for p in plans() if p['t_dash'] is None]
    WO = WALK_OFF if dash else [p for p in WALK_OFF if p['t_dash'] is None]
    while todo:
        c, fr = todo.pop()
        if (c, fr) in seen:
            continue
        # anda pelo chão
        seg = [c]
        for step in (-1, 1):
            cc = c
            while True:
                n = cc + step
                if room.solid(n, fr - 1) or room.solid(n, fr - 2):
                    break
                if not standing(room, n, fr):
                    break
                cc = n; seg.append(cc)
        for cc in seg:
            seen.add((cc, fr))
        ends = (min(seg), max(seg))
        sample = sorted(set(seg[::3]) | {ends[0], ends[1], ends[0] + 1, ends[1] - 1})
        for cc in sample:
            if cc not in seg:
                continue
            x = cc * T + T / 2
            y = fr * T
            if cc <= room.c0 + 5 or cc >= room.c0 + room.w - 6:
                exits.add(('porta', 'esq' if cc <= room.c0 + 5 else 'dir', fr))
            for p in PL:
                res = sim(room, x, y, p, double_jump)
                if isinstance(res, tuple):
                    nc = int(math.floor(res[0] / T)); nr = int(round(res[1] / T))
                    if (nc, nr) not in seen:
                        todo.append((nc, nr))
                elif isinstance(res, str) and res.startswith('out'):
                    exits.add(('borda', res[4:], None))
        for side, cc in ((-1, ends[0]), (1, ends[1])):
            x = cc * T + T / 2 + side * 14
            for p in WO:
                if p['dir0'] != side:
                    continue
                res = sim(room, x, fr * T, p, double_jump)
                if isinstance(res, tuple):
                    nc = int(math.floor(res[0] / T)); nr = int(round(res[1] / T))
                    if (nc, nr) not in seen:
                        todo.append((nc, nr))
                elif isinstance(res, str) and res.startswith('out'):
                    exits.add(('borda', res[4:], None))
    return seen, exits


def reached_mark(seen, c, r, radius=1):
    """A letra em (c, r) (linha onde o objeto fica, em pé no chão r + 1) se alcança se o player fica em pé perto."""
    for dc in range(-radius, radius + 1):
        for fr in (r + 1, r + 2, r):
            if (c + dc, fr) in seen:
                return True
    return False


def report(path, letters='kacrhxdjeFiCfsuEtzKBGD3', doubles=True):
    room = Room(path)
    s0, e0 = reach(room, False)
    out = ['== ' + room.name]
    s1, e1 = (reach(room, True) if doubles else (s0, e0))
    for ch, c, r in room.marks(letters):
        a, b = reached_mark(s0, c, r), reached_mark(s1, c, r)
        tag = 'sim' if a else ('só com Pulo Duplo' if b else 'NÃO')
        out.append('  %s (col %d, linha %d): %s' % (ch, c, r, tag))
    out.append('  saídas sem Pulo Duplo: %s' % sorted(str(x) for x in e0))
    out.append('  saídas com Pulo Duplo: %s' % sorted(str(x) for x in e1))
    return s0, s1, '\n'.join(out)


if __name__ == '__main__':
    here = os.path.dirname(os.path.abspath(__file__))
    paths = [a for a in sys.argv[1:] if not a.startswith('--')] or sorted(os.path.join(here, f) for f in os.listdir(here) if f.endswith('.txt'))
    for p in paths:
        print(report(p)[2])
