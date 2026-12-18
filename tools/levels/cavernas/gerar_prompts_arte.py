# Gera docs/05_ai_handoffs/prompts_arte_cavernas.md: um prompt por tira (o gerador de imagens faz uma tira por vez).
# Uso (na raiz do projeto): python3 tools/levels/cavernas/gerar_prompts_arte.py docs/05_ai_handoffs/prompts_arte_cavernas.md
# Para mudar um prompt, mude aqui e rode de novo: cada bloco repete o guia de estilo e a descrição do personagem.
import sys
OUT = sys.argv[1]

STYLE = """STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view."""

def rules(n, scale, ground, extra=""):
    return (f"FRAME RULES: exactly {n} frames, each 512x512 (strip total {n*512}x512), left to right with no gaps and no borders. "
            f"{scale} {ground} Same scale in every frame. {extra}"
            "Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).").replace("  ", " ")

CHARS = []

def char(**k):
    CHARS.append(k)

# ---------------------------------------------------------------- Golem
char(
 title="Golem de Cristal", key="golem",
 desc='THE CHARACTER (keep identical in every image): a "Crystal Golem", an old stone hauler of a ruined underground crystal laboratory. Wide and LOW silhouette (wider than tall), heavy body of dark mineral-brown and cold-grey rock, short thick legs, a small dim teal eye-slit in a head sunk between the shoulders. Pale teal crystals grow out of its BACK like a broken ridge. Its RIGHT ARM ends in a huge club of pale teal crystal, like a mace grown out of the rock. Slow, patient, tool-like: it does not look angry, it looks like it is still doing a job nobody asked for.',
 scale="The golem is about 260 px tall and 340 px wide when standing.",
 ground="Its feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered.",
 ref="A single full-body reference image of the golem standing still, pure side view facing RIGHT, 512x512.",
 strips=[
  ("idle", 2, "laço", "parado, respirando", ["standing still, weight low.", "the same pose, the body sunk 4 px lower, as if breathing (loops with frame 1)."]),
  ("walk", 4, "laço", "andando devagar", ["heavy step forward with the left leg, body leaning.", "passing pose, body at its highest point.", "heavy step forward with the right leg, the crystal club swinging slightly.", "passing pose again (the loop returns to frame 1)."]),
  ("turn", 3, "uma vez", "virando (é lento: o player passa por trás)", ["still facing right, shoulders starting to twist toward the viewer.", "body facing the viewer (three-quarter front), the club dragging on the ground.", "almost facing LEFT, the last frame before the game flips the sprite."]),
  ("windup", 2, "uma vez, depois segura o quadro 2", "aviso do golpe (0,12 s: tem de ser muito visível)", ["the crystal arm jerks UP behind the head, the body leaning back.", "the arm at its highest, the edges of the crystal club flashing bright TEAL (a crack of light)."]),
  ("slam", 2, "uma vez", "a pancada no chão", ["the club comes down in front of the golem, mid-swing, the body thrown forward.", "the club smashes into the ground in front of it and SINKS in, rock shards flying up."]),
  ("stuck", 2, "laço (1,4 s)", "preso: costas expostas", ["the club stuck in the ground, the golem pulling at it with its whole body, back crystals toward the viewer side.", "the same pull, leaning a little further back (loops with frame 1)."]),
  ("shake", 3, "uma vez", "sacode as costas (resposta aos pogos)", ["the golem hunches down, the back crystals glowing ORANGE.", "it shakes violently, the back crystals bright orange, crystal shards bursting upward from the back.", "it settles back down, the glow fading."]),
  ("hurt", 2, "uma vez", "levou golpe", ["a small recoil: head and shoulders pushed back, chips of rock breaking off.", "back to almost the normal pose."]),
  ("stun", 4, "1–2 uma vez, 3–4 em laço", "postura quebrada (atordoado)", ["the guard breaks: the body jolts back, the club thrown out to the side.", "it slumps forward, the club resting on the ground, the eye-slit dimmed.", "dazed: slumped, swaying slightly to the left.", "dazed: slumped, swaying slightly to the right."]),
  ("death", 4, "uma vez", "morte", ["big cracks open across the body, teal light leaking out.", "the legs give way, the golem drops to its knees.", "the rock body crumbles, the crystal club breaks off.", "a low pile of rubble and broken crystal on the ground."]),
 ])

