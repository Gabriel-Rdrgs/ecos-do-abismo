"""Desenha os mapas ASCII do Pântano da Podridão (tools/levels/pantano/*.txt) a partir de retângulos.
Uso: python3 tools/levels/pantano/gerar_mapas.py tools/levels/pantano
Os .txt são o que vale (o gerador build_pantano.gd vai ler eles); este script só ajuda a refazer o desenho com
as medidas certas. Depois de mudar: python3 tools/levels/pantano/conferir_alcance.py (o que se alcança, com e sem
Pulo Duplo).

Legenda (as letras comuns do level_builder, mais as do Pântano). Revisão de 23/12 (revisao_pantano.md).
  #  pedra            -  viga/beiral atravessável (sobe-se por baixo)   B  parede rachada / parede falsa (quebra com golpes)
  =  laje pendurada por correntes (fixa)   D  porta de um lado só (o builder diz de que lado abre)
  p  onde o player nasce (testar a sala sozinha)   a  Veio de Âmbar   r  Fragmento de Memória   k  Âncora   l  lápide
  h  Último Eco (+10 de vida)   x  Lasca de Eco (a única da área)
  ^  espinhos (um golpe comum da F2 e volta ao último chão seguro; aceitam pogo)
  W  lodo podre (77 de dano, F2, e volta ao último chão seguro; NÃO aceita pogo: a lâmina afunda)
  w  água rasa (só o desenho; anda-se por dentro)
  O  chapéu de cogumelo sobre o lodo (aceita pogo com qualquer arma; não se pisa: quem cai sem golpe passa e afunda)
  v  boca da névoa (no chão, sempre visível)   ,  chão que a névoa cobre na expiração (ela sobe 2 tiles a partir daí)
  :  névoa que nunca baixa (some para sempre quando o Rei cai)
  2  dois anéis de cogumelo claro na pedra, um acima do outro (o sinal do Pulo Duplo: a célula é pedra)
  3  porta do armário das Três Batidas (pedra; o builder usa knocking_wall)
  |  boca de um poço que se sobe (Sopro do Eco: o builder põe shaft_up e echo_draft)
  L  parede lisa (trava da Garra)   N  parede rachada escura (o Ninhal: fechada nesta rodada)
  G  grade do Canal (a saída para a Cidade Afundada, fechada até a Cidade existir)
  f  Fungo Cuspidor   s  Sapo Saltador   u  Aluno Enlouquecido   t  Folhas Soltas (uma letra por folha, em grupos de 3)
  E  A Primeira da Turma (elite)   K  Rei dos Esporos
  i  Ivo, o Aluno   c  o caderno do Ivo   F  a fonte da academia (StillWater da Elowen)   z  Escuta (parar 2 s)
  e  lugar de quest reservado (Caderno de Aluna da Elowen, etapa 3)   C  lugar do Cálamo (etapa 3 dele)
  d  o Pulo Duplo (aparece quando o Rei cai)   j  Fragmento da Chama I
  y  monta-cargas da Torre (plataforma que anda; a trava fica embaixo)
"""
import sys, os
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(os.path.abspath(__file__))


class M:
    def __init__(s, w, r0, r1):
        s.w, s.r0, s.r1 = w, r0, r1
        s.g = {(c, r): '#' for c in range(-6, w + 6) for r in range(r0, r1 + 1)}

    def box(s, c0, c1, ra, rb, ch='.'):
        for c in range(c0, c1 + 1):
            for r in range(ra, rb + 1):
                if (c, r) in s.g:
                    s.g[(c, r)] = ch

    def put(s, c, r, ch): s.g[(c, r)] = ch
    def plat(s, c0, c1, r, ch='-'): s.box(c0, c1, r, r, ch)
    def door_l(s, f): s.box(-6, -1, f - 4, f - 1)
    def door_r(s, f): s.box(s.w, s.w + 5, f - 4, f - 1)

    def pool(s, c0, c1, top, bottom):
        """Água funda: o ar de top a bottom vira W (o chão fica embaixo de bottom)."""
        s.box(c0, c1, top, bottom, 'W')

    def text(s):
        out = ["# coluna -6 linha %d" % s.r0]
        for r in range(s.r0, s.r1 + 1):
            out.append(''.join(s.g[(c, r)] for c in range(-6, s.w + 6)))
        return '\n'.join(out) + '\n'



    def ground(s, c0, c1, f):
        """Chão: pedra da linha f até o fundo do mapa (o player fica em pé na linha f - 1)."""
        s.box(c0, c1, f, s.r1, '#')


