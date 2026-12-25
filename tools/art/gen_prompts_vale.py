"""Gera docs/05_ai_handoffs/prompts_arte_vale.md e os moldes do Vale (assets/source/moldes/molde_vale_*.png).

Os moldes saem dos mapas ASCII (tools/levels/vale/*.txt): se a sala mudar, rode de novo antes de pedir a arte.
Uso (na raiz do repositório):  python3 tools/art/gen_prompts_vale.py
"""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "docs/05_ai_handoffs/prompts_arte_vale.md"
MOLDS = ROOT / "assets/source/moldes"

STYLE = """STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Mood: ruin, melancholy, vastness, silence after something enormous fell. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouettes, soft cel-like shading, subtle texture, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: pale grey-green stone, bone white, dry pale grass, cold greys, worn gold only as thin metal trim. Accent ONLY where asked: spectral teal (echo light).
Lighting: soft overcast daylight from the upper left. Seen exactly from the side (no perspective, no top view)."""
FLAT = "Flat solid magenta (#FF00FF) background, perfectly flat, no shadow or glow on it. No text, no labels, no border"

VELOZ = """THE CHARACTER (keep identical in every image): "the Swift Colossus", an echo of light, the memory of a giant who runs forever. Same people as the attached stone Colossi (long braided hair, robe with thin gold trim, broad shoulder plates), but built for running: LEAN, long legs, bare feet, the robe torn at the knees and pulled back by the wind, no belt tabard. He is made of translucent pale teal-white light, brighter at the outline and almost empty inside, dissolving into streaks behind him. The face is calm and looking straight ahead, never at the viewer."""
CROW = """THE CHARACTER (keep identical in every image): the "Lime Crow", a stone bird the size of a round shield that nests on fallen giants. Body like a chipped lump of chalk-white limestone; big blunt beak like a mason's chisel; wings made of thin overlapping flat stone slabs like roof slates; small hollow black eyes with NO glow; thin dark legs. Heavy, dusty and a little stupid, not elegant."""
SCAV = """THE CHARACTER (keep identical in every image): the "Stone Scavenger", a low, WIDE four-legged beast that gnaws the bodies of fallen giants. Silhouette of a hyena crossed with a badger: huge head and jaw, massive shoulders, back sloping down to small hindquarters. Hide of cracked grey-green stone plates over dark sinew, pale dust on its back. Jaw full of broad flat millstone teeth, with small crumbs of dull AMBER stuck between them. Tiny dark eyes with NO glow. Hungry and patient, not a monster from hell, no horns, no spikes."""


def mold(name, src, cells, hollow=(), fill=(), scale=64, pad=1):
    """Cinza = sólido, magenta = ar, cinza-escuro = o oco por dentro. `cells` = (col0, linha0, col1, linha1)."""
    lines = (ROOT / "tools/levels/vale" / src).read_text().splitlines()
    r0 = int(lines[0].split()[-1])
    at = lambda c, r: lines[1 + r - r0][c + 6]
    c0, ra, c1, rb = cells
    im = Image.new("RGB", ((c1 - c0 + 1 + 2 * pad) * scale, (rb - ra + 1 + pad) * scale), (255, 0, 255))
    d = ImageDraw.Draw(im)
    for c in range(c0, c1 + 1):
        for r in range(ra, rb + 1):
            x, y = (c - c0 + pad) * scale, (r - ra + pad) * scale
            ch = at(c, r)
            inside = any(a <= c <= b and e <= r <= f for a, e, b, f in hollow)
            if inside or ch in "#3" or any(a <= c <= b and e <= r <= f for a, e, b, f in fill):
                d.rectangle([x, y, x + scale - 1, y + scale - 1], fill=(60, 60, 60) if inside else (128, 128, 128))
    im.save(MOLDS / name)
    return im.size


HAND = mold("molde_vale_mao_fechada.png", "02_braco.txt", (70, 8, 89, 13), fill=[(70, 11, 80, 13)])
mold("molde_vale_mao_aberta.png", "02_braco.txt", (70, 8, 89, 13), hollow=[(70, 11, 80, 13)])
FOOT = mold("molde_vale_pe.png", "01_pe.txt", (50, 9, 71, 20))

items = []  # (código, título, arquivo, estrela, onde entra, anexos, prompt)


def add(code, title, file, where, attach, prompt, star=False):
    items.append((code, title, file, star, where, attach, prompt.strip()))


def strip(code, title, file, where, attach, who, frames, size, extra, star=False):
    n = len(frames)
    body = "\n".join("Frame %d: %s" % (i + 1, f) for i, f in enumerate(frames))
    add(code, title, file, where, attach, f"""{STYLE}

{who}

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of {n} frames, pure side view facing RIGHT:
{body}
FRAME RULES: exactly {n} frames, each {size[0]}x{size[1]} (strip total {size[0] * n}x{size[1]}), left to right with no gaps and no borders. {extra} No part of the character may touch or cross the edge of its frame. Same scale in every frame. {FLAT}, no ground shadow, no frame numbers, no motion lines, no slash trails, no dust (the game draws its own).""", star)


T = """I am attaching 2 images:
- IMAGE 1 is a LAYOUT MASK for a side-view game terrain. Grey = solid ground. Magenta = empty air."""
KEEP = "Every grey shape must stay exactly where it is, with exactly the same size and outline. Do not add, remove, move or resize anything. The magenta stays perfectly flat #FF00FF, with no shadow, glow or texture on it."

# ---- 1. A Passada (o que mais ajuda agora)
add("VZ1", "Referência do Colosso Veloz", "veloz_referencia.png", "a corrida que cruza o fundo; depois, o chefe",
    ["assets/source/visao/visao_v2_colossos.png"], f"""{STYLE}

{VELOZ}

The attached image shows the living Colossi of this world: copy their faces, hair, robe trim and rendering style, not their pose. Create a 2D game character reference sheet of "the Swift Colossus". Show the SAME character three times side by side, same scale, feet on the same baseline: 1) running at full speed, pure side view facing RIGHT, body leaning far forward; 2) the same pose as a flat dark silhouette only; 3) standing still, side view facing RIGHT, head bowed, one hand open.
Canvas 1920x1024, character about 820 px tall when standing. {FLAT}, no ground shadow.""", True)
RUN = "He is about 640 px tall. The body stays horizontally centered and the ground line is 40 px above the bottom edge."
strip("VZ2", "Corrida, primeira metade", "veloz_corrida_a_tira.png", "a Passada, quadros 1 a 3 (laço de 6)", ["veloz_referencia.png"], VELOZ,
      ["a giant running stride, RIGHT heel about to strike the ground far ahead, left leg fully stretched behind, body leaning forward.",
       "the whole weight falls on the bent right leg, body at its LOWEST, robe hem whipping back.",
       "passing pose, the left knee swinging forward past the right leg, body rising."], (640, 768), RUN, True)
