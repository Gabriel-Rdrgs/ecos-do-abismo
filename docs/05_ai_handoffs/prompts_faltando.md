# O que falta gerar (21/12/2026)

Só os prompts dos assets que **ainda não chegaram**, todos num lugar só. O texto de cada prompt é o mesmo do documento
de origem (indicado em cada seção), copiado aqui para você não precisar procurar. Quando um item chegar e entrar no
jogo, o agente apaga ele daqui.

**Já está tudo no jogo:** as músicas M0–M6 e M9–M15, **todos os efeitos** (S1–S9, C1–C13, G1–G8, U1–U4, V1–V6) e
todas as imagens dos outros documentos de prompts (Ruínas, Santuário, Vila, Cavernas, Guardião, NPCs, lojas, armas,
cutscenes, visões). Falta só o que está abaixo: três tiras de imagem.

| # | O quê | Ferramenta | Quantos arquivos |
|---|---|---|---|
| 1 | Guardião: 2ª metade do andar (G3b) | gerador de imagem | 1 tira |
| 2 | Sombra do Eco: desfazendo-se (SB8) | gerador de imagem | 1 tira |
| 3 | Misericórdia do Vagante contra o Carrasco (M1) | gerador de imagem | 1 tira |

**Fica de fora daqui** (não é geração por IA ou ainda não tem prompt): M7 e M8 (chefes do Pântano e do Vale, quando
eles existirem), os sussurros em latim gravados por você (`sussurros_latim.md`) e a capa da M2, que veio com o título
errado escrito pela IA ("In-ash of…"), para trocar quando você refizer as capas.

---

## Imagens

**Como gerar:** um prompt = uma imagem. Copie o bloco inteiro (em inglês) e cole. Anexe o que cada item pede. Se o
gerador errar o tamanho, o número de quadros ou a forma, gere de novo numa conversa nova. Fundo magenta liso
**#FF00FF**. Mande no chat: o agente recorta o magenta e liga no jogo.

Se a IA errar, cole na mesma conversa:
- Personagem mudou: `Keep the character exactly as in the attached reference: same proportions, same colors, same weapon.`
- Pés subindo e descendo: `Keep the feet on exactly the same horizontal ground line in every frame.`
- Quadros de tamanhos diferentes: `All frames must be the same size, placed edge to edge, with the character at the same scale.`
- Fundo errado: `The background must be perfectly flat solid magenta #FF00FF, with no shadow, gradient or texture.`
- A tira não sai: peça **um quadro por vez** (`Create only frame 2 of ...`) e salve como `<nome>_02.png`.

### 1. Guardião: andar, 2ª metade (G3b) — de `prompts_arte_guardiao.md`
Hoje o jogo toca a 1ª metade do andar em laço. Anexe a folha de referência do Guardião
(`assets/source/guardiao_referencia_01.jpg`) **e** a 1ª metade do andar (`assets/source/guardiao_andar_a_tira.jpg`).
Salvar: `assets/source/guardiao_andar_b_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, worn tarnished gold, dark mineral brown.
Accent: spectral teal (#4FB8B0-ish) used ONLY for the thin glow inside the helmet's eye slit. No other glow, no orange.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE (a heavy curved single-edged blade on a pole as tall as he is), the blade old and chipped. The silhouette must be unmistakable: tall helm, wide shoulders with the mantle, long glaive.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512 (strip total 2048x512), placed left to right with no gaps. Same character scale in EVERY frame (the knight is about 280 px tall standing, leaving room above him for the raised glaive). The feet stand on the SAME ground line in every frame: 40 px above the bottom edge of the frame. The hips stay horizontally centered in each frame, except where the motion says otherwise. The glaive must stay fully inside the frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines outside the character unless asked.

Using the attached reference sheet and the attached first half of the walk, create a horizontal sprite strip of 4 frames: the SECOND HALF of the same walk cycle, mirroring the legs.
Frame 1: left foot forward touching the ground (contact). Frame 2: weight lands on the left foot, body lowest. Frame 3: right leg passing under the body. Frame 4: body highest, right foot reaching forward (this must flow back into frame 1 of the first half).
Same scale, colors, glaive position and ground line as the first half.
```

