"""Monta docs/05_ai_handoffs/prompts_arte_pantano.md (prompts de arte do Pântano da Podridão).
Uso: python3 tools/levels/pantano/gerar_prompts_arte.py
Cada prompt do arquivo é um bloco completo (guia de estilo + personagem + o que desenhar + regras de tamanho), como nos
outros arquivos de prompts: este script só evita repetir à mão o guia em ~90 blocos. Mude aqui e gere de novo.
"""
import os

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'docs', '05_ai_handoffs',
                   'prompts_arte_pantano.md')

AREA = ('Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit '
        'memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.')
MOOD = ('Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who '
        'wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, '
        'NOT a cute mushroom forest.')
PALETTE = ('Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy '
           'stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where '
           'asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous '
           'ORANGE only for attacks that cannot be parried.')

STYLE_SPRITE = '\n'.join([
    'STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. ' + AREA,
    MOOD,
    'Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, '
    'clean edges suitable for a game sprite. No photorealism, no 3D render look.',
    PALETTE,
    'Lighting: neutral, even, from upper left.',
    'Readability over detail. The silhouette must read clearly at small size in pure side view.',
])
STYLE_SCENE = '\n'.join([
    'STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. ' + AREA,
    MOOD,
    'Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark '
    'outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.',
    PALETTE,
    'Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from '
    'the side (no perspective, no top view).',
])

FRAME_TAIL = ('Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame '
              'numbers, no motion lines, no sparks or effects (the game draws its own).')

out = []


def w(s=''):
    out.append(s)


def block(text):
    w('```')
    w(text.strip('\n'))
    w('```')
    w()


# ---------------------------------------------------------------------------------------------------------------
# Personagens: (chave, título, prefixo do arquivo, descrição, regra de tamanho, tamanho da célula)
CHARS = {}


def char(key, title, prefix, desc, size_rule, cell=512):
    CHARS[key] = dict(title=title, prefix=prefix, desc=desc, size=size_rule, cell=cell)


char('fungo', 'Fungo Cuspidor', 'pantano_fungo',
     'THE CHARACTER (keep identical in every image): a "Spitting Fungus", what is left of a student who took so much '
     'out of himself that only the root remained. A small hunched body of grey-brown bark-like flesh, ROOTED into the '
     'ground (no legs: thick roots spread from its base), arms fused to its sides. Over it, a WIDE flat MUSHROOM CAP, '
     'peat-brown on top with pale yellow-green spotted gills underneath, shaped like the hood of a student\'s cape. '
     'Under the cap, in the shadow, a small round MOUTH-hole and two pale dots for eyes. Tired and sad, never angry.',
     'The fungus is about 220 px tall and 260 px wide (the cap is the widest part). Its root base sits on the SAME '
     'ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered.')
char('sapo', 'Sapo Saltador', 'pantano_sapo',
     'THE CHARACTER (keep identical in every image): a "Leaping Toad", a bog animal the size of a big dog, fat from '
     'eating spores. Squat heavy body of olive and peat-brown warty skin, pale off-white belly, strong folded hind '
     'legs, small cold eyes on top of the head. A cluster of pale yellow-green SPORE BUBBLES grows on its back. Under '
     'its jaw, a big THROAT SAC that is dull grey at rest. Not a student: just an animal, heavy and patient.',
     'The toad is about 200 px tall and 320 px wide when sitting. Its feet stay on the SAME ground line in every '
     'frame, 40 px above the bottom edge, and the body stays horizontally centered.')
char('aluno', 'Aluno Enlouquecido', 'pantano_aluno',
     'THE CHARACTER (keep identical in every image): a "Maddened Student", a young Oracle still in the middle of a '
     'lesson. Thin, slightly stooped, in a long torn student robe of aged off-white with a dark collar, hood down, '
     'short messy hair, a gaunt young face with empty eyes. Pale yellow-green fungus grows out of his back and his '
     'left shoulder like a shelf. In his LEFT hand an OPEN BOOK held close to the face; in his RIGHT hand a long thin '
     'iron SCRIBE\'S STYLUS, like a short rapier. He murmurs while he reads.',
     'The student is about 380 px tall standing. His feet stay on the SAME ground line in every frame, 40 px above '
     'the bottom edge, and the body stays horizontally centered.')
char('folhas', 'Folhas Soltas', 'pantano_folhas',
     'THE CHARACTER (keep identical in every image): a "Loose Leaf", a page the students tore out of themselves. A '
     'single big sheet of old aged off-white paper, damp at the edges, covered in faded handwriting lines (illegible, '
     'no real letters), slightly curled like a wing, with a faint TEAL tint along its torn edge. It has no face: only '
     'the shape of the page.',
     'The page is about 150 px wide and 110 px tall. When it lies on the floor it touches a ground line 40 px above '
     'the bottom edge; when it flies it stays centered in its frame.')
char('primeira', 'A Primeira da Turma (elite)', 'pantano_primeira',
     'THE CHARACTER (keep identical in every image): "The Top of the Class", the best student of the drowned academy. '
     'She erased every mistake she ever made, and so she never makes the same mistake twice. A young Oracle woman, '
     'tall and very straight, in a CLEAN student robe of aged off-white with a dark collar (the only robe in the '
     'marsh without fungus), hair pulled back tight, a calm face with no expression. A thick CLOSED BOOK is strapped '
     'to her LEFT forearm like a small shield, with a few white chalk tally marks on its cover. In her RIGHT hand a '
     'long iron RULER, used like a sword. Her posture is that of someone who always answers correctly. She must look '
     'like a specific person, not a generic enemy.',
     'She is about 430 px tall standing. Her feet stay on the SAME ground line in every frame, 40 px above the '
     'bottom edge, and the body stays horizontally centered.')
char('rei', 'Rei dos Esporos (chefe)', 'pantano_rei',
     'THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the '
     'first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten '
     'remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, '
     'JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in '
     'points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. '
     'In his right hand, the Rector\'s long STAFF of office, overgrown with fungus (his scepter). When seated, thick '
     'ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and '
     'shrink slowly.',
     'Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on '
     'the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered.',
     cell=768)


def strip(key, num, title, fname, frames, play, attach, lines):
    c = CHARS[key]
    n = len(lines)
    cell = c['cell']
    w('### %s %s: `%s_%s.png`' % (num, title, c['prefix'], fname))
    w()
    w('%d quadros, no jogo: **%s**. Anexe %s.' % (n, play, attach))
    w()
    body = [STYLE_SPRITE, '', c['desc'], '',
            'Using the attached reference image (same character, same scale, same ground line), create a horizontal '
            'sprite strip of %d frames, pure side view facing RIGHT:' % n]
    body += ['Frame %d: %s' % (i + 1, l) for i, l in enumerate(lines)]
    body.append('FRAME RULES: exactly %d frames, each %dx%d (strip total %dx%d), left to right with no gaps and no '
                'borders. %s %s' % (n, cell, cell, n * cell, cell, c['size'], FRAME_TAIL))
    block('\n'.join(body))


def reference(key, num, extra=''):
    c = CHARS[key]
    w('### %s Referência: `%s_referencia.png`' % (num, c['prefix']))
    w()
    w('Gere esta primeiro. Nada para anexar.' + (' ' + extra if extra else ''))
    w()
    cell = c['cell']
    block('\n'.join([STYLE_SPRITE, '', c['desc'], '',
                     'Create a reference sheet: the SAME character three times, same scale, on the same ground line: '
                     '1) pure side view facing RIGHT, standing still; 2) the same pose as a flat dark silhouette; '
                     '3) three-quarter view facing right. Canvas %dx%d, each view in its own %dx%d cell, left to right. '
                     '%s Flat solid magenta (#FF00FF) background. No ground shadow, no text, no labels, no borders.'
                     % (3 * cell, cell, cell, cell, c['size'])]))


A1 = lambda key: '`%s_referencia.png`' % CHARS[key]['prefix']
A2 = lambda key: '`%s_referencia.png` + uma tira já aprovada deste personagem (se já houver)' % CHARS[key]['prefix']

# ---------------------------------------------------------------------------------------------------------------
w('# Prompts de arte: Pântano da Podridão (cenário, peças, inimigos, chefe, ícones e o Pulo Duplo)')
w()
w('> Gerado por `tools/levels/pantano/gerar_prompts_arte.py` (mude lá e gere de novo). Layout e mapas:')
w('> `docs/01_game_design/layout_pantano.md`; inimigos: `docs/01_game_design/inimigos_pantano.md`.')
w()
w('**Status (24/12):** os prompts estão **separados por grupo** na pasta `prompts_arte_pantano/` (tabela "Os arquivos",')
w('abaixo), cada arquivo **só com o que falta gerar**. Este aqui é o índice: regras, ordem, o que já chegou e o que fazer')
w('quando a IA errar. O que chegou fica em `assets/source/pantano/` (registro em `LEIAME.md` dessa pasta). Pode mandar')
w('aos poucos: cada imagem substitui uma peça provisória do jogo.')
w()
w('**Um prompt = uma imagem.** Cada bloco já está **completo** (guia de estilo + descrição + o que desenhar + regras de')
w('tamanho): copie o bloco inteiro e cole. Os prompts estão em **inglês** (o gerador segue melhor); as explicações, em')
w('português. **Antes de cada bloco está escrito o que anexar.** Salve tudo em `assets/source/pantano/` com o nome')
w('indicado e me avise: eu recorto o magenta, monto as folhas e ligo no jogo.')
w()
w('**Se o gerador errar** o tamanho, o número de quadros ou a forma, gere de novo do zero numa conversa nova (pedir')
w('"conserta" na mesma conversa costuma mudar o desenho). Frases prontas no fim do arquivo.')
w()
w('**A paleta do Pântano** (diretrizes 1.22: cada área tem a sua, e as vizinhas não repetem a cor dominante): verde-musgo')
w('apagado e marrom de turfa dominam; a pedra cinza-fria da academia; o branco-velho do papel e das túnicas. O')
w('**amarelo-esverdeado dos esporos** aparece pouco e sempre doente. **Teal** = eco e golpe aparável; **laranja** = golpe')
w('não aparável e perigo (o lodo tem a borda laranja). O Santuário é dourado, a Vila é marrom, as Cavernas são teal: o')
w('Pântano é o único verde.')
w()
w('**Personagens marcantes** (pedido do dev): a Primeira da Turma e o Rei precisam parecer **alguém**, com o cuidado da')
w('Liriel e da Elowen. Se a referência sair genérica, gere de novo antes de fazer as tiras.')
w()
w('## Ordem recomendada (o que falta)')
w('1. **Aviso e golpe de cada inimigo**, que já tem a referência: Aluno (A2–A4), Sapo (S2–S7), Folhas (L2–L5),')
w('   a Primeira da Turma (P-2–P-8) e o Rei (R2–R9). O Fungo já tem parado, aviso e cuspe: faltam F5–F8.')
w('2. **Fundo de fora** (C0–C5, com o livro de pedra) e os **fundos de dentro** (CI1–CI4).')
w('3. O resto das tiras, peças do cenário (P1–P9), ícones (I1–I4), efeitos (E1–E2), o Pulo Duplo (D1–D3) e a coroa (R23).')
w()
w('**Fica para depois, com proposta própria ao dev:** o Ivo (aparência junto das falas), a visão do Pântano e a cena do Rei.')
w()