strip("VZ3", "Corrida, segunda metade", "veloz_corrida_b_tira.png", "a Passada, quadros 4 a 6", ["assets/source/vale/veloz_referencia.jpg"], VELOZ,
      ["the FAR leg (the one half hidden behind the robe, darker) stretched far AHEAD, heel about to strike the ground; the NEAR leg (closest to the viewer, in front of the robe hem) stretched far BEHIND; NEAR arm swinging forward, far arm back.",
       "the whole weight falls on the bent FAR leg, body at its LOWEST; the NEAR leg still behind, knee bent, foot in the air.",
       "passing pose, the NEAR knee swinging forward in front of the far leg, body rising (loops back to the first strip)."], (640, 768), RUN, True)
add("VP1", "A pegada", "vale_pegada.png", "C1 e C2, no chão: apagada, acesa e gasta", ["assets/source/ruinas_terreno_01.jpg"], f"""{STYLE}

The attached image shows how the ground of this game is painted (scale and outline only).
Paint THREE versions of the same object side by side, same size, with wide magenta gaps: a giant bare FOOTPRINT pressed into pale grey-green stone, seen exactly from the side as a wide, very shallow dent: a flat piece of ground 700 px wide and only 90 px tall, the heel mark on the left, the five toe marks on the right, a few cracks and small pushed-up stones at the toe end.
1) ASLEEP: a single thin line of spectral teal light along the bottom of the dent.
2) AWAKE: the whole dent filled with bright teal light, thin light threads leaning to the RIGHT.
3) SPENT: no light at all, only dust.
Canvas 2560x512. {FLAT}.""", True)
add("VP2", "A pedra que rola", "vale_pedra_rola.png", "C2 e C6: o perigo da área", ["assets/source/colosso_enterrado.jpg"], f"""{STYLE}

The attached image shows a fallen stone giant of this world: this boulder is a broken piece of one of them.
Paint, side by side with wide magenta gaps:
1) ONE large rolling boulder, almost perfectly round (it will be ROTATED by the game, so light it evenly, no strong shadow on one side), pale grey-green stone, heavy cracks, a fragment of carved robe trim with worn gold still visible on it, about 420 px wide.
2) The same boulder breaking: five separate chunks flying slightly apart.
3) Four small loose pebbles, each different.
The outline must say "danger": a thin rim of dull rust-orange dust around the first boulder only.
Canvas 1536x512. {FLAT}.""", True)

# ---- 2. Peças únicas
add("P1", "A mão fechada", "vale_mao_fechada.png", "C2: a parede de onde vêm as três batidas",
    ["assets/source/moldes/molde_vale_mao_fechada.png", "assets/source/visao/visao_v2_colossos.png"], f"""{STYLE}

I am attaching 2 images. IMAGE 1 is a LAYOUT MASK: grey = solid stone, magenta = air. IMAGE 2 shows the stone Colossi of this world (copy the hands, the sleeve trim and the rendering).
Task: paint IMAGE 1 as the CLOSED FIST of a gigantic fallen stone Colossus lying on the ground, big as a house, seen from the side. The arm comes from the LEFT, sunk in the ground, with only the edge of the sleeve (thin worn gold trim) showing near the bottom left. The back of the hand is the flat top; on the RIGHT the big knuckles go down like steps. The fingers are curled back under the palm, so on the LEFT face, near the ground, the four fingertips are pressed tightly together like a closed door, with only thin dark lines between them.
Pale grey-green weathered stone, long cracks, dry pale grass growing in the creases. No light coming out. {KEEP}
Every top edge is perfectly straight and level, exactly at the top of the grey shape: characters walk on it.
Output: same size and proportions as IMAGE 1 ({HAND[0]}x{HAND[1]}). No text, no border, no characters.""", True)
add("P2", "A mão que se abriu", "vale_mao_aberta.png", "C2, depois de responder às batidas",
    ["assets/source/moldes/molde_vale_mao_aberta.png", "vale_mao_fechada.png"], f"""{STYLE}

I am attaching 2 images. IMAGE 1 is a LAYOUT MASK: grey = solid stone, dark grey = the hollow inside the hand, magenta = air. IMAGE 2 is the approved closed fist.
Task: paint the SAME hand as IMAGE 2, identical in every detail, but the four fingertips on the left have LIFTED: where the mask is dark grey we now see into the hollow of the palm, a small sheltered place in deep shadow, with the lines of the palm on its back wall, a bed of dry grass and a few personal things left by someone who lived there (a bowl, a folded cloth). Very soft, faint light inside, no glow.
{KEEP}
Output: same size and proportions as IMAGE 1. No text, no border, no characters.""")
add("P3", "Os dedos do pé", "vale_pe.png", "C1: a escada que dá a volta no pé",
    ["assets/source/moldes/molde_vale_pe.png", "assets/source/visao/visao_v2_colossos.png"], f"""{STYLE}

I am attaching 2 images. IMAGE 1 is a LAYOUT MASK: grey = solid stone, magenta = air. IMAGE 2 shows the stone Colossi of this world (copy the stone and the rendering).
Task: paint IMAGE 1 as the FOOT of a gigantic fallen Colossus: the shape rises like a staircase, and each step is one enormous bare stone toe, from the little toe (lowest, left) to the big toe (highest, right), each with a flat worn toenail as the tread of the step. Behind and to the right, the sole of the foot. Pale grey-green weathered stone, deep cracks, dust and dry pale grass between the toes. It must be recognised as a foot only after a second look.
{KEEP}
Every top edge is perfectly straight and level, exactly at the top of the grey shape: characters walk on it.
Output: same size and proportions as IMAGE 1 ({FOOT[0]}x{FOOT[1]}). No text, no border, no characters.""")
add("P4", "A correia da sandália", "vale_correia.png", "C1: a ponte de couro onde pousam as Gralhas", ["assets/source/moldes/molde_vale_pe.png", "vale_pe.png"], f"""{STYLE}

The second image is the approved giant stone foot; this object belongs to it.
Paint a giant SANDAL STRAP used as a bridge, seen exactly from the side: a long, thick, straight band of old cracked leather, 96 px thick, with a double line of heavy stitching and thin worn gold studs, dry grass hanging from its lower edge. Paint THREE separate pieces side by side with magenta gaps, all with exactly the same height and thickness, so they can be joined in a row: 1) left end, riveted to a stone block; 2) MIDDLE piece, 640 px wide, SEAMLESS: its left and right edges continue each other exactly; 3) right end, with a big dull bronze buckle.
The top edge is perfectly straight and level along all three pieces. Canvas 1920x512. {FLAT}.""")
add("P5", "Decoração do Vale", "vale_decoracao.png", "todas as salas", ["assets/source/ruinas_decoracao_01.jpg"], f"""{STYLE}

The attached image shows the scale and outline of this game's props. Paint EIGHT separate props in 2 rows of 4, wide magenta gaps, all standing on a flat base line:
1) a tall tuft of dry pale grass bent by the wind; 2) a low wide patch of the same grass; 3) a broken piece of a giant stone finger lying on the ground; 4) a giant dull gold ring half buried, grass growing through it; 5) a crow's nest made of stone chips and dry grass; 6) a pile of gnawed stone crumbs with small bits of dull amber; 7) a runner's cairn: a small pile of flat stones with a strip of faded cloth tied to it; 8) a worn pair of small human sandals placed neatly side by side.
Canvas 1920x1080. {FLAT}, no ground shadow.""")

