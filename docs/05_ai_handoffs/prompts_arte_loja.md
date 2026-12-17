# Prompts de arte — ícones da loja do Santuário

**Entregues (17/12):** Luz Reconfortante, Lâmina Sagrada, Agulhas de Cristal, Sebo Consagrado, Sebo de
Lampadário, Gume de Eco, Leque de Eco, Dardo Errante e a agulha em voo (`agulha_em_voo.jpg` → `assets/vfx/vfx_agulha_cristal.png`, `SHOP_VFX`). As fontes ficam em `assets/source/icones_loja/<nome>.jpg`; `python3 tools/art/process_art.py loja`
recorta o fundo, centra e grava os PNGs de 64 × 64 nos lugares abaixo.

Provisórios sobrando: os três **objetos dos arcos** (seção no fim: Cinza do Incensário, Frasco de Cristal e Frasco com Água Parada), que hoje usam ícones da loja emprestados. Para um item novo: gere a imagem com fundo cinza-escuro liso, salve em `assets/source/icones_loja/` com o
nome do item, acrescente o nome em `SHOP_ICONS` (`process_art.py`; se havia provisório, tire a linha dele de
`placeholder_icons.py`) e rode o comando acima.

Referência de estilo: os ícones que já existem (`icone_dardo_de_eco.png`, `icone_olhar_faminto.png`): objeto
pintado, sem moldura, um pouco de brilho, legível pequeno.

## Loja da Liriel (entregue)

### Luz Reconfortante (rito de cura)
```
Game inventory icon, hand-painted dark fantasy style. A small brass censer-lantern held from a short chain,
glowing with a soft warm amber-white light that spills out in gentle rays; tiny motes of light drifting
upward. Worn gold metal with dark patina, melancholic sacred mood, ruined cathedral aesthetic.
Single centered object, clean readable silhouette at small size, no frame, no text.
Palette: faded gold, warm amber light, off-white glow, cold grey shadows.
Plain flat solid dark grey background (#2a2a2e) for easy cutout. Square 1:1.
```

### Lâmina Sagrada (rito de encantamento)
```
Game inventory icon, hand-painted dark fantasy style. A worn steel sword blade seen diagonally (hilt bottom-left,
tip top-right), its edge lit by a thin line of white-gold holy light, with faint glowing prayer script
running along the fuller. Old leather grip, tarnished brass crossguard. Melancholic, sacred, slightly corrupted.
Single centered object, clean readable silhouette at small size, no frame, no text.
Palette: cold grey steel, white-gold glow, faded gold, mineral brown.
Plain flat solid dark grey background (#2a2a2e) for easy cutout. Square 1:1.
```

## Cinto e Elowen (entregues)
Memória vai em `assets/ui/memorias/`; consumível em `assets/ui/consumiveis/`. Mesmo estilo e fundo dos prompts acima.

### Gume de Eco → `assets/ui/memorias/icone_gume_de_eco.png`
```
Game inventory icon, hand-painted dark fantasy style. A worn steel sword seen diagonally (hilt bottom-left,
tip top-right), its edge coated in spectral teal crystallized echo, small translucent crystal shards
floating off the blade. Cold, arcane, melancholic. Single centered object, readable at small size,
no frame, no text. Palette: cold grey steel, spectral teal glow, faded black.
Plain flat solid dark grey background (#2a2a2e) for easy cutout. Square 1:1.
```

### Agulhas de Cristal → `assets/ui/consumiveis/icone_agulhas_de_cristal.png`
```
Game inventory icon, hand-painted dark fantasy style. Three long thin needles of translucent teal crystal,
bundled with a worn leather cord, slightly fanned out. Faint inner glow. Scholar's tool turned weapon.
Single centered object, readable at small size, no frame, no text.
Palette: spectral teal, off-white highlights, mineral brown leather.
Plain flat solid dark grey background (#2a2a2e) for easy cutout. Square 1:1.
```

### Sebo Consagrado → `assets/ui/consumiveis/icone_sebo_consagrado.png`
```
Game inventory icon, hand-painted dark fantasy style. A small cracked clay jar of pale candle tallow,
sealed with white-gold wax stamped with a small sun sigil, a soft warm glow seeping from the rim.
Humble sacred object from a ruined chapel. Single centered object, readable at small size, no frame, no text.
Palette: aged off-white, faded gold, warm amber glow, mineral brown clay.
Plain flat solid dark grey background (#2a2a2e) for easy cutout. Square 1:1.
```

### Sebo de Lampadário → `assets/ui/consumiveis/icone_sebo_de_lampadario.png`
```
Game inventory icon, hand-painted dark fantasy style. A dented old tin lamp-oil can filled with dark tallow
mixed with glittering teal crystal dust, a faint teal glow at the opening. Alchemical, scholarly, worn.
Single centered object, readable at small size, no frame, no text.
Palette: cold grey tin, faded black, spectral teal sparkle.
Plain flat solid dark grey background (#2a2a2e) for easy cutout. Square 1:1.
```

