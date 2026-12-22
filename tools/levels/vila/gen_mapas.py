import sys, collections
OUT = sys.argv[1]
class G:
    def __init__(s, W, r0, r1):
        s.W, s.r0, s.r1 = W, r0, r1
        s.g = {(c, r): '#' for c in range(-6, W + 6) for r in range(r0, r1 + 1)}
    def fill(s, c0, c1, ra, rb, ch):
        for c in range(c0, c1 + 1):
            for r in range(ra, rb + 1):
                if (c, r) in s.g: s.g[(c, r)] = ch
    def put(s, c, r, ch): s.g[(c, r)] = ch
    def text(s):
        L = ['# coluna -6 linha %d' % s.r0]
        for r in range(s.r0, s.r1 + 1):
            L.append(''.join(s.g[(c, r)] for c in range(-6, s.W + 6)))
        return '\n'.join(L) + '\n'

rooms = {}
# V1 Portões Fechados: 96 x 18 de dentro (linhas -6..11), chão 12
v = G(96, -12, 17)
v.fill(0, 95, -6, 11, '.')
v.fill(-6, -1, 8, 11, '.'); v.fill(96, 101, 8, 11, '.')    # portas
v.fill(52, 57, 3, 11, '#'); v.fill(52, 57, 8, 11, '.'); v.put(55, 11, 'D')  # muralha + portão (os pilares do arco são decoração: pillar())
v.fill(58, 62, 6, 7, '#')   # adarve sobre a poterna (linhas 8–11 livres: passagem de volta do portão)
# torre de vigia (col. 61–68): é a arte pintada; a colisão (plinto, tábuas e piso da cabine) sai das medidas dela
# no build_vila.gd (watchtower()), não do mapa: as tábuas não caem em linhas inteiras
v.put(16, 11, 'k'); v.put(36, 11, 'v'); v.put(48, 11, 'v'); v.put(90, 11, 'p')
v.fill(54, 56, 4, 5, '.'); v.fill(57, 57, 4, 5, 'B'); v.put(54, 5, 'h')   # Último Eco dentro da muralha
rooms['01_portoes'] = v
# V2 Ruas de Lótus: 120 x 23 (linhas 0..22)
v = G(120, -6, 28)
v.fill(0, 119, 0, 22, '.')
v.fill(84, 119, 11, 28, '#'); v.fill(40, 83, 17, 28, '#')
v.fill(60, 67, 13, 16, '#'); v.fill(68, 69, 15, 16, '#')    # casa no terraço B + degrau
v.fill(58, 59, 15, 16, '#')    # degrau do lado oeste: na volta (de C para A) a parede de 4 tiles não se pulava (dev, 18/12)
v.fill(80, 83, 14, 14, '-'); v.fill(36, 39, 20, 20, '-')
v.fill(120, 125, 7, 10, '.'); v.fill(-6, -1, 19, 22, '.')
v.fill(114, 119, 5, 5, '-'); v.put(117, 4, 'a')             # sacada alta (Pulo Duplo)
v.put(92, 10, 'v'); v.put(63, 12, 'l'); v.put(112, 10, 'p')
rooms['02_ruas'] = v
# V3 Capela: 72 x 20 (linhas 0..19), chão da nave 20
v = G(72, -6, 25)
v.fill(0, 71, 0, 19, '.')
v.fill(18, 19, 0, 15, '#')                                  # parede da torre
v.fill(70, 71, 0, 15, '#')                                  # parede acima da saída direita (embute o arco gótico)
v.fill(0, 1, 0, 3, '#')                                     # parede acima da saída esquerda (embute o arco gótico)
for r in (17, 14, 11, 8): v.fill(0, 3, r, r, '-')
v.fill(6, 17, 5, 6, '#'); v.put(14, 4, 'r')                 # câmara do sino
v.fill(-6, -1, 4, 7, '.'); v.fill(72, 77, 16, 19, '.')
# refúgio da irmã (dev, 22/12): Âncora escondida no teto grosso da nave; a parede rachada é o fundo da câmara do sino
v.fill(20, 69, 0, 5, '#'); v.fill(19, 25, 1, 4, '.'); v.fill(18, 18, 2, 4, 'B'); v.put(23, 4, 'k')
v.put(46, 19, 'v'); v.put(66, 19, 'p')
rooms['03_capela'] = v
# V4 Porão do Coletor: 72 x 16 (linhas 4..19), chão 20
v = G(72, -8, 25)
v.fill(0, 63, 4, 19, '.')
v.fill(60, 63, 2, 3, '.')                                   # alto do poço (fechado: entra-se pela casa do Coletor)
v.fill(64, 69, 1, 4, '.')                                   # patamar da escada para a casa do Coletor (chão 5)
for r in (17, 14, 11, 8): v.fill(60, 63, r, r, '-')
v.fill(50, 53, 4, 15, '#')                                  # verga do portão da arena
v.fill(6, 9, 4, 15, '#')                                    # verga da câmara da pedra (4 de largura: a grade)
v.fill(64, 64, 17, 17, '#'); v.fill(64, 64, 18, 19, 'B'); v.fill(65, 69, 17, 19, '.')    # parede rachada + nicho
v.put(16, 19, 'C'); v.put(57, 19, 'p')
rooms['04_porao'] = v
# V5 Ponte Partida: 312 x 13 (13 telas), tabuleiro na linha 9; da direita (V3) para a esquerda (a quebra).
# 6 trechos com ritmo estilo Hollow Knight (pogo, dash, lajes que cedem, pilares alternados, rotas de Superdash):
#   1. Vão 281..273 com laje que cede (276..278) + Vagante
#   2. Corredor de espinhos (255..248, pogo + dash ou Superdash cancelado antes da guarita)
#   3. Guarita pintada (226..233, bloqueia Superdash — escalada pelos beirais)
#   4. Abismo largo 214..190 (2 sinos de pogo + laje que cede no meio; Superdash cruza reto)
#   5. Pilares em alturas alternadas 179..110 (sobe/desce + sino + laje que cede + Lanterneiro + Mariposa — Superdash não serve)
#   6. Espinhos de rota dupla (92..87), vão 77..71 com sino de pogo, passarela do Veio de Âmbar e grande quebra (10..23)
W = 312
v = G(W, -6, 18)
v.fill(0, W - 1, 0, 12, '.'); v.fill(0, W - 1, 13, 18, '.')
v.fill(0, 9, 9, 10, '#')                      # lado de lá (o Vale)
v.fill(24, W + 5, 9, 10, '#')                 # tabuleiro base
v.fill(-6, -1, 0, 18, '#'); v.fill(W, W + 5, 11, 18, '#'); v.fill(W, W + 5, 5, 8, '.')
# vãos principais: 281..273 (laje que cede), 213..191 (abismo dos sinos), 179..110 (pilares alternados), 77..71 (pogo+dash)
for c0, c1 in ((273, 281), (191, 213), (110, 179), (71, 77)):
    v.fill(c0, c1, 9, 10, '.')
