"""Confere, nos mapas ASCII do Vale, o que o player alcança com cada habilidade (simulação da física do jogo).
Uso (raiz do projeto): python3 tools/levels/vale/conferir_alcance.py [sala ...]

Física (player.gd, player_jump.gd, player_dash.gd, player_claw.gd): corpo 20 x 56, anda 180 px/s, gravidade 980, pulo -460,
dash 420 px/s por 0,18 s. Garra: agarra na pedra lisa (L), pulo da parede com empurrão de 210 px/s por 0,12 s.
Propostas do Vale: dash na esteira da Passada 620 px/s por 0,30 s, para quem salta até 20 tiles depois da pegada, no
sentido dela; Investida 600 px/s por 0,96 s (18 tiles), do chão ou da parede; o segundo pulo é o do Pântano (-460).
Não é o jogo: serve para conferir as medidas do papel. O teste de rota de verdade roda no Godot.
"""
import math, os, re, sys
from multiprocessing import Pool

HERE = os.path.dirname(os.path.abspath(__file__))
T, WB, HB = 32.0, 20.0, 56.0
SPEED, GRAV, JUMP, DT = 180.0, 980.0, -460.0, 1 / 60.0
DASH = (420.0, 0.18)
WAKE = (620.0, 0.36)
WAKE_RANGE = 16
CHARGE = (600.0, 0.96)

# modo: (nome, pulo duplo, investida, passada, células que deixam de ser sólidas, células que passam a ser sólidas)
MODES = [
    ('1a visita (Dash, Garra, Passada)', 0, 0, 1, 'BY', ''),
    ('sem usar a Passada', 0, 0, 0, 'BY', ''),
    ('+ atalhos abertos', 0, 0, 1, 'BDY', '~S'),
    ('+ Impacto', 0, 0, 1, 'BDYQ', ''),
    ('+ Pulo Duplo', 1, 0, 1, 'BY', ''),
    ('Investida, pegadas apagadas', 0, 1, 0, 'BDYX', '~S'),
]


class Room:
    def __init__(s, path, opened='', closed=''):
        lines = open(path).read().splitlines()
        a = re.match(r'# coluna (-?\d+) linha (-?\d+)', lines[0])
        s.c0, s.r0 = int(a[1]), int(a[2])
        s.rows = lines[1:]
        s.h, s.w = len(s.rows), len(s.rows[0])
        assert all(len(l) == s.w for l in s.rows)
        s.solid_set = (set('#LXQB3DY') - set(opened)) | set(closed)

    def ch(s, c, r):
        i, j = r - s.r0, c - s.c0
        return s.rows[i][j] if 0 <= i < s.h and 0 <= j < s.w else '.'

    def solid(s, c, r): return s.ch(c, r) in s.solid_set

    def marks(s, letters):
        return [(ch, s.c0 + j, s.r0 + i) for i, l in enumerate(s.rows) for j, ch in enumerate(l) if ch in letters]

    def standing(s, c, r):
        return (s.solid(c, r) or s.ch(c, r) == '-') and not s.solid(c, r - 1) and not s.solid(c, r - 2) and s.ch(c, r - 1) != 'W'


def cells(a, b): return range(math.floor(a / T), math.floor((b - 0.001) / T) + 1)


def sim(m, x, y, d0, d1, ts, vy=0.0, kick=0, dj=None, dash=None, dashv=DASH, charge=0):
    """Um salto. Devolve ('chao', c, r), ('garra', lado, c, r), ('saida', lado) ou None (caiu no vale)."""
    t, left, used, dd = 0.0, 0.0, False, 0
    if charge:
        left, used, dd, dashv = CHARGE[1], True, charge, CHARGE
    while t < 4.0:
        d = d0 if t < ts else d1
        if dj is not None and t >= dj:
            vy, dj = JUMP, None
        if dash is not None and not used and t >= dash:
            used, left, dd = True, dashv[1], d1 or d0
        if left > 0:
            vx, vy = dd * dashv[0], 0.0
            left -= DT
        else:
            vx = kick * 210.0 if kick and t < 0.12 else d * SPEED
            vy += GRAV * DT
        nx = x + vx * DT
        rs = cells(y - HB, y)
        if any(m.solid(c, r) for c in cells(nx - WB / 2, nx + WB / 2) for r in rs):
            side = 1 if vx > 0 else -1
            left = 0.0
            wc = math.floor((x + side * (WB / 2 + 5)) / T)
            if not (kick and t < 0.12) and t > 0.03:
                for yy in (y - 48, y - 28, y - 8):
                    if m.ch(wc, math.floor(yy / T)) == 'L':
                        return ('garra', side, math.floor(x / T), math.floor(y / T))
        else:
            x = nx
        ny = y + vy * DT
        cs = cells(x - WB / 2, x + WB / 2)
        if vy > 0:
            for r in range(math.floor((y - 0.01) / T) + 1, math.floor(ny / T) + 1):
                if any(m.solid(c, r) or m.ch(c, r) == '-' for c in cs):
                    if t > 0.03 or not charge:
                        return ('chao', math.floor(x / T), r)
        elif vy < 0 and any(m.solid(c, r) for c in cs for r in cells(ny - HB, ny)):
            ny, vy = y, 0.0
        y = ny
        t += DT
        if any(m.ch(c, math.floor((y - 1) / T)) == 'W' for c in cs):
            return None
        if y - HB > (m.r0 + m.h) * T: return ('saida', 'baixo')
        if y - HB < (m.r0 + 5) * T: return ('saida', 'cima')
        if x < m.c0 * T: return ('saida', 'esq')
        if x > (m.c0 + m.w) * T: return ('saida', 'dir')
    return None