def mist(m, c0, c1, f, bocas=()):
    """Névoa da respiração: marca a linha logo acima do chão f (onde ficam os pés) de c0 a c1; as bocas são 'v'."""
    for c in range(c0, c1 + 1):
        if m.g.get((c, f - 1)) == '.':
            m.g[(c, f - 1)] = 'v' if c in bocas else ','


maps = {}

# M1 Margem: 72 x 18. A porta da direita é a do contrato (volta para a S3, entrada porta_esq).
# Sem névoa (a respiração só se ouve, de longe). Ao fundo, o gigante da área: um livro de pedra aberto, afundado até a metade.
m = M(72, -6, 21)
m.box(0, 71, 0, 17)
m.ground(56, 71, 12)                      # o fim da estrada da academia (chão 12)
m.ground(44, 55, 14)                      # degrau (chão 14)
m.ground(0, 43, 16)                       # a margem (chão 16)
m.ground(16, 21, 14)                      # monte de raízes (o Fungo em cima)
m.box(32, 36, 16, 17, 'W')                # o primeiro lodo (5 tiles: pula-se), sem inimigo perto: lugar seguro para ver
m.box(0, 15, 15, 15, 'w'); m.box(22, 31, 15, 15, 'w'); m.box(37, 43, 15, 15, 'w')
m.door_r(12); m.door_l(16)
m.put(18, 13, 'f'); m.put(48, 13, 'f')
m.put(62, 11, 'l'); m.put(66, 11, 'p')
maps['01_margem'] = m

# M2 Charco Raso: 96 x 18. Entra-se pela direita. A aula da respiração vem antes do primeiro Sapo: uma boca só,
# sem inimigo, e um toco de 2 (a névoa sobe 2: em cima dele não chega). Beiral com os dois anéis: reservatório de Eco.
m = M(96, -6, 21)
m.box(0, 95, 0, 17)
m.ground(0, 95, 16)
for c0, c1 in ((74, 78), (52, 55), (28, 32)):             # lodos de 5, 4 e 5
    m.box(c0, c1, 16, 17, 'W')
m.plat(75, 77, 15)                                        # tronco deitado no 1º lodo (apoiado na lama)
m.ground(8, 13, 14)                                       # toco (o Fungo em cima)
m.ground(83, 84, 14)                                      # toco da aula: espera-se em cima dele
mist(m, 80, 90, 16, bocas=(88,))
m.box(47, 47, 0, 9, '#'); m.put(47, 8, '2'); m.put(47, 9, '2')   # pilar quebrado que desce do teto, com os anéis
m.plat(43, 46, 10)                                        # beiral preso ao pilar: 6 acima do chão (Pulo Duplo)
m.put(45, 9, 'f')                                          # o Fungo no beiral: cospe em quem passa embaixo. O prêmio é um reservatório de Eco
m.box(14, 27, 15, 15, 'w'); m.box(36, 42, 15, 15, 'w'); m.box(60, 71, 15, 15, 'w')
m.door_r(16); m.door_l(16)
m.put(10, 13, 'f'); m.put(38, 15, 's'); m.put(48, 15, 'f'); m.put(50, 15, 's'); m.put(64, 15, 's')
m.put(32, 12, 'b')
m.put(93, 15, 'p')
maps['02_charco'] = m

