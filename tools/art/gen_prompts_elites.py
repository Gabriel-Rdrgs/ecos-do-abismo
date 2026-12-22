"""Gera docs/05_ai_handoffs/prompts_arte_elites.md (o estilo e o personagem se repetem em todo prompt).

Uso (na raiz do repositório):  python3 tools/art/gen_prompts_elites.py
"""
from pathlib import Path

OUT = Path(__file__).resolve().parents[2] / "docs/05_ai_handoffs/prompts_arte_elites.md"

STYLE = """STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view."""

VIGIL = """THE CHARACTER (keep identical in every image): "the Last Vigil", the last Echo-Wanderer of a bridge watch who never left his post. An upright, tall, gaunt figure, broader and about 20 percent taller than the attached Broken Wanderer. A long heavy watchman's coat of faded black over cold grey rags, torn at the hem, with a short stiff shoulder cape covered in ash; a deep hood, the face only darkness with NO glowing eyes. A dead grey scar where a chest rune used to be. In his RIGHT hand (the hand nearer the viewer) a long, dull grey, chipped longsword. In his LEFT hand an old iron vigil lantern with a small warm orange flame, on a short chain. The lantern flame is the ONLY warm light. NO teal anywhere. He looks tired and dutiful, not angry."""

GOLEM = """THE CHARACTER (keep identical in every image): a "Mirrored Golem": EXACTLY the same body as the attached Crystal Golem (wide and LOW silhouette, dark mineral-brown and cold-grey rock, short thick legs, a dim teal eye-slit in a head sunk between the shoulders, pale teal crystals like a broken ridge on its BACK, the RIGHT ARM ending in a huge club of pale teal crystal), but its chest, belly, shoulder and forehead are covered by large flat plates of polished silver-white MIRROR CRYSTAL, bolted on with worn bronze clamps like crude armor. The plates are smooth and bright with one simple diagonal highlight each; one of them is cracked. Its BACK has NO plates, only rock and teal crystals. The front reads bright and flat, the back reads dark and rough: the player must tell front from back at a glance."""

BG = "Flat solid magenta (#FF00FF) background. No ground shadow, no text"
V_SIZE = "The character is about 330 px tall when standing (this leaves room above the head for the raised sword and lantern). The feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered."
G_SIZE = "The golem is about 270 px tall and 350 px wide when standing. Its feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered."