# Lista
w('## Lista')
w()
w('| # | Asset | Onde entra |')
w('|---|---|---|')
for row in [
    ('T1–T3', 'Materiais: o chão natural do brejo (turfa, raízes, musgo)', 'terreno de todas as salas (skin `"pantano"`)'),
    ('T4', 'Peças especiais: lodo podre, chapéu de cogumelo, boca da névoa, os dois anéis, parede escura, grade', 'M2, M4, M5, M6, M7, M9'),
    ('C0–C5', 'Fundo de fora (6 camadas), com o **livro de pedra** gigante', 'M1, M2, M3, M6, M7'),
    ('CI1–CI4', 'Fundos de dentro: estufa, torre, auditório, canal', 'M4, M5, M8, M9'),
    ('P1–P9', 'Peças: fonte, estufa inteira, portão da arena, trono, monta-cargas, armário, casa do canaleiro, decoração, tocos', 'várias'),
    ('I1–I4', 'Ícones: Pulo Duplo, Fragmento da Chama I, Caderno do Ivo, Lição Decorada', 'tela de habilidade, inventário'),
    ('E1–E2', 'Efeitos: projéteis e a raiz do Rei', 'inimigos e chefe'),
    ('F1–F9', 'Fungo Cuspidor', 'M1, M2, M4, M6'),
    ('S1–S12', 'Sapo Saltador', 'M2, M6, M7'),
    ('A1–A10', 'Aluno Enlouquecido', 'M5'),
    ('L1–L6', 'Folhas Soltas', 'M5, M9'),
    ('P-1–P-14', 'A Primeira da Turma (elite)', 'M3'),
    ('R1–R23', 'Rei dos Esporos (chefe), com a coroa solta', 'M8'),
    ('D1–D3', 'Pulo Duplo do Vagante (espada, machado, Lâminas)', 'player'),
]:
    w('| %s | %s | %s |' % row)
w()
w('---')
w()

# ---------------------------------------------------------------------------------------------------------------
w('## Materiais (T1–T4)')
w()
w('Mesmo processo da Vila e do Santuário: a IA recebe o **molde** e pinta as peças já encaixando. Mesmos moldes; só muda')
w('o material. **Não anexe os arquivos `_guia`.**')
w()
w('**O chão do Pântano é NATURAL** (dev, 24/12): turfa, raízes, musgo e lodo, sem blocos, lajes nem tijolos. A 1ª T1 saiu')
w('com a alvenaria das Ruínas e repetia o chão das outras áreas. A academia afundada aparece nas **peças** e nos **fundos**')
w('(arcos, estantes, a fonte, o trono), nunca no chão que se pisa. No máximo uma pedra solta, redonda e meio enterrada.')
w()
MATERIAL = '''The ground is NATURAL bog earth, NOT masonry: absolutely no bricks, no cut blocks, no flagstones, no tiles, no carved stone, no grid pattern of any kind.
Floor, wall and ceiling must look clearly DIFFERENT:
- FLOOR (the top surface of every shape, where a character walks): a thick cap of dark wet PEAT EARTH, packed and slightly lumpy, covered by a mat of flat olive moss and short wet grass, with a few small pale mushrooms and fallen dead leaves. Peat brown and moss olive. The top line is straight and level overall (small soft bumps of a few pixels are fine), exactly at the top of the grey shape.
- WALLS (the left and right sides of every shape): a cut bank of layered peat and dark mud, with thick tangled ROOTS running through it, wet streaks, moss hanging over the top edge, a few shelf fungi, and here and there ONE half-buried round grey boulder (natural, never cut).
- CEILINGS (the underside of every shape): overhanging dark earth held together by a mass of dangling roots and strands of pale fungus, dripping, staying INSIDE the grey area.
- OUTER CORNERS: rounded, the moss mat folding over the edge, roots poking out.
- INNER CORNERS (floor meeting a wall that goes up): a soft slope of mud, dead leaves and small mushrooms along the bottom of the wall.
- DEEP INSIDE the big shapes: the earth gets darker the farther it is from the air, down to a dark green-black in the middle, with faint root shapes. Only the faces next to the air are light.
- Same texture scale, same light and same style everywhere in the image.'''

w('### T1 Todas as junções (a principal): `pantano_terreno_01.png`')
w()
w('Anexe, nesta ordem: 1) `assets/source/moldes/molde_terreno_01.png` 2) `assets/source/cavernas/cavernas_terreno_01.jpg`')
w('(só como exemplo de material **natural** pintado num molde; o molde dela é outro e as cores e cristais não entram).')
w()
block(STYLE_SCENE + '''

I am attaching 2 images:
- IMAGE 1 is a LAYOUT MASK for a side-view game terrain. Grey = solid ground. Magenta = empty air.
- IMAGE 2 is only an EXAMPLE of a natural ground material painted on another mask for another level: see how a natural material wraps every shape, with a thick cap on the tops and the faces fitting around the corners. Do NOT copy its shapes, its colors or its crystals.

Task: paint IMAGE 1, filling every grey area with the natural ground of the marsh described below.
Every grey shape must stay exactly where it is, with exactly the same size and outline. Do not add, remove, move or resize anything. The magenta stays perfectly flat #FF00FF, with no shadow, glow or texture on it.

''' + MATERIAL + '''

Output: same size and proportions as IMAGE 1 (3:2). No text, no grid lines, no numbers, no border, no characters.''')

w('### T2 Variações: `pantano_terreno_02.png`')
w()
w('Anexe: 1) `assets/source/moldes/molde_terreno_02.png` 2) a sua T1 aprovada (`pantano_terreno_01.png`).')
w()
block(STYLE_SCENE + '''

I am attaching 2 images:
- IMAGE 1 is a LAYOUT MASK (grey = solid ground, magenta = air): a wide horizontal slab at the top and a U shape at the bottom.
- IMAGE 2 is the approved terrain painting of this level. Use EXACTLY its material: same moss-covered peat earth on the floor, same root-filled banks of layered peat on the walls, same dangling roots under the ceilings, same texture scale and colors. Natural ground only: no bricks, no blocks, no flagstones.

Task: paint IMAGE 1, filling every grey area with that same material. Every grey shape stays exactly where it is, with the same size and outline. The magenta stays perfectly flat #FF00FF.
The long straight edges are the important part here. Along their length, make them VARIED, but always at the same height and thickness, so any piece fits next to any other:
- floors: a shallow puddle of dark water sunk into the moss, a patch of reeds cut short, a cluster of tiny pale mushrooms, a half-buried rotten branch;
- walls: a thick knot of roots, a big shelf fungus, a half-buried round boulder, a seam of wet clay with a trickle of water;
- ceilings: a dripping root, a hanging strand of pale fungus.
Deep inside the big shapes the earth fades to dark green-black.

Output: same size and proportions as IMAGE 1 (3:2). No text, no grid lines, no border, no characters.''')

w('### T3 Beirais, tábuas e floreiras: `pantano_plataformas_01.png`')
w()
w('Anexe: 1) `assets/source/moldes/molde_plataformas_01.png` 2) a sua T1 aprovada. Confira que nenhum suporte foi')
w('pintado por cima da parede. Cada viga do mapa vira uma destas peças (o gerador escolhe pela sala).')
w()
block(STYLE_SCENE + '''

I am attaching 2 images:
- IMAGE 1 is a LAYOUT MASK (grey = solid, magenta = air).
- IMAGE 2 is the approved terrain painting of this level: use exactly its material, colors and block size.

Task: paint IMAGE 1, seen exactly from the side, keeping every grey shape exactly where it is and exactly the same size:
- The two tall grey columns at the left and right edges: plain academy walls like IMAGE 2. Keep them exactly as wide as the mask.
- The two ledges sticking out of the walls (each one is a thin slab with a slanted part underneath): an old wooden BOOKSHELF board, dark and swollen with damp, with a few rotten books still on it, whose slanted underside is a carved wooden bracket. Paint the bracket ONLY inside the slanted grey part; never paint over the wall.
- The slab at the top center, with the two thin dark vertical bars above it: a long iron-and-wood PLANTER box from a greenhouse, overgrown with fungus, hanging from two rusted chains (the two bars).
- The slab at the bottom center: a FALLEN TREE TRUNK lying flat, half sunk in dark mud, bark covered in moss and small mushrooms.
Every walkable top is perfectly straight and level, exactly at the top of its grey shape. The magenta stays perfectly flat #FF00FF.

Output: same size and proportions as IMAGE 1 (3:2). No text, no grid lines, no border, no characters.''')