# M3 Academia Afundada: 96 x 20. O respiro: a fonte, a biblioteca, nenhum inimigo no caminho e nenhuma Âncora.
# No alto da biblioteca (galeria, chão 10), A Primeira da Turma, vista de baixo; sobe-se por três beirais.
m = M(96, -10, 27)
m.box(0, 95, 4, 22)
m.box(0, 19, -4, 3)                                       # o vão alto da biblioteca (a galeria da elite)
m.ground(20, 79, 23)                                      # o pátio (chão 23)
m.ground(80, 95, 15)                                      # terraço da entrada (chão 15)
m.plat(76, 79, 20); m.plat(76, 79, 17)                    # beirais de volta ao terraço
m.ground(16, 19, 21)                                      # degrau (chão 21)
m.ground(0, 15, 19)                                       # piso da biblioteca (chão 19)
m.ground(47, 47, 21); m.ground(54, 54, 21)                # a borda da fonte
m.ground(48, 53, 22)                                      # o fundo da fonte (água parada)
m.box(0, 11, 10, 10, '#'); m.plat(12, 19, 10)             # a galeria (chão 10); a ponta larga deixa subir por baixo
m.plat(8, 15, 16)                                         # tábua da estante, embaixo da ponta; o vão é de 6 tiles (Pulo Duplo)
m.put(10, 8, '2'); m.put(10, 9, '2')                      # os dois anéis na beira da galeria, vistos de baixo
m.door_r(15); m.door_l(19)
m.put(50, 21, 'F'); m.put(43, 22, 'z')
m.box(56, 60, 24, 26)                                      # canto quieto atrás da fonte, sem item
m.ground(56, 60, 27)
m.box(57, 58, 23, 23)                                     # a boca do canto, no chão do pátio
m.put(6, 9, 'E')
m.put(8, 18, 'e'); m.put(4, 18, 'l')
m.put(88, 14, 'p')
maps['03_academia'] = m

# M4 Estufas de Esporos: 72 x 14 (+ chaminé lisa de 16 e a passagem do Vale). O cruzamento da área.
# Direita: a única estufa de vidro inteiro, com a Âncora (serve ao Rei e ao Canal). Esquerda: a névoa (duas bocas)
# e um Fungo, que cospe mais dentro dela. No meio da chaminé lisa, um nicho com o Último Eco 2 (Garra).
m = M(72, -16, 25)
m.box(0, 71, 4, 17)                                       # a estufa (chão 18)
m.ground(0, 71, 18)
m.box(56, 59, -12, 3)                                     # chaminé lisa (Garra) que sobe do teto
for r in range(-12, 4): m.put(55, r, 'L')
for r in range(-9, 4): m.put(60, r, 'L')
m.box(52, 55, -5, -4); m.put(53, -4, 'h')                 # o nicho do Último Eco, na parede da esquerda da chaminé
m.box(56, 71, -14, -11)                                   # no alto: a passagem para o Vale (chão -10)
m.door_r(18); m.door_l(18); m.door_r(-10)
m.box(30, 33, 18, 25)                                     # poço no chão → M6 (o Brejo)
m.ground(10, 11, 16); m.ground(22, 23, 16)                # floreiras de 2: em cima delas a névoa não chega
mist(m, 3, 28, 18, bocas=(7, 18))
m.plat(44, 47, 15); m.plat(48, 51, 12)                    # floreiras penduradas
m.plat(51, 54, 9); m.plat(51, 54, 6)                      # sobe até a boca da chaminé; o alto continua pedindo a Garra
m.put(16, 17, 'f'); m.put(40, 17, 'f')
m.put(64, 17, 'k')
m.put(68, 17, 'p')
maps['04_estufas'] = m