# (arquivo, título, uso no jogo, [quadros], extra)
VIGIL_STRIPS = [
    ("vigilia_costas_tira.png", "De costas, olhando a ponte", "laço, antes da luta",
     ["seen from BEHIND in three-quarter view, standing still and looking away into the distance (to the LEFT), lantern hanging low at his side, sword tip resting on the ground.",
      "the same pose, the coat hem moved slightly by the wind, shoulders 3 px lower as if breathing."]),
    ("vigilia_vira_tira.png", "Percebe o jogador e se vira", "uma vez",
     ["the back view again, the head just starting to turn over the shoulder.",
      "body halfway turned, the lantern lifting to light whoever is there.",
      "side view facing RIGHT, lantern held forward at chest height, sword raised to a low guard."]),
    ("vigilia_walk_tira.png", "Andar", "laço",
     ["slow heavy patrol walk, contact pose, right leg forward, the lantern swinging back.", "weight moving over the front leg.",
      "passing pose, body at its highest.", "contact pose, left leg forward, the lantern swinging forward.",
      "weight moving over the front leg.", "passing pose (loops with frame 1)."]),
    ("vigilia_windup_tira.png", "Corte segurado: levanta a espada ⭐", "uma vez, segura o quadro 3",
     ["he plants his feet and pulls the lantern arm back to balance.", "the sword rises with one arm.",
      "the sword fully raised and pulled back behind the head, body arched, frozen in tension."]),
    ("vigilia_hold_tira.png", "Corte segurado: treme ⭐", "laço (0,4 a 1,2 s)",
     ["exactly the last wind-up pose, sword raised behind the head.",
      "the same pose with a tiny tremble of the arm and the blade, only a very small difference."]),
    ("vigilia_attack_tira.png", "Corte segurado: desce ⭐", "uma vez",
     ["the sword halfway down, body thrown forward.", "the blade fully down in front of him at knee height, deep lunge.",
      "the follow-through, the blade touching the ground."]),
    ("vigilia_recover_tira.png", "Recuperar", "uma vez",
     ["bent forward, the sword still low, catching his breath.", "straightening up back into the low guard."]),
    ("vigilia_lanterna_aviso_tira.png", "Lanterna no chão: aviso ⭐", "uma vez, segura o quadro 3",
     ["he lets the sword hang and lifts the lantern to the height of his face.",
      "the lantern high above his head at the end of its chain, the flame grown to twice its size, bright orange.",
      "the same pose pulled further back, the whole body stretched, the flame at its brightest."]),
    ("vigilia_lanterna_tira.png", "Lanterna no chão: bate ⭐", "uma vez",
     ["the lantern swinging down in front of him.", "crouched, the lantern smashed against the ground at arm's length in front of him, its flame bursting low.",
      "still crouched, the flame small again, pulling the lantern back."]),
    ("vigilia_acende_tira.png", "Acende a lâmina (metade da vida) ⭐", "uma vez (1 s: a hora de bater)",
     ["he lowers his head and brings the blade next to the lantern.", "the blade touches the open lantern, the first fire on the edge near the guard.",
      "he slides the blade slowly across the lantern, half of the edge burning.", "he raises the sword in front of his face, the whole edge burning orange, the lantern flame now almost out."]),
    ("vigilia_fogo_walk_tira.png", "Andar com a lâmina acesa", "laço",
     ["the same walk as before, contact pose, right leg forward, but the sword's edge BURNS with low orange flames and he leans forward.",
      "weight moving over the front leg, blade burning.", "passing pose, blade burning.", "contact pose, left leg forward, blade burning.",
      "weight moving over the front leg, blade burning.", "passing pose, blade burning (loops with frame 1)."]),
    ("vigilia_fogo_windup_tira.png", "Corte aceso: levanta e segura ⭐", "uma vez, depois 2 e 3 em laço",
     ["the burning sword rises with one arm.", "the burning sword fully raised behind the head, body arched.",
      "the same pose with a tiny tremble, the flames in a slightly different shape."]),
    ("vigilia_fogo_attack_tira.png", "Corte aceso: desce ⭐", "uma vez",
     ["the burning sword halfway down, body thrown forward.", "the burning blade fully down at knee height, deep lunge.",
      "the follow-through, the burning blade touching the ground."]),
    ("vigilia_hurt_tira.png", "Levou golpe", "uma vez",
     ["head and shoulders thrown back, the lantern swinging.", "bringing the weight forward again."]),
    ("vigilia_atordoado_tira.png", "Postura quebrada", "1–2 uma vez, 3–4 em laço",
     ["staggering back, the sword arm falling.", "dropping onto one knee, the sword tip on the ground.",
      "on one knee, head hanging, leaning on the sword.", "the same pose, the body 4 px lower (loops with frame 3)."]),
    ("vigilia_misericordia_queda_tira.png", "Golpe de misericórdia: cai", "uma vez",
     ["on one knee, struck in the chest, back arching.", "falling backwards, the sword slipping from his hand.", "hitting the ground on his back.",
      "lying on his back, one arm still around the lantern.", "lying still."]),
    ("vigilia_misericordia_levanta_tira.png", "Golpe de misericórdia: levanta", "uma vez",
     ["lying on his back, one hand searching for the sword.", "propped on one elbow.", "on one knee, pushing up with the sword.", "standing in the low guard."]),
    ("vigilia_morte_tira.png", "Morte: a lanterna apaga por último ⭐", "uma vez",
     ["he falls to both knees, the sword already on the ground.", "kneeling, he gently sets the lantern down in front of him with both hands.",
      "his body starts crumbling into grey ash from the shoulders, the lantern still lit.",
      "only a heap of ash and the empty coat, the lantern still lit beside it.",
      "the heap of ash and the lantern, its flame OUT, a thin line of smoke."]),
]