# ---------------------------------------------------------------- Eco Retido
char(
 title="Eco Retido", key="eco_retido",
 desc='THE CHARACTER (keep identical in every image): an "Echo Retained", the ghost of a laboratory ASSISTANT whose memory was cut out and turned into crystal. A translucent, pale teal-white figure with NO face (a smooth hood-like blur where the face would be). It wears a long work APRON in aged off-white and LONG GLOVES up to the elbows, and holds a short crystal SCALPEL in its right hand. It floats a little above the ground, the lower robe fading into mist. Thin, slightly hunched, repeating the same gestures.',
 scale="The figure is about 300 px tall from the top of the hood to the end of the mist.",
 ground="The end of the mist floats 60 px above the bottom edge in every frame, and the body stays horizontally centered.",
 ref="A single full-body reference image of the ghost floating still, pure side view facing RIGHT, 512x512.",
 note="O corte falso (o eco) **não precisa de tira**: o jogo desenha a tira do corte de novo, mais transparente e com contorno teal. O \"aparecer\" é a tira do \"sumir\" de trás para a frente.",
 strips=[
  ("float", 4, "laço", "flutuando", ["floating, the scalpel held low.", "the body drifts 6 px up.", "the body at its highest, the apron swaying.", "the body drifts back down (loops with frame 1)."]),
  ("windup", 2, "uma vez, segura o quadro 2", "aviso do corte (0,4 s)", ["the scalpel rises above the shoulder.", "the scalpel held HIGH, its edge glowing bright TEAL, the body leaning back."]),
  ("cut", 3, "uma vez", "o corte", ["the arm sweeps down diagonally, mid-cut.", "the cut ends low in front of the body, arm fully extended.", "recovery: the arm comes back to the chest."]),
  ("fade", 3, "uma vez", "sumindo (o jogo toca ao contrário para aparecer)", ["the figure starts to come apart at the edges into mist.", "half of the figure is mist, the apron still visible.", "only a faint teal haze where the figure was."]),
  ("hurt", 2, "uma vez", "levou golpe", ["the figure flickers and bends back, its outline breaking for a moment.", "back to almost the normal pose."]),
  ("stun", 4, "1–2 uma vez, 3–4 em laço", "atordoado (depois do parry no corte verdadeiro)", ["the body jolts back, the scalpel arm flung wide.", "it sags, head hanging, the scalpel pointing at the ground.", "dazed: hanging in the air, tilted slightly left, outline faint.", "dazed: the same, tilted slightly right."]),
  ("death", 4, "uma vez", "morte", ["the figure arches back, the scalpel slipping from the glove.", "it unravels into long drifting teal threads.", "only the apron and the gloves remain, falling.", "a few teal threads and the small scalpel lying on the ground line."]),
 ])

