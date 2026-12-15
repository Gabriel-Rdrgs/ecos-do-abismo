# Prompts de Arte — Primeiro inimigo: Oco Cinzento

Prompts prontos para gerar no ChatGPT (imagens) ou no Gemini a arte do inimigo básico das Ruínas Cinzentas
(`scenes/enemy/enemy_basic.tscn`). Hoje ele é um placeholder de polígonos (capuz cinza com olhos laranja).
O agente de código integra os arquivos no Godot depois.

Os prompts estão em **inglês** porque os geradores de imagem seguem melhor instruções em inglês.
As explicações estão em português.

**Diferença para o documento do player:** aqui cada bloco de prompt já vem **completo**
(o guia de estilo está dentro). Você só copia o bloco inteiro e cola. Não precisa montar nada.

---

## 1. Passo a passo (leia uma vez)

1. Abra uma **conversa nova** no ChatGPT (ou Gemini). Use a mesma conversa para todas as imagens do
   inimigo: assim a IA lembra do personagem.
2. Copie o bloco **E1** inteiro (tudo que está dentro da caixa cinza) e cole na conversa. Envie.
3. Olhe o resultado. Se não gostar, peça de novo ou use uma frase de correção da seção 5.
   Repita até a **vista de perfil** (a primeira figura) ficar boa.
4. Baixe a imagem e salve como `oco_referencia_01.png`.
5. Para cada animação (E2 a E7):
   - **anexe** a imagem `oco_referencia_01.png` (botão de clipe / "+"),
   - cole o bloco inteiro,
   - envie, confira, baixe e salve com o nome indicado embaixo do bloco.
6. Me envie as imagens aqui no chat (como você fez com o player). Eu recorto o fundo,
   monto a folha de sprites e ligo as animações no Godot.

Pode mandar aos poucos. Com **E1 + E3 + E4** (referência, aviso e golpe) já dá para começar.

### O que esperar de cada imagem
- Fundo **magenta liso** (`#FF00FF`). É de propósito: facilita recortar. Se vier fundo transparente, melhor ainda.
- O inimigo **olhando para a direita**. O Godot espelha para a esquerda.
- Animações vêm como uma **tira**: os quadros lado a lado, da esquerda para a direita.
- Não precisa acertar o tamanho exato em pixels. O importante: mesmo tamanho do personagem em todos
  os quadros e pés sempre na mesma linha.

---

## 2. O conceito (decisão sua)

O GDD não define o inimigo comum das Ruínas Cinzentas. Esta é a **proposta**; se quiser outra
criatura, me diga antes de gerar e eu reescrevo os prompts.

**Oco Cinzento**: a casca de um soldado da era dos Colossos. O eco dele foi devorado pelo Abismo;
sobrou só a carapaça de pedra e pano, movida por uma brasa laranja no peito. É o "eco que falhou",
um espelho do jogador.

Por que funciona no jogo:
- **Silhueta** larga, curvada e mais baixa que o Eco-Vagante (que é magro e ereto). Dá para distinguir os dois num relance.
- **Laranja = perigo.** No jogo, o inimigo fica laranja antes de atacar. A arte reforça: a brasa do peito acende no aviso do golpe.
- Combina com o bioma: pedra colossal rachada, estátuas quebradas (GDD 3.2).

---

## 3. Prompts do inimigo

### E1. Folha de referência (FAÇA PRIMEIRO)
Não precisa anexar nada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, dark mineral brown.
Accent: ember orange (#FF7A1F-ish) used ONLY for the eyes and the chest crack. No teal anywhere.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Create a 2D game character reference sheet of an enemy, "the Hollow Grey": the empty husk of an ancient stone soldier whose soul was devoured by the Abyss.
Body: hunched forward like a tired statue, heavy and broad-shouldered, shorter and wider than a human, about 5 heads tall.
Armor: cracked grey stone plates fused with rotten faded-black cloth; a torn hood; NO face, only a dark hollow under the hood with two small glowing ember-orange eyes.
Chest: a deep crack in the stone breastplate with a faint ember-orange glow inside.
Weapon: a short, heavy, broken stone blade held in the right hand, chipped, no glow.

Show the SAME character three times, side by side, same scale, feet on the same baseline:
1) pure side view facing RIGHT, neutral standing pose, blade held low;
2) pure side view facing RIGHT, same pose, as a flat dark silhouette only (to check readability);
3) three-quarter view facing right.