# ---- 3. Terreno
add("T1", "Terreno: todas as junções", "vale_terreno_01.png", "o chão e as paredes de todas as salas",
    ["assets/source/moldes/molde_terreno_01.png", "assets/source/ruinas_terreno_01.jpg"], f"""{STYLE}

{T}
- IMAGE 2 is a terrain that was already painted on this exact mask for another level. Copy HOW it is built: the same scale, the thick cap on every top, every grey shape filled exactly. Do NOT copy its bricks.

Task: paint IMAGE 1 again, filling every grey area with the BODY OF A FALLEN STONE GIANT: not masonry, not bricks. {KEEP}
Floor, wall and ceiling must look clearly DIFFERENT:
- FLOOR (the top of every shape, where a character walks): a thick pale cap of worn smooth stone skin, with short dry pale grass and lichen in the cracks. The top line is perfectly straight and level, exactly at the top of the grey shape. The grass may rise at most 6 px above it.
- WALLS (left and right sides): big carved folds of a stone robe, long vertical curves, cracked and weathered, here and there a thin line of worn gold trim.
- CEILINGS (undersides): the hollow underside of the folds, darker, with hanging dry roots.
- OUTER CORNERS: one rounded worn edge wrapping both faces. INNER CORNERS: dust and small stone chips gathered at the foot of the wall.
- DEEP INSIDE the big shapes: the stone gets darker the farther it is from the air, down to a dark grey-green black in the middle.
Same scale, light and style everywhere.
Output: same size and proportions as IMAGE 1 (3:2). No text, no grid lines, no border, no characters.""", True)
add("T2", "Terreno: variações", "vale_terreno_02.png", "para as retas longas não se repetirem",
    ["assets/source/moldes/molde_terreno_02.png", "vale_terreno_01.png"], f"""{STYLE}

{T}
- IMAGE 2 is the approved terrain of this level. Use EXACTLY its material, scale and colors.

Task: paint IMAGE 1, filling every grey area with that same stone giant's body. {KEEP}
Along the long straight edges make it VARIED, always at the same height and thickness, so any piece fits next to any other:
- floors: a wide crack, a bare smooth patch, a tuft of taller grass (at most 6 px above the line), three small gnaw marks;
- walls: a deep fold, a broken piece of gold trim, claw scratches;
- ceilings: longer roots, a missing chip.
Output: same size and proportions as IMAGE 1 (3:2). No text, no grid lines, no border, no characters.""")
add("T3", "Terreno: beirais", "vale_plataformas_01.png", "beirais e lajes",
    ["assets/source/moldes/molde_plataformas_01.png", "vale_terreno_01.png"], f"""{STYLE}

{T}
- IMAGE 2 is the approved terrain of this level: use exactly its material, colors and scale.

Task: paint IMAGE 1, keeping every grey shape exactly where it is and exactly the same size:
- The two tall grey columns at the left and right edges: plain walls like IMAGE 2, exactly as wide as the mask.
- The two ledges sticking out of the walls (a thin slab with a slanted part underneath): a flat fold of the stone robe; the slanted underside is a carved stone bracket. Paint the bracket ONLY inside the slanted grey part, never over the wall.
- The slab at the top center, with two thin dark bars above it: a slab of pale stone hanging from two thick old ropes (the two bars).
- The slab at the bottom center: a giant stone finger lying flat, its top worn level.
Every walkable top is perfectly straight and level. The magenta stays perfectly flat #FF00FF.
Output: same size and proportions as IMAGE 1 (3:2). No text, no grid lines, no border, no characters.""")

