# Prompts dos chats em paralelo — 2ª rodada de áreas (19/12): Pântano e Vale

> **Atualização (dev, 23/12):** o prompt do **Chat D** abaixo foi **substituído** por `prompt_chat_pantano.md` (branch
> `feat/pantano`). O Pântano agora é **F2**. Não há `feat/vale`: só existem `master` e `feat/pantano`. O contrato das
> portas continua valendo.

Cada chat cria **uma área inteira**: layout, salas, inimigos, chefe, habilidade, NPCs e o mestre de Técnica.
Decisão do dev (19/12). Cada um na sua branch, saindo da `master` atualizada. Cole cada bloco num chat novo.

| Chat | Ferramenta | Branch | Área |
|---|---|---|---|
| D | Claude Code | `feat/pantano` | **Pântano da Podridão**: Rei dos Esporos → **Pulo Duplo**; Ivo, o Aluno; etapas 1–2 do arco da Elowen |
| E | Antigravity | `feat/vale` | **Vale dos Colossos Caídos**: Eco do Colosso Veloz → **Investida**; o Titã Remanescente; **Gorm** e a Técnica **Impacto** |

**Ordem de merge: D (Pântano) → E (Vale).** Os dois mexem em `scripts/player/` (o Pulo Duplo; a Investida e o
Impacto). O E faz `git merge master` depois do merge do D e resolve os conflitos.

## Como as áreas se ligam (contrato)
As **passagens entre áreas** (Santuário ↔ Pântano, Pântano ↔ Vale, Vale ↔ Vila) são abertas pelo chat principal
(o mesmo que abriu a Vila e as Cavernas) **depois** dos merges. Cada área deixa as suas portas prontas, cada uma
com uma porta de verdade (`door_left` / `door_right`):
- **Pântano ↔ Santuário:** `scenes/world/pantano/pantano_01_<nome>.tscn`, com porta à **direita** que volta para
  `res://scenes/world/santuario/santuario_03_passagem.tscn`, entrada `porta_esq` (a saída do Pântano, hoje com entulho).
- **Pântano ↔ Vale:** a "subida lisa" do Pântano (só com a Garra) termina numa porta para
  `res://scenes/world/vale/vale_01_pe.tscn` (nome fechado em 23/12), entrada `do_pantano`. O Vale cria essa entrada e uma porta de
  volta para a sala do Pântano, entrada `do_vale`. Os nomes das salas vão no `tech_design.md` de cada um; o chat
  principal confere e liga os dois lados depois.
- **Vale ↔ Vila:** a última sala do Vale tem a porta para o outro lado da **Ponte Partida**
  (`res://scenes/world/vila/vila_05_ponte.tscn`, entrada `do_vale`). O lado da Vila é do chat principal.
- O Rito do Alívio da Liriel já reage à primeira sala de qualquer pasta nova em `scenes/world/<área>/`: use as
  pastas `pantano/` e `vale/`, sem subpastas.

## Donos nesta rodada
| Arquivos | D (Pântano) | E (Vale) |
|---|---|---|
| `scenes/world/pantano/**`, `tools/levels/build_pantano.gd`, `tools/levels/pantano/**`, `scripts/world/pantano_*`, `assets/**/pantano*` | ✅ | ✗ |
| `scenes/world/vale/**`, `tools/levels/build_vale.gd`, `tools/levels/vale/**`, `scripts/world/vale_*`, `assets/**/vale*` | ✗ | ✅ |
| Inimigos: `scenes/enemy/pantano_*` / `vale_*` (e os chefes) | os do Pântano | os do Vale |
| `scripts/player/**` | só o **Pulo Duplo** (de preferência num script novo) | só a **Investida** e as **Técnicas** (scripts novos, ex.: `player_charge_dash.gd`, `player_techniques.gd`) |
| `scripts/player/player.gd` | só **acrescentar** as linhas que ligam o Pulo Duplo | só **acrescentar** as linhas da Investida e das Técnicas, depois do merge do D |
| NPCs | Ivo (`scenes/npc/ivo*`, `data/talks/ivo.tres`, `data/dialog/ivo_*`) e a **Elowen** (`data/talks/elowen.tres`, o `StillWater`) | o Titã Remanescente e o Gorm (`titan*`, `gorm*`) |
| `scripts/autoload/game_manager.gd` | só `_player_data` / `_apply_player_data`, se a habilidade precisar | idem, depois do merge do D |
| `scripts/enemy/enemy_base.gd` | só **acrescentar** | só **acrescentar** |
| `scripts/systems/item_catalog.gd` (`ORDER`), `audio_manager.gd`, `level_builder.gd` | só **acrescentar**, numa linha nova no fim | idem |
| Santuário, Vila, Cavernas, Ruínas (salas e builders), `talking_npc.gd`, `npc_talks.gd`, `project.godot`, autoloads, InputMap | ✗ (pergunte) | ✗ (pergunte) |
| CHANGELOG, backlog, CREDITS.md | só a seção "Pântano (feat/pantano)" | só a seção "Vale (feat/vale)" |

