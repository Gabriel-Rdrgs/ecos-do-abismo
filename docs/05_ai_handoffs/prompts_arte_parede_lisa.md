# Prompts de arte: parede lisa da Garra (Cavernas, Ruínas, Santuário, Vila)

**Status (19/12):** P1 Cavernas no jogo (`cavernas_parede_lisa_01.jpg`). P4 Vila pronta (`vila_parede_lisa_01.jpg` → `assets/tilesets/vila/vila_parede_lisa.png`), guardada até uma sala da Vila ter parede lisa. P3 Santuário pronta (`santuario_parede_lisa_01.jpg`): o Santuário é do chat A, então só a original está no repositório; `python3 tools/levels/cavernas/processar_parede_lisa.py santuario` gera a folha quando uma sala de lá tiver parede lisa. P2 Ruínas no jogo (Salão das Ruínas). No jogo as lajes são escurecidas e sem a moldura (ver `CavernasTileArt`): a arte clara fica legível no molde, mas solta demais na sala. Hoje a parede lisa é desenhada em código (cinza-azulado com três riscos:
`scripts/world/cavernas_tile_art.gd`). As Cavernas já têm uma versão gerada (coluna da esquerda do
`assets/source/cavernas/cavernas_travas_01.jpg`, o T4), ainda não ligada; o prompt P1 abaixo só serve se você
quiser refazê-la no formato novo (8 lajes em vez de 4).

## O que é a parede lisa
É a parede em que **só a Garra** agarra (o resto do jogo é parede comum). O jogador precisa reconhecê-la **de
longe e em qualquer área**, então o sinal é o mesmo nas quatro, e só o material muda:
- **mais lisa e mais clara** que a parede comum da área (polida, quase sem junta, sem pedra solta);
- **três riscos fundos de garra na diagonal** em cada laje (o sinal "dá para subir com garras"), escuros, sem
  brilho teal (as Ruínas não usam teal, e assim fica igual em todo lugar).

## O formato (igual nas quatro áreas)
- Molde: `assets/source/moldes/cavernas/molde_parede_lisa_01.png` (1024x640): **duas colunas de 4 quadrados**.
  Cinza = parede, magenta = ar. O `_guia` numera as 8 lajes: é só para você entender, não anexe.
- Cada quadrado vira **uma laje inteira, com junta nas quatro bordas**. Assim qualquer laje encaixa em cima,
  embaixo ou do lado de qualquer outra, e a parede pode ter a altura e a largura que a sala pedir. O jogo sorteia
  uma das 8 por célula (por isso as lajes são parecidas, mas não iguais: os riscos mudam de lugar).
- O contorno escuro da borda da parede o jogo desenha; a arte não precisa.

## Como fazer (para cada área)
1. **Conversa nova** no Gemini ou no ChatGPT (com edição de imagem).
2. Anexe **as 2 imagens, nesta ordem**: 1) o molde; 2) o terreno da área (o arquivo indicado em cada prompt).
3. Cole o bloco inteiro e envie.
4. Confira antes de salvar: as duas colunas estão no mesmo lugar e do mesmo tamanho do molde; o fundo continua
   magenta liso; dá para ver as 8 lajes separadas por junta; cada laje tem os três riscos; a parede é
   claramente **diferente** do terreno da imagem 2 (mais lisa e mais clara).
5. Se errou o tamanho ou a forma, gere de novo numa conversa nova (pedir "conserta" costuma mudar o desenho).
6. Salve em `assets/source/parede_lisa/` com o nome indicado e me mande. Pode mandar uma de cada vez.

**Ordem sugerida:** P2 Ruínas (já tem parede lisa no Salão), P1 Cavernas (só se quiser refazer), depois P3
Santuário e P4 Vila. Santuário e Vila ainda **não têm** parede lisa em nenhuma sala: a arte fica guardada até
alguém pôr uma (as salas delas são dos outros chats; decisão sua de onde).

---

### P1 Cavernas de Cristal (opcional, refazer o T4): `cavernas_parede_lisa_01.png`
Anexe: 1) `molde_parede_lisa_01.png` 2) `assets/source/cavernas/cavernas_terreno_01.jpg`

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes. No photorealism, no 3D render look.
Palette: cold greys, faded black, dark mineral brown, aged off-white. Lighting: dim and cold.

I am attaching 2 images:
- IMAGE 1 is a TEMPLATE: two vertical columns of 4 squares each. GREY = wall, MAGENTA = empty air.
- IMAGE 2 is the normal cave rock of this level, for reference only. Do NOT copy it: the wall you paint must look clearly DIFFERENT from it.

