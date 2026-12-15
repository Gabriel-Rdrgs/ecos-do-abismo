# Prompts de Arte — Cura: Âmbar dos Colossos

Tudo o que envolve a cura do jogo. Substitui o "frasco de cura" genérico (seção 5 do
`prompts_arte_hud.md`, que fica obsoleta).

Os prompts estão em **inglês** porque os geradores de imagem seguem melhor instruções em inglês.
As explicações estão em português. Cada bloco já vem **completo**: copie a caixa cinza inteira e cole.

---

## 1. O conceito (aprovado)

> *Os Colossos não choravam de dor. Choravam para lembrar.*

Na Era dos Colossos, os gigantes viviam em harmonia com os Ecos. Quando sofriam, escorria deles
uma seiva quente que endurecia em **âmbar**. Dentro do âmbar ficou presa uma memória daquele tempo
de paz. O Eco-Vagante é uma alma feita de memórias partidas: ao esmagar uma lasca de âmbar contra a
runa do peito, ele absorve essa memória de quando o mundo estava inteiro, e as rachaduras do corpo se fecham.

| No jogo | O que é | Como aparece |
|---|---|---|
| **Lasca de Âmbar** | a "carga" de cura (hoje: 3) | ícone na HUD, cheio ou gasto |
| **Usar a lasca** | tecla Q, 0,7 s exposto | o personagem aperta a lasca contra a runa do peito |
| **Veio de Âmbar** | upgrade: +1 lasca para sempre | pedaço de colosso caído com um veio de âmbar brilhando |
| **Recarga** | ao descansar no altar | as lascas "se refazem" com o calor do altar |

Por que funciona:
- **Âmbar guarda coisas presas no tempo.** É a metáfora perfeita para memória, o tema do jogo.
- **O primeiro bioma** (Ruínas Cinzentas) é da Era dos Colossos: os Veios de Âmbar aparecem em
  estátuas e corpos de gigantes, que já estão no cenário.
- **A cor âmbar não briga com nada:** o teal é o Eco, o azul é a mana e o vermelho é a vida.

### Textos dos itens (para o futuro inventário)
- **Lasca de Âmbar** — *Seiva endurecida de um Colosso. Guarda o calor de uma era em que o mundo
  lembrava de si mesmo. Esmagada contra a alma, fecha suas rachaduras por um instante.*
- **Veio de Âmbar** — *Ainda pulsa dentro da pedra do gigante caído. Quem o arranca carrega uma
  lasca a mais. Dizem que os Colossos choravam para não esquecer.*

---

## 2. Passo a passo (leia uma vez)

1. Gere **A1 primeiro**. Ela define como o âmbar se parece.
2. Nas outras (A2, A3, A4), **anexe a imagem A1** junto do prompt, para o âmbar sair igual.
3. Na A4 (animação), anexe **também** `assets/source/ecovagante_referencia_01.jpg` (o personagem).
4. Use uma **conversa nova** para cada bloco, copie a caixa inteira e envie.
5. Me mande as imagens aqui. Eu recorto, integro e troco o frasco provisório por elas.

Fundos:
- **Objetos (A1, A2, A4): magenta liso `#FF00FF`.**
- **Efeitos de luz (A3): preto puro `#000000`.** No Godot o preto some e só a luz fica.

---

## 3. Os prompts