### 2. Sombra do Eco: desfazendo-se (SB8) — de `prompts_arte_sombra.md`
Quando o jogador vence a Sombra (Fase 3 das diretrizes HK), ela devolve o Eco. Deve soar como **alívio**, não como uma
morte violenta. Anexe a folha de referência da Sombra (`assets/source/sombra/sombra_referencia.jpg`).
Salvar: `assets/source/sombra/sombra_desfaz_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): faded black, ash greys, dark smoky blue-grey, a few aged off-white ash flecks.
Accent: spectral teal (#3FE0D0-ish) ONLY for the two eye points inside the hood, the thin cracks in the body and the broken blade of light. No other glow, no orange, no gold.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Echo Shade", the lost echo of the attached hero (the Eco-Vagante). It has EXACTLY the hero's upper silhouette: the same deep hood, the same shoulder cape and the same posture, but its body is made of dark ash and cracked smoky black glass, with thin glowing teal fissures running through the chest and arms. The hood is EMPTY inside: pure darkness with two small teal eye points. It has NO legs: below the waist the cape becomes long, tattered ribbons of smoke-cloth that fade into drifting ash. It floats about 40 px above the ground, slightly hunched, as if carrying a weight. In its right hand it holds a BROKEN sword made of teal light: only the hilt and the lower half of the blade exist, the edge of the break is jagged. Small flakes of ash drift off its shoulders and the cape ends. It must read as "the hero, broken and hollow", NOT as a round black blob, NOT as a mask, NOT as a new creature.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512, placed left to right with no gaps. Same character scale in EVERY frame (the same height as the hero in the attached reference: about 400 px from the bottom of the smoke-cloth to the top of the hood). The bottom of the smoke-cloth floats on the SAME line in every frame: 40 px above the bottom edge of the frame. The character stays horizontally centered. Everything stays fully inside the frame. Paint everything fully OPAQUE (the game adds the transparency). Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.

Using the attached reference sheet, create a horizontal sprite strip of 8 frames (total 4096x512) of the shade DISSOLVING after being defeated, facing RIGHT. It must feel like relief, not a violent death: the lost echo returning home.
Frame 1: the shade freezes, arms open, head tilted up, all the cracks glowing bright teal.
Frame 2: the cracks widen, light leaking out.
Frame 3: the broken sword shatters into small teal fragments.
Frame 4: the lower smoke-cloth dissolves into ash drifting upward.
Frame 5: the arms and the cape crumble into ash and glass flakes floating up.
Frame 6: only the hood and the chest remain, glowing.
Frame 7: the hood collapses into a small swirl of teal light and ash.
Frame 8: a few last ash flakes and a small teal spark rising (almost empty frame).
Same scale in every frame; everything stays inside the frame.
```

### 3. Misericórdia do Vagante contra o Carrasco (M1) — de `prompts_arte_vila.md`
O golpe de misericórdia no Carrasco ajoelhado (postura quebrada). Anexe `assets/source/ecovagante_referencia_01.jpg` e
`assets/source/ecovagante_golpe_pesado_tira.jpg`.
Salvar: `assets/source/vila/ecovagante_misericordia_carrasco_tira.png`
```
Using the attached character reference and heavy attack strip (same character, scale and sword; teal glow on the eyes, chest rune and blade), create a horizontal sprite strip of 6 frames: a FINISHING BLOW against a huge hooded executioner kneeling on one knee in front of him (the executioner is NOT drawn), pure side view facing RIGHT.
Frame 1: he walks in close, sword low.
Frame 2: steps up onto the invisible kneeling giant's raised knee, one foot high, body rising.
Frame 3: at the top, grabbing forward with the left hand (as if seizing the hood), sword raised high with the right hand.
Frame 4: IMPACT: driving the sword straight down to the hilt in front of him at shoulder height (as if between the giant's neck and shoulder), whole body pushing down.
Frame 5: jumping backward off the giant, pulling the sword free, cloak flaring.
Frame 6: landing in a low ready stance, sword out to the side.
Frames 512x512 each, left to right, no gaps (total 3072x512). Standing character about 400 px tall; the same ground line in every frame (frames 2-5 he is up to about 120 px above it). No slash effect, no blood, no motion trail. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
