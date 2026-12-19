# Gera os prompts de arte das Cavernas em três documentos (um prompt = uma imagem; o gerador faz uma tira por vez):
#   docs/05_ai_handoffs/prompts_arte_cavernas_cenario.md   terreno (moldes novos de caverna), travas, fundo, decoração
#   docs/05_ai_handoffs/prompts_arte_cavernas_inimigos.md  inimigos e chefes, uma tira por ação
#   docs/05_ai_handoffs/prompts_arte_laminas.md            a arma (Lâminas Gêmeas)
# Uso (na raiz do projeto): python3 tools/levels/cavernas/gerar_prompts_arte.py
# Para mudar um prompt, mude aqui e rode de novo: cada bloco repete o guia de estilo e a descrição.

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

# ================================================================ montagem dos 3 documentos
DOCS = "docs/05_ai_handoffs/"

def block(w, title, file, how, prompt):
    w(f"### {title}: `{file}`\n")
    if how:
        w(how + "\n")
    w("```\n" + prompt + "\n```\n")

COMMON_HOW = """**Um prompt = uma imagem.** O gerador faz uma imagem (ou tira) por vez. Cada bloco já está **completo**
(guia de estilo + descrição + o que desenhar + regras de tamanho): copie o bloco inteiro e cole, sem montar nada.

**Se o gerador errar** o tamanho, o número de quadros ou a forma, gere de novo do zero numa conversa nova: pedir
"conserta" na mesma conversa costuma mudar o desenho.

Salve em `assets/source/cavernas/` com o nome indicado e me avise: eu corto, monto e ligo no jogo. Pode mandar aos
poucos: cada imagem entra sozinha, e o que faltar continua com o desenho provisório."""

# ---------------------------------------------------------------- 1. cenário
SCENE = """STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look."""

CAVE_MATERIAL = """THE MATERIAL — NATURAL CAVE ROCK (not a building): no bricks, no blocks, no mortar lines, no carved or cut stone, no straight edges.
- FLOORS (the top of a shape, where the character walks): packed dark earth and flat worn rock with small pebbles and a few thin teal crystal veins; a slightly lighter walking surface, kept FLAT.
- WALLS (the sides of a shape): rough cold-grey rock in uneven natural layers (strata), cracks, mineral-brown stains, small crystal buds growing in the cracks.
- CEILINGS (the bottom of a shape, with air below): darker rock with small drip stones (short stalactites) that stay INSIDE the grey area.
- The INSIDE of big shapes: dark rock fading toward faded black, low detail."""

MOLD_RULES = """TEMPLATE RULES: the FIRST attached image is a template: GREY = solid rock, MAGENTA = empty air. Paint the rock over EVERY grey area following its outline EXACTLY. The outline is already irregular on purpose: do NOT straighten it, do NOT add, remove or move rock, do NOT paint anything on the magenta. The result must have exactly the same size as the template and the magenta must stay flat solid magenta (#FF00FF) in exactly the same places. No grid lines, no text, no shadow or glow on the magenta."""