# ---------------------------------------------------------------- Prisma
char(
 title="Prisma Vigia", key="prisma",
 desc='THE CHARACTER (keep identical in every image): a "Prism Sentinel", a tall guardian crystal of a ruined underground laboratory. A slim six-sided prism of pale teal crystal, about three times as tall as it is wide, set on a small base of worn grey stone with dull gold fittings. In the middle of the prism, a round LENS like a big glass eye. It does not move: only the lens changes.',
 scale="The prism with its base is about 360 px tall and 120 px wide.",
 ground="The base stands on the SAME ground line in every frame, 40 px above the bottom edge, horizontally centered.",
 ref="A single reference image of the prism sentinel, pure side view, 512x512.",
 note="O feixe é desenhado pelo jogo: **não peça o raio** nas tiras. O Prisma não tem postura, por isso não tem tira de atordoado.",
 strips=[
  ("idle", 2, "laço", "parado", ["the lens dim, a soft teal glint.", "the lens glint moved slightly (loops with frame 1)."]),
  ("charge", 4, "uma vez", "carregando o feixe (0,8 s)", ["the lens starts to fill with ORANGE light.", "the lens half orange, light seeping into the crystal around it.", "the lens bright orange, the whole prism tinted warm.", "the lens almost white-orange, glowing hard."]),
  ("fire", 2, "laço enquanto atira", "atirando", ["the lens flares white-orange at full strength.", "the same, the flare slightly smaller (loops with frame 1)."]),
  ("pulse", 3, "uma vez", "pulso de perto", ["the lens blinks orange.", "a ring of orange light bursts out around the whole prism.", "the ring fades, the lens dims."]),
  ("hurt", 2, "uma vez", "levou golpe", ["a thin crack appears on the prism, the lens flickers.", "back to normal, the crack still faintly visible."]),
  ("break", 4, "uma vez", "quebra (morte)", ["cracks spread across the whole prism.", "the lens shatters into pieces.", "the prism splits and falls apart.", "only the stone base remains, with crystal shards around it on the ground."]),
 ])

# ---------------------------------------------------------------- Lapidário
char(
 title="Lapidário (mini-chefe)", key="lapidario",
 desc='THE CHARACTER (keep identical in every image): "the Lapidary", an old Oracle who cut memories out of people with two blades, the way someone cuts a gem. Tall and THIN, a long workshop robe in dark mineral brown with the sleeves tied back, a leather apron, a jeweler\'s LENS (loupe) strapped over one eye glinting worn gold, grey skin, a calm and precise posture. He holds TWO SHORT CRYSTAL BLADES of pale teal, one in each hand.',
 scale="He is about 330 px tall standing.",
 ground="His feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and his hips stay horizontally centered.",
 ref="A single full-body reference image of the Lapidary standing in guard, pure side view facing RIGHT, 512x512.",
 strips=[
  ("idle", 2, "laço", "em guarda", ["standing in guard, both blades low, the loupe glinting.", "the same, shoulders slightly lower (loops with frame 1)."]),
  ("walk", 4, "laço", "andando", ["a measured step with the left foot, blades low.", "passing pose.", "a measured step with the right foot.", "passing pose again."]),
  ("cut_windup", 2, "uma vez, segura o quadro 2", "aviso dos cortes", ["both blades rise to the chest.", "both blades raised to one side, their edges flashing bright TEAL."]),
  ("cut_a", 3, "uma vez", "corte rápido com a lâmina da frente", ["the front blade slashes forward, mid-cut.", "the cut ends, arm extended.", "the arm returns to guard."]),
  ("cut_b", 3, "uma vez", "corte rápido com a lâmina de trás", ["the back blade slashes forward in the opposite direction, mid-cut.", "the cut ends, arm extended across the body.", "the arm returns to guard."]),
  ("cut_final", 3, "uma vez", "4º corte, mais pesado", ["both blades pulled far back, the body coiled.", "both blades swing forward together in a wide cut.", "the follow-through, body leaning forward."]),
  ("thrust_windup", 2, "uma vez, segura o quadro 2", "aviso da estocada (NÃO aparável)", ["he steps back, both blades pointing forward.", "crouched low, both blades pointing forward and glowing ORANGE."]),
  ("thrust", 3, "uma vez", "a estocada longa", ["he lunges forward, body almost horizontal, blades leading.", "the lunge at full reach.", "he skids to a stop, still leaning forward."]),
  ("exposed", 2, "laço (0,8 s)", "parado de costas depois da estocada", ["standing with his BACK turned to where he came from, catching his breath, blades low.", "the same, shoulders rising (loops with frame 1)."]),
  ("x_hold", 3, "1 uma vez, 2–3 em laço (tempo variável)", "X segurado (aparável)", ["the blades come together in front of the face.", "blades crossed in an X in front of the face, trembling, glowing teal.", "the same X, the glow slightly stronger."]),
  ("x_cut", 3, "uma vez", "o X solta", ["the blades open outward in an X-shaped slash.", "the slash at full width, arms wide.", "recovery to guard."]),
  ("carve", 3, "uma vez", "corta o teto (as lascas caem)", ["he looks up, blades lowered.", "he slashes UPWARD at the ceiling with both blades.", "arms high, the blades above his head."]),
  ("backstep", 3, "uma vez", "pulo para trás", ["he crouches, ready to jump back.", "in the air, jumping backward, blades held close.", "landing, back in guard."]),
  ("hurt", 2, "uma vez", "levou golpe", ["a small recoil, the head turned away.", "back to almost the guard pose."]),
  ("stun", 4, "1–2 uma vez, 3–4 em laço", "atordoado", ["the guard breaks: the body jolts back, the blades flung wide.", "he sags on one knee, the blades touching the ground.", "dazed: on one knee, head lowered, swaying slightly left.", "dazed: the same, swaying slightly right."]),
  ("death", 5, "uma vez", "morte", ["he staggers, the loupe falling from his eye.", "he drops to his knees.", "the blades slip from his hands.", "he bows forward, kneeling, hands open.", "the same kneeling pose, still, the two blades lying on the ground in front of him."]),
 ])