GOLEM_STRIPS = [
    ("golem_espelhado_idle_tira.png", "Parado", "laço", ["standing still, weight low.", "the same pose, the body sunk 4 px lower, as if breathing (loops with frame 1)."]),
    ("golem_espelhado_walk_tira.png", "Andar", "laço",
     ["heavy step forward with the left leg, body leaning.", "passing pose, body at its highest point.",
      "heavy step forward with the right leg, the crystal club swinging slightly.", "passing pose again (loops with frame 1)."]),
    ("golem_espelhado_turn_tira.png", "Virar", "uma vez",
     ["still facing right, the shoulders starting to twist toward the viewer.", "body facing the viewer (three-quarter front), all the mirror plates visible, the club dragging on the ground.",
      "almost facing LEFT, the last frame before the game flips the sprite."]),
    ("golem_espelhado_windup_tira.png", "Maça: aviso ⭐", "uma vez, segura o quadro 2",
     ["the club arm rising beside the head.", "the club fully raised above the head, crystal glowing pale teal, body leaning back."]),
    ("golem_espelhado_slam_tira.png", "Maça: pancada ⭐", "uma vez",
     ["the club coming down in front of the golem, body thrown forward.", "the club buried in the ground in front of it, body bent low."]),
    ("golem_espelhado_stuck_tira.png", "Preso: costas à mostra ⭐", "laço (1,2 s)",
     ["the club stuck in the ground, the golem pulling with its whole body, the rough back with crystals fully exposed.", "pulling harder, the body 6 px further back."]),
    ("golem_espelhado_fileira_tira.png", "Fileira de cristais: aviso e golpe ⭐", "1–2 aviso, 3 golpe",
     ["both arms raised, the club crystal glowing bright ORANGE.", "the same pose pulled further back, the orange glow at its brightest, light on the mirror plates.",
      "the club driven straight down into the ground right at its feet, the orange glow running into the floor."]),
    ("golem_espelhado_shake_tira.png", "Sacode as costas", "uma vez",
     ["hunched down, the back crystals glowing ORANGE.", "shaking violently to the left.", "shaking violently to the right."]),
    ("golem_espelhado_hurt_tira.png", "Levou golpe", "uma vez", ["the body rocked back by a hit, one mirror plate loose.", "settling back into place."]),
    ("golem_espelhado_quebra_tira.png", "As placas quebram (metade da vida) ⭐", "uma vez; depois o jogo usa a arte do Golem comum",
     ["stopped, thin white cracks running through ALL the mirror plates.", "arms opening, the plates bursting off its chest and shoulders in large shards.",
      "the shards falling around its feet, the bare dark rock chest showing.",
      "standing with NO plates at all, exactly like the attached Crystal Golem, head low, eye-slit brighter."]),
    ("golem_espelhado_stun_tira.png", "Postura quebrada", "1–2 uma vez, 3–4 em laço",
     ["staggering, one leg giving way.", "falling onto one knee, the club arm limp.", "on one knee, head low, eye-slit dark.", "the same pose, the body 4 px lower (loops with frame 3)."]),
]


def block(text: str) -> str:
    return "```\n" + text + "\n```\n"


def strips(rows: list, code: str, char: str, size: str, attach: str, start: int) -> str:
    out = []
    for i, (name, title, use, frames) in enumerate(rows, start):
        n = len(frames)
        lines = "\n".join(f"Frame {k}: {f}" for k, f in enumerate(frames, 1))
        out.append(f"### {code}{i}. {title}: `{name}`\n\n{n} quadros, no jogo: **{use}**. Anexe {attach}.\n\n" + block(
            f"{STYLE}\n\n{char}\n\nUsing the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of {n} frames, pure side view facing RIGHT unless a frame says otherwise:\n{lines}\n"
            f"FRAME RULES: exactly {n} frames, each 512x512 (strip total {512 * n}x512), left to right with no gaps and no borders. {size} No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. {BG}, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own)."))
    return "\n".join(out)


def table(rows: list, code: str, start: int) -> str:
    return "\n".join(f"| ☐ | {code}{i} | {t} | {len(f)} |" for i, (_, t, _, f) in enumerate(rows, start))


