# Prompts de Arte — Golpes para cima e para baixo

O código já existe: **W/↑ + ataque** bate para cima, **S/↓ + ataque no ar** bate para baixo (e quica no
que acertar, o "pogo"). Enquanto a arte não chega, o corpo usa a animação de ataque de lado e só o
corte (VFX) gira. Quando as tiras abaixo existirem, o `player_visuals.gd` passa a tocar
`attack_up` / `attack_down` sozinho: basta a animação existir no `AnimationPlayer`.

Use o **bloco de estilo** e a referência de sempre (`prompts_arte_player_feel_1.md`, seções 1 e 2):
anexe `assets/source/ecovagante_referencia_01.jpg`, quadros 512 × 512, fundo magenta liso, olhando
para a DIREITA, sem desenhar o rastro do corte (o VFX é separado).

---

### D1. Golpe para cima (4 quadros) — no chão e no ar
```
[paste STYLE GUIDE]

Using the attached reference sheet, create a horizontal sprite strip of 4 frames for an UPWARD SWORD SLASH, pure side view facing RIGHT, same character, scale and colors.
Frame 1 (anticipation): sword held low in front of the hips, body slightly crouched, looking up.
Frame 2 (active): fast rising arc — the arm sweeps up so the sword points straight UP above the head, blade fully extended, body stretched upward, heels lifting slightly.
Frame 3 (follow-through): sword continues a little past vertical toward the back, cape and hood flaring upward.
Frame 4 (recovery): returning to a guarded stance, sword lowered in front.
The sword reach in frame 2 should extend clearly above the head (about half the character height).
Do NOT draw the slash trail effect. Frames 512x512 each, left to right, no gaps (total 2048x512). Feet baseline consistent. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
Salvar: `assets/source/ecovagante_attack_up_tira.jpg` (ou .png)

### D2. Golpe para baixo no ar (3 quadros)
É só no ar, então não precisa de pés no chão: o corpo fica "encolhido" acima da espada.
```
[paste STYLE GUIDE]

Using the attached reference sheet, create a horizontal sprite strip of 3 frames for a DOWNWARD AERIAL SWORD STRIKE, pure side view facing RIGHT, same character, scale and colors. The character is in mid-air.
Frame 1 (anticipation): knees pulled up, sword raised beside the head with both hands, cape floating upward.
Frame 2 (active): fast downward stab/slash — the sword points straight DOWN below the feet, arms extended down, legs tucked to the sides so the blade is the lowest point, cape and hood blown upward.
Frame 3 (recovery): body uncurling, sword still low, legs opening for balance.
The sword reach in frame 2 should extend clearly below the feet (about half the character height).
Do NOT draw the slash trail effect. Frames 512x512 each, left to right, no gaps (total 1536x512). Keep the body centered horizontally and at the same height in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
Salvar: `assets/source/ecovagante_attack_down_tira.jpg` (ou .png)

---

## Integração (agente de código)
- Acrescentar as duas linhas em `ANIMS` do `tools/art/process_art.py` e criar as animações
  `attack_up` (4 quadros) e `attack_down` (3 quadros) no `AnimationPlayer` do player, com a mesma
  duração do `attack` (golpe 0,15 s + recuperação 0,30 s).
- No golpe para baixo, conferir se a ponta da espada do quadro 2 cai dentro da hitbox
  (`DOWN_OFFSET` / `DOWN_SIZE` em `player_combat.gd`); no de cima, `UP_OFFSET` / `UP_SIZE`.