# M5 Torre dos Alunos: 32 x 48 (desce). Entra-se no meio (direita, chão 0). O quarto do alto (chão -12) fica
# 6 acima da laje mais alta (linha -6): só com Pulo Duplo. Monta-cargas no poço das col. 24-27, preso em cima;
# a trava fica embaixo, no salão de baixo: depois de soltar, entrada → salão de baixo → porta do Trono sem inimigo.
# O 1º Aluno fica sozinho no andar da entrada, sem chegar ao monta-cargas; o 2º, na cripta. O dormitório só tem Folhas. Na cripta, a porta de um lado só que vem da M7.
m = M(32, -22, 37)
m.box(0, 31, -17, 29)
m.box(0, 7, -12, -12, '#'); m.put(5, -13, 'f')  # quarto do alto: Fungo. O prêmio é um reservatório de Eco
m.put(7, -11, '2'); m.put(7, -10, '2')                    # mísula sob a ponta do quarto, com os dois anéis
m.box(8, 31, 0, 0, '#')                                   # andar da entrada (chão 0); vão à esquerda (0-7)
m.box(24, 27, 0, 0, '.'); m.put(25, 0, 'y')               # o monta-cargas, preso no andar da entrada
m.plat(19, 22, -2, '='); m.plat(14, 17, -4, '='); m.plat(9, 12, -6, '=')   # lajes penduradas por correntes
m.box(23, 23, 1, 23, '#'); m.box(28, 31, 1, 23, '#')      # paredes do poço do monta-cargas
m.box(23, 23, 22, 23, '.')                                 # porta do salão: o player (56 px) sai do monta-cargas embaixo
m.box(0, 16, 8, 8, '#')                                   # 1º andar (chão 8), o dormitório; vão à direita (17-22)
m.box(-4, -2, 6, 7); m.put(-1, 6, '3'); m.put(-1, 7, '3')  # o armário das Três Batidas (o Vagante perdido dentro)
m.box(6, 22, 16, 16, '#')                                 # 2º andar (chão 16): a sala do Ivo; vão à esquerda (0-5)
m.box(0, 11, 24, 24, '#'); m.box(16, 23, 24, 24, '#'); m.box(28, 31, 24, 24, '#')  # salão de baixo (chão 24)
m.ground(0, 31, 30)                                       # a cripta (chão 30), embaixo do salão
m.ground(14, 15, 28); m.plat(12, 13, 26)                   # degrau de pedra e tábua: cripta → salão de baixo
m.box(-5, -1, 26, 29); m.box(-6, -6, 26, 29, 'N')         # a parede rachada escura (o Ninhal), no fundo da cripta
m.door_r(0); m.door_l(24); m.door_r(30)                   # entrada (da M4), porta → Trono, porta ← Lagoa (M7)
# o Veio de Âmbar saiu da cripta: agora fecha o pátio de pogo (M10)
m.put(29, 29, 'D')                                        # porta de um lado só: abre pelo lado da Lagoa
m.plat(0, 3, 5); m.plat(0, 3, 2)                          # beirais de volta: 8 → 0
m.plat(19, 22, 13); m.plat(19, 22, 10)                    # 16 → 8
m.plat(0, 3, 21); m.plat(0, 3, 18)                        # 24 → 16
m.put(4, 7, 't'); m.put(6, 7, 't'); m.put(8, 7, 't'); m.put(14, 7, 'z')
m.put(9, -1, 'u')                                         # o 1º Aluno, sozinho (anda só nas col. 8-18)
m.put(20, 29, 'u')
m.put(12, 15, 'i'); m.put(6, 29, 'l')
m.put(8, 23, 'u')                                         # Aluno no salão de baixo
m.put(30, -1, 'p')
maps['05_torre'] = m