# ---------------------------------------------------------------- Mão do Cristal Vivo
char(
 title="Cristal Vivo: a mão", key="cristal_vivo_mao",
 desc='THE CHARACTER (keep identical in every image): the GIANT HAND of "the Living Crystal", a colossal mass of pale teal crystal. The hand comes down from above: the arm enters from the TOP edge of the frame, the palm and four long jagged crystal fingers point DOWN. Dark veins of trapped memories inside the crystal.',
 scale="The hand fills about 420 px of height, from the top edge down to the fingertips.",
 ground="The fingertips stop 40 px above the bottom edge (except where the frame says the fingers sink in), horizontally centered.",
 ref="A single reference image of the giant crystal hand hanging from above, side view, 512x512.",
 strips=[
  ("hover", 2, "laço", "seguindo o player", ["the hand hanging still, fingers slightly open.", "the same, fingers slightly closed (loops with frame 1)."]),
  ("warn", 2, "uma vez, segura o quadro 2", "aviso (0,15 s)", ["the fingers curl, the hand rising a little.", "the fingers glowing bright ORANGE at the tips."]),
  ("slam", 2, "uma vez", "a pancada", ["the hand rushing down, mid-fall.", "the fingers smashing into the ground, crystal shards flying sideways."]),
  ("stuck", 2, "laço (1,2 s)", "presa no chão (dá para bater nela)", ["the fingers sunk into the ground, cracks on the knuckles.", "the same, the hand trembling as it pulls (loops with frame 1)."]),
 ])

def strip_prompt(c, s):
    name, n, loop, what, frames = s
    lines = [STYLE, "", c["desc"], "",
             f"Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of {n} frames, {'pure side view' if c['key'] in ('prisma', 'cristal_vivo_mao') else 'pure side view facing RIGHT'}:"]
    for i, f in enumerate(frames, 1):
        lines.append(f"Frame {i}: {f}")
    lines.append(rules(n, c["scale"], c["ground"]))
    return "\n".join(lines)

def ref_prompt(c):
    return "\n".join([STYLE, "", c["desc"], "",
        c["ref"] + " " + c["scale"] + " " + c["ground"] + " Flat solid magenta (#FF00FF) background. No ground shadow, no text."])