DOC = f"""# Prompts de arte: elites (Última Vigília e Golem Espelhado)

> Aprovadas pelo dev em 22/12 (`docs/01_game_design/proposta_elites.md`). Este arquivo é **gerado**: para mudar o estilo ou um
> quadro, edite `tools/art/gen_prompts_elites.py` e rode de novo.

**Como usar:** um prompt = uma imagem. Faça primeiro a **referência** (EV1 e EG1), aprove, e **anexe a referência** em todas as
outras; da 3ª imagem em diante, anexe também uma tira já aprovada, para a escala não mudar. Se vier com o número errado de
quadros, gere de novo numa conversa nova.

**Cores que são regra do jogo:** teal = dá para aparar; laranja = não dá. Na Vigília só o fogo é laranja, e ela não tem teal.

**Onde salvar:** Vigília em `assets/source/vila/`; Golem em `assets/source/cavernas/`. Pode me mandar aos poucos: ⭐ são as mais
importantes, porque mostram os avisos dos golpes.

## Lista

| Feito | Código | Imagem | Quadros |
|---|---|---|---|
| ☐ | EV1 | Referência da Última Vigília ⭐ | — |
{table(VIGIL_STRIPS, "EV", 2)}
| ☐ | EV{len(VIGIL_STRIPS) + 2} | Retrato para os Vestígios | — |
| ☐ | EG1 | Referência do Golem Espelhado ⭐ | — |
{table(GOLEM_STRIPS, "EG", 2)}
| ☐ | EG{len(GOLEM_STRIPS) + 2} | Cristal que sobe do chão ⭐ | 4 |
| ☐ | EG{len(GOLEM_STRIPS) + 3} | Cacos das placas | — |
| ☐ | EG{len(GOLEM_STRIPS) + 4} | Retrato para os Vestígios | — |

O fogo no chão da Vigília já existe (é o do Lanterneiro), e a morte e a 2ª metade da luta do Golem usam a arte do Golem comum.

---

## 1. Última Vigília

### EV1. Referência: `vigilia_referencia.png` (FAÇA PRIMEIRO)

Anexe `assets/source/vila/partido_referencia_01.jpg` e `assets/source/vila/lanterneiro_referencia_01.jpg`.

{block(f'''{STYLE}

{VIGIL}

The two attached images are other characters of the same game: use the first for body proportions and rendering style, the second only for the look of the iron lantern. Create a 2D game character reference sheet of "the Last Vigil". Show the SAME character three times side by side, same scale, feet on the same baseline: 1) pure side view facing RIGHT, low guard, sword in the near hand, lantern held forward; 2) the same pose as a flat dark silhouette only; 3) seen from behind in three-quarter view.
Canvas 1536x512, character about 330 px tall. {BG}, no labels, no borders.''')}
{strips(VIGIL_STRIPS, "EV", VIGIL, V_SIZE, "`vigilia_referencia.png` + uma tira já aprovada", 2)}
### EV{len(VIGIL_STRIPS) + 2}. Retrato para os Vestígios: `vestigio_vigilia.png`

Anexe `vigilia_referencia.png`.

{block(f'''{STYLE}

{VIGIL}

A single full-body illustration for an old bestiary page: the Last Vigil standing on a broken stone bridge edge, seen from behind in three-quarter view, holding the lantern up toward the mist. Only the character and one piece of broken bridge stone under his feet.
1024x1024, character centered. {BG}, no border.''')}
---

## 2. Golem Espelhado

### EG1. Referência: `golem_espelhado_referencia.png` (FAÇA PRIMEIRO)

Anexe `assets/source/cavernas/golem_referencia.jpg`.

{block(f'''{STYLE}
Accents: spectral teal for crystal light; igneous orange ONLY for attacks that cannot be parried.

{GOLEM}

Create a 2D game character reference sheet. Show the SAME golem twice side by side, same scale, feet on the same baseline: 1) pure side view facing RIGHT, standing still; 2) the same pose as a flat dark silhouette only.
Canvas 1024x512. The golem is about 270 px tall and 350 px wide. {BG}, no labels, no borders.''')}
{strips(GOLEM_STRIPS, "EG", GOLEM, G_SIZE, "`golem_espelhado_referencia.png` + uma tira já aprovada", 2)}
### EG{len(GOLEM_STRIPS) + 2}. Cristal que sobe do chão: `golem_fileira_cristal_tira.png`

4 quadros, no jogo: **1 é o aviso, 2–4 sobem uma vez**. Nada para anexar.

{block(f'''{STYLE}
Accents: igneous orange for attacks that cannot be parried.

Create a horizontal sprite strip of 4 frames of ONE cluster of crystal spikes erupting from the ground:
Frame 1: only a glowing ORANGE crack on the ground line, about 120 px wide, no spikes.
Frame 2: short sharp crystal tips, 80 px tall, breaking out of the crack, orange light inside.
Frame 3: the full cluster, 230 px tall and 150 px wide, five sharp pale crystals, the tallest in the middle, orange glow at the base.
Frame 4: the same cluster dull and cracked, the orange glow gone.
FRAME RULES: exactly 4 frames, each 256x256 (strip total 1024x256), left to right with no gaps and no borders. The base stands on the SAME ground line, 12 px above the bottom edge, horizontally centered. {BG}, no sparks.''')}
### EG{len(GOLEM_STRIPS) + 3}. Cacos das placas: `golem_espelhado_cacos.png`

Anexe `golem_espelhado_referencia.png`.

{block(f'''{STYLE}

A prop sheet of 6 separate broken shards of polished silver-white mirror crystal, the same material as the golem's plates in the attached image: two large (about 180 px), two medium (about 110 px), two small (about 60 px), sharp irregular shapes, one of them with a bent bronze clamp still attached. Each shard fully separated from the others with at least 40 px of empty space around it, in a 3x2 grid.
768x512. {BG}, no labels.''')}
### EG{len(GOLEM_STRIPS) + 4}. Retrato para os Vestígios: `vestigio_golem_espelhado.png`

Anexe `golem_espelhado_referencia.png`.

{block(f'''{STYLE}

{GOLEM}

A single full-body illustration for an old bestiary page: the Mirrored Golem standing in front three-quarter view; in the largest mirror plate on its chest, a faint blurred reflection of a small hooded wanderer. Only the character.
1024x1024, character centered. {BG}, no border.''')}"""

if __name__ == "__main__":
    OUT.write_text(DOC.rstrip() + "\n")
    print(OUT, len(DOC))