# M6 Brejo Profundo: 72 x 14. Cai-se do poço da estufa. Travessia no ritmo da respiração: troncos deitados no lodo,
# dois chapéus de cogumelo no lodo largo (pogo, com qualquer arma) e um toco de 2 na névoa. A cova sob a névoa que nunca baixa
# (o Último Eco 1, depois do Rei). O Fragmento de Memória atrás da parede falsa do fundo.
m = M(72, -6, 19)
m.box(0, 71, 0, 13)
m.box(30, 33, -6, -1)                                     # chega do poço da M4
m.plat(30, 33, -1, '|')                                   # a boca: Sopro do Eco de volta à M4
m.ground(0, 71, 14)
m.plat(34, 37, 11); m.plat(26, 29, 8); m.plat(34, 37, 5); m.plat(26, 29, 2)   # raízes-prateleira até a boca
m.box(14, 19, 14, 15, 'W'); m.plat(16, 17, 13)            # lodo de 6, com um tronco deitado
m.box(38, 49, 14, 15, 'W'); m.plat(42, 43, 13, 'O'); m.plat(46, 47, 13, 'O')   # lodo largo (12): dois chapéus (pogo)
m.ground(26, 27, 12)                                      # toco
mist(m, 20, 29, 14, bocas=(23,))
m.box(54, 57, 14, 16); m.box(52, 59, 12, 13, ':'); m.box(54, 57, 14, 16, ':')   # a cova (fundo 17) sob a névoa
m.put(55, 16, 'h')
m.box(64, 67, 14, 19)                                     # poço → M7
m.box(-5, -2, 10, 13); m.box(-1, -1, 10, 13, 'B'); m.put(-4, 13, 'r')   # parede falsa → nicho
m.put(30, 13, 's'); m.put(61, 13, 's'); m.put(8, 13, 'f'); m.put(12, 13, 'f')
m.put(30, 9, 'b')
m.put(35, 13, 'p')
maps['06_brejo'] = m

# M7 Lagoa dos Sapos: 72 x 16. Pedras no lodo; o Cálamo na beira (folhas no chão desde a M6); a descida para o
# Canal; no oeste, a porta para a cripta da Torre (de um lado só: abre-se do lado de lá, na M5, chegando daqui).
m = M(72, -6, 21)
m.box(0, 71, 0, 15)
m.box(64, 67, -6, -1)                                     # chega do poço da M6
m.ground(0, 71, 16)
m.box(14, 51, 16, 18, 'W')                                # a lagoa de lodo
for c0 in (17, 26, 35, 44): m.box(c0, c0 + 3, 15, 18, '#')  # pedras (1 acima da margem; vãos de 5)
m.box(4, 7, 16, 21)                                       # a descida para o Canal Velho
m.door_l(16)                                              # → cripta da Torre (M5)
m.door_r(16)                                              # → M10, o pátio de pogo
m.door_r(-1)                                              # volta alta do Pátio, depois do veio
m.box(68, 71, -5, -2)
m.plat(68, 71, -1, '#')                                   # beiral de chegada, sem descer parede até o chão
m.ground(58, 59, 14)                                      # toco
mist(m, 53, 62, 16, bocas=(55,))
m.put(10, 15, 'C')
m.put(27, 14, 's'); m.put(45, 14, 's'); m.put(2, 15, 's')
m.put(36, 13, 'b')
m.put(66, 15, 'p')
maps['07_lagoa'] = m

# M8 Trono dos Esporos: 64 x 16 (arena de 52 + antessala de 12). A porta da arena tem fungo em volta, que incha e
# murcha com a respiração (o builder põe). Galerias baixas 3 acima do chão: a névoa do Rei (2) não chega nelas.
m = M(64, -6, 21)
m.box(0, 63, 0, 15)
m.ground(0, 63, 16)
m.ground(0, 4, 12)                                        # o trono (esquerda)
m.plat(8, 13, 13); m.plat(22, 29, 13); m.plat(40, 45, 13)  # galerias baixas (3 acima do chão)
m.plat(30, 35, 10)                                         # a do meio, mais alta
m.box(52, 53, 0, 11, '#')                                  # verga do portão da arena (col. 52-53)
m.door_r(16)
m.put(2, 11, 'K'); m.put(20, 15, 'd'); m.put(26, 15, 'j')
m.put(58, 15, 'p')
maps['08_trono'] = m