Canvas 1536x512, character about 360 px tall. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no labels, no borders.
```
Salvar: `oco_referencia_01.png`. Repita até o **perfil (1)** ficar bom: corpo curvado, capuz e
lâmina legíveis, laranja só nos olhos e no peito. **Daqui em diante, anexe esta imagem em todos os pedidos.**

### E2. Andar (6 quadros, loop)
É a animação que aparece a maior parte do tempo: patrulha e perseguição.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, dark mineral brown.
Accent: ember orange (#FF7A1F-ish) used ONLY for the eyes and the chest crack. No teal anywhere.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Using the attached reference sheet (use the side view facing right), create a horizontal sprite strip of 6 frames for a slow, heavy WALK cycle loop.
Same character, same scale, same proportions, same colors in every frame. Pure side view facing RIGHT.
Dragging, heavy steps; the hunched shoulders sway side to side; the stone blade is held low in the right hand; the torn cloth swings slightly.
Frames 512x512 each, placed left to right with no gaps (total 3072x512). Feet baseline consistent (the lowest foot touches the same line). Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
Salvar: `oco_walk_tira.png`

### E3. Aviso do golpe — windup (3 quadros) ⭐ a mais importante
É o momento em que o jogador precisa perceber "vai bater, dê o dash". Tem que ser bem claro.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, dark mineral brown.
Accent: ember orange (#FF7A1F-ish) used ONLY for the eyes and the chest crack. No teal anywhere.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Using the attached reference sheet, create a horizontal sprite strip of 3 frames for an ATTACK WIND-UP (a clear telegraph before a heavy strike), pure side view facing RIGHT, same character, scale and colors.
Frame 1: stops and plants the feet, starts raising the stone blade.
Frame 2: blade raised high behind the shoulder, body leaning back, the chest crack and eyes glow brighter orange.
Frame 3: fully coiled, blade at the highest point behind the head, glow at maximum (bright ember orange), clearly about to strike.
The pose must be exaggerated and easy to read at small size. Frames 512x512 each, left to right, no gaps (total 1536x512). Feet baseline consistent. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
Salvar: `oco_windup_tira.png`

### E4. Golpe — attack (3 quadros) ⭐
O alcance da lâmina no quadro 2 vira a área de dano no jogo. Ela precisa estar clara.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, dark mineral brown.
Accent: ember orange (#FF7A1F-ish) used ONLY for the eyes and the chest crack. No teal anywhere.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Using the attached reference sheet, create a horizontal sprite strip of 3 frames for a fast, heavy OVERHEAD SLASH, pure side view facing RIGHT, same character, scale and colors.
Frame 1: the blade swings down and forward from behind the head, body lunging forward.
Frame 2 (impact): blade fully extended forward at chest height, arm straight, front foot stepped forward. The blade reaches clearly in front of the body (about half the character height).
Frame 3: follow-through, blade continuing downward toward the ground, glow starting to fade.
Do NOT draw slash trails or effects (separate VFX). Frames 512x512 each, left to right, no gaps (total 1536x512). Feet baseline consistent. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
Salvar: `oco_attack_tira.png`

### E5. Parado depois do golpe — recover (2 quadros)
É a janela em que o jogador revida. Ele tem que parecer vulnerável.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, dark mineral brown.
Accent: ember orange (#FF7A1F-ish) used ONLY for the eyes and the chest crack. No teal anywhere.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Using the attached reference sheet, create a horizontal sprite strip of 2 frames for a RECOVERY pose after a heavy strike, pure side view facing RIGHT, same character, scale and colors.
Frame 1: the blade tip rests on the ground in front, body bent over and off balance, glow dim.
Frame 2: slowly pulling the blade back up, shoulders still slumped, glow dim.
The character must look exhausted and open to a counter-attack. Frames 512x512 each, left to right, no gaps (total 1024x512). Feet baseline consistent. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
Salvar: `oco_recover_tira.png`

### E6. Levar dano — hurt (2 quadros)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, dark mineral brown.
Accent: ember orange (#FF7A1F-ish) used ONLY for the eyes and the chest crack. No teal anywhere.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Using the attached reference sheet, create a horizontal sprite strip of 2 frames for a HIT REACTION, pure side view facing RIGHT, same character, scale and colors.
Frame 1: knocked backward (to the left) by a hit, head and torso snapped back, a few small grey stone chips flying off the chest.
Frame 2: catching balance, still leaning back.
Frames 512x512 each, left to right, no gaps (total 1024x512). Feet baseline consistent. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
Salvar: `oco_hurt_tira.png`

### E7. Morte — death (5 quadros)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, dark mineral brown.
Accent: ember orange (#FF7A1F-ish) used ONLY for the eyes and the chest crack. No teal anywhere.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Using the attached reference sheet, create a horizontal sprite strip of 5 frames for a DEATH animation, pure side view facing RIGHT, same character, scale and colors.
Frame 1: the orange glow in the eyes and chest flickers out, the blade drops from the hand.
Frame 2: falls to its knees.
Frame 3: the stone body cracks apart.
Frame 4: crumbles forward into falling stone pieces and cloth.
Frame 5: only a small pile of grey rubble and torn cloth on the ground, no glow.
Frames 512x512 each, left to right, no gaps (total 2560x512). Feet/ground baseline consistent. Flat solid magenta (#FF00FF) background. No text, no frame borders.
```
Salvar: `oco_death_tira.png`

