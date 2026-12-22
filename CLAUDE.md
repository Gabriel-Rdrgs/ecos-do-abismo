# CLAUDE.md — Ecos do Abismo

Instruções para agentes de IA (Claude Code, Antigravity, Codex). Leia este arquivo inteiro antes de qualquer tarefa.

## Projeto
Metroidvânia 2D com elementos Souls (Soulsvania) em **Godot 4 + GDScript**. O jogador é o Eco-Vagante, um fragmento de alma no Abismo. Fase atual: protótipo técnico (Fase 1 → Fase 2, Player Feel Pass 1).

O desenvolvedor é **júnior**: explique o que mudou e por quê, em português, em passos pequenos.

## Leia antes de agir (nesta ordem)
1. `docs/04_production/backlog.md` — o que fazer agora (itens abertos)
2. `docs/02_technical/tech_design.md` — arquitetura, collision layers, sinais, convenções
3. `docs/01_game_design/gdd.md` — design do jogo (consulte só a seção relevante)
4. `docs/03_art_animation/art_bible.md` e `animation_bible.md` — apenas para tarefas visuais
5. `docs/05_ai_handoffs/workflow.md` — fluxo entre áreas

## Diretrizes "Hollow Knight" (dev, 21/12) — valem para TODO trabalho de design, área, sala, inimigo e chefe
Leia `docs/01_game_design/diretrizes_hollow_knight.md` (seção 0 no mínimo) antes de criar ou mudar conteúdo jogável.
Resumo do que é obrigatório:
- **Dano não se inventa:** o dano de todo inimigo sai da tabela de faixas (seção 4.3): meta de **golpes para morrer**
  (Área 1: comum 7, chefe 5–6; fim do jogo: comum 4–5, chefe 4). Todo golpe tem aviso (visual + som).
- **Cura híbrida:** Lascas de Âmbar curam 30% em 0,9 s e se recarregam com dano causado (seção 5).
- **Morte:** a Sombra do Eco luta; enquanto existe, mana máxima −1/3 (seção 6; arte em `prompts_arte_sombra.md`).
- **Âncora nunca na porta do chefe:** 1–2 salas antes, corrida de 20–40 s, atalho na 1ª passagem (seção 7).
- **Perigos em toda área, menos no Santuário das Almas** (lá só o desafio do sino; dev, 22/12) (espinhos e afins, dano de um golpe comum da faixa, volta ao chão seguro) (seção 8).
- **Vida cresce explorando:** Vigor com retorno menor + Últimos Ecos (Vagantes que pararam no caminho; +10 cada; seção 9).
- **Build mágica:** a Sede da Lâmina e a família dela (seção 13) são a única forma de ganhar mana fora do descanso.
- **Liberdade:** travado num chefe, o jogador sempre tem outro lugar para ir e ficar mais forte (seção 1.18).
- **Checklists** de sala, inimigo, chefe e área (seção 11) entram no documento de layout de cada área.
- Pegamos **princípios** do HK, nunca nomes, artes, músicas, salas ou chefes dele.

## Som e música
Leia `docs/03_art_animation/audio_bible.md` antes de criar ou trocar qualquer som ou música: cada inimigo e chefe
com **sons próprios** (ids com o prefixo dele), todo golpe com som de aviso, morte própria, chefe com música em duas
fases. Prompts de geração por IA em `docs/05_ai_handoffs/prompts_audio.md`; **todo prompt de som termina com a duração**
(ex.: `0.5 seconds.`), além de trazê-la no título. Antes de criar som para um momento
grande (chefe vencido, Colosso, cutscene), veja os **sons guardados** (`audio_bible.md`, seção 2.4) e sugira ao dev.

## Regras de trabalho
- **Uma tarefa do backlog por sessão.** Escolha o menor incremento jogável.
- Prioridade: jogabilidade testável > legibilidade > feedback > beleza > sofisticação.
- Nunca redefina a visão macro do jogo sozinho. Decisões de design vão para o desenvolvedor.
- Faça commits pequenos, com mensagem clara. Não faça commit de código que não abre no Godot.
- **Branches (dev, 22/12):** trabalhe e faça commit **direto na `master`** (`git pull` antes, `git push` depois). Só
  existem dois branches: `master` e `feat/pantano` (só o trabalho do Pântano). Não crie outros sem o dev pedir; se a
  ferramenta abrir a sessão num branch próprio, leve o trabalho para a `master` e avise o dev do branch que sobrou.
  Nunca use force-push na `master`.
- Ao concluir: marque o item no `backlog.md`, registre no `CHANGELOG.md` e atualize `tech_design.md` se a estrutura mudou.
- Não mexa em arquivos `.uid` e `.import` manualmente.
- Se algo for ambíguo, pergunte antes de implementar.

