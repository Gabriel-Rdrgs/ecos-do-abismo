# Prompts de arte — Golpe de misericórdia (cenas encaixadas, estilo "golpe crítico" dos Souls)

**Status:** pendente. A cena já funciona no jogo com animações provisórias (quadros do golpe pesado no
player; nos inimigos, a queda da morte e a mesma queda ao contrário para levantar). Quando as tiras
chegarem, eu corto e troco os quadros (o tempo da cena não muda).

**Como a cena funciona (para desenhar no ritmo certo):**
- golpe pesado com o inimigo atordoado (dourado) perto → o inimigo é posto na frente do player e os dois
  tocam a cena juntos;
- o **impacto** (a lâmina entra) é o **quadro 4 do player** e o **quadro 1 da tira "golpe" do inimigo**;
- vivo depois do golpe: o inimigo fica caído ~1 s e toca a tira "levanta";
- morto: fica caído e some.

**Regras comuns (todas as tiras):**
- **um personagem por tira** (o player sem o inimigo e vice-versa: o jogo junta os dois);
- vista lateral pura, olhando para a **DIREITA**, mesma escala das tiras antigas (anexe a referência e uma tira já usada);
- pés na mesma linha de chão em todos os quadros (exceto onde o quadro diz que ele salta);
- sem rastro, faísca, sangue ou efeitos (o jogo desenha os seus);
- fundo magenta liso **#FF00FF** (não rosa), sem sombra, sem texto, sem bordas;
- quadros 512×512 lado a lado, sem espaço entre eles.

Depois de gerar, salve em `assets/source/` com os nomes abaixo e me avise.