out = []
w = out.append
w("""# Prompts de arte: Cavernas de Cristal (inimigos, chefes, cenário, itens, visão)

**Status:** a gerar. Hoje tudo nas Cavernas é **desenhado em código** (provisório, legível): os inimigos em
`scripts/enemy/cavernas_*_visuals.gd`, o cenário em `scripts/world/cavernas_*.gd`, os ícones em
`assets/sprites/world/cavernas/`. Cada arte que chegar substitui uma dessas peças.

**Um prompt = uma imagem.** O gerador faz uma tira por vez, então cada ação tem o seu prompt. Cada bloco já está
**completo** (guia de estilo + descrição do personagem + quadros + regras): é só copiar o bloco inteiro e colar.

**Ordem para cada personagem:**
1. gere primeiro a **referência** (uma imagem parada). É ela que fixa o visual;
2. em cada tira, **anexe a referência** (e, a partir da 2ª tira, uma tira já aprovada, para manter a escala);
3. salve em `assets/source/` com o nome indicado (`<personagem>_<ação>_tira.png`) e me avise: eu corto, monto a
   folha e ligo no jogo. Pode mandar aos poucos: cada tira entra sozinha, e o que faltar continua provisório.

**Se o gerador errar** o número de quadros ou a escala, gere de novo a mesma tira: não tente consertar pedindo
"mais um quadro" na mesma conversa (ele costuma mudar o personagem).

**Regras comuns (da art_bible):** teal = eco e golpe **aparável**; laranja = golpe **não aparável**; fundo magenta
liso (#FF00FF); quadros de 512 × 512, sem espaço entre eles; pés sempre na mesma linha de chão; nada de efeito
desenhado (faíscas, rastros, estrelas): o jogo desenha os efeitos.

**Quantas imagens:** Golem 11, Eco Retido 8, Prisma 7, Lapidário 17, mão do Cristal Vivo 5, corpo e núcleo do Cristal
Vivo 6, cenário 11, itens 2, visão 4. Prioridade: os três inimigos comuns > Lapidário > Cristal Vivo > cenário.

---
""")
sec = 1
for c in CHARS:
    w(f"## {sec}. {c['title']}\n")
    if c.get("note"):
        w(c["note"] + "\n")
    w(f"### {sec}.0 Referência: `{c['key']}_referencia.png`\n")
    w("Gere esta primeiro. Nada para anexar.\n")
    w("```\n" + ref_prompt(c) + "\n```\n")
    for j, s in enumerate(c["strips"], 1):
        name, n, loop, what, frames = s
        w(f"### {sec}.{j} {what.capitalize()}: `{c['key']}_{name}_tira.png`\n")
        att = f"`{c['key']}_referencia.png`" + ("" if j == 1 else f" + uma tira já aprovada deste personagem")
        w(f"{n} quadros, no jogo: **{loop}**. Anexe {att}.\n")
        w("```\n" + strip_prompt(c, s) + "\n```\n")
    sec += 1

# ---------------------------------------------------------------- imagens únicas
def single(title, file, how, prompt):
    w(f"### {title}: `{file}`\n")
    if how: w(how + "\n")
    w("```\n" + prompt + "\n```\n")

w(f"## {sec}. Cristal Vivo: corpo e núcleo\n")
w("O corpo é uma imagem grande e parada atrás da arena (o jogo faz ele pulsar e rachar aos poucos). O núcleo é colocado\npor cima, no buraco do meio. O **reflexo do Vagante** não precisa de arte nova: o jogo usa a folha do Eco-Vagante com\num brilho de cristal por cima.\n")
BODY = 'THE CHARACTER: "the Living Crystal", a colossal mass of pale teal crystal growing from the floor of a round underground crystal chamber. A fan of huge jagged crystal spires, the tallest in the middle. Dark veins of trapped memories inside the crystal. In the middle, a round SOCKET where a glowing core sits: leave the socket EMPTY and dark (the core is a separate image).'
for k, (f, d) in enumerate([
    ("cristal_vivo_corpo.png", "The crystal mass intact, quiet, beautiful and cold."),
    ("cristal_vivo_corpo_rachado.png", "The same crystal mass, same shape and size, now CRACKED: long cracks across the spires with ORANGE light leaking through (second phase)."),
    ("cristal_vivo_corpo_quebrado.png", "The same crystal mass, same shape and size, SHATTERED: spires broken in half, pieces on the ground, no light inside, only a faint teal haze."),
], 1):
    how = "Gere esta primeiro." if k == 1 else "Anexe `cristal_vivo_corpo.png` (mesma forma e tamanho)."
    single(f"{sec}.{k} Corpo ({['inteiro','fase 2','vencido'][k-1]})", f, how,
        STYLE + "\n\n" + BODY + "\n\n" + d + " Front view (the boss faces the player), centered, the base of the mass on the bottom edge. Image 1536x1024. Flat solid magenta (#FF00FF) background. No characters, no text.")