w('### T4 Peças especiais: `pantano_especiais_01.png`')
w()
w('Anexe a sua T1 aprovada. Seis peças que o jogador precisa **reconhecer de longe**: cada uma é uma regra da área.')
w()
block(STYLE_SCENE + '''

The attached image is the approved terrain of this level: match its material and brushwork.
Paint a sheet of 6 special pieces, each in its own 512x512 cell, two rows of three (total 1536x1024), pure side view, flat solid magenta (#FF00FF) between and around them:
1) ROTTING MUD (top left): a horizontal strip of deep, thick bog mud seen from the side, 512 wide and 160 tall, placed at the BOTTOM of its cell: dark green-black sludge with sickly yellow-green bubbles and a thin glowing ORANGE rim along its top surface (the sign of danger). Its left and right edges must match so it can repeat horizontally. Its top surface is perfectly flat.
2) MUSHROOM CAP (top middle): a single big flat MUSHROOM CAP about 256 px wide, pale off-white with a thin TEAL edge, on a short thick stalk that goes down out of the bottom of the cell (as if growing out of the mud below). Springy and slightly glossy: it invites a bounce. The top of the cap is 200 px above the bottom edge.
3) MIST VENT (top right): a hole in a muddy stone floor, about 200 px wide, ringed by pale fungus lips, a faint yellow-green stain around it; the floor surface is flat and sits 120 px above the bottom edge. No mist drawn (the game draws the mist).
4) THE TWO RINGS (bottom left): a 256x512 slab of grey academy stone, and on it TWO rings of small PALE GLOWING MUSHROOMS growing in perfect circles, one ABOVE the other, about 90 px wide each. The sign of the double jump: clear and calm, never orange.
5) DARK CRACKED WALL (bottom middle): a 128x512 vertical strip of academy wall, but BLACK, deeply cracked, with a thin dark mist seeping out of the cracks. Its top and bottom edges must match so it can be stacked.
6) CANAL GRATE (bottom right): a 128x512 vertical iron GRATE with thick bars, covered in slime and green rust, with a cold blue-white light behind it (a sunken city far away). Its top and bottom edges must match.
No text, no characters.''')

w('### T5 Boca da névoa, no chão natural: `pantano_boca_nevoa.png`')
w()
w('Substitui só a peça 3 da T4 (a boca saiu num piso de tijolos). Anexe a sua T1 **nova** aprovada.')
w()
block(STYLE_SCENE + '''

The attached image is the approved terrain of this level (natural peat ground): match its material and brushwork.
Paint ONE piece, 512x512, pure side view: a MIST VENT in the marsh ground. A strip of the same moss-covered peat floor, 512 wide, its flat top surface 120 px above the bottom edge and its left and right edges matching so it continues the floor. In the middle, a hole about 200 px wide sunk into the earth, ringed by pale swollen fungus lips and roots, a faint sickly yellow-green stain on the moss around it. No mist drawn (the game draws the mist). No bricks, no stones. Flat solid magenta (#FF00FF) above the floor. No text, no characters.''')

# ---------------------------------------------------------------------------------------------------------------
w('---')
w()
w('## Fundo de fora: 6 camadas (M1, M2, M3, M6, M7)')
w()
w('O brejo é baixo e fechado de névoa: pouca luz do céu, muita umidade. **O gigante da área é um livro de pedra aberto**,')
w('do tamanho de um monte, afundado até a metade, com cogumelos entre as páginas (diretrizes 1.22). Ele aparece **ao longe**')
w('(C1) e mais **perto** (C2), para o jogador reconhecer o Pântano só de olhar.')
w()
w('| Camada | Anda com a câmera | O que tem |')
w('|---|---|---|')
w('| C0 Céu | não anda | céu baixo, cinza-esverdeado, névoa |')
w('| C1 Muito longe | 5% | a silhueta pálida do **livro de pedra** e a torre da academia, na névoa |')
w('| C2 Longe | 15% | o **livro de pedra** maior, com cogumelos entre as páginas; a academia afundada |')
w('| C3 Meio | 30% | árvores mortas, arcos da academia afundados, juncos |')
w('| C4 Perto | 60% | raízes e troncos escuros, cogumelos grandes |')
w('| C5 Frente | 125% | 3 silhuetas quase pretas (juncos, raiz, chapéu de cogumelo) |')
w()
w('**Passo a passo:** gere na ordem **C1 → C2 → C3 → C4 → C0 → C5**, na **mesma conversa**. Anexe na C1')
w('`assets/source/santuario/fundo_c1_muito_longe.jpg` (o mesmo mundo, visto dali). **C0 sem magenta**; **C1 a C5 em')
w('magenta**. Tamanho **1920 × 1080**. Quanto mais longe, mais clara e menos contrastada; nada em C3 e C4 pode parecer')
w('chão que dá para pisar. **Todas repetem na horizontal** (as bordas da esquerda e da direita se continuam).')
w()
LAYERS = [
    ('C1', 'Muito longe', 'pantano_fundo_c1_muito_longe.png',
     'Paint the FARTHEST PARALLAX LAYER for a side-scrolling game: across a flat misty marsh, the pale silhouette of '
     'a GIGANTIC OPEN STONE BOOK, as big as a hill, sunk halfway into the bog at a tilt, its two stone pages rising '
     'like cliffs; beside it, far away, the thin silhouette of an academy tower leaning to one side. Very pale grey-'
     'green, almost the color of the sky, very low contrast, soft edges.\nComposition: everything in the lower 45% of '
     'the image. The bottom 10% is a continuous pale band touching both side edges.'),
    ('C2', 'Longe: o livro de pedra', 'pantano_fundo_c2_livro.png',
     'Paint a FAR PARALLAX LAYER: the GIGANTIC OPEN STONE BOOK seen closer: two huge stone pages rising out of the '
     'bog like a broken hill, carved lines of text worn smooth (illegible, no real letters), clusters of pale '
     'mushrooms and moss growing between the pages, a few dead trees at its foot. Pale grey-green, low contrast, '
     'misty. Only ONE book in the image, off-center.\nComposition: everything in the lower 60% of the image. The '
     'bottom 10% is a continuous pale band touching both side edges.'),
    ('C3', 'Meio', 'pantano_fundo_c3_meio.png',
     'Paint a MIDDLE PARALLAX LAYER: sunken arches and broken columns of a stone academy half under the bog, dead '
     'trees with hanging moss, tall reeds. Muted olive and grey, medium contrast, slightly misty. No flat horizontal '
     'surfaces that look like platforms.\nComposition: everything in the lower 70% of the image, the bottom edge '
     'fully covered.'),
    ('C4', 'Perto', 'pantano_fundo_c4_perto.png',
     'Paint a NEAR PARALLAX LAYER: dark twisted roots, leaning dead trunks and a few big shelf mushrooms, dark '
     'peat-brown and olive, almost no detail in the shadows. No flat horizontal surfaces that look like platforms.\n'
     'Composition: everything in the lower 60% of the image, the bottom edge fully covered.'),
]
for code, name, fname, desc in LAYERS:
    w('### %s %s: `%s`' % (code, name, fname))
    w()
    w('Anexe: %s.' % ('`assets/source/santuario/fundo_c1_muito_longe.jpg`' if code == 'C1' else 'as camadas já aprovadas'))
    w()
    block(STYLE_SCENE + '\n\n' + desc + '\nSEAMLESS HORIZONTAL TILE: the left and right edges must continue each other '
          'exactly.\nNo characters. 1920x1080. Flat solid magenta (#FF00FF) everywhere else. No text, no border.')
w('### C0 Céu: `pantano_fundo_c0_ceu.png`')
w()
w('Anexe as camadas já aprovadas.')
w()
block(STYLE_SCENE + '''

Paint the SKY LAYER (the very back): a low, heavy sky over a marsh, grey-green clouds and thick mist, a faint pale light behind the clouds near the top. No ground, no objects. Soft gradient, lighter near the bottom where the mist is. SEAMLESS HORIZONTAL TILE. 1920x1080, filling the whole image (no magenta). No text, no border.''')
w('### C5 Frente: `pantano_fundo_c5_frente.png`')
w()
w('Anexe as camadas já aprovadas.')
w()
block(STYLE_SCENE + '''

Paint the FOREGROUND LAYER that passes in front of the player: three separate almost-black silhouettes spaced across the image, touching the bottom edge: a clump of tall reeds, a curved hanging root, and one big mushroom cap on a thin stalk. Very dark, soft edges, no detail. SEAMLESS HORIZONTAL TILE. 1920x1080. Flat solid magenta (#FF00FF) everywhere else. No text, no border.''')

w('## Fundos de dentro (M4, M5, M8, M9)')
w()
w('Uma camada só para cada lugar fechado (a parede do fundo, que anda 15% com a câmera); o resto vem da névoa e da')
w('decoração. Anexe a T1 aprovada em todas. 1920 × 1080, **repetem na horizontal e na vertical** (a Torre e o Canal são')
w('altos). Escuras e com pouco contraste: o fundo não compete com o chão.')
w()
INSIDE = [
    ('CI1', 'Estufas (M4)', 'pantano_fundo_ci1_estufa.png',
     'the inside wall of a long ruined GREENHOUSE of iron and glass: tall arched iron frames, most glass panes '
     'broken or fogged, rows of fungus beds on stepped shelves, pale spores floating; dim green-grey light through '
     'the dirty glass.'),
    ('CI2', 'Torre dos Alunos (M5)', 'pantano_fundo_ci2_torre.png',
     'the inside back wall of a narrow students\' dormitory tower: dark wooden panels, rows of small empty beds '
     'seen far away on wooden floors, blackboards covered in faded chalk lines (illegible), damp stains and fungus '
     'creeping down from above.'),
    ('CI3', 'Auditório do Trono (M8)', 'pantano_fundo_ci3_auditorio.png',
     'the back wall of a ruined academic AUDITORIUM: tiers of empty stone benches rising in the dark, tall '
     'lecture windows blocked by fungus, huge pale mushroom growths spreading over everything like a living '
     'ceiling, a faint yellow-green glow of spores in the air.'),
    ('CI4', 'Canal Velho (M9)', 'pantano_fundo_ci4_canal.png',
     'the back wall of an old stone CANAL deep below the marsh: wet cut-stone walls, iron rungs, old lock gates '
     'with rusted wheels, water stains in horizontal bands, a cold blue-grey light from far below.'),
]
for code, name, fname, desc in INSIDE:
    w('### %s %s: `%s`' % (code, name, fname))
    w()
    w('Anexe a sua T1 aprovada.')
    w()
    block(STYLE_SCENE + '\n\nPaint a BACK WALL PARALLAX LAYER for a side-scrolling game, seen exactly from the side: '
          + desc + ' Dark, low contrast, no flat horizontal surfaces that look like platforms.\nSEAMLESS TILE: the '
          'left and right edges continue each other, and so do the top and bottom edges.\n1920x1080, filling the '
          'whole image (no magenta). No characters, no text, no border.')

