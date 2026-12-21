"""Desenha os mapas ASCII do Pântano da Podridão (tools/levels/pantano/*.txt) a partir de retângulos.
Uso: python3 tools/levels/pantano/gerar_mapas.py tools/levels/pantano
Os .txt são o que vale (o gerador build_pantano.gd vai ler eles); este script só ajuda a refazer o desenho com
as medidas certas. Depois de mudar: python3 tools/levels/pantano/conferir_alcance.py (o que se alcança, com e sem
Pulo Duplo).

Legenda (as letras comuns das Ruínas, mais as do Pântano):
  #  pedra            -  viga/beiral atravessável (sobe-se por baixo)   B  parede rachada (quebra com golpes)
  p  onde o player nasce (testar a sala sozinha)   a  Veio de Âmbar   r  Fragmento de Memória   k  Âncora   l  lápide
  W  água funda / lama podre (KillZone: 85 de dano e volta ao último chão firme; não mata)
  w  água rasa (só o desenho; anda-se por dentro)
  L  parede lisa (trava da Garra)   N  parede rachada escura (o Ninhal: fechada nesta rodada)
  G  grade do Canal (a saída para a Cidade Afundada, fechada até a Cidade existir)
  f  Fungo Cuspidor   s  Sapo Saltador   u  Aluno Enlouquecido   K  Rei dos Esporos
  i  Ivo, o Aluno   c  o caderno do Ivo   F  a fonte da academia (StillWater da Elowen)
  e  lugar de quest reservado (Caderno de Aluna da Elowen, etapa 3)   C  lugar do Cálamo (etapa 3 dele)
  h  o Pulo Duplo (aparece quando o Rei cai)   j  Fragmento da Chama I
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


maps = {}

# M1 Margem: 72 x 18. A porta da direita é a do contrato (volta para a S3, entrada porta_esq).
m = M(72, -6, 21)
m.box(0, 71, 0, 17)
m.ground(56, 71, 12)                      # o fim da estrada da academia (chão 12)
m.ground(44, 55, 14)                      # degrau (chão 14)
m.ground(0, 43, 16)                       # a margem (chão 16)
m.ground(16, 21, 14)                      # monte de raízes (o Fungo em cima)
m.box(32, 36, 16, 17, 'W')                # o primeiro poço fundo (5 tiles: pula-se)
m.box(0, 15, 15, 15, 'w'); m.box(22, 31, 15, 15, 'w'); m.box(37, 43, 15, 15, 'w')
m.door_r(12); m.door_l(16)
m.put(18, 13, 'f')
m.put(62, 11, 'l'); m.put(66, 11, 'p')
maps['01_margem'] = m

# M2 Charco Raso: 96 x 18. Ilhas de lama, três poços fundos, os primeiros Sapos.
m = M(96, -6, 21)
m.box(0, 95, 0, 17)
m.ground(0, 95, 16)
for c0, c1 in ((74, 78), (52, 55), (28, 32)):             # poços de 5, 4 e 5
    m.box(c0, c1, 16, 17, 'W')
m.ground(8, 13, 14)                                       # toco (o Fungo em cima)
m.plat(73, 79, 13)                                        # tronco caído sobre o 1º poço
m.box(14, 27, 15, 15, 'w'); m.box(36, 50, 15, 15, 'w'); m.box(60, 71, 15, 15, 'w')
m.door_r(16); m.door_l(16)
m.put(10, 13, 'f'); m.put(42, 15, 's'); m.put(64, 15, 's')
m.put(90, 15, 'p')
maps['02_charco'] = m

# M3 Academia Afundada: 96 x 20. Pátio com a fonte e a Âncora; a biblioteca à esquerda.
m = M(96, -4, 27)
m.box(0, 95, 4, 22)
m.ground(20, 79, 23)                                      # o pátio (chão 23)
m.ground(80, 95, 15)                                      # terraço da entrada (chão 15)
m.plat(76, 79, 20); m.plat(76, 79, 17)                    # beirais de volta ao terraço
m.ground(16, 19, 21)                                      # degrau (chão 21)
m.ground(0, 15, 19)                                       # piso da biblioteca (chão 19)
m.ground(47, 47, 21); m.ground(54, 54, 21)                # a borda da fonte
m.ground(48, 53, 22)                                      # o fundo da fonte (água parada)
m.plat(28, 33, 20)                                        # sacada da academia (o Fungo cospe dela)
m.door_r(15); m.door_l(19)
m.put(50, 21, 'F'); m.put(36, 22, 'k'); m.put(66, 22, 'u'); m.put(30, 19, 'f')
m.put(8, 18, 'e'); m.put(4, 18, 'l')
m.put(88, 14, 'p')
maps['03_academia'] = m

# M4 Estufas de Esporos: 72 x 14 (+ chaminé lisa de 16 e a passagem do Vale).
m = M(72, -16, 25)
m.box(0, 71, 4, 17)                                       # a estufa (chão 18)
m.ground(0, 71, 18)
m.box(56, 59, -12, 3)                                     # chaminé lisa (Garra) que sobe do teto
for r in range(-12, 4): m.put(55, r, 'L')
for r in range(-9, 4): m.put(60, r, 'L')
m.box(56, 71, -14, -11)                                   # no alto: a passagem para o Vale (chão -10)
m.door_r(18); m.door_l(18); m.door_r(-10)
m.box(30, 33, 18, 25)                                     # poço no chão → M6 (Sopro do Eco para voltar)
m.plat(46, 49, 15); m.plat(50, 53, 12)                    # floreiras penduradas
m.put(51, 11, 'f'); m.put(18, 17, 'u')
m.put(66, 17, 'p')
maps['04_estufas'] = m

# M5 Torre dos Alunos: 32 x 48 (desce). Entra-se no meio (direita, chão 0). O quarto do alto (chão -12) fica
# 6 acima da estante mais alta (linha -6): só com Pulo Duplo. Monta-cargas no poço das col. 24-27 (preso em cima;
# a trava fica embaixo, no salão de baixo).
m = M(32, -22, 37)
m.box(0, 31, -17, 29)
m.box(0, 7, -12, -12, '#'); m.put(3, -13, 'c')            # o quarto do alto, com o caderno
m.box(8, 31, 0, 0, '#')                                   # andar da entrada (chão 0); vão à esquerda (0-7)
m.box(24, 27, 0, 0, '.'); m.put(25, 0, 'y')               # o monta-cargas, preso no andar da entrada
m.plat(16, 19, -3); m.plat(10, 13, -6)                    # estantes
m.box(23, 23, 1, 23, '#'); m.box(28, 31, 1, 23, '#')      # paredes do poço do monta-cargas
m.box(0, 16, 8, 8, '#')                                   # 1º andar (chão 8); vão à direita (17-22)
m.box(6, 22, 16, 16, '#')                                 # 2º andar (chão 16): a sala do Ivo; vão à esquerda (0-5)
m.box(0, 11, 24, 24, '#'); m.box(16, 23, 24, 24, '#'); m.box(28, 31, 24, 24, '#')  # salão de baixo (chão 24)
m.ground(0, 31, 30)                                       # a cripta (chão 30), embaixo do salão
m.box(-5, -1, 26, 29); m.box(-6, -6, 26, 29, 'N')         # a parede rachada escura (o Ninhal), no fundo da cripta
m.door_r(0); m.door_l(24)                                 # entrada (da M4) e porta → Trono dos Esporos
m.plat(4, 7, 5); m.plat(4, 7, 2)                          # beirais de volta: 8 → 0
m.plat(17, 20, 13); m.plat(17, 20, 10)                    # 16 → 8
m.plat(2, 5, 21); m.plat(2, 5, 18)                        # 24 → 16
m.plat(12, 15, 27)                                        # cripta → 24
m.put(10, 7, 'u'); m.put(20, 23, 'u'); m.put(14, -1, 'f')
m.put(12, 15, 'i'); m.put(-3, 29, 'a'); m.put(6, 29, 'l')
m.put(30, -1, 'p')
maps['05_torre'] = m

# M6 Brejo Profundo: 72 x 14. Cai-se do poço da estufa; troncos sobre a lama funda; segredo atrás da parede rachada.
m = M(72, -6, 19)
m.box(0, 71, 0, 13)
m.box(30, 33, -6, -1)                                     # chega do poço da M4
m.ground(0, 71, 14)
m.box(36, 41, 14, 15, 'W'); m.box(14, 19, 14, 15, 'W')    # lama funda (6)
m.plat(37, 40, 11); m.plat(15, 18, 11)                    # troncos
m.box(60, 63, 14, 19)                                     # poço → M7
m.box(-5, -2, 10, 13); m.box(-1, -1, 10, 13, 'B'); m.put(-4, 13, 'r')   # parede rachada → nicho
m.put(26, 13, 's'); m.put(50, 13, 's'); m.put(8, 13, 'f')
m.put(30, 13, 'p')
maps['06_brejo'] = m

# M7 Lagoa dos Sapos: 72 x 16. Pedras na lagoa; o Cálamo (etapa 3) na beira da descida para o Canal.
m = M(72, -6, 21)
m.box(0, 71, 0, 15)
m.box(60, 63, -6, -1)                                     # chega do poço da M6
m.ground(0, 71, 16)
m.box(12, 51, 16, 18, 'W')                                # a lagoa (funda: a água fica no nível da margem)
for c0 in (16, 25, 34, 43): m.box(c0, c0 + 3, 15, 18, '#')  # pedras (1 acima da margem; vãos de 5)
m.box(0, 3, 16, 21)                                       # a descida para o Canal Velho
m.put(8, 15, 'C')
m.put(26, 14, 's'); m.put(44, 14, 's'); m.put(58, 15, 's')
m.put(62, 15, 'p')
maps['07_lagoa'] = m

# M8 Trono dos Esporos: 64 x 16 (arena de 52 + antessala de 12).
m = M(64, -6, 21)
m.box(0, 63, 0, 15)
m.ground(0, 63, 16)
m.ground(0, 4, 12)                                        # o trono (esquerda)
m.plat(8, 13, 13); m.plat(22, 29, 13); m.plat(40, 45, 13)  # galerias baixas (3 acima do chão)
m.plat(30, 35, 10)                                         # a do meio, mais alta
m.box(52, 53, 0, 11, '#')                                  # verga do portão da arena (col. 52-53)
m.door_r(16)
m.put(2, 11, 'K'); m.put(20, 15, 'h'); m.put(26, 15, 'j')
m.put(58, 15, 'p')
maps['08_trono'] = m

# M9 Canal Velho: 32 x 32 (desce). Embaixo, à esquerda, a boca do túnel da Cidade fica 6 acima do fundo, sob um
# beiral que impede de chegar nela por cima: só com Pulo Duplo.
m = M(32, -6, 38)
m.box(0, 31, 1, 32)
m.box(0, 3, -6, 0)                                        # chega de cima (a descida da M7)
m.ground(0, 31, 33)
m.box(0, 7, 19, 22, '#')                                  # o beiral sobre a boca do túnel
m.box(-5, -1, 23, 26)                                     # o túnel (chão 27)
m.box(-6, -6, 23, 26, 'G')                                # a grade (Cidade Afundada, fechada)
for r in (30, 27, 24, 21, 18): m.plat(24, 31, r)          # subida pela direita
m.plat(14, 21, 15); m.plat(6, 13, 12); m.plat(0, 7, 9); m.plat(6, 13, 6); m.plat(0, 7, 3)
m.box(8, 31, 32, 32, 'w')
m.put(-3, 26, 'a')
m.put(20, 32, 'p')
maps['09_canal'] = m

if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    for k, v in maps.items():
        open(os.path.join(OUT, k + '.txt'), 'w').write(v.text())
        print('==', k)
        print(v.text())