CORE = 'A round core of spectral TEAL light, like a heart of glass with faint memories swirling inside, about 200 px wide, centered.'
for k, (f, d) in enumerate([
    ("cristal_vivo_nucleo_fechado.png", "CLOSED: the core is dim, covered by curved plates of crystal that close over it like an eyelid."),
    ("cristal_vivo_nucleo_aberto.png", "OPEN: the plates pulled back, the core bright and exposed."),
    ("cristal_vivo_nucleo_atordoado.png", "STUNNED: the plates open, the core flickering with a white-gold glow."),
], 4):
    how = "Anexe `cristal_vivo_nucleo_fechado.png` (mesmo tamanho)." if k > 4 else "Gere esta primeiro do núcleo."
    single(f"{sec}.{k} Núcleo ({['fechado','aberto','atordoado'][k-4]})", f, how,
        CORE + " " + d + " Stylized hand-painted 2D game art, soft glow. Image 512x512. Flat solid BLACK background (it will be added as light). No text.")
sec += 1

w(f"## {sec}. Cenário\n")
w("Os tiles têm 32 × 32 px no jogo; peça grande (128 × 128 por tile) e eu reduzo. Uma folha por material.\n")
TILE = "Tile sheet for a 2D side-scrolling dark fantasy game, stylized hand-painted, readable, seamless edges. Each tile 128x128 px, arranged in a grid with no gaps: top edge, left edge, right edge, inner fill, top-left corner, top-right corner, bottom edge, and a variation of the inner fill (8 tiles, 4 columns x 2 rows, total 512x256). Underground crystal caves inside ruined laboratories of an ancient order of Oracles. Palette: cold greys, faded black, dark mineral brown, pale teal crystal. Flat solid magenta (#FF00FF) background behind the tiles. No text."
for k, (f, t, d) in enumerate([
    ("cavernas_tiles_rocha.png", "Rocha", "MATERIAL: cave rock in cold grey and mineral brown with thin pale teal crystal veins."),
    ("cavernas_tiles_lisa.png", "Parede lisa (Garra)", "MATERIAL: POLISHED WALL, smooth dark stone, slightly shiny, with three diagonal CLAW scratches every few tiles (it marks a wall that can be climbed). It must look clearly different from the normal rock."),
    ("cavernas_tiles_cristal.png", "Cristal grosso (Investida)", "MATERIAL: THICK CRYSTAL, translucent pale teal blocks, chunky and faceted, clearly breakable by a charge."),
    ("cavernas_tiles_gelo.png", "Gelo negro", "MATERIAL: BLACK ICE, blue-white ice over dark stone, matte, NO teal."),
    ("cavernas_tiles_espelho.png", "Teto espelhado", "MATERIAL: MIRROR CEILING, strips of tarnished silver mirror set in dark stone, with faint reflections."),
], 1):
    single(f"{sec}.{k} {t}", f, "", TILE + "\n" + d)
k = 6
for f, t, d in [
    ("cavernas_fundo_longe.png", "Fundo de longe", "FAR layer: deep cave darkness with huge faint silhouettes of crystal spires in dark teal. Full background, NO magenta."),
    ("cavernas_fundo_meio.png", "Fundo do meio", "MIDDLE layer: dark stone pillars and abandoned laboratory scaffolding, worktables and wooden mine beams, in cold grey. Flat solid magenta (#FF00FF) where it is empty."),
    ("cavernas_fundo_perto.png", "Fundo de perto", "NEAR layer: hanging crystal stalactites from the top edge and crystal clusters on the bottom edge, dark, with pale teal edges. Flat solid magenta (#FF00FF) where it is empty."),
]:
    single(f"{sec}.{k} {t}", f, "Anexe a camada já aprovada, para manter o estilo." if k > 6 else "",
        "Parallax background layer for a 2D side-scrolling dark fantasy game, 1920x1080, painterly, dark, muted cold palette, seamless left and right edges (it repeats horizontally). Underground crystal caves inside ruined laboratories of an ancient order of Oracles.\n" + d + " No characters, no text.")
    k += 1