---

## Chat D — Pântano da Podridão (`feat/pantano`, Claude Code)

```text
# Contexto
Projeto "Ecos do Abismo" (Godot 4.8, GDScript tipado), metroidvânia Souls sobre cair, voltar e continuar.
O mundo e o tom estão fechados: agora é construir uma área inteira a partir do que já foi decidido, sem
redesenhar. Outro chat (E, Antigravity, branch feat/vale) constrói ao mesmo tempo o Vale dos Colossos Caídos.
Você entra primeiro no merge.

Antes de tudo, leia: CLAUDE.md; docs/05_ai_handoffs/prompts_chats_pantano_vale.md (OBRIGATÓRIO: o contrato das
portas e a tabela de donos); docs/04_production/backlog.md; docs/02_technical/tech_design.md;
docs/01_game_design/mapa_mundo.md (Pântano, Pulo Duplo, rotas); docs/01_game_design/gdd.md (busque "Rei dos
Esporos"); docs/01_game_design/planejamento_futuro.md (seção 2: ritmos dos inimigos; a regra do parry);
docs/01_game_design/roteiro_subtexto.md (3.6 "Ivo, o Aluno" e 3.8, o arco longo da Elowen);
docs/01_game_design/npcs_interativos.md; docs/01_game_design/layout_vila.md e layout_cavernas.md (os exemplos
mais recentes de documento de layout, com as medidas); inimigos_vila.md e inimigos_cavernas.md (exemplos de
documento de inimigos); docs/03_art_animation/art_bible.md; docs/guia_de_escrita.md.
Depois me resuma em poucas linhas o que entendeu do Pântano.

# Branch
Crie e use `feat/pantano`, saindo da master atualizada. Push só nela.

# O que já está decidido (não redesenhe)
- Era: os Oráculos (a academia). Oráculos jovens testaram memórias em si mesmos e viraram fungo.
- 9 salas. Inimigos novos: fungo que cospe, sapo saltador, aluno enlouquecido. Lembre a regra: em toda área,
  pelo menos um inimigo em que o parry é a melhor resposta e um em que outra mecânica é melhor.
- Chefe: Rei dos Esporos (fase 1 à distância e venenosa, fase 2 corpo a corpo; deixa o chão perigoso por um
  tempo: o jogador se move e luta no alto). Recompensa: o **Pulo Duplo** + o Fragmento da Chama I.
- Entra pelo Santuário (S3, Passagem Oeste). É a "rota segura" do jogo.
- Segredos e "volta depois": a Torre dos Alunos com uma parede rachada escura (o Ninhal, futuro: deixe fechada);
  a subida lisa para o Vale (só com a Garra; contrato no prompts_chats_pantano_vale.md).
- NPC Ivo, o Aluno (roteiro 3.6): apagou cada erro e repete o mesmo todo dia. O jogador leva a ele um caderno
  antigo dele mesmo; ele lê os próprios erros e, pela primeira vez, erra um erro novo, e fica orgulhoso disso.
- Elowen, etapas 1–2 (tech_design, "Arco da Elowen", à espera do Pântano): as falas já existem em data/dialog/;
  faltam as fases `pedido` e `frasco_guardado` em data/talks/elowen.tres e a StillWater (scripts/world/
  still_water.gd) na fonte da academia, que grava `agua_parada`. Siga exatamente o que o tech_design descreve.
- Com o Pulo Duplo, outros lugares já prontos passam a abrir (o nicho do teto da S3, o beiral do Portão Branco
  na Torre, a Cripta do Limiar nas Ruínas, a sacada
  com o Fragmento de Memória no alto da arena do Guardião, sala 8: da laje da direita até a linha -5: 6 tiles, uns 192 px; se o Pulo Duplo não chegar, avise o dev, que a sacada desce ou ganha um apoio). NÃO mexa nessas salas: só confira, num teste, que o Pulo Duplo
  alcança a altura que elas pedem, e me diga onde não alcança.

# Tarefa 1 — Layout e inimigos (para eu aprovar ANTES de construir)
- docs/01_game_design/layout_pantano.md, no formato do layout_vila.md: o que a área é, a ordem em que o
  jogador vê as coisas, a tabela de tamanhos, as regras de design conferidas, as medidas, e cada sala com
  mapa ASCII. Onde ficam a Âncora, o Ivo, a fonte da Elowen, a arena do chefe, os segredos e as portas.
- docs/01_game_design/inimigos_pantano.md, no formato do inimigos_cavernas.md: os três inimigos e o Rei dos
  Esporos (ritmo, o que funciona contra cada um, números iniciais).
- Pulo Duplo: proponha a altura, se ele reseta no dash e na parede (Garra), e a cerimônia de ganhar.
Pare e me mostre. Só construa depois do meu ok.

# Tarefa 2 — As salas, os inimigos, o chefe e o Pulo Duplo
- Gerador tools/levels/build_pantano.gd (estende level_builder.gd, lê mapas ASCII), salas em scenes/world/pantano/.
- Inimigos e o Rei dos Esporos (arena, fases, barra de chefe, música, misericórdia). O chefe grava a marca de
  vencido pela constante DEFEATED_FLAG (como os outros chefes), e o Pulo Duplo vai no save.
- Pulo Duplo no player: scripts pequenos (de preferência um novo); player.gd só integra. Tela de habilidade
  nova (AbilityGetScreen) e a aba Habilidades. Teclas na tela sempre por ActionPrompt.
- Arte: eu gero as imagens. Use placeholders legíveis e escreva os prompts em inglês (paleta da art_bible,
  fundo sólido liso) em docs/05_ai_handoffs/prompts_arte_pantano.md.

# Tarefa 3 — Ivo e a Elowen
- Ivo: cena do NPC (use o TalkingNpc como a Liriel), conversas por fase (data/talks/ivo.tres), o caderno
  (item-chave) num lugar de backtracking, e o desfecho. Me mostre as falas ANTES de gravar, no tom do
  guia_de_escrita.md.
- Elowen, etapas 1–2: as fases e a StillWater, como o tech_design descreve.

# Diretrizes novas (21/12) — leia antes do layout
- Leia docs/01_game_design/diretrizes_hollow_knight.md (seções 0, 4, 7, 8, 9 e 11). Valem para esta área:
  - dano dos inimigos e do chefe pela tabela de faixas (seção 4.3; esta área é a faixa F2; dev, 23/12);
  - Âncora 1–2 salas antes do chefe, com atalho (seção 7);
  - um perigo próprio da área (seção 8.2) e até 2 Últimos Ecos (seção 9; letra `h` no mapa, já existe: deixe o
    lugar marcado no layout);
  - os checklists da seção 11 entram no documento de layout.
- A cura, a Sombra do Eco e a fórmula de vida vão mudar em outra frente: não mexa nelas.

# Testes
- Teste de rota (como tests/cavernas_route_check.gd): da porta do Santuário até o Pulo Duplo.
- tests/double_jump_check.gd: o Pulo Duplo, o save, e as alturas dos lugares que ele abre em outras áreas.
- Ivo e Elowen: as fases abrem na ordem (veja tests/npc_talks_check.gd).
- Você mexeu no player: rode a bateria inteira antes de pedir o merge.

# Regras
- GDScript tipado, sinais, Timer (não await create_timer), dano pelo CombatCalculator.
- Não edite .uid nem .import à mão. Salas: mude o builder e gere de novo, nunca o .tscn à mão.
- Commits pequenos (Conventional Commits, em português), ex.: "docs(pantano): layout das 9 salas".
- Assets de fora: só gratuitos com licença comercial; ANTES de baixar, me liste o que quer usar e espere o ok.
- Antes de pedir o merge: git merge master na sua branch e resolva os conflitos.
- CHANGELOG, backlog e CREDITS.md: crie a seção "Pântano (feat/pantano)" e escreva só nela. tech_design:
  descreva a área, o Pulo Duplo e os nomes das salas que têm as portas do contrato.

# Como reportar
Ao fim de cada tarefa: o que mudou e por quê (em português, passos pequenos, o dev é júnior), os testes
rodados com o resultado, os arquivos compartilhados que tocou, e como testar no Godot (cena, teclas, o que
deve acontecer). Dúvida de lore ou estilo: pergunte, não suponha.
```