# ---------------------------------------------------------------------------------------------------------------
w('---')
w()
w('## Peças do cenário (P1–P9)')
w()
w('Cada peça em magenta liso, vista lateral pura, apoiada numa linha de chão **40 px acima da borda de baixo** (o que')
w('pende do teto encosta na borda de cima). Anexe a T1 aprovada em todas (a mesma pedra).')
w()
PIECES = [
    ('P1', 'A fonte da academia (M3)', 'pantano_fonte.png', '2 células: a fonte como está e a fonte depois que a Elowen pegou a água (igual, com um círculo de ondas)',
     'Two cells of 768x512 side by side (total 1536x512). In both: the old FOUNTAIN of the academy courtyard seen from the side: a low round basin of grey stone with a carved rim, a small column in the middle with a worn stone bowl on top, and inside the basin perfectly STILL, DARK, CLEAR water, the only clean water in the marsh: no fungus, no moss on it, a faint silver reflection. Cell 2 is identical except for a few gentle concentric ripples on the water surface. The basin floor rests on the ground line.'),
    ('P2', 'A estufa inteira, com a Âncora (M4)', 'pantano_estufa_inteira.png', '1 imagem: a moldura que fica em volta da Âncora',
     'One image of 1024x768: the only INTACT GREENHOUSE bay left: a tall arched iron frame with all its glass panes whole and clean, a little fogged, a soft warm grey light inside, a few healthy green plants in clay pots (the only healthy plants in the marsh). The middle of the bay is EMPTY (the game places the rest anchor there). Its base rests on the ground line.'),
    ('P3', 'O portão da arena com fungo (M8)', 'pantano_portao_arena.png', '2 quadros: o fungo murcho e o fungo inchado (a respiração)',
     'Two cells of 512x768 side by side (total 1024x768): the stone GATE of the auditorium, a tall arched doorway of academy stone, its frame overgrown with thick pale fungus and a heavy mushroom growth over the lintel. Cell 1: the fungus deflated, flat and tight against the stone. Cell 2: the SAME gate, the fungus SWOLLEN, puffed out, with pale yellow-green spores at its gills, as if inhaling. The opening of the doorway is magenta (empty). The base rests on the ground line.'),
    ('P4', 'O trono do Reitor (M8)', 'pantano_trono.png', '2 células: inteiro (com raízes) e rachado (depois da fase 1)',
     'Two cells of 768x768 side by side (total 1536x768): the RECTOR\'S THRONE of the auditorium, a tall high-backed chair of carved academy stone with a worn gold seal on top. Cell 1: thick roots and fungus grown all over it, as if something sat there for a hundred years (the seat itself is empty). Cell 2: the same throne CRACKED down the middle, the roots torn and hanging loose. The base rests on a ground line 60 px above the bottom edge.'),
    ('P5', 'O monta-cargas e a trava (M5)', 'pantano_monta_cargas.png', '3 células: a plataforma, a trava presa, a trava solta',
     'Three cells of 512x512 side by side (total 1536x512): 1) a small wooden DUMBWAITER platform of the tower, 4 tiles wide (about 480 px), heavy planks with an iron frame and two iron rings on top for the chains, seen from the side, centered; 2) the LOCK LEVER on a stone wall plate, rusty, jammed in the up position, with a broken chain; 3) the same lever pulled DOWN, free. The lever plates rest on the ground line.'),
    ('P6', 'O armário das Três Batidas (M5)', 'pantano_armario.png', '2 células: fechado e aberto (vazio por dentro)',
     'Two cells of 384x512 side by side (total 768x512): a tall narrow wooden WARDROBE built into a dormitory wall, dark swollen wood, a small carved knot as a handle. Cell 1: closed, with three small worn marks near the handle, as if knocked on from inside for years. Cell 2: the door open, the inside dark and empty, a folded blanket on the floor. The base rests on the ground line.'),
    ('P7', 'A casa do canaleiro (M9)', 'pantano_casa_canaleiro.png', '1 imagem: o fundo do nicho onde fica a Âncora escondida',
     'One image of 768x512: the inside of a tiny room carved into the canal wall where an old canal keeper lived: a narrow cot, a cold iron lantern on a hook, a coil of rope, a small shelf with a cup, a lock-gate wheel leaning on the wall. Quiet, still, a little warm in the gloom. The space in the middle is EMPTY (the game places the rest anchor there). The floor rests on the ground line.'),
    ('P8', 'Decoração (8 peças)', 'pantano_deco.png', '8 peças',
     'Eight separate props, each in its own 512x512 cell, two rows of four (total 2048x1024), standing on the ground line of their cell (hanging items touch the top edge): 1) a tall academy BOOKSHELF, swollen with damp, books fallen out; 2) a student WRITING DESK with an inkwell and a pile of wet pages; 3) a BLACKBOARD on legs covered in faded chalk lines (illegible); 4) a narrow dormitory BED, the blanket perfectly made; 5) a pile of drowned BOOKS with mushrooms growing out of them; 6) a cluster of tall pale MUSHROOMS; 7) REEDS and roots in shallow water; 8) a carved academy PLAQUE on a post, letters worn away (illegible).'),
    ('P9', 'Tocos e floreiras de esperar', 'pantano_tocos.png', '2 peças (o jogo põe em cima dos blocos de 2 tiles onde se espera a névoa passar)',
     'Two props, each in its own 512x512 cell (total 1024x512): 1) a broad cut TREE STUMP about 256 px wide and 256 px tall, its top flat and level, roots spreading into the mud, moss on the sides; 2) a heavy stone PLANTER box of the greenhouse, about 256 px wide and 256 px tall, its top flat and level, overgrown with fungus on the sides. Both stand on the ground line; their flat tops are where a character stands, so keep them perfectly level.'),
]
for code, name, fname, what, desc in PIECES:
    w('### %s %s: `%s`' % (code, name, fname))
    w()
    w('%s. Anexe a sua T1 aprovada.' % what[0].upper() + what[1:] if what else 'Anexe a sua T1 aprovada.')
    w()
    block(STYLE_SCENE + '\n\nThe attached image is the approved terrain of this level: match its stone, colors and '
          'brushwork.\n' + desc + '\nPure side view. Flat solid magenta (#FF00FF) background. No characters, no text, '
          'no border.')

# ---------------------------------------------------------------------------------------------------------------
w('## Ícones (I1–I4)')
w()
w('Fundo **preto** liso (como os outros ícones). 512 × 512. Legíveis em tamanho pequeno.')
w()
ICONS = [
    ('I1', 'Pulo Duplo (medalhão da habilidade)', 'pulo_duplo_medalhao.png', 'Anexe `assets/source/cavernas/garra_medalhao.jpg` (o mesmo formato de medalhão).',
     'Round medallion icon for an ability, 512x512: "THE SECOND ATTEMPT" (double jump): two small rings of pale glowing mushrooms, one above the other, over a rising arc of spectral TEAL light, carved into a polished dark stone disc with a thin worn-gold rim. Readable at small size. Flat solid BLACK background. No text.'),
    ('I2', 'Fragmento da Chama I', 'fragmento_chama_1.png', 'Anexe `assets/source/cavernas/fragmento_chama_2.jpg` (o II, para o mesmo desenho).',
     'Key item icon, 512x512: "FRAGMENT OF THE WHITE FLAME I", a jagged shard of pale stone with a small WHITE-GOLD flame burning inside it, as if trapped, with a thin film of dried moss on one edge (it was found in a marsh). Soft glow, readable at small size. Flat solid BLACK background. No text.'),
    ('I3', 'Caderno do Ivo', 'caderno_do_ivo.png', 'Nada para anexar.',
     'Key item icon, 512x512: an old student NOTEBOOK, small, its cover of worn dark leather swollen with damp, tied with a faded ribbon, a few loose pages sticking out with tidy handwriting lines (illegible), one corner chewed by mold. Readable at small size. Flat solid BLACK background. No text.'),
    ('I4', 'Lição Decorada (Memória)', 'licao_decorada.png', 'Anexe um ícone de Memória que já existe (para o mesmo formato).',
     'Memory charm icon, 512x512: a small CLOSED BOOK with three white chalk tally marks on its cover, bound with a thin iron ruler across it like a clasp, inside a round frame of worn gold. Calm, precise. Readable at small size. Flat solid BLACK background. No text.'),
]
for code, name, fname, att, desc in ICONS:
    w('### %s %s: `%s`' % (code, name, fname))
    w()
    w(att)
    w()
    block(STYLE_SCENE + '\n\n' + desc)

w('## Efeitos (E1–E2)')
w()
w('A névoa, as poças e as ondas o jogo desenha em código. Só estes precisam de imagem.')
w()
w('### E1 Projéteis: `pantano_projeteis.png`')
w()
w('Nada para anexar.')
w()
block(STYLE_SPRITE + '''

Paint 4 small game projectiles, each in its own 256x256 cell, left to right (total 1024x256), centered in the cell, pure side view, moving to the RIGHT:
1) the FUNGUS SPIT: a lumpy ball of yellow-green spores about 70 px wide with a glowing ORANGE rim (cannot be parried);
2) the KING'S SPORE BALL: the same kind of ball but bigger, about 110 px wide, orange rim;
3) the KING'S TEAL SPORE: a smooth round spore about 90 px wide glowing spectral TEAL (can be parried), a soft pale core;
4) a TORN PAGE flying like a blade: an off-white paper sheet about 120 px wide, edge-on and slightly curved, its leading edge glowing ORANGE.
No trails, no motion lines. Flat solid magenta (#FF00FF) background. No text.''')
w('### E2 A raiz do Rei: `pantano_raiz_tira.png`')
w()
w('4 quadros, no jogo: **uma vez** (1 = a marca no chão, segura; 2–4 = sobe). Nada para anexar.')
w()
block(STYLE_SPRITE + '''

Create a horizontal sprite strip of 4 frames of a ROOT bursting out of the ground, pure side view:
Frame 1: only a small mound of cracked mud with a faint TEAL glow in the cracks (the warning mark on the floor).
Frame 2: the tip of a thick twisted root breaking out, mud flying.
Frame 3: the root at full height, about 260 px tall, twisted, dark brown with pale fungus, its tip glowing TEAL.
Frame 4: the root starting to sink back, cracking.
FRAME RULES: exactly 4 frames, each 256x384 (strip total 1024x384), left to right with no gaps. The ground line is 30 px above the bottom edge in every frame and the root grows from its center. Flat solid magenta (#FF00FF) background. No text, no frame numbers, no motion lines.''')

