# O que falta gerar (22/12/2026)

Os perigos das Cavernas (diretrizes HK, Fase 4) já estão no jogo com **arte e sons provisórios** (os cristais teal
recoloridos e sons de cristal de outros inimigos). Os prompts abaixo trazem a versão definitiva. Todo o resto já
chegou: as músicas M0–M6 e M9–M15, os efeitos S1–S9, C1–C17, G1–G8, U1–U4, V1–V6 e as imagens dos documentos de prompts.

## 1. Perigos das Cavernas — imagens (ChatGPT/Gemini)

Fundo magenta liso (#FF00FF), como os outros cenários. Salve em `assets/source/cavernas/` com os nomes indicados e me
avise: o `tools/levels/cavernas/processar_perigos.py` passa a usar estas no lugar dos cristais recoloridos.

### P1. Cristais cortantes (tira que emenda) — `cavernas_cristais_cortantes_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette: cold greys, faded black, dark mineral brown. These crystals are a DANGER: deep igneous red-orange (#D9542B to #F08A4B), sharp and jagged, clearly different from the pale teal crystals of the area. No teal on them.

A HAZARD STRIP for the floor: a long horizontal row of SHARP, JAGGED red-orange crystal shards growing out of a thin band of dark cave rubble, 1536x192. The shards point UP and slightly outward like blades, of mixed heights (tallest about 70% of the image height), tightly packed with no wide gaps, every shard ends in a clean sharp point. The rubble band at the bottom is flat and continuous. The LEFT and RIGHT edges must match so the strip can repeat seamlessly (the same rubble height and no shard cut in half at the edges). Pure side view. Everything that is not crystal or rubble is flat solid magenta (#FF00FF). No glow halo, no characters, no text.
```

### P2. Cristal que cai (pendurado no teto) — `cavernas_cristal_que_cai.png`
```
(same STYLE GUIDE and palette as P1)

A single CLUSTER OF RED-ORANGE CRYSTALS HANGING FROM A CAVE CEILING, two parts side by side on one 1024x512 image:
LEFT: only the small chunk of dark ceiling rock it hangs from, flat on top (it touches the ceiling), with a few broken crystal stubs under it, about 300 px wide and 90 px tall.
RIGHT: only the crystal cluster that falls: one long central crystal pointing straight DOWN with a sharp tip, surrounded by smaller jagged crystals, about 260 px wide and 380 px tall, its top edge flat (where it broke from the rock), with a few hairline cracks glowing faintly orange (it is about to break loose).
Pure side view. Everything else flat solid magenta (#FF00FF). No glow halo, no characters, no text.
```

## 2. Perigos das Cavernas — sons (ElevenLabs): C18

Mesmo jeito dos C1–C17 (`prompts_audio.md`): gere 4 de cada, guarde 2 e me mande os wav. Força **0,7**.
- **C18a Aviso** (`queda_cristal_warn`; **0,7 s**: cobre o tremor de 0,6 s):
```
A cluster of crystals hanging from a cave ceiling starting to crack loose: sharp glassy cracking and creaking, tiny crystal grit and dust trickling down, a faint rock rumble. Tense, close. No music, no voice. 0.7 seconds.
```
- **C18b Queda** (`queda_cristal_fall`; **0,4 s**):
```
A heavy crystal shard falling fast through the air: a short sharp whistling whoosh with a faint glassy ring. No impact, no voice. 0.4 seconds.
```
- **C18c Quebra** (`queda_cristal_shatter`; **1,0 s**):
```
A big crystal cluster smashing on a rock floor: a bright loud glass shatter, shards scattering and tinkling on stone, a short dull rock thud under it. Cave reverb. No explosion, no voice. 1.0 seconds.
```

**Fica de fora daqui** (não é geração por IA ou ainda não tem prompt): M7 e M8 (chefes do Pântano e do Vale, quando
eles existirem), os sussurros em latim gravados por você (`sussurros_latim.md`) e a capa da M2, que veio com o título
errado escrito pela IA ("In-ash of…"), para trocar quando você refizer as capas.