# ---- 4. Fundo
LAY = "SEAMLESS HORIZONTAL TILE: the left and right edges must continue each other exactly."
P = "No characters, no sky. 1920x1080. " + FLAT + "."
add("F1", "Fundo: muito longe", "vale_fundo_c1_muito_longe.png", "a Vila, a Torre do Sino e a Ponte, ao longe",
    ["assets/source/vila/vila_fundo_c1_muito_longe.jpg"], f"""{STYLE}

The attached image is the same landscape seen from the opposite side (from the village). Copy its light, haze and softness.
Paint the FARTHEST PARALLAX LAYER: across a deep misty valley, a distant highland with, very small, a closed village with a thin chapel tower, a lonely tall bell tower on its own hill, and one end of a long broken stone bridge. Very pale grey-green, almost the color of the sky, very low contrast, soft edges.
Composition: everything in the lower 40% of the image; the bottom 10% is a continuous pale band touching both side edges. {LAY}
{P}""", True)
add("F2", "Fundo: longe", "vale_fundo_c2_colossos.png", "outros Colossos caídos", ["vale_fundo_c1_muito_longe.png", "assets/source/visao/visao_v5_colossos_caidos.png"], f"""{STYLE}

Same style and horizon as the first image; the second shows the Colossi of this world.
Paint the SECOND PARALLAX LAYER: two or three GIGANTIC hooded stone Colossi fallen long ago, lying on their side and on their back like hills, grass growing on them: a shoulder, a hood, a hand open to the sky. Pale grey-green, a little more contrast than the far layer, still hazy. No fire, no cracks of light, no teal.
Composition: they rise from the bottom edge to at most 55% of the height, with wide gaps between them. No long flat tops that look like walkable platforms. {LAY}
{P}""", True)
add("F3", "Fundo: meio", "vale_fundo_c3_meio.png", "o corpo em que se anda", ["vale_fundo_c2_colossos.png"], f"""{STYLE}

Same style and horizon. Paint the MIDDLE PARALLAX LAYER: closer parts of one lying giant: long sloping folds of a stone robe like cliffs, a line of worn gold trim running through them, tall dry grass bending to the right in the wind. Grey-green, medium contrast, clearly less than the game's foreground.
Composition: rises from the bottom edge to at most 60%, in 3 groups with gaps. Only sloped, curved shapes, nothing flat. {LAY}
{P}""", True)
add("F4", "Fundo: perto", "vale_fundo_c4_perto.png", "logo atrás do jogador", ["vale_fundo_c3_meio.png"], f"""{STYLE}

Same style. Paint the NEAR PARALLAX LAYER, just behind the playable area: a few large DARK, almost silhouette shapes: tall dry grass, a broken stone finger pointing up, a runner's cairn with a strip of cloth in the wind. Dark grey-green, low detail, a faint pale rim of light on the upper-left edges.
Composition: everything stands on the bottom edge and stays in the lower 45%; at least half of the width is empty. No flat tops. {LAY}
{P}""")
add("F0", "Céu", "vale_fundo_c0_ceu.png", "o primeiro céu aberto do jogo", ["vale_fundo_c1_muito_longe.png"], f"""{STYLE}

Same world as the attached image. Paint ONLY THE SKY: the first open sky of the game, wide and pale, a high thin layer of cloud pulled into long streaks by the wind, all in the same direction (to the right); a colder grey at the top, bone-white light low on the horizon. Calm, immense, a little sad. The lower third is a hazy pale tone (it will be covered).
No sun, no birds, no mountains, no characters. 1920x1080, filled edge to edge. No text, no border.""", True)
add("F5", "Frente", "vale_fundo_c5_frente.png", "silhuetas perto da câmera", ["vale_fundo_c4_perto.png"], f"""{STYLE}

Paint THREE SEPARATE FOREGROUND SILHOUETTES, side by side with wide magenta gaps: (1) a big clump of tall dry grass bent to the right, on the bottom edge; (2) a hanging fold of stone robe with roots, coming down from the top edge; (3) a leaning broken stone finger on the bottom edge. VERY close to the camera: almost black, slightly out of focus, simple shapes.
{P}""")

# ---- 5. Gralha
add("G1", "Referência da Gralha de Cal", "gralha_referencia.png", "C1 e C6", ["assets/source/mariposa_referencia_01.jpg"], f"""{STYLE}

{CROW}

The attached image is another flying creature of this game: use it only for rendering style and scale. Create a 2D game character reference sheet of the "Lime Crow", the SAME bird three times side by side, same scale: 1) perched, wings folded, side view facing RIGHT; 2) flying, wings open, side view facing RIGHT; 3) the flying pose as a flat dark silhouette only.
Canvas 1536x512, the perched bird about 220 px tall. {FLAT}, no ground shadow.""", True)
B = "The bird's body stays at the same point of every frame."
A = ["gralha_referencia.png"]
strip("G2", "Pousada", "gralha_pousada_tira.png", "laço, antes de notar o jogador", A, CROW,
      ["perched, wings folded, head sunk between the shoulders.", "the same pose, the head turned a little, pecking at its own stone feathers.", "alert: neck stretched up, looking to the right, wings slightly open."], (512, 512), B)
strip("G3", "Voar", "gralha_voo_tira.png", "laço", A, CROW, ["wings high above the body.", "wings halfway down, body rising.", "wings fully down.", "wings halfway up, body sinking."], (512, 512), B, True)
strip("G4", "Mergulho: aviso e golpe", "gralha_mergulho_tira.png", "1–2 aviso (0,5 s), 3–4 mergulho", A, CROW,
      ["pulling back in the air, wings spread wide open, chest out.", "the same pose at its widest, a thin teal glint on the edge of the beak (parry cue).", "diving down to the right at 45 degrees, wings folded back, beak first like a chisel.", "the same dive, wings pressed tighter."], (512, 512), B, True)
strip("G5", "Dano e morte", "gralha_morte_tira.png", "1 dano; 2–5 morte", A, CROW,
      ["knocked back, wings twisted.", "falling, wings limp.", "hitting the ground, cracks across the body.", "broken into five or six pale stone pieces.", "only small white rubble and dust."], (512, 512), B)

# ---- 6. Carniceiro
add("C1", "Referência do Carniceiro de Pedra", "carniceiro_referencia.png", "C2 e C3", ["assets/source/oco_referencia_01.jpg"], f"""{STYLE}

{SCAV}

The attached image is another enemy of this game: use it only for rendering style and outline. Create a 2D game character reference sheet of the "Stone Scavenger", the SAME beast three times side by side, same scale, feet on the same baseline: 1) standing, side view facing RIGHT, mouth closed; 2) side view facing RIGHT, jaw wide open; 3) the first pose as a flat dark silhouette only.
Canvas 1920x512, the beast about 260 px tall and 420 px long. {FLAT}, no ground shadow.""", True)
B = "The beast is about 260 px tall and 420 px long when standing. Its feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered."
A = ["carniceiro_referencia.png", "uma tira já aprovada dele, da 3ª imagem em diante"]
Z = (640, 512)
strip("C2", "Roendo e parado", "carniceiro_parado_tira.png", "laço, antes de notar o jogador", A, SCAV, ["head down, gnawing at the stone ground.", "the same pose, jaw closed on the stone, neck tense.", "head raised, listening.", "head raised, body 4 px lower as if breathing."], Z, B)
strip("C3", "Andar", "carniceiro_andar_tira.png", "laço", A, SCAV, ["NEAR front leg reaching far forward, NEAR hind leg stretched far BACK; FAR front leg back, FAR hind leg forward under the belly.",
       "weight on the near front leg; the FAR hind paw is down, the NEAR hind paw lifts off the ground, knee bent.",
       "passing pose: near front leg vertical; the NEAR hind leg swings forward under the belly, paw in the air; far front paw in the air.",
       "the opposite of frame 1: FAR front leg reaching forward, FAR hind leg stretched back; NEAR front leg back, NEAR hind leg forward under the belly.",
       "the opposite of frame 2: weight on the far front leg, the FAR hind paw lifts off the ground.",
       "the opposite of frame 3: near front paw in the air, far hind leg swinging forward (loops with frame 1)."], Z, B, True)