# ---------------------------------------------------------------------------------------------------------------
w('---')
w()
w('## Fungo Cuspidor (F1–F9)')
w()
w('Teal **nunca** no Fungo: o cuspe dele é laranja (não se apara). O chapéu respira junto da área.')
w()
reference('fungo', 'F1')
strip('fungo', 'F2', 'Parado, respirando', 'idle_tira', 4, 'laço', A1('fungo'), [
    'resting, the cap relaxed.', 'the cap swelling slightly, rising 6 px.', 'the cap at its fullest.',
    'the cap shrinking back (loops with frame 1).'])
strip('fungo', 'F3', 'Aviso do cuspe (0,6 s: o chapéu incha)', 'windup_tira', 2, 'uma vez, segura o quadro 2', A2('fungo'), [
    'the cap starts to swell up, the body leaning back.',
    'the cap HUGELY swollen and tilted back, the gills glowing ORANGE, the mouth wide open.'])
strip('fungo', 'F4', 'Cuspe', 'spit_tira', 3, 'uma vez', A2('fungo'), [
    'the cap snaps forward, the mouth pushed forward.', 'the cap flattened forward, the mouth at its widest (the spit leaves here; do not draw it).',
    'the cap bouncing back to rest.'])
strip('fungo', 'F5', 'Fecha o chapéu (de perto)', 'close_tira', 2, 'uma vez, segura o quadro 2 (o jogo toca de trás para a frente para abrir)', A2('fungo'), [
    'the cap starts to fold down over the body.', 'the cap fully CLOSED down to the ground like a shell, the body hidden underneath, only the rim and roots visible.'])
strip('fungo', 'F6', 'Levou golpe', 'hurt_tira', 2, 'uma vez', A2('fungo'), [
    'a recoil: the cap jolts back, a few pale spore flakes breaking off.', 'back to almost the normal pose.'])
strip('fungo', 'F7', 'Postura quebrada (atordoado)', 'stun_tira', 4, '1–2 uma vez, 3–4 em laço', A2('fungo'), [
    'the guard breaks: the cap thrown open wide and tilted to the side.', 'the cap drooping, limp, the eyes dimmed.',
    'dazed: drooping, swaying slightly to the left.', 'dazed: drooping, swaying slightly to the right.'])
strip('fungo', 'F8', 'Morte (murcha)', 'death_tira', 4, 'uma vez', A2('fungo'), [
    'the cap cracks, losing its color.', 'the cap collapses sideways, the body bending.',
    'everything wilting into the mud, spores drifting off.', 'a small dry wilted heap of grey fungus and roots on the ground.'])
w('### F9 Conferir')
w()
w('Ponha as tiras lado a lado: o chapéu tem o mesmo tamanho em todas e a base fica na mesma linha.')
w()

w('## Sapo Saltador (S1–S12)')
w()
w('O papo e a língua acendem em **laranja** (agarrão: não se apara). Nunca teal no Sapo.')
w()
reference('sapo', 'S1')
strip('sapo', 'S2', 'Parado', 'idle_tira', 2, 'laço', A1('sapo'), [
    'sitting, throat sac slowly pulsing.', 'the same pose, the body 4 px lower, the sac slightly bigger (loops with frame 1).'])
strip('sapo', 'S3', 'Agacha (aviso do salto, 0,35 s)', 'crouch_tira', 2, 'uma vez, segura o quadro 2', A2('sapo'), [
    'lowering the body, hind legs folding.', 'pressed flat to the ground, hind legs fully loaded, eyes fixed forward.'])
strip('sapo', 'S4', 'Salto', 'jump_tira', 3, 'uma vez (o jogo segura o 2 na subida e o 3 na queda)', A2('sapo'), [
    'launching: hind legs fully stretched, body angled up.', 'in the air, rising: legs trailing behind, body stretched.',
    'in the air, falling: legs spread and reaching down, belly forward, the underside glowing faintly ORANGE (the landing hurts).'])
strip('sapo', 'S5', 'Pouso', 'land_tira', 2, 'uma vez', A2('sapo'), [
    'slamming into the ground, body squashed flat, mud splashing.', 'recovering to the sitting pose.'])
strip('sapo', 'S6', 'Papo inchado (aviso da língua, 0,35 s)', 'sac_tira', 2, 'uma vez, segura o quadro 2', A2('sapo'), [
    'the throat sac starts to inflate.', 'the throat sac HUGELY inflated and glowing bright ORANGE, the mouth tight shut, the body leaning forward.'])
strip('sapo', 'S7', 'A língua', 'tongue_tira', 3, 'uma vez', A2('sapo'), [
    'the mouth snaps open, the tongue shooting out about 200 px forward.', 'the tongue fully extended straight forward, about 380 px long, its sticky tip glowing ORANGE.',
    'the tongue pulling back in.'])
strip('sapo', 'S8', 'Língua presa no chão (a hora de bater)', 'stuck_tira', 2, 'laço (1,0 s)', A2('sapo'), [
    'the tongue stretched forward along the ground, its tip STUCK in the mud, the toad straining.',
    'the same, pulling a little harder (loops with frame 1).'])
strip('sapo', 'S9', 'Desequilibrado (pogo nas costas)', 'offbalance_tira', 2, 'uma vez', A2('sapo'), [
    'landed on its side, legs kicking.', 'rolling back onto its feet, dazed.'])
strip('sapo', 'S10', 'Levou golpe', 'hurt_tira', 2, 'uma vez', A2('sapo'), [
    'a recoil, body flinching back, a spore bubble bursting on its back.', 'back to almost the normal pose.'])
strip('sapo', 'S11', 'Postura quebrada (atordoado)', 'stun_tira', 4, '1–2 uma vez, 3–4 em laço', A2('sapo'), [
    'the guard breaks: the body flips half over.', 'lying belly up, legs limp.',
    'dazed: belly up, rocking slightly to the left.', 'dazed: belly up, rocking slightly to the right.'])
strip('sapo', 'S12', 'Morte', 'death_tira', 4, 'uma vez', A2('sapo'), [
    'the spore bubbles on its back burst one after another.', 'the toad slumps, the throat sac deflating.',
    'it sinks halfway into the mud.', 'only the top of its back and a few deflated bubbles left above the mud.'])

w('## Aluno Enlouquecido (A1–A10)')
w()
w('O brilho da lição é **teal** (a estocada se apara). Nada laranja no Aluno.')
w()
reference('aluno', 'A1')
strip('aluno', 'A2', 'Andando, lendo', 'walk_tira', 4, 'laço', A1('aluno'), [
    'a slow step with the left foot, reading the open book.', 'passing pose, lips moving.',
    'a slow step with the right foot, the stylus hanging low.', 'passing pose again (the loop returns to frame 1).'])
strip('aluno', 'A3', 'A lição: as duas batidas', 'taps_tira', 3, 'uma vez (1–2 = 1ª batida, 2–3 = 2ª)', A2('aluno'), [
    'the stylus raised, about to tap the open book.', 'the stylus TAPPING the page, its tip glowing TEAL.',
    'the stylus raised again for the second tap, the tip still glowing TEAL.'])
strip('aluno', 'A4', 'A estocada', 'thrust_tira', 2, 'uma vez', A2('aluno'), [
    'a fast lunge: the stylus thrust straight forward at chest height, arm fully extended, glowing TEAL, the book held back.',
    'holding the lunge, the front foot planted.'])
strip('aluno', 'A5', 'Relendo (a janela)', 'reread_tira', 2, 'laço (0,9 s)', A2('aluno'), [
    'standing still, nose in the open book, the stylus forgotten at his side.', 'the same, turning his head slightly (loops with frame 1).'])
strip('aluno', 'A6', 'Vira a página', 'page_tira', 3, 'uma vez', A2('aluno'), [
    'lifting a page with the stylus hand.', 'the page halfway turned.', 'the page turned, starting to read again.'])
strip('aluno', 'A7', 'Levou golpe', 'hurt_tira', 2, 'uma vez', A2('aluno'), [
    'a recoil, head snapping back, the book clutched to the chest.', 'back to almost the normal pose.'])
strip('aluno', 'A8', 'Postura quebrada: deixa cair o livro', 'stun_tira', 4, '1–2 uma vez, 3–4 em laço', A2('aluno'), [
    'the guard breaks: the BOOK falls out of his hand, his arms thrown out.', 'kneeling, staring at the book on the ground.',
    'dazed: kneeling, swaying slightly to the left.', 'dazed: kneeling, swaying slightly to the right.'])
strip('aluno', 'A9', 'Morte', 'death_tira', 4, 'uma vez', A2('aluno'), [
    'he stops, looks at the book one last time.', 'drops to his knees, the stylus falling.',
    'collapsing forward, the fungus on his back spreading over him.', 'a body under a blanket of pale fungus, the book open beside it.'])
w('### A10 Conferir')
w()
w('O livro fica sempre na mão esquerda e o estilete na direita em todas as tiras.')
w()

w('## Folhas Soltas (L1–L6)')
w()
reference('folhas', 'L1', 'Peça três folhas diferentes (a referência mostra uma; nas tiras, varie só a escrita apagada).')
strip('folhas', 'L2', 'Dormindo no chão', 'sleep_tira', 2, 'laço', A1('folhas'), [
    'lying flat on the ground like any other old page, very still.', 'the same, one corner lifting a little in a draft (loops with frame 1).'])
strip('folhas', 'L3', 'Acordando (o farfalhar)', 'wake_tira', 3, 'uma vez', A2('folhas'), [
    'the page curling up from the ground.', 'rising into the air, edges fluttering.', 'floating upright, curved like a wing.'])