# M9 Canal Velho: 32 x 32 (desce). Embaixo, à esquerda, a boca do túnel da grade fica 6 acima do fundo, sob um
# beiral que impede de chegar nela por cima: só com Pulo Duplo (a Lasca de Eco). No fundo, atrás da parede falsa,
# a casa do canaleiro com a Âncora escondida; a Escuta da comporta dá a pista.
m = M(32, -6, 38)
m.box(0, 31, 1, 32)
m.box(4, 7, -6, 0)                                        # chega de cima (a descida da M7)
m.ground(0, 31, 33)
m.box(0, 7, 19, 22, '#')                                  # o beiral sobre a boca do túnel
m.put(7, 21, '2'); m.put(7, 22, '2')                      # os dois anéis na cara da laje, vistos do fundo
m.box(-5, -1, 23, 26)                                     # o túnel (chão 27)
m.box(-6, -6, 23, 26, 'G')                                # a grade (Cidade Afundada, fechada)
m.box(-5, -2, 29, 32); m.box(-1, -1, 29, 32, 'B')         # a casa do canaleiro, atrás da parede falsa
m.put(-3, 32, 'k')
for r in (30, 27, 24, 21, 18): m.plat(24, 31, r)          # subida pela direita
m.plat(14, 21, 15); m.plat(6, 13, 12); m.plat(0, 7, 9); m.plat(6, 13, 6); m.plat(0, 7, 3)
m.box(8, 31, 32, 32, 'w')
m.put(-3, 26, 'x'); m.put(-5, 26, 'c'); m.put(2, 32, 'z')  # o caderno do Ivo, no túnel (Pulo Duplo)
m.put(27, 20, 'f')                                        # Fungo na passarela, cospe no poço
m.put(3, 2, 'f')                                          # segundo Fungo na passarela do alto, junto do teto
m.put(8, 11, 't'); m.put(10, 11, 't'); m.put(12, 11, 't')
m.put(20, 32, 'p')
maps['09_canal'] = m

# M10 Pátio dos Chapéus: sala de pogo. O chão é lodo e espinho. Sobe-se quicando nos chapéus.
# No alto, o único Veio de Âmbar da área. Libélula e Fungo atrapalham a corrente.
m = M(28, -16, 24)
m.box(0, 27, -16, 20)
m.ground(0, 27, 20)
m.door_l(20)
m.door_l(3)                                               # atalho de volta à Lagoa, no alto do veio
m.put(-3, 3, 'D')
m.box(5, 24, 20, 21, 'W')
for c in range(6, 24):
    m.put(c, 19, '^')
# Cada chapéu fica um degrau acima do beiral anterior: o quique sobe, o erro cai no espinho.
m.plat(6, 7, 18, 'O'); m.plat(10, 12, 15); m.plat(8, 9, 14, 'O')
m.plat(12, 14, 12); m.plat(10, 11, 11, 'O'); m.plat(15, 17, 9)
m.plat(13, 14, 8, 'O'); m.plat(18, 20, 6); m.plat(16, 17, 5, 'O')
m.plat(2, 4, 16); m.plat(21, 24, 12); m.plat(2, 5, 8)
m.plat(17, 25, 3)
m.put(22, 2, 'a')
# segundo lance, mais duro: chapéus a 4 tiles, sem beiral de descanso. Paga o Último Eco.
m.plat(16, 17, -1, 'O'); m.plat(10, 11, -5, 'O'); m.plat(16, 17, -9, 'O')
m.plat(20, 23, -13)
m.put(21, -14, 'h')
m.put(11, 14, 'b'); m.put(22, 11, 'f'); m.put(16, 8, 'b')
m.put(2, 19, 'p')
maps['10_patio'] = m

if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    for k, v in maps.items():
        open(os.path.join(OUT, k + '.txt'), 'w').write(v.text())
        print('==', k)
        print(v.text())