## Convenções de código
- GDScript **tipado** (`var x: int`, `func f() -> void`).
- Uma cena principal por entidade; script principal com o mesmo nome da cena.
- Scripts pequenos e com responsabilidade única (evitar scripts monolíticos). Exemplo: `player.gd` integra, `player_combat.gd` ataca, `player_magic.gd` conjura.
- Cálculo separado de lógica visual. Dano passa por `CombatCalculator` (`scripts/systems/combat_calculator.gd`, classe estática, **não** é autoload).
- Comunicação por **sinais**, sem polling. Layout estilo Souls (decisão do dev, 16/12; o teste `tests/controls_check.gd` trava a tabela). Teclas: Espaço pula, J ataque (W/S + J = golpe para cima / para baixo no ar), L ataque forte, Shift dash, U parry, K magia, Q usa o item do cinto (âmbar ou consumível), E interagir/descansar, R troca magia, F troca item do cinto, Esc pausa, Tab/I inventário. Controle: A pula, RB ataque, RT ataque forte, LT dash, LB parry, B magia, X usa o item do cinto, Y interage, direcional ↑/↓ troca magia, ←/→ troca item do cinto, **Start pausa, Select inventário**; o direcional não move (só o analógico esquerdo). Na tela do inventário: F/R (teclado) ou RB/LB (controle) trocam de aba, setas/WASD/direcional andam na grade, E/J/Espaço/Enter ou A equipam e tiram do cinto (aba Consumíveis), Esc/B voltam; na aba Mapa o R é o zoom. A HUD escuta `hp_changed`, `stamina_changed`, `mana_changed` e `eco_changed` do player. Teclas mostradas na tela: use `ActionPrompt` (ações do InputMap), nunca a letra escrita à mão: ela troca sozinha para o botão do controle (autoload `InputDevice`).
- Use nós `Timer` em vez de `await create_timer`.
- Refatore só quando houver ganho real de clareza.

## Estrutura real do repositório
- `scenes/` e `scripts/` com subpastas `player`, `enemy`, `ui`, `world`, `projectiles` (e `systems`, `autoload` em scripts)
- `assets/` (sprites, texturas, vfx, ui), `docs/`
- Cena de teste: `scenes/world/test_level.tscn` + `scripts/world/test_level.gd`
- Atenção: o `tech_design.md` descreve `enemies/` como estrutura *desejada*; hoje a pasta se chama `enemy/`. Não renomeie sem pedir.

## Collision layers (não alterar sem registrar)
| Layer | Valor | Uso |
|---|---|---|
| 1 | 1 | Player |
| 2 | 2 | AttackArea do player |
| 3 | 4 | HurtBox do player |
| 4 | 8 | HurtBox dos inimigos |
| 5 | 16 | Mundo (chão, paredes) |
| 6 | 32 | Ataques inimigos |

Regras: Player → Layer 1/Mask 16. Chão/paredes → Layer 16/Mask 0. AttackArea → Layer 2/Mask 8. HurtBox do inimigo → Layer 8/Mask 2 (o corpo do inimigo fica fora da Layer 8). HurtBox do player → Layer 4/Mask 32. Ataque inimigo → Layer 32/Mask 4.

## Fórmulas de atributos
- HP = 100 + 20×min(VIG,20) + 10×clamp(VIG−20,0,15) + 4×max(VIG−35,0) + 10×(Últimos Ecos)
- STA_MAX = 50 + STA * 10
- MANA_MAX = 20 + (INT + FTH) * 4 (mana = magia; só enche ao descansar/renascer, exceto pela família da Sede da Lâmina; o **Eco** é o recurso ganho dos inimigos e perdido na morte)

## Testes
- Ainda não há testes automáticos. Ao implementar lógica de cálculo (dano, stats), proponha testes com GdUnit4 ou GUT e peça aprovação antes de adicionar o plugin.
- **Rode só os testes ligados ao que mudou** (cada um abre o Godot: a bateria inteira leva ~15 min). A bateria
  completa só antes de mexer em algo compartilhado (GameManager, player, salas) ou quando o dev pedir.
- Sempre diga ao desenvolvedor **como testar manualmente** no Godot (qual cena abrir, quais teclas apertar, o que deve acontecer).

## Arte (resumo da art_bible)
- Tom: ruína, melancolia, mistério, espiritualidade corrompida. Evitar fantasia medieval limpa.
- Paleta base: cinzas frios, preto desbotado, off-white envelhecido, dourado gasto, marrom mineral.
- Acentos: teal espectral (eco), branco-dourado (Conclave), laranja ígneo (Abismo).
- Legibilidade acima de detalhe. Silhueta clara em visão lateral.
- Ao pedir imagens a outra IA: escreva o prompt **em inglês** (o gerador responde melhor; a explicação em volta fica em português), com a paleta acima, peça fundo sólido liso e salve em `assets/sprites/` com nomes padronizados (`personagem_acao_frame.png`).

## Divisão entre ferramentas
- Um agente de código por vez no repositório. Faça commit antes de trocar de ferramenta.
- Geração de imagens fica com ChatGPT/Gemini; o agente de código integra os arquivos ao Godot.

## Próximos itens abertos (ver backlog para a lista atual)
- Revisar magia simples (`eco_projectile`)
- Consolidar dummy/inimigo com HurtBox separado
- Player Feel Pass 1: assets mínimos, AnimationPlayer com máquina de estados, feedback de ataque/dash/cast