---

## 4. Extra opcional — boneco de treino (dummy)

Hoje o dummy é um quadrado com o ícone do Godot. Prioridade baixa.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Create a single 2D game sprite of a TRAINING DUMMY in pure side view: a short weathered stone post with a crossbar, wrapped in torn faded cloth and old rope, with a cracked stone slab tied to it as a "chest". About as tall as a short person. No glow.
Canvas 512x512, dummy about 300 px tall, standing on the bottom of the canvas. Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```
Salvar: `dummy_treino_01.png`

---

## 5. Quando a IA errar — frases de correção

Cole na mesma conversa:
- Personagem mudou: `Keep the character EXACTLY as in the attached reference sheet: same hood, stone armor, cloth, blade and colors. Only the pose changes.`
- Virou de frente: `Pure side view (profile) facing RIGHT. The camera is exactly at the character's side, no three-quarter angle.`
- Fundo errado: `The background must be a single flat solid color #FF00FF, no gradient, no texture, no shadow on the ground.`
- Tamanhos diferentes entre quadros: `All frames must use the same character scale, and the feet must touch the same horizontal line in every frame.`
- Laranja demais: `Use ember orange ONLY in the two eyes and the chest crack. Everything else is grey stone and dark cloth.`
- Ficou parecido demais com o herói: `Make it more hunched, wider and heavier, with no face visible under the hood. It must not look like a slim swordsman.`
- A tira não funciona de jeito nenhum: peça **um quadro por vez**, por exemplo: `Create only frame 2 of the WIND-UP: blade raised high behind the shoulder ... single 512x512 image.` e salve como `oco_windup_02.png`.
- Ficou realista/3D demais: `Less realistic: stylized hand-painted 2D game art, simpler shapes, fewer tiny details, clean readable silhouette.`

---

## 6. Checklist antes de me enviar
- [ ] Inimigo olhando para a direita em todos os quadros
- [ ] Mesma escala e pés na mesma linha
- [ ] Fundo magenta liso
- [ ] Laranja só nos olhos e no peito
- [ ] Silhueta diferente do Eco-Vagante quando você diminui a imagem para ~100 px de altura

### Ordem recomendada
1. E1 referência → 2. E3 aviso do golpe → 3. E4 golpe → 4. E2 andar → 5. E5 recover → 6. E6 dano → 7. E7 morte → 8. dummy (opcional).