def scene_doc() -> str:
    out = []
    w = out.append
    w("""# Prompts de arte: Cavernas de Cristal — cenário (terreno, travas, fundo e decoração)

**Status:** a gerar. Hoje o cenário das Cavernas é provisório (o tileset das Ruínas escurecido e peças desenhadas em
código: `scripts/world/cavernas_*.gd`). Inimigos e chefes: `prompts_arte_cavernas_inimigos.md`. A arma:
`prompts_arte_laminas.md`.

""" + COMMON_HOW + """

## Por que moldes novos
Nas Ruínas e no Santuário o terreno é **construído**: blocos retos, juntas, quinas a 90 graus. Na caverna a rocha é
**natural**: paredes e tetos tortos, saliências e gotejos. O jogo continua montando o chão com peças que se encaixam
(o "dual grid" das Ruínas), então os moldes novos são **irregulares por dentro de cada peça e exatos nas bordas
entre as peças**: qualquer peça encaixa com qualquer vizinha, sem costura. O **chão** quase não ondula (é onde o
player pisa); paredes e teto ondulam bastante.

Os moldes estão em `assets/source/moldes/cavernas/` (gerados por `tools/levels/cavernas/moldes_cavernas.py`). Os
arquivos `_guia` (grade azul, faixa amarela onde se pisa) são **só para você entender**: não anexe na IA.

## Ordem
1. **T0, a amostra do material** (sem molde): fixa o visual da rocha. Todo o resto anexa ela.
2. **T1** (todas as junções): sozinho já troca o terreno das 8 salas.
3. T2, T3, T4 (variações, plataformas, travas), depois o fundo e a decoração.

Confira antes de salvar cada terreno: o magenta continua no mesmo lugar (ponha lado a lado com o molde); os pisos
(amarelo no guia) estão retos; nada de tijolo ou bloco cortado.

---

## 1. Terreno
""")
    block(w, "T0 Amostra do material (sem molde)", "cavernas_material_amostra.png", "Gere esta primeiro. Nada para anexar.",
          SCENE + "\n\n" + CAVE_MATERIAL + "\n\nPaint a MATERIAL SAMPLE: a wide cross-section of a cave, 1536x768: a flat rock floor along the bottom third, a rough rock wall rising on the left, a low overhanging rock ceiling across the top with a few short stalactites, a few small pale teal crystals growing in the cracks. Pure side view, like a slice of the cave seen from the side. Everything that is not rock is flat solid magenta (#FF00FF). No characters, no text.")
    block(w, "T1 Todas as junções (a principal)", "cavernas_terreno_01.png",
          "Anexe, nesta ordem: 1) `assets/source/moldes/cavernas/molde_cavernas_terreno_01.png` 2) `cavernas_material_amostra.png`.\n\n"
          "**Atenção (1ª tentativa, 18/12):** a IA desenhou uma cena nova (chão em bacia, blocos em outros lugares) em vez de "
          "pintar o molde, e isso não serve: o jogo corta a imagem em peças de 128 px. Se acontecer de novo, use o modo de "
          "**editar imagem** sobre o próprio molde (em vez de gerar uma imagem nova) e confira lado a lado com o molde antes de salvar.",
          SCENE + "\n\n" + CAVE_MATERIAL + "\n\n" + MOLD_RULES + "\nThe SECOND attached image is the approved material sample: use the same rock, colors and brushwork. This is a TILESET SHEET, not a scene: the game cuts it into 128x128 pieces, so every grey shape must stay exactly where it is, even if the picture as a whole does not look like a natural cave. Image size 1536x1024.")
    block(w, "T2 Variações (chão, teto, paredes e miolo)", "cavernas_terreno_02.png",
          "Anexe, nesta ordem: 1) `molde_cavernas_terreno_02.png` 2) `cavernas_material_amostra.png` 3) `cavernas_terreno_01.png` (já aprovado).",
          SCENE + "\n\n" + CAVE_MATERIAL + "\n\n" + MOLD_RULES + "\nThe SECOND attached image is the material sample and the THIRD is an approved painted template: match them exactly in rock, colors and brushwork, but vary the details (different cracks, pebbles and crystal buds) so the repeated pieces do not look identical. This is a TILESET SHEET, not a scene: the game cuts it into 128x128 pieces, so every grey shape must stay exactly where it is, even if the picture as a whole does not look like a natural cave. Image size 1536x1024.")
    block(w, "T3 Plataformas: saliência de rocha, viga da mina e prancha", "cavernas_plataformas_01.png",
          "Anexe, nesta ordem: 1) `molde_cavernas_plataformas_01.png` 2) `cavernas_material_amostra.png`.",
          SCENE + "\n\n" + CAVE_MATERIAL + "\n\n" + MOLD_RULES + """
What each grey shape is:
- the two tall shapes on the left and right edges: rough cave rock walls;
- the shape coming out of the LEFT wall (upper left): a natural ROCK LEDGE growing out of the wall, flat on top, its underside tapering irregularly back into the wall;
- the thin bar on the RIGHT (middle) with a diagonal under it: an old WOODEN MINE BEAM fixed into the right wall, flat on top, held by a diagonal wooden BRACE that goes down into the wall; dark weathered wood, rusty iron brackets and nails;
- the thin bar at the bottom with two vertical posts: a wooden mine PLANK walkway on two wooden POSTS that go down to the ground; same old wood.
The tops of the ledge, the beam and the plank are where the character walks: keep them flat. Image size 1536x1024.""")
    block(w, "T4 Travas: parede lisa, cristal grosso, gelo negro e teto espelhado", "cavernas_travas_01.png",
          "Anexe, nesta ordem: 1) `molde_cavernas_travas_01.png` 2) `cavernas_material_amostra.png`. Estas quatro são blocos que o jogador precisa **reconhecer de longe** (cada uma pede uma habilidade).",
          SCENE + "\n\n" + MOLD_RULES + """
Each grey rectangle is a special block that must look clearly DIFFERENT from the normal cave rock of the attached sample:
- the tall narrow one on the left (1 x 4 tiles): a POLISHED SMOOTH WALL: smooth pale-grey stone, slightly shiny, with three deep diagonal CLAW scratches every tile (the sign that it can be climbed with claws). It repeats vertically: its top and bottom edges must match so it can be stacked;
- the block in the middle (2 x 3 tiles): THICK CRYSTAL: a chunky, faceted, translucent pale teal crystal block with darker cracks inside, clearly breakable by a charge;
- the flat one at the bottom right (4 x 1 tiles): BLACK ICE floor: blue-white ice over dark stone, matte, NO teal; its top is flat (the character walks on it);
- the flat one at the top right (4 x 1 tiles): a MIRROR CEILING: strips of tarnished silver mirror set into dark rock, facing down, with faint reflections.
The flat ones repeat horizontally: their left and right edges must match. Image size 1536x640.""")

    w("## 2. Fundo (parallax): 6 camadas\n")
    w("""Seis camadas, como em todo cenário (`art_bible.md`), reinterpretadas para um lugar **fechado**: no lugar do céu, a
parede de rocha do fundo; no lugar do horizonte, o grande vazio da caverna. Gere na ordem da tabela, cada uma numa
conversa nova, anexando as que já estão prontas (o estilo e a luz ficam iguais).

| Camada | O que tem | Anda com a câmera |
|---|---|---|
| C0 | parede de rocha do fundo (faz o papel do céu) | quase parada |
| C1b | o grande vazio da caverna, brilho teal fraco lá no fundo | muito pouco |
| C1 | formações de cristal gigantes na névoa | pouco |
| C2 | andaimes da mina e bancadas do laboratório | médio |
| C3 | rochas e estalactites próximas, quase pretas | quase como o mundo |
| C4 | frente: estalactites e cristais passando na frente do player (opcional) | mais rápido que o mundo |

**Regra de ouro: o fundo não pode competir com o chão.** Quanto mais longe, mais claro, mais azulado e com menos
contraste; nada de superfície reta e horizontal nas C2 e C3 que pareça plataforma (rocha torta, andaime inclinado).
**Todas repetem na horizontal e na vertical** (as bordas de cima e de baixo também se encaixam): o Poço (K3) tem 4
telas de altura e a Descida (K8), 3,5, e sem céu o fundo aparece acima e abaixo do player.\n""")
    LAYER = "Parallax background layer for a 2D side-scrolling game, 1920x1080, painterly. It must TILE SEAMLESSLY in both directions: the left edge continues into the right edge AND the top edge continues into the bottom edge (it repeats horizontally and vertically). Pure side view, no perspective floor. "
    for k, (code, f, t, d, how) in enumerate([
        ("C0", "cavernas_fundo_c0_parede.png", "Parede do fundo (o céu da caverna)",
         "BACK WALL layer, the farthest: the far rock wall of an enormous cave, filling the WHOLE image: soft, very dark blue-grey rock with large vague natural shapes (folds, cracks, faint strata), almost no detail, very low contrast, a few tiny faint teal glints like distant crystals. It must stay calm behind everything. Full image, NO magenta.",
         "Gere esta primeiro. Nada para anexar."),
        ("C1b", "cavernas_fundo_c1b_vazio.png", "O grande vazio",
         "VERY FAR layer, in front of the back wall: the great hollow of the cave: huge, very distant rock masses and columns framing a deep dark void; deep inside the void, a faint soft teal glow, as if a crystal heart were beating far below. Extremely pale and low contrast (lighter than everything in front of it), no black, no detail, softly blurred. Flat solid magenta (#FF00FF) where you can see the back wall through it (big gaps between the rock masses).",
         "Anexe `cavernas_fundo_c0_parede.png`."),
        ("C1", "cavernas_fundo_c1_cristais.png", "Cristais ao longe",
         "FAR layer: giant crystal formations seen through a thin mist: enormous pale teal crystal spires and clusters rising from below and hanging from above, some broken, at different heights, with large gaps between groups. Pale, bluish, low contrast, softly blurred, a soft inner teal glow. Flat solid magenta (#FF00FF) in the gaps.",
         "Anexe `cavernas_fundo_c0_parede.png` e `cavernas_fundo_c1b_vazio.png`."),
        ("C2", "cavernas_fundo_c2_mina.png", "Mina e laboratório",
         "MIDDLE layer: old mine scaffolding and the abandoned laboratories of the Oracles carved into the rock: leaning wooden scaffolds and ladders, rope pulleys, a stone balcony with worktables, glass vats with crystals, rock pillars. Medium cold grey with a blue tint, more detail than the far layers but still lighter and less contrasted than the game's ground. Nothing flat and horizontal that could look like a walkable platform: tilted beams, broken planks, crooked rock. Groups spread out with large gaps. Flat solid magenta (#FF00FF) where it is empty.",
         "Anexe `cavernas_fundo_c0_parede.png`, `cavernas_fundo_c1_cristais.png`."),
        ("C3", "cavernas_fundo_c3_rochas.png", "Rochas de perto",
         "NEAR layer: big dark rock formations close to the viewer: stalactites hanging from above, rock spurs and crystal clusters rising from below, mostly along the top and bottom of the image, almost black (silhouettes) with thin pale teal rim light on the edges. The middle band of the image stays mostly empty. No flat horizontal surfaces. Flat solid magenta (#FF00FF) where it is empty.",
         "Anexe `cavernas_fundo_c2_mina.png`."),
        ("C4", "cavernas_fundo_c4_frente.png", "Frente (opcional)",
         "FOREGROUND layer, passes IN FRONT of the character: only a few elements, far apart: two or three long dark stalactites hanging from the top edge and one or two dark crystal clusters at the bottom edge, pure near-black silhouettes with a very thin teal rim light, slightly blurred (very close to the camera). At least 80% of the image is empty: flat solid magenta (#FF00FF).",
         "Anexe `cavernas_fundo_c3_rochas.png`."),
    ]):
        block(w, f"{code} {t}", f, how, SCENE + "\n\n" + LAYER + d + " No characters, no text.")

    w("## 3. Decoração\n")
    w("Cada folha tem 4 peças lado a lado, em células de 512 × 512, apoiadas numa linha de chão 40 px acima da borda de baixo (o que pende do teto encosta na borda de cima). Visão lateral pura.\n")
    DECO = " Each item in its own 512x512 cell, left to right, no gaps (total 2048x512), standing on a ground line 40 px above the bottom edge (hanging items touch the top edge instead). Pure side view, readable silhouettes. Flat solid magenta (#FF00FF) background. No shadow, no text."
    for k, (f, t, d) in enumerate([
        ("cavernas_deco_cristais.png", "Cristais", "4 crystal clusters of pale teal crystal growing out of dark rock: small (about 120 px tall), medium (220 px), large (360 px), and one HANGING from the ceiling, pointing down."),
        ("cavernas_deco_mina.png", "Mina", "4 mine props: a small rusty ore CART on a short piece of rail, a wooden support FRAME (two posts and a beam across the top, about 380 px tall), a pile of broken crystal ore, an old LANTERN hanging from a hook (touching the top edge)."),
        ("cavernas_deco_laboratorio.png", "Laboratório", "4 laboratory props of the Oracles: a toppled stone WORKBENCH, glass JARS with crystallized fog inside, a broken brass LENS on a tall stand, a VAT of dark stone with crystals growing around something you cannot quite see."),
        ("cavernas_deco_criptas.png", "Criptas", "4 crypt props: an upright crystal COFFIN in a stone niche with a blurred human silhouette inside (no face), the same coffin CRACKED and empty, a small stone offering BOWL with dried flowers, a stone LECTERN with an open book turned to crystal."),
    ], 1):
        block(w, f"D{k} {t}", f, "", SCENE + "\n\n" + d + DECO)
    block(w, "D5 Cristal que repete vozes", "cavernas_cristal_que_fala.png",
          "2 quadros: calado e falando (o jogo troca quando o player chega perto e mostra a frase).",
          SCENE + "\n\nA single \"ECHO CRYSTAL\": a slim cluster of three pale teal crystals, about 220 px tall, growing from a small mound of dark rock; inside the biggest crystal a faint blurred human shape, like a memory trapped in glass. Two frames side by side, each 512x512 (total 1024x512), standing on a ground line 40 px above the bottom edge, same position in both: Frame 1: QUIET: the crystal dim, the shape inside barely visible. Frame 2: SPEAKING: the crystal glowing bright teal from inside, the shape inside clearer, as if it were saying something. Flat solid magenta (#FF00FF) background. No text, no sound waves.")
    block(w, "D6 Pilar de cristal (arena do Cristal Vivo)", "cavernas_pilar.png",
          "3 quadros: inteiro, rachado (a mão bateu) e quebrado (só a base). O jogador se esconde atrás dele do feixe.",
          SCENE + "\n\nA thick PILLAR of pale teal crystal growing from the floor, about 1.5 times as tall as a man (about 420 px) and 120 px wide, faceted, solid-looking. Three frames side by side, each 512x512 (total 1536x512), the base on a ground line 40 px above the bottom edge in all three: Frame 1: INTACT. Frame 2: CRACKED: big cracks, a few chips missing. Frame 3: BROKEN: only a jagged stump about 100 px tall and shards on the ground. Flat solid magenta (#FF00FF) background. No text.")
    block(w, "D7 Portão de cristal (Mina)", "cavernas_portao_de_cristal.png",
          "2 quadros: fechado e se desfazendo (quando o Lapidário cai). Serve também para a tranca da arena.",
          SCENE + "\n\nA GATE made of raw crystal that grew across a narrow rock passage: a vertical wall of jagged pale teal crystal, 1 tile wide and 4 tiles tall (about 128 x 512 px), filling the opening from floor to ceiling. Draw ONLY the crystal: NO rock ceiling, NO floor, NO walls (the game already has them): the crystal touches the top and the bottom edges of each frame. Two frames side by side, each 256x512 (total 512x512): Frame 1: CLOSED, solid. Frame 2: CRUMBLING: cracking apart into falling shards, half transparent. Flat solid magenta (#FF00FF) everywhere else. No text.")
    TOMB = 'THE TOMB (keep identical in every image): the grave of a young apprentice in an abandoned crystal mine. A low rectangular stone coffin-box of worn grey stone, about 3 tiles long and knee-high, with a plain heavy lid. Simple, humble, cared for: no skulls, no ornaments. (The headstone is a separate image already in the game.)'
    for k, (t, f, d, how) in enumerate([
        ("Coberto de cristal (Lapidário vivo)", "tumulo_coberto.png", "The whole coffin is buried under a jagged mass of raw pale teal crystal that grew over it; its outline can only be guessed through the translucent crystal. The crystal mass is a bit larger than the coffin (about 420 px wide).", "Gere esta primeiro."),
        ("Aberto (Lapidário vencido)", "tumulo_aberto.png", "The crystal has shattered away: a few broken teal shards on the ground around it. The lid is closed. Leave the top of the lid EMPTY (the blades are a separate image placed on top by the game).", "Anexe `tumulo_coberto.png`."),
        ("Vazio (lâminas tomadas)", "tumulo_vazio.png", "No crystal. The heavy lid has slid off to the RIGHT and rests tilted, one end on the edge of the box and the other end on the ground, showing the dark empty inside of the box.", "Anexe `tumulo_aberto.png`."),
    ], 8):
        block(w, f"D{k} Túmulo da aprendiz: {t}", f, how, SCENE + "\n\n" + TOMB + "\n\n" + d + " Pure side view. The coffin is about 300 px wide; centered in a 512x256 image, standing on a ground line 20 px above the bottom edge. Flat solid magenta (#FF00FF) background. No characters, no shadow, no text.")

    w("## 4. Ícones e a visão da área\n")
    w("Os ícones provisórios estão em `assets/sprites/world/cavernas/`. A visão: cada quadro cobre a tela (sem magenta); os nomes são os que o jogo já procura em `assets/cutscenes/visao/`.\n")
    block(w, "I1 Garra (medalhão da habilidade)", "garra_medalhao.png", "",
          SCENE + "\n\nRound medallion icon for an ability, 512x512: \"THE CLAW\", three deep diagonal claw marks of spectral teal light carved into a polished dark stone disc, with a thin worn-gold rim. Readable at small size. Flat solid BLACK background. No text.")
    block(w, "I2 Fragmento da Chama II", "fragmento_chama_2.png", "",
          SCENE + "\n\nKey item icon, 512x512: \"FRAGMENT OF THE WHITE FLAME\", a jagged shard of pale teal crystal with a small WHITE-GOLD flame burning inside it, as if trapped. Soft glow, readable at small size. Flat solid BLACK background. No text.")
    for k, (f, d) in enumerate([
        ("visao_cavernas_1_bancadas.png", "An underground laboratory of Oracles in long robes, bent over stone workbenches, carefully drawing glowing threads of memory out of sleeping people and sealing them into small crystals. Quiet, clinical, sad."),
        ("visao_cavernas_2_pedra.png", "Shelves upon shelves of small memory crystals, thousands of them, each with a faint scene trapped inside; a single Oracle's gloved hand placing one more on the shelf."),
        ("visao_cavernas_3_crescendo.png", "The crystals have grown together into one huge living mass that fills the hall, swallowing the shelves and the benches; its teal core pulsing like a heart."),
        ("visao_cavernas_4_o_que_nao_para.png", "One lone Oracle, alone in the dark at a bench, still cutting and storing memories, unable to stop, the crystal mass creeping over his shoulders."),
    ], 1):
        block(w, f"V{k} Visão, quadro {k}", f, "A partir do 2º, anexe o 1º (mesmo estilo)." if k > 1 else "",
              SCENE + "\n\nPainterly cinematic frame, 1920x1080, soft focus at the edges, lit by spectral teal crystal light. " + d + " No text, no logos.")
    return "\n".join(out)