# Trecho 5: pilares em alturas alternadas (10 -> 8 -> [sino 160] -> [laje 152..154] -> 7 -> 10 -> 8 -> 10)
for c, top_r in ((174, 10), (131, 10), (122, 8), (114, 10)):
    v.fill(c, c + 2, top_r, 18, '#')
v.fill(165, 168, 8, 18, '#')                  # pilar alto 2 (4 tiles: pouso confortável do sino 160 nos dois sentidos)
v.fill(143, 146, 7, 18, '#')                  # pilar alto do Lanterneiro (4 tiles de largura)
# lajes suspensas por correntes: rota aérea acima do Lanterneiro, acima dos espinhos e até o Veio de Âmbar
v.fill(136, 138, 7, 7, '=')                   # laje suspensa ligando o pilar baixo (131..133) ao pilar alto (143..146) nos dois sentidos
v.fill(89, 91, 6, 6, '=')                     # rota alta alternativa sobre os espinhos (87..92)
v.fill(56, 59, 6, 6, '='); v.fill(44, 47, 6, 6, '=')
v.fill(34, 37, 4, 4, '='); v.fill(26, 30, 5, 5, '=')
v.fill(226, 233, 2, 8, '#')                   # guarita no meio da ponte
for r in (6, 3):
    v.fill(234, 236, r, r, '-')               # beirais na face direita (ida)
    v.fill(223, 225, r, r, '-')               # beirais na face esquerda (volta)
for c in (4, 30, 50, 80, 102, 184, 220, 240, 264, 290):  # pilares estruturais da ponte
    if v.g[(c, 10)] == '#': v.fill(c, c + 1, 11, 18, '#')
v.put(267, 8, 'v'); v.put(218, 8, 'v'); v.put(145, 6, 'l'); v.put(100, 8, 'v'); v.put(55, 8, 'l'); v.put(27, 8, 'l'); v.put(306, 8, 'p')
rooms['05_ponte'] = v
for k, v in rooms.items():
    open(f'{OUT}/{k}.txt', 'w').write(v.text())