strip("C4", "Duas mordidas rápidas", "carniceiro_mordida_tira.png", "1 aviso; 2 mordida; 3 aviso; 4 mordida", A, SCAV,
      ["neck pulled back, jaw opening, a thin teal glint on the teeth (parry cue).", "lunging forward, jaw snapped shut in front of him.", "neck pulled back to the other side, jaw opening again, the same teal glint.", "second lunge, jaw snapped shut lower."], Z, B, True)
strip("C5", "A pausa: rosna", "carniceiro_rosna_tira.png", "laço de 0,7 s, entre a segunda e a terceira mordida", A, SCAV,
      ["frozen after the bite, body low, jaw closed, staring ahead, front paws spread.", "the same pose with a tiny tremble of the shoulders and lips pulled back, only a very small difference."], Z, B, True)
strip("C6", "A terceira mordida", "carniceiro_terceira_tira.png", "1–2 aviso; 3–4 golpe", A, SCAV,
      ["the whole body rises on the hind legs, jaw wide open.", "the same pose at its highest, a strong teal glint across all the teeth (parry cue).", "falling forward with the whole weight, jaw closing.", "landed, jaw shut on the ground, front paws flat, stuck for a moment."], Z, B, True)
strip("C7", "Levou golpe", "carniceiro_dano_tira.png", "uma vez", A, SCAV, ["head knocked aside, stone chips on the shoulder lifting.", "bringing the head back."], Z, B)
strip("C8", "Postura quebrada", "carniceiro_atordoado_tira.png", "1–2 uma vez, 3–4 laço", A, SCAV, ["front legs giving way.", "chest on the ground, jaw hanging open.", "chest on the ground, head swaying to the left.", "the same, head swaying to the right (loops with frame 3)."], Z, B)
strip("C9", "Golpe de misericórdia: cai e levanta", "carniceiro_misericordia_tira.png", "1–3 cai, 4–6 levanta", A, SCAV,
      ["struck in the neck, head thrown back.", "rolling onto its side.", "lying on its side, still.", "lying on its side, one paw scratching the ground.", "pushing up on the front legs.", "standing low, head shaking."], Z, B)
strip("C10", "Morte", "carniceiro_morte_tira.png", "uma vez", A, SCAV, ["legs folding.", "falling on its side, the stone plates cracking apart.", "a broken heap, small crumbs of dull amber rolling out of the jaw.", "only grey rubble with three crumbs of amber."], Z, B)

# ---- 7 a 9. Sala C3, Peito Aberto (24/12)
FOLLOWER = """THE CHARACTER (keep identical in every image): the "Follower", a hollow apprentice of a running giant, human-sized. VERY thin and tall, the whole body leaning forward as if it were always about to fall into a run; long legs, short torso. Grey dry skin, an old short running robe in pale bone cloth with one thin worn gold trim, torn at the knees and stiff with dust, strips of cloth trailing from the shoulders. The feet are worn down to bare bone. The face is hidden by a plain cracked stone mask with two empty eye holes and NO glow. Exhausted and obedient, not aggressive. No weapon."""
MEMORY = """THE CHARACTER (keep identical in every image): the "Colossus Echo", the memory of a fallen giant: ONLY a torso, a bowed hooded head and ONE huge arm, rising out of the ground; no legs, no second arm (the other shoulder dissolves into light). Same people as the attached stone Colossi: hooded robe with thin gold trim, broad shoulder plate, big blunt fingers. Made of FADED, tired translucent teal-grey light, brighter at the outline, almost empty inside. The inside of the hood is empty."""
ST = ["seguidor_referencia.png", "uma tira já aprovada dele, da 3ª imagem em diante"]
SB = "The character is about 380 px tall. The feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the hips stay horizontally centered."
SZ = (512, 512)
add("SG1", "Referência do Seguidor", "seguidor_referencia.png", "C3 e o Cerco", ["assets/source/oco_referencia_01.jpg", "assets/source/vale/veloz_referencia.jpg"], f"""{STYLE}

{FOLLOWER}

IMAGE 1 is another enemy of this game: use it only for rendering style, outline and human scale. IMAGE 2 is the giant he follows: use it only for the cut of the robe and the gold trim. He is NOT made of light.
Create a 2D game character reference sheet of the "Follower", the SAME character three times side by side, same scale, feet on the same baseline: 1) standing, leaning forward, side view facing RIGHT; 2) full sprint, side view facing RIGHT; 3) the first pose as a flat dark silhouette only.
Canvas 1920x640, the character about 480 px tall. {FLAT}, no ground shadow.""", True)
strip("SG2", "Parado", "seguidor_parado_tira.png", "laço, antes de notar o jogador", ST, FOLLOWER, ["standing, leaning forward, arms hanging, weight on the near foot.", "the same, chest a little lower as if out of breath.", "the same, weight on the far foot.", "the same as frame 2 on the far foot (loops with frame 1)."], SZ, SB)
strip("SG3", "Aviso: raspa o pé", "seguidor_aviso_tira.png", "0,6 s: 1 agacha; 2–3 raspa três vezes", ST, FOLLOWER,
      ["crouching low like a sprinter, both hands almost touching the ground, a thin ORANGE rim of light on the bare foot bones (danger cue).", "the same crouch, the NEAR foot scraping BACK along the ground, same orange rim.", "the same crouch, the near foot brought FORWARD again, same orange rim."], SZ, SB, True)