# ---------------------------------------------------------------- 2. inimigos
def enemies_doc() -> str:
    out = []
    w = out.append
    w("""# Prompts de arte: Cavernas de Cristal — inimigos e chefes (uma tira por ação)

**Status:** a gerar. Hoje os inimigos são desenhados em código (`scripts/enemy/cavernas_*_visuals.gd`). Cenário:
`prompts_arte_cavernas_cenario.md`. A arma: `prompts_arte_laminas.md`.

""" + COMMON_HOW + """

**Ordem para cada personagem:** primeiro a **referência** (uma imagem parada, que fixa o visual); em cada tira,
**anexe a referência** e, a partir da 2ª, uma tira já aprovada do mesmo personagem (para manter a escala).

**Regras comuns:** teal = golpe **aparável**; laranja = golpe **não aparável**; fundo magenta liso (#FF00FF); quadros
de 512 × 512 sem espaço entre eles; pés sempre na mesma linha de chão; nada de efeito desenhado (faíscas, rastros,
estrelas): o jogo desenha os efeitos. Prioridade: Golem, Eco Retido, Prisma > Lapidário > Cristal Vivo.

---
""")
    sec = 1
    for c in CHARS:
        w(f"## {sec}. {c['title']}\n")
        if c.get("note"):
            w(c["note"] + "\n")
        block(w, f"{sec}.0 Referência", f"{c['key']}_referencia.png", "Gere esta primeiro. Nada para anexar.", ref_prompt(c))
        for j, s in enumerate(c["strips"], 1):
            name, n, loop, what, frames = s
            att = f"`{c['key']}_referencia.png`" + ("" if j == 1 else " + uma tira já aprovada deste personagem")
            block(w, f"{sec}.{j} {what[0].upper() + what[1:]}", f"{c['key']}_{name}_tira.png",
                  f"{n} quadros, no jogo: **{loop}**. Anexe {att}.", strip_prompt(c, s))
        sec += 1
    w(f"## {sec}. Cristal Vivo: corpo e núcleo\n")
    w("O corpo é uma imagem grande e parada atrás da arena (o jogo faz ele pulsar e rachar). O núcleo vai por cima, no\nburaco do meio. O **reflexo do Vagante** não precisa de arte nova: o jogo usa a folha do Eco-Vagante com um brilho de\ncristal por cima.\n")
    BODY = 'THE CHARACTER: "the Living Crystal", a colossal mass of pale teal crystal growing from the floor of a round underground crystal chamber. A fan of huge jagged crystal spires, the tallest in the middle. Dark veins of trapped memories inside the crystal. In the middle, a round SOCKET where a glowing core sits: leave the socket EMPTY and dark (the core is a separate image).'
    for k, (f, d, t) in enumerate([
        ("cristal_vivo_corpo.png", "The crystal mass intact, quiet, beautiful and cold.", "inteiro"),
        ("cristal_vivo_corpo_rachado.png", "The same crystal mass, same shape and size, now CRACKED: long cracks across the spires with ORANGE light leaking through (second phase).", "fase 2"),
        ("cristal_vivo_corpo_quebrado.png", "The same crystal mass, same shape and size, SHATTERED: spires broken in half, pieces on the ground, no light inside, only a faint teal haze.", "vencido"),
    ], 1):
        block(w, f"{sec}.{k} Corpo ({t})", f, "Gere esta primeiro." if k == 1 else "Anexe `cristal_vivo_corpo.png` (mesma forma e tamanho).",
              STYLE + "\n\n" + BODY + "\n\n" + d + " Front view (the boss faces the player), centered, the base of the mass on the bottom edge. Image 1536x1024. Flat solid magenta (#FF00FF) background. No characters, no text.")
    CORE = 'A round core of spectral TEAL light, like a heart of glass with faint memories swirling inside, about 200 px wide, centered.'
    for k, (f, d, t) in enumerate([
        ("cristal_vivo_nucleo_fechado.png", "CLOSED: the core is dim, covered by curved plates of crystal that close over it like an eyelid.", "fechado"),
        ("cristal_vivo_nucleo_aberto.png", "OPEN: the plates pulled back, the core bright and exposed.", "aberto"),
        ("cristal_vivo_nucleo_atordoado.png", "STUNNED: the plates open, the core flickering with a white-gold glow.", "atordoado"),
    ], 4):
        block(w, f"{sec}.{k} Núcleo ({t})", f, "Gere esta primeiro do núcleo." if k == 4 else "Anexe `cristal_vivo_nucleo_fechado.png` (mesmo tamanho).",
              STYLE + "\n\n" + CORE + " " + d + " Image 512x512. Flat solid BLACK background (it will be added as light). No text.")
    return "\n".join(out)