strip('folhas', 'L4', 'Voando', 'fly_tira', 3, 'laço', A2('folhas'), [
    'floating, edges curled up.', 'floating, edges flat.', 'floating, edges curled down (loops with frame 1).'])
strip('folhas', 'L5', 'Treme e mergulha', 'dive_tira', 3, '1–2 em laço no aviso (0,4 s), 3 no mergulho', A2('folhas'), [
    'stopped in mid-air, trembling, its torn edge glowing brighter TEAL.', 'the same, trembling the other way.',
    'diving forward and down edge-first like a thrown blade.'])
strip('folhas', 'L6', 'Rasga (morte)', 'tear_tira', 3, 'uma vez', A2('folhas'), [
    'a tear running down the middle of the page.', 'torn in two halves pulling apart.', 'small scraps of paper falling.'])

w('## A Primeira da Turma (P-1–P-14)')
w()
w('Elite: tem de parecer uma pessoa (o cuidado da Liriel e da Elowen). Régua **teal** (aparável); página e avanço com o')
w('livro em **laranja**. A túnica dela é a única **limpa** do Pântano.')
w()
reference('primeira', 'P-1')
strip('primeira', 'P-2', 'Em guarda', 'idle_tira', 4, 'laço', A1('primeira'), [
    'standing in guard, the book-shield forward, the ruler held low and back.', 'the same, a calm breath.',
    'the same, eyes following something.', 'the same (loops with frame 1).'])
strip('primeira', 'P-3', 'Andando', 'walk_tira', 4, 'laço', A2('primeira'), [
    'a precise step with the left foot, book forward.', 'passing pose.', 'a precise step with the right foot.', 'passing pose again.'])
strip('primeira', 'P-4', 'Aviso da régua (0,45 s)', 'ruler_windup_tira', 2, 'uma vez, segura o quadro 2', A2('primeira'), [
    'raising the ruler above her head.', 'the ruler held HIGH, its edge glowing TEAL, the body still and exact.'])
strip('primeira', 'P-5', 'A régua desce', 'ruler_strike_tira', 2, 'uma vez', A2('primeira'), [
    'the ruler slashing down in front of her.', 'the ruler down at the end of the strike, the body balanced.'])
strip('primeira', 'P-6', 'Arranca e joga a página', 'page_throw_tira', 3, 'uma vez', A2('primeira'), [
    'opening the book-shield and gripping a page.', 'tearing the page out, its edge glowing ORANGE.',
    'throwing it forward with a flick of the wrist (the page leaves here; do not draw it flying).'])
strip('primeira', 'P-7', 'Aviso do avanço com o livro (0,5 s)', 'charge_windup_tira', 2, 'uma vez, segura o quadro 2', A2('primeira'), [
    'bringing the closed book in front of her body.', 'crouched behind the book-shield, its edges glowing ORANGE, ready to push forward.'])
strip('primeira', 'P-8', 'Avanço com o livro', 'charge_tira', 2, 'laço durante o avanço', A2('primeira'), [
    'driving forward behind the book, long stride.', 'the same, the other foot forward.'])
strip('primeira', 'P-9', 'Devolve o golpe repetido', 'counter_tira', 3, 'uma vez', A2('primeira'), [
    'the book-shield turned sharply to meet a blow, its cover flashing WHITE.', 'pushing the blow back, the book open like a fan.',
    'back in guard, one more chalk mark on the cover.'])
strip('primeira', 'P-10', 'Larga o livro (abaixo de 50%)', 'drop_book_tira', 3, 'uma vez', A2('primeira'), [
    'the strap snaps, the book slipping off her arm.', 'the book falling to the ground, her face finally showing doubt.',
    'standing without the book, the ruler in both hands, less straight than before.'])
strip('primeira', 'P-11', 'Tropeça (depois do avanço, sem o livro)', 'trip_tira', 2, 'laço (0,8 s)', A2('primeira'), [
    'stumbling forward, off balance, one hand reaching down.', 'catching herself on one knee (loops with frame 1).'])
strip('primeira', 'P-12', 'Levou golpe', 'hurt_tira', 2, 'uma vez', A2('primeira'), [
    'a small recoil, the book-shield pushed aside.', 'back to guard.'])
strip('primeira', 'P-13', 'Postura quebrada (atordoada)', 'stun_tira', 4, '1–2 uma vez, 3–4 em laço', A2('primeira'), [
    'the guard breaks: the ruler knocked out wide.', 'on one knee, head down.',
    'dazed: on one knee, swaying slightly to the left.', 'dazed: on one knee, swaying slightly to the right.'])
strip('primeira', 'P-14', 'Morte', 'death_tira', 4, 'uma vez', A2('primeira'), [
    'she stops, looking at her own hand as if she had made a mistake.', 'sinking to her knees, the ruler falling.',
    'sitting on the ground, her robe at last stained by the mud.', 'lying still, a single loose page settling on her.'])

w('## Rei dos Esporos (R1–R23)')
w()
w('Chefe em duas fases: **sentado e fundido ao trono** (fase 1) e **de pé** (fase 2). O trono é a peça P4 (separado):')
w('nas tiras da fase 1, desenhe **só o Rei sentado, sem o trono**, com as raízes descendo até a linha do chão (o jogo põe')
w('o trono atrás). Aparáveis em **teal** (esporo teal, raiz, cetro); não aparáveis em **laranja** (chuva, pisão, salto,')
w('sacudida). O lampejo branco antes do cetro e da raiz o jogo desenha. Células de **768 × 768**.')
w()
reference('rei', 'R1')
strip('rei', 'R2', 'Sentado, respirando (fase 1)', 'seated_idle_tira', 4, 'laço', A1('rei'), [
    'seated (no throne drawn), roots from his legs and back going down to the ground line, the cap relaxed.',
    'chest and cap swelling slowly.', 'at the fullest breath, a few spores drifting up.', 'breathing out (loops with frame 1).'])
strip('rei', 'R3', 'Incha (aviso da chuva, 0,6 s)', 'swell_tira', 2, 'uma vez, segura o quadro 2', A2('rei'), [
    'seated, the cap starting to swell, head tilting back.', 'the cap HUGELY swollen, the gills glowing ORANGE.'])
strip('rei', 'R4', 'Lança a chuva', 'rain_tira', 3, 'uma vez', A2('rei'), [
    'seated, the cap snapping forward and up.', 'the cap flattened, spores bursting upward from the gills (the balls leave here; do not draw them).',
    'settling back.'])
strip('rei', 'R5', 'Esporo teal (aviso 0,5 s e lançamento)', 'teal_tira', 3, '1–2 aviso (segura o 2), 3 lança', A2('rei'), [
    'seated, raising the staff, the cap glowing faintly TEAL.', 'the cap glowing bright TEAL, a single spore forming at the gills.',
    'the staff pointing forward (the spore leaves here; do not draw it).'])
strip('rei', 'R6', 'Inspira (2 s, a respiração da área)', 'inhale_tira', 2, 'laço durante a inspiração', A2('rei'), [
    'seated, the cap CLOSING down over his head, chest swelling enormously, roots tense.', 'the same, swollen a little more (loops with frame 1).'])
strip('rei', 'R7', 'Expira (a névoa)', 'exhale_tira', 3, 'uma vez, depois segura o 3', A2('rei'), [
    'seated, the cap bursting open.', 'leaning forward, a heavy breath pouring out from under the cap (do not draw the mist).',
    'slumped forward, emptied, slowly breathing.'])
strip('rei', 'R8', 'Chama a raiz (aviso, segura)', 'root_call_tira', 2, 'uma vez, segura o quadro 2 (0,4–1,0 s, tremendo)', A2('rei'), [
    'seated, one hand pressing down on his knee, roots tightening.', 'gripping hard, the roots in his legs glowing TEAL, the whole body trembling still.'])
strip('rei', 'R9', 'Sacudida (perto do trono)', 'shake_tira', 3, 'uma vez', A2('rei'), [
    'seated, hunching down, the cap rim glowing ORANGE.', 'shaking violently, spores bursting off his shoulders.', 'settling back.'])
strip('rei', 'R10', 'Troca de fase: arranca as raízes', 'rise_tira', 4, 'uma vez (2 s)', A2('rei'), [
    'seated, gripping the armrests (not drawn), roots straining.', 'tearing his legs free, roots snapping.',
    'half standing, torn roots hanging from his back and legs.', 'standing at full height for the first time, the staff planted.'])
strip('rei', 'R11', 'De pé, parado (fase 2)', 'stand_idle_tira', 4, 'laço', A2('rei'), [
    'standing, torn roots hanging, breathing heavily.', 'the cap rising with the breath.', 'at the fullest breath.', 'breathing out.'])
strip('rei', 'R12', 'Andando', 'walk_tira', 4, 'laço', A2('rei'), [
    'a slow heavy step with the left foot, the staff as a cane.', 'passing pose.', 'a slow heavy step with the right foot.', 'passing pose again.'])
strip('rei', 'R13', 'Ergue o cetro (segura)', 'scepter_raise_tira', 2, 'uma vez, segura o quadro 2 (0,4–1,1 s)', A2('rei'), [
    'lifting the staff with both hands.', 'the staff HIGH above his head, its fungus glowing TEAL, the body trembling still.'])
strip('rei', 'R14', 'O cetro desce', 'scepter_strike_tira', 3, 'uma vez', A2('rei'), [
    'the staff coming down in a wide arc in front of him.', 'the staff hitting the ground far in front.', 'pulling the staff back up.'])
strip('rei', 'R15', 'Aviso do pisão (0,45 s)', 'stomp_windup_tira', 2, 'uma vez, segura o quadro 2', A2('rei'), [
    'slowly lifting one huge foot.', 'the foot HIGH, the cap rim flashing ORANGE, leaning back.'])
strip('rei', 'R16', 'Pisão', 'stomp_tira', 3, 'uma vez, depois segura o 3 (a janela, 1,2 s)', A2('rei'), [
    'the foot slamming down, mud bursting out to both sides.', 'both feet planted, body shaking.', 'stuck in place, panting, head low.'])