---

## Chat E — Vale dos Colossos Caídos (`feat/vale`, Antigravity)

```text
# Contexto
Projeto "Ecos do Abismo" (Godot 4.8, GDScript tipado), metroidvânia Souls sobre cair, voltar e continuar.
O mundo e o tom estão fechados: agora é construir uma área inteira a partir do que já foi decidido, sem
redesenhar. Outro chat (D, Claude Code, branch feat/pantano) constrói ao mesmo tempo o Pântano da Podridão.
Ele entra primeiro no merge; você faz `git merge master` depois e resolve os conflitos.

Antes de tudo, leia (nesta ordem): CLAUDE.md (as regras valem para você também);
docs/05_ai_handoffs/prompts_chats_pantano_vale.md (OBRIGATÓRIO: o contrato das portas e a tabela de donos);
docs/04_production/backlog.md; docs/02_technical/tech_design.md; docs/01_game_design/mapa_mundo.md (Vale dos
Colossos, Investida, rotas); docs/01_game_design/gdd.md (busque "Titã Remanescente");
docs/01_game_design/combate_v2.md (seções 2, 4 e 6: postura e Técnicas); docs/01_game_design/npcs_interativos.md
(1.4: os mestres das Técnicas); docs/01_game_design/planejamento_futuro.md (seções 2 e 3);
docs/01_game_design/layout_vila.md (a Ponte Partida, que liga a Vila ao Vale) e layout_cavernas.md (exemplos
de documento de layout); inimigos_cavernas.md (exemplo de documento de inimigos); docs/03_art_animation/
art_bible.md; docs/guia_de_escrita.md.
Depois me resuma em poucas linhas o que entendeu do Vale.

# Branch
Crie e use `feat/vale`, saindo da master atualizada. Push só nela.

# O que já está decidido (não redesenhe)
- Era: os Colossos. Os corpos gigantes da visão ("caímos de olhos abertos") deitados ao ar livre. Anda-se por
  ombros, braços e rostos. É a área mais aberta do jogo: céu, vento, escala.
- 7 salas. Inimigos novos: carniceiro de pedra, eco de Colosso. Em toda área: pelo menos um inimigo em que o
  parry é a melhor resposta e um em que outra mecânica é melhor.
- Chefe: Eco do Colosso Veloz (o mesmo Colosso da estátua que deu o Dash nas Ruínas). Recompensa: a **Investida
  do Colosso** (segura, carrega e dispara reto, longe; quebra cristal) + o Fragmento da Chama VI (o que a
  intro mostra queimando no horizonte).
- Entra pelo Pântano (a subida lisa, com a Garra). Volta pela Ponte Partida até a Vila, que só se cruza com a
  Investida. O contrato das portas está no prompts_chats_pantano_vale.md.
- NPC Titã Remanescente (GDD): o último Colosso ferido, encontrado no fim; dá uma visão da Era dos Colossos e
  bônus de força.
- NPC Gorm, o Quebra-Pedra (npcs_interativos.md 1.4, aprovado): um entalhador da era dos Colossos que quebra
  pedra para achar os rostos deles. Fica trabalhando no rosto de um Colosso deitado. Ensina a Técnica
  **Impacto** com um teste curto na sala (quebrar 3 pisos rachados e atordoar um inimigo de pedra), sem custo
  de Eco. Ele e a Mestra Isolda (Fortaleza, futura) pararam de se falar; ele pede ao jogador para levar um
  recado, sem admitir que sente falta. Grave a marca, mesmo sem a Isolda existir ainda.
- Técnicas (combate_v2): golpes carregados, ganhos no mundo, que NÃO ocupam espaço de Memória.
  Impacto = segurar L ~1 s, no chão: onda curta à frente que atordoa (postura) e quebra piso rachado.
  Não é o Ground Pound (S + K no ar). A Estocada (segurar J) vem depois, com a Isolda: deixe o sistema pronto
  para recebê-la com pouco código.

# Tarefa 1 — Layout, inimigos e controles (para eu aprovar ANTES de construir)
- docs/01_game_design/layout_vale.md, no formato do layout_vila.md: o que a área é, a ordem em que o jogador
  vê as coisas, a tabela de tamanhos, as regras de design conferidas, as medidas, cada sala com mapa ASCII.
  Onde ficam a Âncora, o Gorm, o Titã, a arena do chefe, os segredos e as portas.
- docs/01_game_design/inimigos_vale.md, no formato do inimigos_cavernas.md: os inimigos e o chefe.
- Investida: como se segura, carrega e solta; a distância; o que ela quebra; como se cancela.
- Impacto: como o segurar L convive com o ataque pesado de hoje (o pesado NÃO pode ficar mais lento), o
  aviso de carga (brilho, som, tremor), o custo, o dano (pelo CombatCalculator) e o dano de postura.
Pare e me mostre. Só construa depois do meu ok.

# Tarefa 2 — As salas, os inimigos, o chefe e a Investida
- Gerador tools/levels/build_vale.gd (estende level_builder.gd, lê mapas ASCII), salas em scenes/world/vale/.
- Inimigos e o Eco do Colosso Veloz (arena, fases, barra de chefe, música, misericórdia). O chefe grava a
  marca de vencido pela constante DEFEATED_FLAG, como os outros chefes. A Investida vai no save.
- Investida no player: um script novo (ex.: scripts/player/player_charge_dash.gd); player.gd só integra,
  depois do merge do D. Tela de habilidade nova e aba Habilidades. Teclas sempre por ActionPrompt.
- Arte: eu gero as imagens. Use placeholders legíveis e escreva os prompts em INGLÊS (paleta da art_bible,
  fundo sólido liso) em docs/05_ai_handoffs/prompts_arte_vale.md.

# Tarefa 3 — Gorm, o Impacto e o Titã
- O sistema de Técnicas (ex.: scripts/player/player_techniques.gd), só com o Impacto, e uma função pública
  para aprender uma Técnica (o Gorm chama agora; a Isolda vai chamar no futuro).
- Gorm: cena do NPC (use o TalkingNpc como a Liriel), conversas por fase, o teste na sala, o recado.
- Titã Remanescente: a visão e o bônus. Me mostre as falas dos dois ANTES de gravar, no tom do
  guia_de_escrita.md.

# Diretrizes novas (21/12) — leia antes do layout
- Leia docs/01_game_design/diretrizes_hollow_knight.md (seções 0, 4, 7, 8, 9 e 11). Valem para esta área:
  - dano dos inimigos e do chefe pela tabela de faixas (seção 4.3; esta área é a faixa F3);
  - Âncora 1–2 salas antes do chefe, com atalho (seção 7);
  - um perigo próprio da área (seção 8.2) e até 2 Últimos Ecos (seção 9; letra `h` no mapa, já existe: deixe o
    lugar marcado no layout);
  - os checklists da seção 11 entram no documento de layout.
- A cura, a Sombra do Eco e a fórmula de vida vão mudar em outra frente: não mexa nelas.

# Testes
- Teste de rota (como tests/cavernas_route_check.gd): da porta do Pântano até a Investida.
- tests/charge_dash_check.gd e tests/techniques_check.gd: as habilidades, o save, e que o ataque pesado
  normal continua igual. Rode ANTES e DEPOIS: tests/parry_check.gd, posture_check.gd, controls_check.gd,
  game_feel_check.gd.
- Cada teste abre o Godot: godot --headless --path . -s res://tests/<nome>.gd (leva alguns minutos; as
  rotas longas passam de 4 min). Você mexeu no player: rode a bateria inteira antes de pedir o merge.

# Regras
- GDScript tipado, sinais, Timer (não await create_timer), dano pelo CombatCalculator.
- Não edite arquivos .uid nem .import à mão (o Godot cria sozinho). Salas: mude o builder e gere de novo,
  nunca o .tscn à mão. Não faça commit de nada que não abre no Godot.
- Teclas: não crie teclas novas nem mude o InputMap (tests/controls_check.gd trava a tabela).
- Commits pequenos (Conventional Commits, em português), ex.: "docs(vale): layout das 7 salas".
- Assets de fora: só gratuitos com licença comercial; ANTES de baixar, me liste o que quer usar e espere o ok.
- Antes de pedir o merge: git merge master na sua branch (depois do merge do Pântano) e resolva os conflitos.
- CHANGELOG, backlog e CREDITS.md: crie a seção "Vale (feat/vale)" e escreva só nela. tech_design: descreva a
  área, a Investida, as Técnicas e os nomes das salas que têm as portas do contrato.

# Como reportar
Ao fim de cada tarefa: o que mudou e por quê (em português, passos pequenos, o dev é júnior), os testes
rodados com o resultado, os arquivos compartilhados que tocou, e como testar no Godot (cena, teclas, o que
deve acontecer). Dúvida de lore, tom ou estilo: pergunte, não suponha.
```