strip("SG4", "Corrida", "seguidor_corrida_tira.png", "o golpe, laço", ST, FOLLOWER,
      ["contact: NEAR leg stretched far forward, FAR leg stretched far back, body leaning 45 degrees.", "NEAR leg bent under the body carrying the weight, FAR knee passing it.", "push-off: NEAR leg stretched far back, FAR knee high in front, both feet off the ground.",
       "the opposite of frame 1: FAR leg stretched far forward, NEAR leg stretched far back.", "the opposite of frame 2: FAR leg carrying the weight, NEAR knee passing it.", "the opposite of frame 3: FAR leg stretched far back, NEAR knee high in front, both feet off the ground (loops with frame 1)."],
      SZ, SB + " Check that the near leg and the far leg really swap places between frames 1-3 and 4-6.", True)
strip("SG5", "Bate na parede e fica tonto", "seguidor_tonto_tira.png", "1–2 uma vez; 3–4 laço de 1,5 s", ST, FOLLOWER,
      ["body crushed forward against an INVISIBLE vertical wall on his right, mask turned aside, arms flat against it (do not draw the wall).", "thrown one step back, arms open, head back.", "standing bent over, hands on the knees, head swaying to the left.", "the same, head swaying to the right (loops with frame 3)."], SZ, SB, True)
strip("SG6", "Levou golpe", "seguidor_dano_tira.png", "uma vez", ST, FOLLOWER, ["shoulder knocked back, head turned aside.", "leaning forward again."], SZ, SB)
strip("SG7", "Golpe de misericórdia: cai e levanta", "seguidor_misericordia_tira.png", "1–3 cai, 4–6 levanta", ST, FOLLOWER,
      ["struck in the chest, back arched.", "falling to his knees.", "lying on his side, still.", "lying on his side, one foot still moving as if running.", "pushing up on both hands.", "standing low, one hand on the ground."], (640, 512), SB)
strip("SG8", "Morte", "seguidor_morte_tira.png", "uma vez", ST, FOLLOWER, ["one last step, leg giving way.", "falling forward, arms loose.", "lying face down, one arm stretched ahead.", "only the empty robe and the broken stone mask in the dust."], (640, 512), SB)

ET = ["eco_colosso_referencia.png", "uma tira já aprovada dele, da 3ª imagem em diante"]
EZ = (768, 768)
EB = "The echo is about 640 px tall with the arm raised. The torso rises from the SAME ground line in every frame, 40 px above the bottom edge, fading out softly at the waist, and does not move sideways."
add("EC1", "Referência do Eco de Colosso", "eco_colosso_referencia.png", "C3, embaixo, à esquerda", ["assets/source/vale/vale_fundo_c2_colossos.jpg", "assets/source/vale/veloz_referencia.jpg"], f"""{STYLE}

{MEMORY}

IMAGE 1 shows the stone Colossi: use it for the hood, robe, shoulder plate and proportions. IMAGE 2 shows how echoes of light are painted in this game: use it for the light, but this one is older and more faded.
Create a 2D game character reference sheet of the "Colossus Echo", the SAME character twice side by side, same scale, side view facing RIGHT, same ground line: 1) the arm raised straight up, open palm turned to the sky, holding up a ceiling that is no longer there; 2) the arm resting on the ground, palm down.
Canvas 1536x768, the echo about 640 px tall in the first pose. {FLAT}, no ground shadow.""", True)
strip("EC2", "O gesto", "eco_colosso_gesto_tira.png", "laço lento: não ataca até levar um golpe", ET, MEMORY, ["palm to the sky, arm straight, holding.", "the arm sinks a little, elbow bending, head lower.", "the elbow at its lowest, shoulder trembling.", "pushing up again (loops with frame 1)."], EZ, EB, True)
strip("EC3", "O braço", "eco_colosso_braco_tira.png", "1–2 aviso de 0,9 s; 3–4 golpe", ET, MEMORY,
      ["the head turns down toward the viewer's right, the raised hand closes into a fist.", "the fist pulled back at its highest, a strong ORANGE rim of light on the knuckles (danger cue).", "the arm falling forward to the right.", "the fist flat on the ground in front of him, arm stretched."], EZ, EB, True)
strip("EC4", "Postura quebrada", "eco_colosso_atordoado_tira.png", "1–2 uma vez; 3–4 laço", ET, MEMORY, ["head thrown back, light flickering, thin cracks across the chest.", "the arm falls limp to the ground.", "torso bent over the arm, head hanging, swaying left.", "the same, swaying right (loops with frame 3)."], EZ, EB)
strip("EC5", "O fim do gesto", "eco_colosso_morte_tira.png", "uma vez: solta o teto devagar", ET, MEMORY, ["palm to the sky one last time.", "the hand opens and lets go, fingers relaxing, head rising.", "the arm lowers gently, the outline breaking into pale motes.", "only the hood and the hand still visible, fading.", "a few pale motes of light above the ground."], EZ, EB)