# ---------------------------------------------------------------- 3. a arma
WEAPON_STYLE = STYLE.replace("Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.",
                             "Accent: spectral teal (#3FE0D0-ish) for the crystal of the blades and the character's eyes and chest rune.")
BLADES = 'THE WEAPON (keep identical in every image): "the TWIN BLADES", a PAIR of short crystal blades, one for each hand. Each blade is a slim, slightly curved shard of pale teal crystal about as long as a forearm (blade 2.5x the length of the grip), translucent at the edge and denser at the spine, with a short grip wrapped in dark-brown leather and a small, simple worn-gold guard. Made for an apprentice: light, precise, a little worn (small chips on the edges). Both blades are the same; one is a mirror of the other.'
HERO = 'THE CHARACTER: the Eco-Vagante from the attached reference sheet (same hooded armored wanderer, same cloak, same proportions). In this strip he holds THE TWIN BLADES instead of his sword: one short crystal blade in each hand.'
HERO_STRIPS = [
    ("idle", 4, "laço", "parado em guarda", ["guard stance: knees bent, the front blade held forward at chest height, the back blade low and reversed along the forearm.", "the same, breathing: shoulders slightly lower.", "the same as frame 1.", "the same, the blades turning a little in the hands (loops with frame 1)."]),
    ("combo_1", 3, "uma vez", "golpe 1: corte rápido com a lâmina da frente", ["a quick horizontal cut forward with the front blade, mid-swing.", "the cut ends, front arm extended.", "back to guard."]),
    ("combo_2", 3, "uma vez", "golpe 2: corte com a lâmina de trás", ["the back blade swings forward across the body, mid-swing, the body turning.", "the cut ends, the back arm extended across.", "back to guard, now with the other blade in front."]),
    ("combo_3", 3, "uma vez", "golpe 3: corte de baixo para cima", ["both knees bent, the front blade low.", "a rising diagonal cut, from the hip to above the head.", "recovery."]),
    ("combo_4", 3, "uma vez", "golpe 4: estocada dupla", ["both blades pulled back to the hips.", "both blades thrust forward together, arms straight.", "recovery."]),
    ("combo_5", 4, "uma vez (o fim do combo; o dash pode cancelar a partir do quadro 3)", "golpe 5: giro com as duas lâminas", ["he turns his back for an instant, both blades out wide.", "a full spin, both blades sweeping around at chest height.", "the spin ends facing forward, arms crossed in front.", "recovery to guard, a little off balance."]),
    ("heavy", 5, "uma vez", "golpe pesado: avança ~2 tiles cortando", ["crouched low, both blades pulled back, weight on the back foot.", "he dashes forward low, blades leading (the body 80 px forward of the center).", "a crossing X cut at full reach (the body 140 px forward).", "the follow-through, blades low (140 px forward).", "recovery (140 px forward)."]),
    ("parry", 3, "uma vez", "parry (janela curta)", ["both blades snap up crossed in front of the face.", "the blades turn outward, deflecting.", "back to guard."]),
    ("pogo", 3, "uma vez (no ar)", "golpe para baixo no ar (pogo baixo e rápido)", ["in the air, knees up, both blades pointing straight DOWN under the feet.", "the blades stabbing down, the body compact.", "the bounce: the body rising, blades pulled back up."]),
    ("up", 3, "uma vez", "golpe para cima", ["the front blade raised, looking up.", "a quick upward cut above the head.", "recovery."]),
]