def reach(m, start, double, charge, wake):
    seen, clung, exits, todo = set(), set(), set(), []
    prints = m.marks('<>') if wake else []

    def add(res):
        if res is None: return
        if res[0] == 'saida': exits.add(res[1])
        elif res[0] == 'chao':
            c, r = res[1], res[2]
            for cc in (c, c - 1, c + 1):
                if m.standing(cc, r):
                    if (cc, r) not in seen: todo.append(('c', cc, r))
                    return
        elif res not in clung:
            todo.append(res)

    add(('chao', start[0], start[1]))
    djs = (None, 0.3, 0.5) if double else (None,)
    while todo:
        n = todo.pop()
        if n[0] == 'c':
            _, c, r = n
            if (c, r) in seen: continue
            seg = [c]
            for st in (-1, 1):
                cc = c + st
                while m.standing(cc, r):
                    seg.append(cc); cc += st
            seen.update((cc, r) for cc in seg)
            a, b = min(seg), max(seg)
            if a <= m.c0: exits.add('esq')
            if b >= m.c0 + m.w - 1: exits.add('dir')
            for cc in sorted(set(range(a, b + 1, 2)) | {a, b}):
                y = r * T
                xs = [cc * T + 16] + ([a * T - 4] if cc == a else []) + ([b * T + 36] if cc == b else [])
                for x in xs:
                    if any(m.solid(q, w) for q in cells(x - 10, x + 10) for w in cells(y - HB, y)): continue
                    add(sim(m, x, y, 0, 0, 0, JUMP))
                    for d in (-1, 1):
                        w = any(abs(r - (pr + 1)) <= 2 and 0 <= (cc - pc) * d <= WAKE_RANGE and (ch == '>') == (d > 0) for ch, pc, pr in prints)
                        for dv in ((DASH, WAKE) if w else (DASH,)):
                            for dj in djs:
                                for ds in (None, 0.2, 0.45, 0.7):
                                    if dv is WAKE and ds is None: continue
                                    add(sim(m, x, y, d, d, 0, JUMP, dj=dj, dash=ds, dashv=dv))
                        for dj in djs:
                            for ts in (0.25, 0.45, 0.7):
                                add(sim(m, x, y, 0, d, ts, JUMP, dj=dj))
                                add(sim(m, x, y, -d, d, ts, JUMP, dj=dj))
                        if charge: add(sim(m, x, y, d, d, 0, charge=d))
            for x, d in ((a * T - 9, -1), (b * T + 41, 1)):     # sai andando da beirada
                y = r * T
                if any(m.solid(q, w) for q in cells(x - 10, x + 10) for w in cells(y - HB, y)): continue
                for ds in (None, 0.05):
                    add(sim(m, x, y + 1, d, d, 0, dash=ds)); add(sim(m, x, y + 1, 0, d, 0.3, dash=ds)); add(sim(m, x, y + 1, 0, -d, 0.15))
            for cc in seg:                                      # desce pela viga
                if m.ch(cc, r) == '-': add(sim(m, cc * T + 16, r * T + 1, 0, 0, 0))
        else:
            if n in clung: continue
            clung.add(n)
            _, side, c, r = n
            x = c * T + (T - 11 if side > 0 else 11)
            for y in (r * T + 8, r * T + 30):
                if any(m.solid(q, w) for q in cells(x - 10, x + 10) for w in cells(y - HB, y)): continue
                add(sim(m, x, y, 0, 0, 0))
                for dj in djs:
                    for ts in (0.12, 0.3, 0.5):
                        add(sim(m, x, y, -side, side, ts, JUMP, kick=-side, dj=dj))
                    for ds in (None, 0.2, 0.45):
                        add(sim(m, x, y, -side, -side, 0, JUMP, kick=-side, dj=dj, dash=ds))
                if charge: add(sim(m, x, y, -side, -side, 0, charge=-side))
    return seen, clung, exits


def job(a):
    name, i, start = a
    label, dj, ch, wk, op, cl = MODES[i]
    m = Room(os.path.join(HERE, name + '.txt'), op, cl)
    start0 = start
    if start is None:
        _, c, r = m.marks('p')[0]
        start = (c, r + 1)
    seen, _, ex = reach(m, start, dj, ch, wk)
    hit = {}
    for l, c, r in m.marks('kahrxmIjgcseZVGTCztv<>'):
        hit[(l, c, r)] = any((c + dc, f) in seen for dc in (-1, 0, 1) for f in (r + 1, r + 2))
    # ninguém fica preso: de cada coisa alcançada tem de haver caminho até a mesma porta por onde se entra
    stuck = []
    if start0 is None:
        for (l, c, r), ok in hit.items():
            if not ok: continue
            f = next((c + dc, f) for f in (r + 1, r + 2) for dc in (0, -1, 1) if (c + dc, f) in seen)
            back, _, ex2 = reach(m, f, dj, ch, wk)
            if start not in back or not set(ex) <= set(ex2): stuck.append('%s(%d,%d)' % (l, c, r))
    return name, i, hit, sorted(ex), stuck


if __name__ == '__main__':
    names = [a for a in sys.argv[1:]] or sorted(f[:-4] for f in os.listdir(HERE) if f.endswith('.txt'))
    with Pool(4) as p:
        res = p.map(job, [(n, i, None) for n in names for i in range(len(MODES))], 1)
    for n in names:
        print('== ' + n)
        rs = {i: (h, e, k) for nn, i, h, e, k in res if nn == n}
        for i, md in enumerate(MODES):
            print('  %-34s saídas %-24s falta: %s' % (md[0], ','.join(rs[i][1]), ' '.join('%s(%d,%d)' % k for k, v in rs[i][0].items() if not v) or '-'))
            if rs[i][2]: print('      SEM VOLTA: ' + ' '.join(rs[i][2]))
