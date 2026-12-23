"""Desenha os mapas ASCII das Cavernas (tools/levels/cavernas/*.txt) a partir de retângulos.
Uso: python3 tools/levels/cavernas/gerar_mapas.py tools/levels/cavernas
Os .txt são o que vale (o gerador build_cavernas.gd lê eles); este script só ajuda a refazer o desenho com
as medidas certas. Depois de rodar: python3 tools/levels/cavernas/render_layout.py (a imagem do layout)."""
import sys, os
OUT = sys.argv[1]
class M:
    def __init__(s, w, r0, r1):
        s.w, s.r0, s.r1 = w, r0, r1
        s.g = {(c, r): '#' for c in range(-6, w + 6) for r in range(r0, r1 + 1)}
    def box(s, c0, c1, ra, rb, ch='.'):
        for c in range(c0, c1 + 1):
            for r in range(ra, rb + 1):
                if (c, r) in s.g: s.g[(c, r)] = ch
    def put(s, c, r, ch): s.g[(c, r)] = ch
    def plat(s, c0, c1, r, ch='-'): s.box(c0, c1, r, r, ch)
    def door_l(s, f): s.box(-6, -1, f - 4, f - 1)
    def door_r(s, f): s.box(s.w, s.w + 5, f - 4, f - 1)
    def text(s):
        out = ["# coluna -6 linha %d" % s.r0]
        for r in range(s.r0, s.r1 + 1):
            out.append(''.join(s.g[(c, r)] for c in range(-6, s.w + 6)))
        return '\n'.join(out) + '\n'
maps = {}

# K1 Galeria Refratária: 96 x 26
m = M(96, -16, 27)
m.box(0, 95, 1, 21)            # galeria
m.box(0, 19, 6, 9)             # (entrada) ar acima da prateleira
m.box(0, 19, 10, 21, '#')      # degrau alto da entrada (chão 10)
m.door_l(10)
m.plat(20, 23, 10); m.plat(20, 23, 13); m.plat(20, 23, 16); m.plat(20, 23, 19)   # beirais de volta (vazados: sobe-se 3)
m.box(0, 95, 0, 0, '#')
m.box(0, 3, -12, 0)                                            # chaminé lisa (Garra) que sobe do teto
for r in range(-12, 6): m.put(-1, r, 'L')
for r in range(-9, 1): m.put(4, r, 'L')
m.box(4, 9, -12, -10); m.put(8, -10, 'r')                      # nicho com Fragmento
m.box(44, 47, 22, 27)          # poço para K4
m.box(76, 95, 14, 15, '#')     # prateleira da saída para K2 (chão 14)
m.box(76, 95, 16, 21, '#')
m.door_r(14)
m.plat(72, 75, 19); m.plat(72, 75, 16)
m.put(30, 21, 'g'); m.put(88, 13, 'c'); m.put(60, 21, 'f')
m.put(3, 9, 'p'); m.put(16, 9, 'C'); m.put(10, 9, 'l')
maps['01_galeria'] = m

# K2 Mina dos Lapidários: 72 x 20
m = M(72, -8, 23)
m.box(0, 71, 0, 17)
m.door_l(9); m.box(0, 9, 9, 17, '#')                            # degrau da entrada (chão 9)
m.plat(10, 12, 9); m.plat(10, 12, 12); m.plat(10, 12, 15)       # volta à entrada (vazados: sobe-se 3)
m.box(62, 71, 14, 17, '#'); m.door_r(14)                        # saída K3 (chão 14), portão de cristal
for r in range(10, 14): m.put(71, r, 'Y')
m.plat(56, 61, 15)
m.put(36, 17, 'b'); m.put(66, 13, 'T')
m.put(3, 8, 'p')
maps['02_mina'] = m

# K3 Poço Cristalino: 32 x 64 (sobe; o alto só com a Garra)
m = M(32, -54, 11)
m.box(0, 31, -50, 5)
m.door_l(6)
for r in range(-50, -2): m.put(-1, r, 'L'); m.put(32, r, 'L')
m.box(1, 30, -50, -50)
m.box(12, 19, -54, -51)        # boca do alto (Arquivo; fechada por entulho até o Arquivo existir)
m.plat(26, 31, 3); m.plat(26, 31, 0)                              # vigas presas na parede direita (sobe um pouco sem Garra)
m.box(0, 4, -24, -21, '#'); m.box(27, 31, -38, -35, '#')           # pedras salientes (descanso na subida)
m.box(-5, -1, -30, -27); m.put(-4, -27, 'a')
for r in range(-26, -2): m.put(-1, r, 'L')                        # alcova (Garra) com Veio de Âmbar
m.put(14, 5, 'k'); m.put(4, 5, 'p')
maps['03_poco'] = m