def weapon_doc() -> str:
    out = []
    w = out.append
    w("""# Prompts de arte: Lâminas Gêmeas (a arma)

**Status:** a gerar. Hoje as lâminas são provisórias (duas linhas desenhadas em código sobre o túmulo e o ícone
`assets/sprites/world/cavernas/icone_laminas_gemeas.png`). O túmulo onde elas ficam está no documento do cenário
(`prompts_arte_cavernas_cenario.md`, D8–D10).

""" + COMMON_HOW + """

**Ordem:**
1. **A1, a folha de referência da arma**: fixa o desenho das lâminas. Todo o resto anexa ela.
2. A2 e A3 (ícone e as lâminas deitadas): podem ser gerados já.
3. **Seção B (o Eco-Vagante com as lâminas): espere o merge da Vila.** O sistema de armas é do chat B; depois do
   merge eu confirmo quais linhas da folha do player mudam com a arma (pode ser só o ataque) e aviso o que gerar.

---

## A. A arma
""")
    block(w, "A1 Folha de referência", "laminas_gemeas_referencia.png", "Gere esta primeiro. Nada para anexar.",
          WEAPON_STYLE + "\n\n" + BLADES + "\n\nWeapon reference sheet, 1536x512, three views side by side with space between them: (1) ONE blade lying flat, pure side view, point to the RIGHT, about 400 px long; (2) the same blade seen from its edge (thin), same length; (3) the PAIR held together, crossed in an X. Flat solid magenta (#FF00FF) background. No hands, no characters, no text, no labels.")
    block(w, "A2 Ícone (Inventário e tela de nova arma)", "laminas_gemeas_icone.png", "Anexe `laminas_gemeas_referencia.png`.",
          WEAPON_STYLE + "\n\n" + BLADES + "\n\nWeapon icon, 512x512: the two blades crossed in an X, centered, filling about 80% of the image. Soft teal glow along the crystal edges. Readable at small size. Flat solid BLACK background. No text.")
    block(w, "A3 As lâminas deitadas no túmulo", "laminas_gemeas_no_tumulo.png", "Anexe `laminas_gemeas_referencia.png`. Fica sobre a tampa do túmulo; é ela que sobe até o player na cerimônia.",
          WEAPON_STYLE + "\n\n" + BLADES + "\n\nThe two blades lying crossed on a flat surface, seen from the side and slightly above, as if placed there with care. About 200 px wide, centered in a 512x256 image, resting on a ground line 60 px above the bottom edge. Flat solid magenta (#FF00FF) background. No surface drawn, no shadow, no text.")
    w("---\n\n## B. O Eco-Vagante com as lâminas (depois do merge da Vila)\n")
    w("Anexe sempre `assets/source/ecovagante_referencia_01.jpg`, `assets/source/ecovagante_attack_tira.jpg` (escala e traço)\ne `laminas_gemeas_referencia.png`; a partir da 2ª tira, também uma tira das lâminas já aprovada.\n")
    for j, (name, n, loop, what, frames) in enumerate(HERO_STRIPS, 1):
        lines = [WEAPON_STYLE, "", HERO, "", BLADES, "",
                 f"Using the attached reference sheet, the attached strip (same character, same scale, same ground line) and the attached weapon reference, create a horizontal sprite strip of {n} frames, pure side view facing RIGHT:"]
        for i, f in enumerate(frames, 1):
            lines.append(f"Frame {i}: {f}")
        lines.append(f"FRAME RULES: exactly {n} frames, each 512x512 (strip total {n * 512}x512), left to right, no gaps and no borders. "
                     "Same scale as the attached strip: the standing character is about 400 px tall; his feet stand on the SAME ground line in every frame "
                     "and his hips stay horizontally centered (except where a frame says he moves forward). No slash effect, motion trail or sparks "
                     "(the game draws its own). Flat solid magenta (#FF00FF) background. No ground shadow, no text.")
        block(w, f"B{j} {what[0].upper() + what[1:]}", f"ecovagante_laminas_{name}_tira.png", f"{n} quadros, no jogo: **{loop}**.", "\n".join(lines))
    return "\n".join(out)

for name, fn in (("prompts_arte_cavernas_cenario.md", scene_doc), ("prompts_arte_cavernas_inimigos.md", enemies_doc), ("prompts_arte_laminas.md", weapon_doc)):
    open(DOCS + name, "w").write(fn())
    print(DOCS + name)