add("PA1", "A costela que vira ponte", "vale_costela_ponte.png", "C3: cai e fecha o vão de 14", ["assets/source/vale/vale_terreno_01.jpg", "assets/source/vale/vale_correia.jpg"], f"""{STYLE}

Use the attached images as reference for the stone and for the size of the detail (same world).
Create ONE single object: a giant stone RIB of a fallen Colossus, lying horizontally, seen exactly from the side. It is a bridge: the TOP edge is almost perfectly FLAT and straight from end to end (the player walks on it); the underside is gently curved like a real rib, thicker in the middle. Old bone-like stone, a few cracks, dry pale grass in two places, one broken end and one worn joint end.
Canvas 1920x512. The rib is 1792 px long and about 150 px thick at the middle, centered, touching neither edge of the canvas. {FLAT}.""", True)
add("PA2", "As costelas do Cerco", "vale_costelas_cerco.png", "C3: descem e fecham os dois lados durante as ondas", ["assets/source/vale/vale_costela_ponte.png"], f"""{STYLE}

The attached image is another rib of the same giant: same stone, same line, same amount of detail.
Create ONE single object: a GATE made of THREE giant stone ribs side by side, seen exactly from the side, coming down from the ceiling like a closing cage: vertical, slightly curved, each ending in a blunt worn point at the bottom, overlapping enough that nobody could pass between them. Dark sinew-like roots tie them together near the top. The top end is cut straight (it is hidden inside the ceiling).
Canvas 512x1024. The gate is 960 px tall and about 260 px wide, centered. {FLAT}.""", True)
add("PA3", "Decoração do peito", "vale_decoracao_peito.png", "C3, dentro do peito", ["assets/source/vale/vale_decoracao.jpg"], f"""{STYLE}

The attached image is the prop sheet of the same area: match its scale, line and stone exactly.
Create a prop sheet of 6 separate objects for the inside of a fallen giant's chest, in 2 rows of 3, side view, bottoms on the row baseline, nothing overlapping:
Row 1: 1) a broken rib stump rising from the floor; 2) a big fallen piece of a stone shoulder plate with worn gold trim; 3) a hardened puddle of dull amber on the floor, NO glow.
Row 2: 4) a curtain of dry roots hanging from above; 5) a heap of small ribs and rubble; 6) an old rope ladder hook and a torn strip of cloth left by someone who climbed here.
Canvas 1920x1024. {FLAT}.""")
add("PA4", "Fundo: dentro do peito", "vale_fundo_peito.png", "C3, atrás da parte de baixo", ["assets/source/vale/vale_fundo_c3_meio.jpg"], f"""{STYLE}

The attached image is the background of the same area seen from outside: same colors, same haze, same painting.
Create the background of the INSIDE of the giant's chest: a long, low hall made by rows of huge stone ribs curving from the ceiling to the floor, one behind another, fading into cool grey haze. Pale daylight falls through the gaps between the ribs. Far in the middle, very faint, a large dark rounded shape wrapped in roots: the heart. It has a barely visible dull amber tone, NO glow.
Low contrast and lighter than the playable layer, no strong outlines, no objects that look like platforms, no characters. The left and right edges must match so the image can repeat horizontally.
Canvas 2048x768, the painting fills the whole canvas. No text, no border.""", True)

# ---- 10. Sala C4, Leito do Veloz (24/12): o chefe, a Investida e o Fragmento VI
VR = ["assets/source/vale/veloz_referencia.jpg"]
VT = VR + ["uma tira já aprovada dele pequeno, da 2ª em diante"]
SMALL = "He is now HUMAN-SIZED: about 380 px tall when standing. The feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the hips stay horizontally centered."
VS = (512, 512)
LIMB = """This is ONE LIMB of a giant about to enter the screen, seen huge and close. Same translucent teal-white light, same worn gold trim. The limb is sharp and bright at the hand or foot and dissolves into loose streaks of light where it leaves the picture, so the cut end never shows a hard edge."""
add("VL1", "O pé do gigante", "veloz_chefe_pe.png", "C4, fase 1: três passos", VR, f"""{STYLE}

{VELOZ}

{LIMB}
Paint TWO versions side by side, same size, wide magenta gap, pure side view, toes pointing RIGHT: his bare foot and leg up to the knee.
1) COMING DOWN: heel first, toes raised.
2) PLANTED: the whole foot flat on the ground line, the leg straight above it, carrying his weight.
Canvas 2048x1280, the foot about 620 px long. {FLAT}, no ground, no shadow, no dust.""", True)
add("VL2", "A mão que varre", "veloz_chefe_varre.png", "C4, fase 1: a mão que varre a pista", VR, f"""{STYLE}

{VELOZ}

{LIMB}
Paint TWO versions side by side, same size, wide magenta gap, pure side view, fingers pointing RIGHT: his forearm lying along the ground.
1) READY: the hand rests on its edge, fingers slightly curled, the wrist pulled back.
2) SWEEPING: the hand flat and open, palm forward like a broom, fingers spread, the forearm stretched low behind it.
Canvas 2560x768, the hand about 420 px tall. {FLAT}, no ground, no shadow.""", True)
add("VL3", "A palma", "veloz_chefe_palma.png", "C4, fase 1: a palma, com a mão que fica presa", VR, f"""{STYLE}

{VELOZ}

{LIMB}
Paint THREE versions side by side, same size, wide magenta gaps: his forearm coming straight DOWN from above, seen from the side.
1) RAISED: the open hand high, palm facing down, fingers spread.
2) STRUCK: the palm flat on the ground line, wrist bent.
3) STUCK: the same hand with the fingers sunk into cracks and curled, the forearm trembling and dimmer.
Canvas 2560x1024, the hand about 520 px wide. {FLAT}, no ground, no shadow, no debris.""", True)
strip("VL4", "Pequeno: parado e corrida", "veloz_peq_corrida_tira.png", "C4, fase 2: 1 parado; 2 a 5 corrida (laço)", VR, VELOZ,
      ["standing still, barely: chest forward, weight on the front foot, arms loose, as if stopping hurt.",
       "running, contact: the NEAR leg stretched far ahead, the FAR leg stretched far behind.",
       "running, the NEAR leg bent under the body carrying the weight, the FAR knee passing it.",
       "the opposite of frame 2: the FAR leg stretched far ahead, the NEAR leg stretched far behind.",
       "the opposite of frame 3: the FAR leg carrying the weight, the NEAR knee passing it (loops with frame 2)."], VS, SMALL, True)
strip("VL5", "Pequeno: avisos e golpes", "veloz_peq_golpes_tira.png", "C4, fase 2: 1 agacha; 2–3 punho; 4–5 freada", VT, VELOZ,
      ["crouched like a sprinter about to start, fingertips on the ground, a thin ORANGE rim of light on the near foot (danger cue).",
       "one step, the NEAR fist pulled back beside the ribs, a thin bright TEAL glint on the knuckles (parry cue).",
       "the same fist thrown straight forward, the whole body behind it.",
       "skidding to a stop, both feet forward, body leaning far back, one arm pulled behind, the same teal glint on that hand.",
       "still skidding, the arm swept across in front of him at waist height."], VS, SMALL, True)
strip("VL6", "Pequeno: tonto e atordoado", "veloz_peq_tonto_tira.png", "C4, fase 2: 1 bate na parede; 2–3 tonto (laço)", VT, VELOZ,
      ["running straight into an invisible wall on the RIGHT: shoulder and cheek crushed against it, one knee up.",
       "stumbling back, head low, one hand on the forehead, body swaying to the left.",
       "the same, swaying to the right (loops with frame 2)."], VS, SMALL)
