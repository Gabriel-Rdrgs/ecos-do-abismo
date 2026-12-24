"""Desenha os mapas ASCII do Vale dos Colossos (tools/levels/vale/*.txt) a partir de retângulos.
Uso (raiz do projeto): python3 tools/levels/vale/gerar_mapas.py
Os .txt são o que vale (o gerador build_vale.gd vai ler eles). Depois de mudar: conferir_alcance.py (o que se
alcança com cada habilidade) e render_vale.py (a imagem do layout).

Legenda (as letras comuns do level_builder, mais as do Vale):
  #  pedra      -  viga/correia atravessável (sobe-se por baixo)      L  pedra lisa (Garra)
  X  cristal grosso (Investida)   Q  piso rachado (Impacto)   B  parede falsa   3  dedos da mão fechada (Três Batidas)
  D  porta de um lado só (abre por dentro)   Y  laje do ombro (empurra-se; vira o atalho C6 -> C1)
  ~  ponte da costela (vazio até a costela cair)   S  pedaços da laje caída na C1 (vazio até ela cair)
  W  o vale lá embaixo (120 e volta ao último chão seguro)
  >  <  pegada do Veloz: chama a Passada, para a direita / para a esquerda
  p  onde o player nasce (testar a sala sozinha)   k  Âncora   a  Veio de Âmbar   r  Fragmento de Memória   h  Último Eco
  x  Lasca de Eco   m  a Sede da Lâmina (cai do Sedento)   I  a Investida   j  Fragmento da Chama VI
  g  Gralha de Cal (uma por letra)   c  Carniceiro de Pedra   s  Seguidor   e  Eco de Colosso   Z  o Sedento (elite)
  V  Eco do Colosso Veloz (chefe)   G  Gorm   T  o Titã Remanescente   C  Cálamo   z  Escuta   t  a costela que se solta
"""
import os
OUT = os.path.dirname(os.path.abspath(__file__))


class M:
    def __init__(s, w, r0, r1):
        s.w, s.r0, s.r1 = w, r0, r1
        s.g = {(c, r): '#' for c in range(-6, w + 6) for r in range(r0, r1 + 1)}

    def box(s, c0, c1, ra, rb, ch='.'):
        for c in range(c0, c1 + 1):
            for r in range(ra, rb + 1):
                if (c, r) in s.g:
                    s.g[(c, r)] = ch

    def put(s, c, r, ch):
        assert s.g[(c, r)] == '.', (c, r, s.g[(c, r)], ch)
        s.g[(c, r)] = ch

    def plat(s, c0, c1, r, ch='-'): s.box(c0, c1, r, r, ch)
    def smooth(s, c, ra, rb): s.box(c, c, ra, rb, 'L')
    def door_l(s, f): s.box(-6, -1, f - 4, f - 1)
    def door_r(s, f): s.box(s.w, s.w + 5, f - 4, f - 1)

    def text(s):
        out = ["# coluna -6 linha %d" % s.r0]
        for r in range(s.r0, s.r1 + 1):
            out.append(''.join(s.g[(c, r)] for c in range(-6, s.w + 6)))
        return '\n'.join(out) + '\n'


maps = {}

# C1 Pé do Colosso, 72 x 20: entra-se embaixo (Pântano), dá-se a volta no pé e sai-se por cima, do mesmo lado
m = M(72, -6, 26)
m.box(0, 71, 1, 20)
m.box(0, 43, 9, 11, '#')                                   # a perna deitada (chão 9), por cima da entrada
m.door_l(21); m.door_l(9)
for c0, c1, f in ((50, 53, 19), (54, 57, 17), (58, 61, 15), (62, 65, 13), (66, 67, 11), (68, 71, 9)):
    m.box(c0, c1, f, 20, '#')                              # os dedos do pé: degraus de 2
m.plat(44, 67, 9)                                          # a correia da sandália, presa dos dois lados
m.box(20, 23, -6, 0)                                       # a boca do ombro (atalho da C6)
m.box(24, 27, 3, 8, 'S'); m.box(28, 31, 5, 8, 'S'); m.box(32, 35, 7, 8, 'S')
for c, r, ch in ((3, 20, 'p'), (22, 20, '>'), (52, 8, 'g'), (55, 8, 'g'), (58, 8, 'g')):
    m.put(c, r, ch)
maps['01_pe'] = m

# C2 Braço Estendido, 96 x 11 (+ a subida lisa): a mão fechada, o vão da Passada, o cotovelo com a Âncora
m = M(96, -8, 22)
m.box(0, 95, 3, 13)
m.door_r(14); m.door_l(14)
m.box(70, 84, 8, 13, '#'); m.box(85, 86, 10, 13, '#'); m.box(87, 89, 12, 13, '#')   # a mão e os dedos
m.box(74, 80, 11, 13); m.box(70, 73, 11, 13, '3')          # dentro da mão
m.plat(66, 69, 11); m.plat(66, 69, 9)                      # o polegar: volta para cima da mão
m.box(90, 95, 3, 9, '#'); m.box(92, 95, 5, 7); m.box(90, 91, 5, 7, 'X')   # o nicho do cristal, em cima da porta
m.box(40, 49, 14, 17); m.box(40, 49, 18, 22, 'W')          # o vão de 10
m.box(8, 11, -8, 2)                                        # a subida para o rosto
m.smooth(7, -8, 10); m.smooth(12, -8, 10)
for c, r, ch in ((93, 13, 'p'), (77, 13, 'v'), (94, 7, 'h'), (62, 13, '<'), (56, 13, 'c'), (26, 13, '>'), (20, 13, 'k'),
                 (33, 13, 'z')):
    m.put(c, r, ch)
maps['02_braco'] = m

