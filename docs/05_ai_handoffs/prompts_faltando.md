# O que falta gerar (21/12/2026)

Só os prompts dos assets que **ainda não chegaram**, todos num lugar só (copiados do documento de origem). Quando um
item chegar e entrar no jogo, o agente apaga ele daqui.

**Já está no jogo:** as músicas M0–M6 e M9–M15, os efeitos S1–S9, C1–C13, G1–G8, U1–U4, V1–V6 e todas as imagens dos
documentos de prompts. Falta só o que está abaixo: o golpe leve, o pogo, a Mariposa e a laje que vira, que ainda usam gravações antigas (o dev pediu
para trocar, 21/12).

| # | O quê | Ferramenta | Quantos arquivos |
|---|---|---|---|
| 1 | C14 Ataque leve (`swing`) | ElevenLabs | 3 |
| 2 | C15 Pogo, preciso e fraco (`pogo`, `pogo_soft`) | ElevenLabs | 2 + 2 |
| 3 | C16 Mariposa de Cinza: aviso, mergulho e morte | ElevenLabs | 2 + 2 + 2 |
| 4 | C17 Laje que vira: aviso, virar e voltar | ElevenLabs | 2 + 2 + 2 |

**Fica de fora daqui** (não é geração por IA ou ainda não tem prompt): M7 e M8 (chefes do Pântano e do Vale, quando
eles existirem), os sussurros em latim gravados por você (`sussurros_latim.md`) e a capa da M2, que veio com o título
errado escrito pela IA ("In-ash of…"), para trocar quando você refizer as capas.

---

## Sons no ElevenLabs (Sound Effects)

**Como gerar** (resumo de `prompts_audio.md`):
- **Duração:** a indicada em cada prompt (não deixe no automático).
- **Força do prompt (Prompt Influence):** **0,7**; suba para 0,8 se ele inventar música, voz ou outro objeto.
- **Laço** desligado. Escolha a que começa na hora (sem silêncio antes), sem música, com fim limpo.
- **Salve** em `assets/source/audio_ia/efeitos/` com o código + `_v1`, `_v2`… (ex.: `C14_swing_v1.mp3`) e mande no
  chat: o agente corta, iguala o volume e liga no jogo.

### 1. Ataque leve (C14) · id `swing` · **0,35 s** · força **0,7** · gere 6, guarde 3
O som mais repetido do jogo: curto, leve e que não cansa. Salvar `C14_swing_v1…v3`.
```
A light old sword swung fast by a ghostly wanderer: short crisp swish of air, a faint glassy shimmer at the tip. Dry, close, quick. No impact, no metal ring, no voice. 0.35 seconds.
```

### 2. Pogo (C15) · ids `pogo` e `pogo_soft` · força **0,7** · gere 4 de cada, guarde 2
**Preciso** (acertou em cheio um inimigo ou espinho) · **0,5 s** · salvar `C15_pogo_v1…`
```
A sword tip striking down on a hard shell, then bouncing up: a crisp sharp tick of steel on stone, a short springy upward whoosh, tiny glass shimmer. Dry, close. No voice, no ring. 0.5 seconds.
```
**Fraco** (quicou de raspão) · **0,45 s** · salvar `C15_pogo_soft_v1…`
```
A sword tip glancing down off soft ground and bouncing up: a dull muffled tap, a soft short upward swish of cloth and air. Dry, close, quiet. No ring, no voice. 0.45 seconds.
```

### 3. Mariposa de Cinza (C16) · força **0,7** · gere 4 de cada, guarde 2
Asas de pó e cinza, chiado seco: nada de pássaro, morcego ou inseto de verão.

**Aviso do mergulho** · id `moth_windup` · **0,5 s** (o tempo exato do aviso no jogo) · salvar `C16_mariposa_aviso_v1…`
```
A large ash moth rearing up before a dive: dry dusty wings flaring with a papery rustle, a thin raspy hissing screech rising, ash puffing. Close, eerie. No bird, no bat squeak, no voice. 0.5 seconds.
```
**Mergulho** · id `moth_dive` · **0,5 s** · salvar `C16_mariposa_mergulho_v1…`
```
A large ash moth diving fast: a sharp papery wing whoosh passing by, dry dust trailing behind, quick swell then cut. Dry, close. No wind howl, no laser, no voice, no impact. 0.5 seconds.
```
**Morte** · id `moth_death` · **1,2 s** · salvar `C16_mariposa_morte_v1…`
```
A large ash moth struck down: a brittle papery crunch, a weak fading raspy hiss, wings crumbling into dry ash and dust drifting down. Quiet, melancholic. No squeal, no splat, no voice. 1.2 seconds.
```

### 4. Laje que vira (C17) · força **0,7** · gere 4 de cada, guarde 2
Laje de pedra pendurada por **uma** corrente: ao pousar, treme por 0,55 s (aviso), vira em 0,22 s e derruba quem está em cima; 2,2 s depois volta ao lugar em 0,6 s. Pedra e ferro velho, nada de madeira.

**Aviso** · id `slab_creak` · **0,6 s** (cobre o tremor) · salvar `C17_laje_aviso_v1…`
```
A heavy stone slab hanging by one rusty chain starts to give way: the chain creaks and rattles under strain, stone grinding, grit trickling down. Tense, close. No music, no voice. 0.6 seconds.
```
**Virar** · id `slab_tip` · **0,9 s** · salvar `C17_laje_vira_v1…`
```
A hanging stone slab suddenly tipping over: a loud chain clank snapping taut, heavy stone swinging and scraping, dust and pebbles falling. Stone hall reverb. No crash, no explosion, no voice. 0.9 seconds.
```
**Voltar ao lugar** · id novo `slab_return` · **1,0 s** (hoje a volta não tem som) · salvar `C17_laje_volta_v1…`
```
A heavy stone slab swinging back level on its chain: slow rusty chain rattle, a low stone groan, a soft dull thud as it settles, a little dust. Stone hall reverb. No music, no voice. 1.0 seconds.
```