# K4 Laboratório: 96 x 22
m = M(96, 2, 26)
m.box(0, 95, 12, 19)
m.box(44, 47, 2, 11)           # poço vindo de K1 (Sopro do Eco)
m.box(48, 49, 12, 17, '#'); m.plat(44, 47, 17); m.plat(44, 47, 14)   # coluna de cristal pendurada + vigas
m.door_r(20)
m.box(20, 23, 20, 26)          # poço para K6
m.box(-5, -3, 16, 19); m.put(-4, 19, 'r')                         # alcova atrás do cristal
m.box(-2, -1, 16, 19, 'X')                                          # cristal (Investida)
m.box(62, 71, 17, 19, '#'); m.box(58, 61, 19, 19, '#'); m.box(72, 75, 19, 19, '#')   # bancada caída (degraus dos dois lados)
m.put(8, 19, 'n'); m.put(30, 19, 'g'); m.put(84, 19, 'f'); m.put(74, 18, 'c')
m.put(45, 19, 'p'); m.put(54, 19, 'k')   # a Âncora (22/12): serve ao Cristal Vivo e ao Lapidário
maps['04_laboratorio'] = m

# K5 Criptas Cristalinas: 72 x 24
m = M(72, -6, 23)
m.box(0, 71, 0, 17)
m.door_l(18)
m.box(50, 53, 18, 23)          # queda para o chefe (paredes lisas: só volta com a Garra)
for r in range(18, 24): m.put(49, r, 'L'); m.put(54, r, 'L')
m.box(12, 19, 16, 17, '#'); m.box(20, 27, 14, 17, '#'); m.box(28, 35, 12, 17, '#')  # criptas empilhadas (degraus de 2)
m.plat(36, 71, 9)                                                   # galeria alta (vazada, presa na parede direita)
m.box(58, 71, 4, 8, 'E'); m.put(70, 8, 'a')                         # canto escuro (Lamparina)
m.put(42, 17, 'f'); m.put(44, 8, 'f'); m.put(66, 17, 'c')
m.put(3, 17, 'p')
maps['05_criptas'] = m

# K6 Salão dos Espelhos: 72 x 18
m = M(72, -4, 19)
m.box(0, 71, 0, 13)
m.box(20, 23, -4, -1)          # poço vindo de K4
m.box(24, 25, 0, 11, '#')       # coluna pendurada do teto
for r in (11, 8, 5, 2): m.plat(20, 23, r)
m.box(40, 55, 0, 9, '#'); m.box(40, 55, 9, 9, 'M')                  # corredor dos espelhos (teto de cristal que reflete)
m.box(64, 67, 14, 19)          # descida para K8
m.box(0, 13, 5, 6, '#'); m.put(1, 4, 'h')   # prateleira do Último Eco (Fase 6): pulo + dash da viga da linha 5
m.put(36, 13, 'w'); m.put(48, 13, 'c'); m.put(10, 13, 'g'); m.put(60, 13, 'c')
m.put(30, 13, 'p')
if m.g[(4, 11)] != 'B': m.box(0, 4, 7, 10, '#'); m.box(0, 3, 11, 13); m.box(4, 4, 11, 13, 'B')   # Sede da Lâmina
m.box(56, 71, -2, -1); m.box(50, 55, 1, 3)                          # Coração de Eco: o alto da direita e o nicho
m.plat(69, 71, 11); m.plat(65, 67, 8, '='); m.plat(69, 71, 5); m.plat(62, 65, 3, '=')
maps['06_espelhos'] = m

# K7 Coração Refletido: 56 x 18 (arena do chefe)
m = M(56, -8, 21)
m.box(0, 55, 0, 15)
m.box(52, 55, -8, -1)            # a queda (canto direito): parede lisa até o alto
for r in range(-8, 0): m.put(51, r, 'L')
for r in range(-8, 16): m.put(56, r, 'L')
for c in (8, 18, 37, 47): m.box(c, c + 1, 13, 15, 'P')
m.put(28, 15, 'V'); m.put(46, 15, 'p')
maps['07_coracao'] = m

# K8 Descida Fria: 32 x 46
m = M(32, -4, 51)
m.box(0, 31, 1, 45)
m.box(2, 5, -4, 0)
for k, y in enumerate(range(4, 44, 3)):
    if k % 2 == 0: m.box(0, 17, y, y, '#')
    else: m.box(14, 31, y, y, '#')
m.box(12, 19, 46, 51, 'Z')     # gelo: fim da linha (Cidade Afundada, depois)
m.put(26, 45, 'a'); m.put(6, 45, 'l')
m.put(3, 3, 'p')
m.box(28, 31, 20, 24, '#'); m.box(28, 28, 22, 24, 'B'); m.box(29, 31, 22, 24)              # Fôlego Arcano atrás da parede rachada
maps['08_descida'] = m

os.makedirs(OUT, exist_ok=True)
for k, v in maps.items():
    open(os.path.join(OUT, k + '.txt'), 'w').write(v.text())
    print('==', k); print(v.text())