# C3 Peito Aberto, 96 x 21: o esterno (chão 12) partido no meio; embaixo, a caixa do peito (chão 22)
m = M(96, -6, 27)
m.box(0, 95, 1, 21)
m.box(0, 39, 12, 13, '#'); m.box(54, 95, 12, 13, '#')
m.box(84, 95, 14, 21, '#')
m.door_r(12); m.door_l(12)
m.box(0, 3, 12, 13); m.plat(0, 3, 12); m.plat(0, 3, 15); m.plat(0, 3, 18); m.plat(0, 3, 20)   # a volta para cima
m.plat(40, 53, 12, '~')                                    # a costela caída
m.box(24, 25, 1, 5, '#'); m.box(24, 31, 6, 6, '#')         # costela quebrada, presa no teto (6 tiles acima)
m.box(62, 63, 1, 8, '#'); m.plat(64, 69, 6); m.plat(64, 73, 9); m.box(74, 75, 1, 9, '#')     # costelas do Cálamo
for c, r, ch in ((93, 11, 'p'), (28, 5, 'h'), (67, 5, 'C'), (58, 11, 'c'), (37, 11, 't'), (30, 21, 'e'), (68, 21, 's'),
                 (82, 21, 'a'), (47, 21, 'z')):
    m.put(c, r, ch)
maps['03_peito'] = m

# C4 Leito do Veloz, 64 x 14: a pista (0..51) e a antessala (54..63)
m = M(64, -4, 22)
m.box(0, 63, 2, 15)
m.box(52, 63, 2, 9, '#'); m.box(52, 53, 10, 11, '#')        # a antessala é uma passagem baixa; a verga do portão
m.door_r(16)
m.box(0, 3, 12, 15, '#')                                   # o joelho de pedra (o degrau, col. 4-5, cai dele depois da luta)
for c, r, ch in ((61, 15, 'p'), (12, 15, 'V'), (26, 15, 'I'), (2, 11, 'j')):
    m.put(c, r, ch)
maps['04_leito'] = m

# C5 Rosto de Pedra, 48 x 53: sobe. O rosto é a massa da direita; à esquerda, céu e o andaime do Gorm
m = M(48, -36, 28)
m.box(0, 23, -31, 21)
m.box(24, 47, -31, -26)                                    # a testa (chão -25)
m.door_r(-25)
m.box(8, 11, 22, 28)                                       # a boca da subida que vem da C2
for r in (19, 16, 13, 10, 7): m.plat(16, 21, r)            # o andaime, apoiado no chão
m.box(24, 41, 6, 9)                                        # a boca (chão 10): o Gorm
for f in (10, 14, 18):                                     # a garganta: o teste do Impacto
    m.box(30, 41, f + 1, f + 3)
    m.box(33, 36, f, f, 'Q')
m.box(26, 29, 19, 21); m.box(24, 25, 19, 21, 'D')          # sai embaixo, por uma porta de um lado só
m.smooth(24, 11, 18); m.smooth(24, -8, 5); m.smooth(24, -24, -12)
m.box(24, 33, -11, -10); m.plat(21, 23, -9)                # o olho (chão -9) e a maçã do rosto
m.box(37, 39, -25, -18); m.smooth(36, -24, -20)            # a dobra da orelha
m.box(40, 40, -20, -18, 'B'); m.box(41, 46, -21, -18)      # dentro do ouvido
for c, r, ch in ((4, 21, 'p'), (27, 9, 'G'), (39, 21, 'e'), (31, -10, 'T'), (44, -18, 'k')):
    m.put(c, r, ch)
maps['05_rosto'] = m

# C6 Ombro, 96 x 13 (+ a cova da clavícula embaixo): a elite fica fora do caminho
m = M(96, -4, 28)
m.box(0, 95, 1, 13)
m.door_l(14); m.door_r(14)
m.box(24, 61, 16, 21); m.box(24, 29, 14, 15)               # a cova (chão 22) e a abertura
for r in (14, 17, 19): m.plat(24, 27, r)
m.box(68, 71, 14, 28); m.box(68, 71, 14, 15, 'Y')          # a laje: embaixo, a C1
m.box(76, 85, 14, 19); m.box(76, 85, 20, 28, 'W')          # o vão de 10
m.box(12, 17, 15, 17); m.box(12, 15, 14, 14, 'Q'); m.plat(12, 13, 16)   # o bolso da Lasca
for c, r, ch in ((3, 13, 'p'), (17, 17, 'x'), (20, 13, 'z'), (40, 13, 's'), (54, 21, 'Z'), (58, 21, 'm'), (64, 13, '>'),
                 (56, 13, 'g'), (58, 13, 'g'), (60, 13, 'g'), (92, 13, '<')):
    m.put(c, r, ch)
maps['06_ombro'] = m

# C7 Mirante, 72 x 13 (+ o beiral de baixo): respiro, a vista e a ponte
m = M(72, -6, 28)
m.box(0, 71, 1, 13)
m.box(20, 23, 12, 13, '#'); m.box(24, 71, 10, 13, '#')
m.door_l(14); m.door_r(10)
m.box(8, 45, 16, 21); m.box(8, 11, 14, 15)                 # o beiral de baixo (chão 22)
for r in (14, 17, 19): m.plat(8, 11, r)
m.box(28, 37, 22, 28, 'W')
for c, r, ch in ((3, 13, 'p'), (16, 21, '>'), (43, 21, 'r'), (41, 21, '<')):
    m.put(c, r, ch)
maps['07_mirante'] = m

if __name__ == '__main__':
    for n, m in maps.items():
        open(os.path.join(OUT, n + '.txt'), 'w').write(m.text())
        print(n, m.w, 'x', m.r1 - m.r0 + 1)