Task: paint every grey square of IMAGE 1 as one SLAB of a POLISHED SMOOTH WALL that can be climbed only with claws.
- The material: smooth pale-grey stone worn glassy by water, slightly shiny, with very faint thin pale veins; much smoother and paler than the rough rock of IMAGE 2. No loose stones, no crystals, no ledges, nothing to hold on to.
- Every slab has THREE deep parallel diagonal CLAW SCRATCHES, dark, cut into the stone (the sign that it can be climbed with claws). The scratches change place, angle and length a little from slab to slab, so the 8 slabs look similar but not identical. No glow in the scratches.
- Each slab fills its grey square exactly, with a thin dark joint on its four edges, so any slab can be placed above, below or beside any other.
Keep both columns exactly where they are, at exactly the same size. Do not paint anything on the magenta: it stays perfectly flat #FF00FF, with no shadow, glow or texture. No grid lines, no numbers, no text. Same image size as IMAGE 1 (1024x640).
```

### P2 Ruínas: `ruinas_parede_lisa_01.png`
Anexe: 1) `molde_parede_lisa_01.png` 2) `assets/source/ruinas_terreno_01.jpg`

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE RUINS, the cracked masonry of a colossal ancient temple.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes. No photorealism, no 3D render look.
Palette: cold greys, faded black, aged off-white, worn dull gold, dark mineral brown. No teal, no orange. Lighting: soft, from the upper left.

I am attaching 2 images:
- IMAGE 1 is a TEMPLATE: two vertical columns of 4 squares each. GREY = wall, MAGENTA = empty air.
- IMAGE 2 is the normal ruined masonry of this level, for reference only. Do NOT copy it: the wall you paint must look clearly DIFFERENT from it.

Task: paint every grey square of IMAGE 1 as one SLAB of a POLISHED SMOOTH WALL that can be climbed only with claws.
- The material: large slabs of polished pale off-white marble, the facing of the old temple that survived, worn smooth and slightly shiny, with faint grey veins and at most one thin hairline crack per slab; much smoother and paler than the cracked masonry of IMAGE 2. No loose blocks, no carvings to hold on to, no ledges.
- Every slab has THREE deep parallel diagonal CLAW SCRATCHES, dark, cut into the marble (the sign that it can be climbed with claws). The scratches change place, angle and length a little from slab to slab, so the 8 slabs look similar but not identical. No glow in the scratches.
- Each slab fills its grey square exactly, with a thin dark joint on its four edges, so any slab can be placed above, below or beside any other.
Keep both columns exactly where they are, at exactly the same size. Do not paint anything on the magenta: it stays perfectly flat #FF00FF, with no shadow, glow or texture. No grid lines, no numbers, no text. Same image size as IMAGE 1 (1024x640).
```

### P3 Santuário: `santuario_parede_lisa_01.png`
Anexe: 1) `molde_parede_lisa_01.png` 2) `assets/source/santuario_terreno_01.jpg`

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE SANCTUARY, a high sanctuary of resting souls built of pale limestone.
Mood: quiet faith, relief, melancholy. NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes. No photorealism, no 3D render look.
Palette: aged off-white, warm pale stone, soft greys, worn gold details. Lighting: soft, from the upper left.

I am attaching 2 images:
- IMAGE 1 is a TEMPLATE: two vertical columns of 4 squares each. GREY = wall, MAGENTA = empty air.
- IMAGE 2 is the normal stone of this level, for reference only. Do NOT copy it: the wall you paint must look clearly DIFFERENT from it.

Task: paint every grey square of IMAGE 1 as one SLAB of a POLISHED SMOOTH WALL that can be climbed only with claws.
- The material: smooth polished white limestone slabs, almost seamless, slightly shiny, very pale and cool next to the warm stone of IMAGE 2, with a thin worn gold line inlaid along the joints. No carvings, no moldings, no ledges, nothing to hold on to.
- Every slab has THREE deep parallel diagonal CLAW SCRATCHES, dark, cut into the white stone (the sign that it can be climbed with claws; they look like old wounds on a clean surface). The scratches change place, angle and length a little from slab to slab, so the 8 slabs look similar but not identical. No glow in the scratches.
- Each slab fills its grey square exactly, with a thin joint on its four edges, so any slab can be placed above, below or beside any other.
Keep both columns exactly where they are, at exactly the same size. Do not paint anything on the magenta: it stays perfectly flat #FF00FF, with no shadow, glow or texture. No grid lines, no numbers, no text. Same image size as IMAGE 1 (1024x640).
```

### P4 Vila: `vila_parede_lisa_01.png`
Anexe: 1) `molde_parede_lisa_01.png` 2) `assets/source/vila_terreno_01.jpg`

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE VILLAGE, a closed village of the living on a windy highland, poor houses of fieldstone and timber.
Mood: fear, shut doors, quiet grief. NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes. No photorealism, no 3D render look.
Palette: dark mineral brown, cold greys, faded black, aged off-white. Lighting: soft, overcast, from the upper left.

I am attaching 2 images:
- IMAGE 1 is a TEMPLATE: two vertical columns of 4 squares each. GREY = wall, MAGENTA = empty air.
- IMAGE 2 is the normal stone and timber of this level, for reference only. Do NOT copy it: the wall you paint must look clearly DIFFERENT from it.

Task: paint every grey square of IMAGE 1 as one SLAB of a SMOOTH WALL that can be climbed only with claws.
- The material: smooth panels of old whitewashed lime plaster over stone, dirty off-white, a little damp and stained by rain streaks running down, edges of each panel slightly worn; much smoother and paler than the rough fieldstone of IMAGE 2. No exposed stones, no timber beams, no nails, no ledges, nothing to hold on to.
- Every slab has THREE deep parallel diagonal CLAW SCRATCHES, dark, gouged through the plaster (the sign that it can be climbed with claws). The scratches change place, angle and length a little from slab to slab, so the 8 slabs look similar but not identical. No glow in the scratches.
- Each slab fills its grey square exactly, with a thin dark joint on its four edges, so any slab can be placed above, below or beside any other.
Keep both columns exactly where they are, at exactly the same size. Do not paint anything on the magenta: it stays perfectly flat #FF00FF, with no shadow, glow or texture. No grid lines, no numbers, no text. Same image size as IMAGE 1 (1024x640).
```

---

## Depois de gerar
O agente de código corta as 8 lajes de cada imagem (128 px cada, 32 no jogo), salva a folha da área em
`assets/sprites/world/` e faz o `CavernasTileArt` ("lisa") desenhar uma laje sorteada por célula no lugar do
desenho em código, com a folha da área da sala (Cavernas e o Salão das Ruínas primeiro). Santuário e Vila
entram quando alguma sala deles tiver parede lisa.