### A1. Lasca de Âmbar — ícone cheio e gasto (FAÇA PRIMEIRO)
As duas versões na mesma imagem, para combinarem. A da direita aparece na HUD quando as lascas acabam.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game UI icon, crisp readable silhouette, soft shading, soft inner glow, clean edges.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: warm glowing AMBER (around #E8963A, pale gold core) used only for the amber.

Create two versions of the same game ICON, side by side, same size and same shape:
an "AMBER SHARD" — a rough, chunky shard of fossil amber broken from something enormous, about as tall as a thumb, with a jagged top and a flatter base where a sliver of grey cracked stone is still attached.
LEFT version (full): the amber glows warmly from inside; deep in the amber there is a faint trapped shape — a tiny curled leaf or a wisp of light, like a preserved memory. Pale-gold highlight on one facet.
RIGHT version (spent): the exact same shard but dull, cloudy, grey-brown and cold, with a fine crack across it and no glow.
Simple, bold silhouettes that read clearly at 28 px tall. Upright, centered in each half.
Canvas 1024x512: each icon about 380 px tall, one centered in each half. Flat solid magenta (#FF00FF) background. No text, no frame, no shadow.
```
Salvar: `ambar_lasca_icone_01.png`

### A2. Veio de Âmbar (item na fase)
Fica flutuando ou encravado no cenário. Pegar dá +1 lasca para sempre.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft shading, soft glow, clean edges.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: warm glowing AMBER (around #E8963A, pale gold core), matching the attached amber shard icon.

Create a single small collectible ITEM for a 2D side-view game: an "AMBER VEIN" — a fist-sized broken chunk of grey cracked colossus stone (it looks like a fragment of a giant statue's finger or knuckle), with a thick vein of glowing amber running through it and bulging out of the crack like hardened tears. A few tiny drops of amber at the bottom edge.
It must look precious and clearly different from the small shard: bigger, with more stone and more glow.
Must read clearly at 36 px tall. Centered, slightly tilted.
Canvas 512x512, item about 380 px tall, centered. Flat solid magenta (#FF00FF) background. No text, no frame, no shadow.
```
Salvar: `ambar_veio_item_01.png`

### A3. Efeito de cura (6 quadros) — efeito de luz
Toca no peito do personagem quando a cura acontece. Também serve ao pegar um Veio de Âmbar.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Rendering: stylized hand-painted 2D game art, soft glow, clean shapes. No photorealism.
Accent: warm glowing AMBER (around #E8963A) with a pale gold-white core.

Create a horizontal sprite strip of 6 frames of a HEALING effect for a 2D side-view game, played once.
Frame 1: a small bright amber spark in the center.
Frames 2–3: thin glowing amber lines spread outward from the center like cracks or veins of light, with a soft warm glow.
Frames 4–5: the veins fade while small amber motes and tiny shards of light drift upward.
Frame 6: only a few faint motes remain, almost gone.
Keep it compact (it sits on the character's chest, roughly the size of a torso). Centered in every frame.
Frames 256x256 each, left to right, no gaps (total 1536x256). Pure black (#000000) background. No character, no text.
```
Salvar: `vfx_cura_ambar_tira.png`

### A4. Eco-Vagante usando a lasca (4 quadros)
Anexe **as duas imagens**: `ecovagante_referencia_01.jpg` (o personagem) e a A1 (o âmbar).
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and sword edge; warm AMBER (around #E8963A) only for the amber shard and its glow.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Using the attached character reference sheet and the attached amber shard icon, create a horizontal sprite strip of 4 frames of the character HEALING with an amber shard, pure side view facing RIGHT, same character, scale and colors.
The sword stays lowered in the right hand; the small amber shard is held in the LEFT hand.
Frame 1: the left hand raises the glowing amber shard in front of the chest; the head bows slightly toward it.
Frame 2: the shard is pressed firmly against the chest rune; the amber light flares warmly and the rune turns amber for a moment.
Frame 3: the shard crumbles into light; warm amber glow runs along the cracks of the stone armor.
Frame 4: recovery — the left arm lowers, the glow fades, the chest rune returns to teal.
Frames 512x512 each, left to right, no gaps (total 2048x512). Character about 400 px tall, feet on the same baseline in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
Salvar: `ecovagante_cura_tira.png`

---

## 4. Frases de correção

Cole na mesma conversa, depois da imagem:
- "Make the amber warmer and more glowing, like honey lit from inside."
- "Simpler shape, fewer facets, it must read at a very small size."
- "Keep exactly the same shard shape for both versions; only the glow and color change."
- "The character must stay the same size and the feet on the same line in all frames."
- "Use a perfectly flat magenta #FF00FF background, no gradient, no shadow."
- "Pure black background, nothing else in the image except the light effect."