strip('rei', 'R17', 'Agacha e salta (até a galeria)', 'jump_tira', 4, '1 segura 0,5 s, 2–3 no ar, 4 pousa', A2('rei'), [
    'crouching low, legs loaded, the cap glowing ORANGE.', 'leaping up, torn roots trailing.', 'at the top of the leap, about to fall.',
    'landing heavily, knees bent.'])
strip('rei', 'R18', 'Levou golpe', 'hurt_tira', 2, 'uma vez', A2('rei'), [
    'standing, a recoil, the cap jolting back, spores puffing.', 'back to almost the normal pose.'])
strip('rei', 'R19', 'Postura quebrada (de joelhos)', 'stun_tira', 4, '1–2 uma vez, 3–4 em laço', A2('rei'), [
    'the guard breaks: the staff knocked aside.', 'falling to his knees, the cap drooping.',
    'dazed: on his knees, swaying slightly to the left.', 'dazed: on his knees, swaying slightly to the right.'])
strip('rei', 'R20', 'Atordoado no trono (fase 1, esporos devolvidos)', 'seated_stun_tira', 2, 'laço', A2('rei'), [
    'seated, slumped sideways, the cap tilted, dazed.', 'the same, swaying the other way.'])
strip('rei', 'R21', 'Morte, parte 1', 'death1_tira', 4, 'uma vez', A2('rei'), [
    'on his knees, he stops breathing: the cap freezes.', 'the cap cracking along its rim.',
    'his hands open, the staff falling.', 'he lifts his head as if trying to remember something.'])
strip('rei', 'R22', 'Morte, parte 2 (o fungo cai como neve)', 'death2_tira', 4, 'uma vez', A2('rei'), [
    'the cap drying out, turning grey.', 'the whole body crumbling into pale flakes.',
    'the flakes falling slowly like snow, the gown collapsing.', 'only the empty gown, the gold chain and the staff on the ground (the cap is NOT drawn: it is a separate piece).'])
w('### R23 A coroa solta: `pantano_rei_coroa.png`')
w()
w('Peça separada (o jogo a deixa cair na morte e ela fica no chão da M8 para sempre). Anexe %s.' % A2('rei'))
w()
block(STYLE_SPRITE + '\n\n' + CHARS['rei']['desc'] + '\n\nUsing the attached reference image, paint ONLY the King\'s mushroom CAP-CROWN, without the King, in two cells of 768x768 side by side (total 1536x768), pure side view: 1) the cap as he wears it, alive, peat-brown with pale yellow-green gills, its rim cut in points, upright and centered; 2) the SAME cap after his death, dried out and grey, lying tilted on the ground line 60 px above the bottom edge, one point of the rim broken off. Same scale as the reference. Flat solid magenta (#FF00FF) background. No text, no shadow.')


# ---------------------------------------------------------------------------------------------------------------
w('---')
w()
w('## Pulo Duplo do Vagante (D1–D3)')
w()
w('O segundo pulo no ar: **uma pirueta curta** (o primeiro gesto da habilidade). 3 quadros, no jogo: **uma vez**, depois')
w('volta à tira de pulo que já existe. O anel de esporos sob os pés o jogo desenha. Ordem: **D1** primeiro (espada); **D2**')
w('e **D3** editando a D1 (só troca a arma, como as tiras da Garra).')
w()
w('Regras: vista lateral pura, olhando para a **direita**, a mesma escala das tiras antigas (em pé teria ~400 px); no ar,')
w('sem chão nem sombra; sem faíscas, poeira ou rastro; fundo magenta liso; quadros 512 × 512 lado a lado (total 1536 × 512).')
w()
PLAYER_STYLE = '''STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal for the eyes, chest rune and weapon glow.
Lighting: neutral, even, from upper left. Readability over detail. Pure side view.'''
DJ = '''Using the attached character reference and the attached jump strip (same character, same scale, same {weapon}; teal glow on the eyes, chest rune and weapon), create a horizontal sprite strip of 3 frames of the Echo-Wanderer doing a DOUBLE JUMP in mid-air, pure side view facing RIGHT:
Frame 1: at the top of the first jump, knees pulled up tight to the chest, body curled, the cloak flung up.
Frame 2: a quick forward SOMERSAULT, half way: the body upside down and tucked, the {weapon} held close to the body.
Frame 3: coming out of the somersault upright and stretching UP, legs extending downward, arms rising, the cloak swirling below him.
Frames 512x512 each, left to right, no gaps (total 1536x512). The character, if he stood up straight, would be about 400 px tall; keep the whole body inside each frame. No sparks, no dust, no rings, no motion lines. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.'''
for code, name, fname, att, weapon in [
    ('D1', 'com a espada', 'ecovagante_pulo_duplo_tira.jpg',
     '`assets/source/ecovagante_referencia_01.jpg` e `assets/source/ecovagante_jump_tira.jpg`', 'sword'),
    ('D2', 'com o Machado de Ásper', 'ecovagante_machado_pulo_duplo_tira.jpg',
     'a D1 aprovada e `assets/source/ecovagante_machado_jump_tira.jpg`', "heavy hero's axe"),
    ('D3', 'com as Lâminas Gêmeas', 'ecovagante_laminas_pulo_duplo_tira.jpg',
     'a D1 aprovada e `assets/source/ecovagante_laminas_jump_tira.jpg`', 'twin crystal blades, one in each hand'),
]:
    w('### %s Pulo Duplo, %s: `%s`' % (code, name, fname))
    w()
    w('Anexe %s.' % att)
    w()
    block(PLAYER_STYLE + '\n\n' + DJ.format(weapon=weapon))

w('---')
w()
w('## Quando a IA errar (cole na mesma conversa)')
w('- Personagem mudou: `Keep the character exactly as in the attached reference: same proportions, same colors, same weapon.`')
w('- Pés subindo e descendo: `Keep the feet on exactly the same horizontal ground line in every frame.`')
w('- Quadros de tamanhos diferentes: `All frames must be the same size, placed edge to edge, with the character at the same scale.`')
w('- Fundo errado: `The background must be perfectly flat solid magenta #FF00FF, with no shadow, gradient or texture.`')
w('- Ficou com cara de cogumelo fofo: `Less cute: damp, sad and half rotten, like a drowned school. No smiling faces.`')
w('- A tira não sai: peça **um quadro por vez** (`Create only frame 2 of ...`, uma imagem do tamanho de um quadro) e salve')
w('  como `<nome>_02.png`.')
w()
w('## Checklist antes de enviar')
w('1. Fundo magenta liso, sem sombra (ícones e C0: o que o bloco pedir).')
w('2. Inimigos olhando para a **direita**.')
w('3. Mesmo tamanho e mesma linha do chão em todos os quadros.')
w('4. Laranja **só** em golpe que não se apara e no lodo; teal **só** em golpe aparável e eco.')
w('5. Nada de letra de verdade (livros, lousas e placas com linhas ilegíveis).')
w('6. Nome do arquivo como indicado, em `assets/source/pantano/`.')