Início de todos os prompts (cole antes de cada um):

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. Readability over detail. Pure side view.
```

---

## Player (Eco-Vagante) — 3 cenas, 6 quadros cada

Anexe `assets/source/ecovagante_referencia_01.jpg` e `assets/source/ecovagante_golpe_pesado_tira.jpg`.
O inimigo **não** aparece: o Vagante golpeia o ar, como se ele estivesse ali.

### 1. Contra o Oco — `ecovagante_misericordia_oco_tira.png`
```
Using the attached character reference and heavy attack strip (same character, scale and sword; teal glow on the eyes, chest rune and blade), create a horizontal sprite strip of 6 frames: a FINISHING BLOW against a staggered humanoid enemy standing right in front of him (the enemy is NOT drawn), pure side view facing RIGHT.
Frame 1: he steps in close, grabbing forward with the left hand (as if seizing the enemy's shoulder), sword drawn back at the hip, point forward.
Frame 2: pulling the invisible enemy toward him, sword cocked back for a thrust, body coiled.
Frame 3: the thrust begins, driving the sword forward at chest height with both hands.
Frame 4: IMPACT: sword fully thrust forward to the hilt (as if through the enemy's chest), body leaning in, cloak flaring back.
Frame 5: he plants the front foot and kicks forward (as if kicking the enemy off the blade), pulling the sword back.
Frame 6: recovery: sword lowered and flicked to the side, back in a ready stance.
Frames 512x512 each, left to right, no gaps (total 3072x512). Standing character about 400 px tall; same ground line in every frame. No slash effect, no blood, no motion trail. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```

### 2. Contra a Mariposa — `ecovagante_misericordia_mariposa_tira.png`
```
Using the attached character reference and heavy attack strip (same character, scale and sword), create a horizontal sprite strip of 6 frames: a FINISHING BLOW against a stunned flying moth hovering at his chest height right in front of him (the moth is NOT drawn), pure side view facing RIGHT.
Frame 1: crouching low, sword held back two-handed, eyes on the target above.
Frame 2: springing up off the ground (feet slightly above the ground line), left hand reaching forward and up as if grabbing the moth's body.
Frame 3: in the air, holding the invisible moth with the left hand, sword raised high behind the head.
Frame 4: IMPACT: in the air, the sword driven down and forward through the invisible moth in front of his chest.
Frame 5: landing on one knee, sword pointing down toward the ground in front (as if pinning the falling moth), cloak settling.
Frame 6: rising back to a ready stance, sword lowered.
Frames 512x512 each, left to right, no gaps (total 3072x512). Standing character about 400 px tall; the ground line is the same in every frame (frames 2-4 he is above it, jumping about 60 px). No slash effect, no blood, no motion trail. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```

### 3. Contra o Guardião — `ecovagante_misericordia_guardiao_tira.png`
```
Using the attached character reference and heavy attack strip (same character, scale and sword), create a horizontal sprite strip of 6 frames: a FINISHING BLOW against a giant staggered knight (about 1.5 times his height) bent over in front of him (the knight is NOT drawn), pure side view facing RIGHT.
Frame 1: running start, low, sword held back.
Frame 2: leaping up high and forward (feet well above the ground line), sword raised overhead with both hands.
Frame 3: at the top of the leap, body arched back, sword point aimed down and forward.
Frame 4: IMPACT: still in the air, sword plunged down and forward to the hilt (as if into the giant's chest/helm in front of him), both hands on the hilt, legs tucked.
Frame 5: kicking off backward from the invisible giant, pulling the sword free, body turning in a back flip.
Frame 6: landing in a low ready stance, sword held out to the side.
Frames 512x512 each, left to right, no gaps (total 3072x512). Standing character about 400 px tall; the ground line is the same in every frame (frames 2-5 he is in the air, up to about 150 px above it). No slash effect, no blood, no motion trail. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```

---

## Inimigos — "golpe e queda" (5 quadros) e "levanta" (4 quadros)

### 4. Oco — `oco_misericordia_queda_tira.png` e `oco_misericordia_levanta_tira.png`
Anexe `assets/source/oco_referencia_01.jpg` e `assets/source/oco_atordoado_tira.jpg`.
```
Using the attached character reference and stagger strip (same hollow armored husk, same scale, ember-orange eyes and chest crack), create a horizontal sprite strip of 5 frames of it RECEIVING A FINISHING THRUST through the chest from someone in front of it (the attacker is NOT drawn), pure side view facing RIGHT.
Frame 1: IMPACT: body jolted, bent forward over the (invisible) blade at chest height, arms thrown out, head snapping forward, the ember glow in the chest crack flaring bright.
Frame 2: kicked off backward: staggering back, arms limp, sword falling from the hand.
Frame 3: falling backward, knees giving way.
Frame 4: hitting the ground on its back, sword lying beside it.
Frame 5: lying flat on its back on the ground, motionless, eye glow dimmed.
Frames 512x512 each, left to right, no gaps (total 2560x512). Same scale as the attached strip; the ground line is the same in every frame. No blood, no sparks, no motion lines. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
```
Same character (attach the "fall" strip you just made), create a horizontal sprite strip of 4 frames of it GETTING UP after being knocked down, pure side view facing RIGHT.
Frame 1: lying on its back, one hand reaching for the sword on the ground.
Frame 2: pushing itself up to one knee, sword in hand, head hanging.
Frame 3: rising, using the sword as a support, eye glow returning.
Frame 4: standing again, hunched, sword ready, back to a fighting stance.
Frames 512x512 each, left to right, no gaps (total 2048x512). Same scale and ground line as the fall strip. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```

### 5. Mariposa — `mariposa_misericordia_queda_tira.png` e `mariposa_misericordia_levanta_tira.png`
Anexe `assets/source/mariposa_referencia_01.jpg` e `assets/source/mariposa_atordoada_tira.jpg`.
```
Using the attached creature reference and stun strip (same ash moth, same scale), create a horizontal sprite strip of 5 frames of it RECEIVING A FINISHING BLOW in mid-air and falling, pure side view facing RIGHT.
Frame 1: IMPACT: body pierced and folded around the hit, wings thrown up and back, a burst of grey ash shaken off the wings.
Frame 2: tumbling, body turned sideways, one wing crumpled.
Frame 3: falling nose-down, wings limp and half closed.
Frame 4: hitting the ground on its side, wings spread flat on the floor.
Frame 5: lying still on the ground, wings flat and torn, antennae bent.
Frames 512x512 each, left to right, no gaps (total 2560x512). Same creature scale as the attached strip; in frames 4-5 it rests on a ground line 40 px above the bottom edge. No blood, no sparks, no motion lines. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```
```
Same creature (attach the fall strip you just made), create a horizontal sprite strip of 4 frames of it TAKING OFF AGAIN after being knocked down, pure side view facing RIGHT.
Frame 1: lying on the ground, wings starting to twitch.
Frame 2: pushing up on its legs, wings raised, shaking off ash.
Frame 3: first heavy flap, lifting off the ground.
Frame 4: hovering again, slightly unsteady, wings up.
Frames 512x512 each, left to right, no gaps (total 2048x512). Same scale and ground line as the fall strip. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```

### 6. Guardião — `guardiao_misericordia_queda_tira.jpg` e `guardiao_misericordia_levanta_tira.jpg`
Anexe `assets/source/guardiao_referencia_01.jpg` e `assets/source/guardiao_atordoado_tira.jpg`.
```
THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE, the blade old and chipped.

Using the attached reference and stagger strip (same scale), create a horizontal sprite strip of 5 frames of the Warden RECEIVING A FINISHING BLOW: someone leaps onto him and plunges a sword into his chest from the front (the attacker is NOT drawn), pure side view facing RIGHT.
Frame 1: IMPACT: hunched forward, body jolted, helm thrown back, a burst of black smoke from the chest, the glaive slipping from one hand.
Frame 2: reeling backward, one hand clutching the chest, the glaive held loosely.
Frame 3: dropping heavily to both knees, smoke pouring from the mantle.
Frame 4: falling forward onto his hands, the glaive lying on the ground.
Frame 5: down on the ground on hands and knees, head hanging, the eye slit dim.
FRAME RULES: every frame is 512x512 (strip total 2560x512), left to right with no gaps. Same scale as the attached strip (the knight is about 280 px tall standing). The feet/knees stand on the SAME ground line in every frame: 40 px above the bottom edge. The glaive must stay fully inside the frame. No blood, no sparks, no motion lines. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
```
Same character and scale (attach the fall strip you just made), create a horizontal sprite strip of 4 frames of the Warden GETTING UP: Frame 1: on hands and knees, gripping the glaive. Frame 2: one knee up, planting the glaive to push himself up. Frame 3: rising, smoke gathering back into the mantle, the eye slit glowing again. Frame 4: standing in a combat stance, glaive ready.
FRAME RULES: every frame is 512x512 (strip total 2048x512), left to right with no gaps; the same ground line 40 px above the bottom edge; the glaive fully inside the frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