### Agulha em voo → `assets/vfx/vfx_agulha_cristal.png` (96 × 16)
```
2D game projectile sprite, side view: a single thin needle of translucent teal crystal flying horizontally,
point to the right, with a short faint glow trail. Hand-painted dark fantasy style.
Plain flat solid dark grey background (#2a2a2e). Wide 6:1 image.
```

## Arcanas da Elowen (entregues)

### Leque de Eco → `assets/ui/memorias/icone_leque_de_eco.png`
```
Game inventory icon, hand-painted dark fantasy style. Three small spectral teal echo darts bursting outward
in a fan from a single glowing point, like a hand of cards made of light. Arcane, melancholic.
Single centered composition, readable at small size, no frame, no text.
Palette: spectral teal, off-white glow, faded black.
Plain flat solid dark grey background (#2a2a2e) for easy cutout. Square 1:1.
```

### Dardo Errante → `assets/ui/memorias/icone_dardo_errante.png`
```
Game inventory icon, hand-painted dark fantasy style. A single spectral teal echo dart curving through the air,
leaving a long curled glowing trail behind it, as if searching for something. Lonely, arcane, melancholic.
Single centered composition, readable at small size, no frame, no text.
Palette: spectral teal, off-white glow, faded black.
Plain flat solid dark grey background (#2a2a2e) for easy cutout. Square 1:1.
```

## Objetos dos arcos (pendentes)
Vão para `assets/ui/objetos/` (aba Objetos do inventário, junto com o mapa do Cálamo e o pergaminho). Já estão
em `SHOP_ICONS`; o comando pula a imagem que ainda não existe. Mesmo estilo e fundo dos prompts acima.
Depois de rodar o comando, troque o `icon` em `data/items/<nome>.tres` para `res://assets/ui/objetos/icone_<nome>.png`.

**Os dois frascos são o mesmo frasco.** Gere primeiro o vazio; para o cheio, mande o vazio junto como
referência ("same vial as the reference image") para o formato, a rolha e o vidro não mudarem.

### Cinza do Incensário → `assets/source/icones_loja/cinza_do_incensario.jpg`
Liriel guardou a cinza do incensário da Capela. "Ainda tem a forma de um nome."
```
Game inventory icon, hand-painted dark fantasy style. A small square of worn, frayed off-white linen cloth,
folded open, holding a little mound of soft grey incense ash. Pressed into the ash, the faint outline of a
single handwritten word in an old flowing script, unreadable, its strokes glowing very faintly white-gold
like the last warmth of an ember. A few ash flakes lifting off. Quiet, intimate, mournful, sacred.
Single centered object, clean readable silhouette at small size, no frame, no text, no legible letters.
Palette: aged off-white linen, cool ash grey, faded black, very faint white-gold glow.
Plain flat solid dark grey background (#2a2a2e) for easy cutout. Square 1:1.
```

### Frasco de Cristal → `assets/source/icones_loja/frasco_de_cristal.jpg`
Emprestado pela Elowen, vazio. "Leve como um fôlego. Feito para guardar o que não se pode segurar com as mãos."
```
Game inventory icon, hand-painted dark fantasy style. A slender, delicate empty vial of thin clear crystal
with a faint teal tint, a small worn cork stopper wrapped with a thread of faded brass wire. The glass is
very thin and catches a cold highlight along one side; it looks almost weightless. Scholar's instrument,
elegant and fragile. Standing upright, slightly turned.
Single centered object, clean readable silhouette at small size, no frame, no text.
Palette: clear glass with spectral teal tint, off-white highlights, faded gold wire, mineral brown cork.
Plain flat solid dark grey background (#2a2a2e) for easy cutout. Square 1:1.
```

### Frasco com Água Parada → `assets/source/icones_loja/frasco_com_agua.jpg`
A mesma ampola, cheia na fonte do Pântano. "Não se mexe, nem quando você corre. Parece esperar alguém olhar para ela."
```
Game inventory icon, hand-painted dark fantasy style. Same vial as the reference image: slender thin crystal
vial with a worn cork stopper and brass wire. Now filled two-thirds with dark, perfectly still water, deep
murky green-teal like a swamp pool, its surface flat as a mirror. On that surface, a single small pale
reflection, like a distant light or an eye looking back. The vial is tilted slightly, but the water does not
move. Uncanny, silent, patient.
Single centered object, clean readable silhouette at small size, no frame, no text.
Palette: clear glass with teal tint, dark murky green-teal water, off-white reflection, mineral brown cork.
Plain flat solid dark grey background (#2a2a2e) for easy cutout. Square 1:1.
```