strip("VL7", "O fim: tropeça, ajoelha, estende a mão", "veloz_peq_fim_tira.png", "C4, depois da luta; o quadro 5 fica esperando o jogador", VT, VELOZ,
      ["trying to run one more time, the legs weak, the body falling ahead of the feet.",
       "tripping, both arms forward to catch himself.",
       "down on both knees, both hands on the ground, head hanging.",
       "kneeling upright, breathing, looking for the first time at someone in front of him.",
       "kneeling on one knee, the NEAR arm stretched to the right with the open palm UP, offered. Tired and calm. This frame matters most."], VS, SMALL, True)
add("VL8", "Medalhão da Investida", "habilidade_investida.png", "tela da habilidade e inventário", ["assets/sprites/world/cavernas/habilidade_garra.png", "assets/source/vale/veloz_referencia.jpg"], f"""{STYLE}

IMAGE 1 is another ability emblem of this game: copy its rendering, its weight and how much of the canvas it fills. IMAGE 2 is only for the light and the gold trim.
One emblem, centered: a bare foot of pale teal light at the instant it leaves the ground, long straight streaks of light behind it, a broken ring of worn gold around it that the foot has just run through. Readable at 48 px. No text.
Canvas 1024x1024. {FLAT}.""", True)
add("VL9", "Fragmento da Chama VI", "fragmento_chama_6.png", "C4, em cima do joelho; inventário", ["assets/sprites/world/cavernas/fragmento_chama_2.png"], f"""{STYLE}

The attached image is another Fragment of the same White Flame: same family, same size, same white-gold core, but a DIFFERENT piece.
One fragment, centered: a small white-gold flame held inside a chip of pale kneecap stone worn smooth on one side, as if something had run past it for centuries. A few thin teal streaks all lean to the LEFT.
Canvas 1024x1024. {FLAT}.""")
PLAYER = ["a folha de sprites do Eco-Vagante que você usou nas outras tiras dele"]
strip("VL10", "O Eco-Vagante na Investida", "player_investida_tira.png", "1–2 carrega (laço); 3–4 corre (laço); 5 freia", PLAYER,
      "THE CHARACTER: the player character exactly as in the attached sheet: same proportions, same dark hooded cloak, same blade, same teal light. Do not redesign anything.",
      ["crouched low, one hand on the ground, blade held back, a thin teal light gathering under the feet.",
       "the same crouch, a little lower, the light brighter, the cloak starting to pull backwards.",
       "running flat out, body almost horizontal, blade pointing forward, cloak stretched straight behind.",
       "the same run with the legs swapped, the same height (loops with frame 3).",
       "stopping, both feet forward, body leaning back, cloak thrown ahead."], VS,
      "He is about 260 px tall when standing. The feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the hips stay horizontally centered.", True)

# As tiras da Investida com as outras duas armas (a VL10 veio com a espada)
for code, arm, file, held in (("VW1", "Machado de Asper", "machado", "the heavy two-handed AXE from the attached sheet, held low behind the body with both hands on the shaft"),
        ("VW2", "Lâminas Gêmeas", "laminas", "the TWO short TWIN BLADES from the attached sheet, one in each hand, points backwards")):
    strip(code, "O Eco-Vagante na Investida, com %s" % arm, "ecovagante_%s_investida_tira.png" % file, "1–2 carrega (laço); 3–4 corre (laço); 5 freia",
          ["assets/source/ecovagante_investida_tira.jpg", "assets/sprites/player/ecovagante_%s_sheet.png" % file],
          "THE CHARACTER: IMAGE 1 is the exact strip to redo: keep the same five poses, the same proportions, cloak, teal light and frame layout. IMAGE 2 is the same character with his other weapon. Change ONLY the weapon: he now carries %s." % held,
          ["crouched low, weapon held back, a thin teal light gathering under the feet.",
           "the same crouch, a little lower, the light brighter, the cloak starting to pull backwards.",
           "running flat out, body leaning far forward, weapon trailing, cloak stretched straight behind.",
           "the same run with the legs swapped, the same height (loops with frame 3).",
           "stopping, both feet forward, body leaning back, cloak thrown ahead."], (400, 400),
          "He is about 325 px tall when standing. The feet stand on the SAME ground line in every frame, 22 px above the bottom edge.")

# Já chegaram (estão no jogo: tools/levels/vale/processar_arte.py). O texto delas fica aqui e sai do .md, que só mostra o
# que falta. REDO: chegou, mas vale refazer.
DONE = ("VZ", "VL", "VP", "P", "T", "F", "G", "C", "SG", "EC")
REDO = {}
todo = [i for i in items if i[0] in REDO or not i[0].startswith(DONE)]
md = ["""# Prompts de arte: Vale dos Colossos (só o que falta)

> Arquivo **gerado** por `tools/art/gen_prompts_vale.py`: para mudar um prompt, edite lá e rode de novo. O que já chegou sai
> daqui sozinho. Layout: `docs/01_game_design/layout_vale.md`; inimigos: `inimigos_vale.md`.

**Falta: %d.** Já chegaram e estão no jogo: %d.

**Como usar**
- Um prompt = uma imagem. O bloco já vem completo: copie inteiro e cole.
- **Anexe as imagens da linha "Anexe", na ordem.** Salve em `assets/source/vale/` com o nome indicado, ou me mande aqui.

**As VW** não têm pressa: enquanto não chegam, com o machado e com as Lâminas a Investida usa a pose do dash.

**Ainda sem prompt:** o Sedento, o Gorm e o Titã. Saem quando a sala de cada um for a próxima.

**Sons que faltam:** `prompts_audio.md`, blocos VP, VG, VC, VS, VE, VK, VV e VI.""" % (len(todo), len(items) - len(todo))]
for code, title, file, star, where, attach, prompt in todo:
    att = " · ".join("%d. %s" % (i + 1, "`%s`" % a if a.endswith((".png", ".jpg")) else a) for i, a in enumerate(attach))
    md.append("\n---\n\n## %s. %s: `%s`\n\nNo jogo: %s.\n**Anexe:** %s\n\n```\n%s\n```" % (code, title, file, where, att, prompt))
OUT.write_text("\n".join(md) + "\n")
missing = [a for i in items for a in i[5] if a.startswith("assets/") and not (ROOT / a).exists()]
print(len(items), "prompts; anexos que não existem:", missing)