for f, t, d in [
    ("cavernas_deco_cristais.png", "Cristais", "4 items: a small crystal cluster growing from the floor, a medium one, a large one, and a cluster hanging from the ceiling (pointing down)."),
    ("cavernas_deco_laboratorio.png", "Laboratório", "4 items: a toppled stone workbench, glass jars with crystallized fog inside, a broken brass lens on a stand, a pile of crystal shards."),
    ("cavernas_deco_criptas.png", "Criptas", "4 items: a crystal coffin standing upright in a stone niche with a blurred human silhouette inside (no face), the same coffin cracked, a stone lectern with an engraved rune, a small offering bowl with dried flowers."),
]:
    single(f"{sec}.{k} Decoração: {t}", f, "",
        "Decoration sprites for a 2D side-scrolling dark fantasy game, stylized hand-painted, pure side view, readable silhouettes. Palette: cold greys, faded black, dark mineral brown, worn gold, pale teal crystal light. " + d + " Each item in its own 512x512 cell, left to right, no gaps (total 2048x512), resting on a ground line 40 px above the bottom edge (the hanging one touches the top edge). Flat solid magenta (#FF00FF) background. No text.")
    k += 1
sec += 1

w(f"## {sec}. Itens\n")
w("Os provisórios estão em `assets/sprites/world/cavernas/` (desenhados por mim): a arte final só troca o arquivo.\n")
single(f"{sec}.1 Garra (medalhão da habilidade)", "garra_medalhao.png", "",
    "Round medallion icon for an ability in a dark fantasy game, 512x512: \"THE CLAW\", three deep diagonal claw marks of spectral teal light carved into a polished dark stone disc, with a thin worn-gold rim. Stylized hand-painted, readable at small size. Flat solid BLACK background. No text.")
single(f"{sec}.2 Fragmento da Chama II", "fragmento_chama_2.png", "",
    "Key item icon for a dark fantasy game, 512x512: \"FRAGMENT OF THE WHITE FLAME\", a jagged shard of pale teal crystal with a small WHITE-GOLD flame burning inside it, as if trapped. Soft glow, stylized hand-painted, readable at small size. Flat solid BLACK background. No text.")
sec += 1

w(f"## {sec}. Visão das Cavernas (4 quadros): `assets/cutscenes/visao/visao_cavernas_*.png`\n")
w("Mesmo jeito da visão das Ruínas: cada quadro é uma pintura que **cobre a tela** (sem magenta). Os nomes são os que\no jogo já procura; enquanto não existem, aparece o provisório. A partir do 2º, anexe o 1º para manter o estilo.\n")
VIS = "Painterly cinematic frame for a dark fantasy game, 1920x1080, dark and melancholic, muted cold palette lit by spectral teal crystal light, soft focus at the edges. No text, no logos.\n"
for k, (f, d) in enumerate([
    ("visao_cavernas_1_bancadas.png", "An underground laboratory of Oracles in long robes, bent over stone workbenches, carefully drawing glowing threads of memory out of sleeping people and sealing them into small crystals. Quiet, clinical, sad."),
    ("visao_cavernas_2_pedra.png", "Shelves upon shelves of small memory crystals, thousands of them, each with a faint scene trapped inside; a single Oracle's gloved hand placing one more on the shelf."),
    ("visao_cavernas_3_crescendo.png", "The crystals have grown together into one huge living mass that fills the hall, swallowing the shelves and the benches; its teal core pulsing like a heart."),
    ("visao_cavernas_4_o_que_nao_para.png", "One lone Oracle, alone in the dark at a bench, still cutting and storing memories, unable to stop, the crystal mass creeping over his shoulders."),
], 1):
    single(f"{sec}.{k} Quadro {k}", f, "", VIS + d)

open(OUT, "w").write("\n".join(out))