# ---------------------------------------------------------------------------------------------------------------
# O que já chegou (24/12): some do arquivo e entra na tabela. Para marcar outra imagem, ponha o código aqui.
DONE = {
    'L3': 'pantano_folhas_wake_tira.png', 'P-2': 'pantano_primeira_idle_tira.png',
    'P-5': 'pantano_primeira_ruler_strike_tira.png` (o 1º quadro não mostra o corte no meio: o jogo faz o giro entre o P-4 e o 2º quadro)',
    'P-4': 'pantano_primeira_ruler_windup_tira.png', 'R5': 'pantano_rei_teal_tira.png',
    'R20': 'pantano_rei_seated_stun_tira.png', 'P5': 'pantano_monta_cargas.png',
    'I1': 'pulo_duplo_medalhao.png', 'I2': 'fragmento_chama_1.png', 'I3': 'caderno_do_ivo.png',
    'I4': 'licao_decorada.png', 'E1': 'pantano_projeteis.png', 'E2': 'pantano_raiz_tira.png',
    'D1': 'ecovagante_pulo_duplo_tira.jpg', 'D2': 'ecovagante_machado_pulo_duplo_tira.jpg',
    'D3': 'ecovagante_laminas_pulo_duplo_tira.jpg',
    'T1': 'pantano_terreno_01.png` (o chão natural, 24/12; as ilhas pequenas saíram arredondadas: valem a partir de 75%)',
    'T2': 'pantano_terreno_02.png` (vale para chão e parede; os tetos da laje saíram finos e ficam de fora)',
    'T5': 'pantano_boca_nevoa.png',
    'T3': 'pantano_plataformas_01.png` (vale: beirais, jardineira e tronco; as paredes de tijolo do molde não entram no jogo)',
    'T4': 'pantano_especiais_01.png` (vale, menos a boca da névoa: vem na T5)',
    'F1': 'pantano_fungo_referencia.png', 'F2': 'pantano_fungo_idle_tira.png', 'F3': 'pantano_fungo_windup_tira.png',
    'F4': 'pantano_fungo_spit_tira.png', 'A1': 'pantano_aluno_referencia.png', 'S1': 'pantano_sapo_referencia.png',
    'L1': 'pantano_folhas_referencia.png (+ _b e _c)', 'P-1': 'pantano_primeira_referencia.png',
    'R1': 'pantano_rei_referencia.png',
    'F5': 'pantano_fungo_close_tira.png', 'F6': 'pantano_fungo_hurt_tira.png',
    'F7': 'pantano_fungo_stun_tira.png` (o balanço do 3–4 saiu fraco: o jogo inclina o sprite)',
    'F8': 'pantano_fungo_death_tira.png', 'A2': 'pantano_aluno_walk_tira.png', 'A5': 'pantano_aluno_reread_tira.png',
    'A6': 'pantano_aluno_page_tira.png', 'A7': 'pantano_aluno_hurt_tira.png', 'A9': 'pantano_aluno_death_tira.png',
    'A3': 'pantano_aluno_taps_tira.png` (refeita com a adaga, 24/12)', 'A4': 'pantano_aluno_thrust_tira.png',
    'A8': 'pantano_aluno_stun_tira.png',
    'S2': 'pantano_sapo_idle_tira.png', 'S3': 'pantano_sapo_crouch_tira.png', 'S4': 'pantano_sapo_jump_tira.png',
    'S5': 'pantano_sapo_land_tira.png', 'S6': 'pantano_sapo_sac_tira.png', 'S7': 'pantano_sapo_tongue_tira.png',
    'S8': 'pantano_sapo_stuck_tira.png', 'S9': 'pantano_sapo_offbalance_tira.png', 'S10': 'pantano_sapo_hurt_tira.png',
    'S11': 'pantano_sapo_stun_tira.png',
    'S12': 'pantano_sapo_death_tira.png` (os quadros 3–4 vieram com uma faixa de lodo pintada: o recorte corta na superfície)',
    'L2': 'pantano_folhas_sleep_tira.png', 'L4': 'pantano_folhas_fly_tira.png', 'L5': 'pantano_folhas_dive_tira.png',
    'L6': 'pantano_folhas_tear_tira.png',
    'P-3': 'pantano_primeira_walk_tira.png', 'P-6': 'pantano_primeira_page_throw_tira.png',
    'P-7': 'pantano_primeira_charge_windup_tira.png', 'P-8': 'pantano_primeira_charge_tira.png',
    'P-9': 'pantano_primeira_counter_tira.png', 'P-10': 'pantano_primeira_drop_book_tira.png',
    'P-11': 'pantano_primeira_trip_tira.png', 'P-12': 'pantano_primeira_hurt_tira.png',
    'P-13': 'pantano_primeira_stun_tira.png', 'P-14': 'pantano_primeira_death_tira.png',
    'R2': 'pantano_rei_seated_idle_tira.png', 'R3': 'pantano_rei_swell_tira.png', 'R4': 'pantano_rei_rain_tira.png',
    'R6': 'pantano_rei_inhale_tira.png', 'R7': 'pantano_rei_exhale_tira.png', 'R8': 'pantano_rei_root_call_tira.png',
    'R9': 'pantano_rei_shake_tira.png', 'R10': 'pantano_rei_rise_tira.png', 'R11': 'pantano_rei_stand_idle_tira.png',
    'R12': 'pantano_rei_walk_tira.png', 'R13': 'pantano_rei_scepter_raise_tira.png', 'R14': 'pantano_rei_scepter_strike_tira.png',
    'R15': 'pantano_rei_stomp_windup_tira.png', 'R16': 'pantano_rei_stomp_tira.png', 'R17': 'pantano_rei_jump_tira.png',
    'R18': 'pantano_rei_hurt_tira.png', 'R19': 'pantano_rei_stun_tira.png', 'R21': 'pantano_rei_death1_tira.png',
    'C0': 'pantano_fundo_c0_ceu.jpg', 'C1': 'pantano_fundo_c1_muito_longe.jpg', 'C2': 'pantano_fundo_c2_livro.jpg',
    'C3': 'pantano_fundo_c3_meio.jpg', 'C4': 'pantano_fundo_c4_perto.jpg',
    'C5': 'pantano_fundo_c5_frente.jpg` (na frente, só na borda de baixo da tela; some quando passa por cima do player)',
    'CI1': 'pantano_fundo_ci1_estufa.jpg` (no fundo da M4)', 'CI2': 'pantano_fundo_ci2_torre.jpg',
    'CI3': 'pantano_fundo_ci3_auditorio.jpg', 'CI4': 'pantano_fundo_ci4_canal.jpg',
    'P1': 'pantano_fonte.jpg` (na M3)', 'P2': 'pantano_estufa_inteira.jpg` (em volta da Âncora, na M4)',
    'P3': 'pantano_portao_arena.jpg', 'P4': 'pantano_trono.jpg', 'P6': 'pantano_armario.jpg',
    'P7': 'pantano_casa_canaleiro.jpg', 'P8': 'pantano_deco.jpg` (a placa veio com letras: o miolo foi apagado)',
    'P9': 'pantano_tocos.jpg` (os tocos nos lugares altos de 2; as floreiras na M4)',
    'R22': 'pantano_rei_death2_tira.png', 'R23': 'pantano_rei_coroa.png` (duas versões: viva, e seca e rachada)',
}
# Chegou, mas vale refazer: o prompt volta com a nota em cima.
REDO = {
}


def filtrar(lines):
    res, skip = [], False
    for ln in lines:
        if ln.startswith('### '):
            code = ln.split()[1]
            skip = code in DONE
            if skip:
                continue
            res.append(ln)
            if code in REDO:
                res.append('')
                res.append(REDO[code])
            continue
        if ln.startswith('## ') or ln.startswith('---'):
            skip = False
        if not skip:
            res.append(ln)
    return res


# Um arquivo por grupo, na ordem de gerar: (começo do título da seção, arquivo, nome curto)
GRUPOS = [
    ('Materiais', '01_terreno.md', 'Terreno (o chão natural)'),
    ('Fungo', '02_fungo.md', 'Fungo Cuspidor'),
    ('Aluno', '03_aluno.md', 'Aluno Enlouquecido'),
    ('Sapo', '04_sapo.md', 'Sapo Saltador'),
    ('Folhas', '05_folhas.md', 'Folhas Soltas'),
    ('A Primeira', '06_primeira.md', 'A Primeira da Turma'),
    ('Rei', '07_rei.md', 'Rei dos Esporos'),
    ('Fundo de fora', '08_fundo_de_fora.md', 'Fundo de fora (o livro de pedra)'),
    ('Fundos de dentro', '09_fundos_de_dentro.md', 'Fundos de dentro'),
    ('Peças', '10_pecas.md', 'Peças do cenário'),
    ('Ícones', '11_icones.md', 'Ícones'),
    ('Efeitos', '12_efeitos.md', 'Efeitos'),
    ('Pulo Duplo', '13_pulo_duplo.md', 'Pulo Duplo do Vagante'),
]
DIR = OUT[:-3] # docs/05_ai_handoffs/prompts_arte_pantano/

LEMBRETE = ('> Só o que **falta** gerar. **Um bloco = uma imagem:** copie o bloco inteiro e cole. Antes de cada bloco está '
            'o que anexar.\n> Salve em `assets/source/pantano/` com o nome do título e me avise. Regras, ordem e '
            'checklist: `../prompts_arte_pantano.md`.')


if __name__ == '__main__':
    lines = filtrar('\n'.join(out).split('\n'))
    topo, secoes = [], []
    for ln in lines:
        if ln.startswith('## '):
            secoes.append([ln])
        elif secoes:
            secoes[-1].append(ln)
        else:
            topo.append(ln)
    por_titulo = {sec[0][3:]: sec for sec in secoes}

    def secao(inicio):
        return next(sec for t, sec in por_titulo.items() if t.startswith(inicio))

    def limpa(sec):
        sec = sec[:]
        while sec and sec[-1] in ('', '---'):
            sec.pop()
        return sec

    os.makedirs(DIR, exist_ok=True)
    for f in os.listdir(DIR):
        if f.endswith('.md'):
            os.remove(os.path.join(DIR, f))
    indice = []
    for inicio, arquivo, nome in GRUPOS:
        sec = limpa(secao(inicio))
        n = sum(1 for ln in sec if ln.startswith('### ') and not 'Conferir' in ln)
        if n == 0:
            continue
        corpo = ['# Pântano: ' + nome, '', LEMBRETE, ''] + sec[1:]
        open(os.path.join(DIR, arquivo), 'w').write('\n'.join(corpo).rstrip() + '\n')
        indice.append((arquivo, nome, n, [ln.split()[1] for ln in sec if ln.startswith('### ') and 'Conferir' not in ln]))

    # Um documento só com TODOS os prompts que faltam (pedido do dev, 24/12), na ordem dos arquivos.
    falta = sum(i[2] for i in indice)
    unico = ['# Pântano: só os prompts que faltam (%d %s)' % (falta, 'imagem' if falta == 1 else 'imagens'), '',
              *(['**Tudo entregue.** Se alguma arte precisar ser refeita, o prompt volta para cá.', ''] if falta == 0 else []),
             '> Um bloco = uma imagem: copie o bloco inteiro e cole. Antes de cada bloco está o que anexar. Salve em',
             '> `assets/source/pantano/` com o nome do título e me avise. O que já chegou não aparece aqui.', '']
    for arquivo, nome, n, codigos in indice:
        corpo = open(os.path.join(DIR, arquivo)).read().split('\n')
        sem_conferir, pula = [], False
        for ln in corpo[4:]:
            if ln.startswith('### ') or ln.startswith('## '):
                pula = 'Conferir' in ln
            if not pula:
                sem_conferir.append(ln)
        unico += ['---', '', '## ' + nome + ' (%d)' % n] + sem_conferir + ['']
    open(OUT[:-3] + '_faltando.md', 'w').write('\n'.join(unico).rstrip() + '\n')

    # O índice (este arquivo): regras, ordem, o que chegou, a lista de arquivos, e o que fazer quando a IA erra.
    final = topo[:]
    final += limpa(secao('Ordem')) + ['']
    final += ['## Os arquivos (um por grupo, na ordem de gerar)', '',
              '**Tudo num documento só:** [`prompts_arte_pantano_faltando.md`](prompts_arte_pantano_faltando.md) (só os '
              'prompts que faltam, na ordem de gerar). Ou por grupo, na pasta `docs/05_ai_handoffs/prompts_arte_pantano/`:', '',
              '| Arquivo | O quê | Imagens | Códigos |', '|---|---|---|---|']
    for arquivo, nome, n, codigos in indice:
        final.append('| [`%s`](prompts_arte_pantano/%s) | %s | %d | %s |' % (arquivo, arquivo, nome, n, ', '.join(c for c in codigos if c[-1].isdigit())))
    final += ['', '## Já chegaram', '', '| # | Arquivo em `assets/source/pantano/` |', '|---|---|']
    final += ['| %s | `%s%s |' % (k, v, '' if '`' in v else '`') for k, v in DONE.items()]
    final += ['']
    for t in ('Quando', 'Checklist'):
        final += limpa(secao(t)) + ['']
    open(OUT, 'w').write('\n'.join(final).rstrip() + '\n')
    print(os.path.normpath(OUT), sum(i[2] for i in indice), 'imagens em', len(indice), 'arquivos')
