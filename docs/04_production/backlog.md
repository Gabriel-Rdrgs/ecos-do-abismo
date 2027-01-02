# Backlog — Ecos do Abismo

## Critério
Itens organizados por prioridade e área. Cada item deve ser pequeno o suficiente para ser concluído, testado e registrado.

---

## P0 — Estruturação
- [x] Criar repositório remoto
- [x] Criar README
- [x] Criar CHANGELOG
- [x] Criar estrutura inicial de docs
- [x] Migrar planejamento para GDD
- [x] Criar context_resume.md
- [x] Criar roadmap.md
- [x] Criar chat_protocol.md
- [x] Criar tech_design.md
- [x] Criar art_bible.md
- [x] Criar animation_bible.md
- [x] Criar workflow.md
- [x] Criar prompts.md
- [x] Criar ROADMAP_DETALHADO.md
- [x] Criar prompts de handoff para cada chat especializado
- [x] Limpar `docs/05_ai_handoffs/`: prompts já usados foram para `arquivo/` (índice em `arquivo/README.md`)

---

## P1 — Protótipo técnico
- [x] Revisar estrutura atual de cenas e scripts
- [x] Consolidar Player.tscn
- [x] Migrar HUD de polling para sinais
- [x] Corrigir collision layers/masks (bug HP player)
- [x] Organizar cena de teste (test_level.tscn + test_level.gd)
- [x] Substituir `await create_timer` por nós Timer no player
- [x] Separar lógica de combate em PlayerCombat.gd
- [x] Separar lógica de magia em PlayerMagic.gd
- [x] Revisar magia simples (eco_projectile)
- [x] Rebalancear a magia: alcance curto (280 px), custo maior (Dardo 24), mana 20 + (INT + FTH) × 4
- [x] Consolidar dummy/inimigo básico com HurtBox separado
- [x] Criar GameManager autoload
- [x] Criar CombatCalculator
- [x] Renascer ao morrer (PlayerSpawn + GameManager) e KillZone para quedas

---

## P1 — Player Feel Pass 1
- [x] Definir assets mínimos para animação (ver animation_bible.md) — prompts em `docs/05_ai_handoffs/arquivo/prompts_arte_player_feel_1.md`
- [x] Gerar assets mínimos no ChatGPT/Gemini usando os prompts (desenvolvedor)
- [x] Processar artes para o Godot (fundo removido, folha do player) — `tools/art/process_art.py`
- [x] Criar visual provisório do personagem com AnimationPlayer
- [x] Criar textura provisória de chão coerente com art_bible
- [x] Integrar AnimationPlayer ao player.gd via estado de máquina simples
- [x] Integrar feedback simples de ataque (corte + faísca + flash no alvo)
- [x] Integrar feedback simples de dash (rastro)
- [x] Integrar feedback simples de cast (dardo animado + explosão de eco)
- [x] Sons placeholder de ataque, dash, cast e acerto — e de todo o resto (passos, pouso, inimigos, Âncora, coletas, menus, vento das Ruínas): `AudioManager` + `tools/audio/gen_sfx.py`

---

## P1 — Combate v2 (proposta em `docs/01_game_design/combate_v2.md`)
- [x] Golpe para cima (W/↑) e para baixo no ar (S/↓) com pogo (quica e recupera o dash)
- [x] Decisões do desenvolvedor sobre a proposta (seção 6 do `combate_v2.md`)
- [x] Arte do Vagante com a espada: golpe para cima, para baixo e pogo + anel de ressonância (D1–D3 e V1 em `prompts_arte_ataques_direcionais.md`), integrada
- [x] Pogo preciso devolve stamina (obstáculo 10, inimigo 6, mesmo inimigo/atrasado 0) — contas na seção 7 do `combate_v2.md`
- [x] Dummy de treino com vida infinita
- [x] Pulo com altura variável (toque curto, segurar longo), tempo de coiote e buffer de pulo
- [x] Espinhos: 25% da vida máxima (mín. 30) e volta ao último chão seguro; dá para fazer pogo neles
- [x] Arte dos espinhos (`espinhos_tira.png`, gerada por `build_spikes()`)
- [x] Layout de controle estilo Souls (A pula, RB/RT ataques, LT dash, LB parry, B magia, X âmbar, Y interage, direcional troca magia/item); `tests/controls_check.gd`
- [x] Golpe pesado (L / RT, desde o início) com a espada: preparo 0,28 s, 1,35× dano (era 1,8×; 4 leves ≈ 3 pesados), hitbox 1,5×, 20 de stamina; `tests/heavy_attack_check.gd`
- [x] (Arte) Tira própria do golpe pesado (6 quadros do dev, linha `attack_heavy` da folha do player)
- [x] Postura e atordoamento dos inimigos (golpe de misericórdia): Oco 40, Mariposa 24, Guardião 160; leve 12, pesado 30; atordoado +50%, misericórdia 2,5×; `tests/posture_check.gd`
- [x] (Arte) Tiras de atordoamento do Oco, da Mariposa e do Guardião (linhas `stun`/`stagger` das folhas) + dica "Inimigo dourado: golpe de misericórdia" na sala 2
- [x] Golpe de misericórdia encaixado (cena player + inimigo, estilo golpe crítico): golpe pesado com o atordoado perto; câmera aproxima, player invulnerável; vivo cai e levanta; `PlayerMercy`, `tests/posture_check.gd`
- [x] (Arte) Tiras do golpe de misericórdia: 3 do player (Oco, Mariposa, Guardião) + "queda"/"levanta" de cada inimigo (`docs/05_ai_handoffs/prompts_arte_misericordia.md`)
- [x] Parry estilo Souls (U / LB): janela 0,12 s, erro deixa vulnerável 0,5 s, custa 10 de stamina (metade volta ao acertar); Oco fica atordoado, Mariposa perde 60% da postura e é empurrada, Guardião perde 1/3 da postura e recua; investida/ascendente/onda não aparáveis (brilho laranja); dica na sala 2; `tests/parry_check.gd`
- [x] (Arte) Tira do parry do Eco-Vagante (5 quadros: guarda, aparou ×2, errou ×2; linha 18 da folha) — `docs/05_ai_handoffs/prompts_arte_parry.md`
- [ ] Técnicas (não ocupam espaço de Memória): leve carregado (estocada), pesado carregado (impacto). Ensinadas por mestres mais adiante no jogo, com teste curto (`npcs_interativos.md` §1.4); + técnica combinada opcional. O Impacto e o sistema entram com o Vale (chat E, `feat/vale`); a Estocada, com a Fortaleza
- [ ] Ground Pound (no ar: S + K): habilidade de movimento, quebra piso selado e afunda placas
- [ ] Machado do Carrasco e Lâminas Gêmeas (mais adiante, com a arte delas)

---

## P1 — Cura: Âmbar dos Colossos (GDD 7.4)
- [x] Cargas de cura, interrupção por dano, recarga no altar, upgrade coletável e save 
- [x] Prompts de arte do âmbar (`docs/05_ai_handoffs/arquivo/prompts_arte_ambar.md`)
- [x] Gerar as artes A1–A4 (desenvolvedor)
- [x] Integrar as artes e renomear frasco → âmbar no código (`PlayerAmber`, `AmberVein`)
- [x] Eco Residual: recuperar parte do rastro da barra de vida acertando inimigos logo após levar dano (2 s, 25%)
- [x] Menu de pausa (Esc): Continuar, Voltar ao título, Sair

---

## P1 — Âncora de Eco: descanso e build (GDD 7.5)
- [x] Nome do checkpoint: Âncora de Eco
- [x] Menu da Âncora ao descansar com E (pausa o jogo): Subir de nível, Memórias (em breve), Levantar
- [x] Subir de nível com Eco (curva Souls), prévia dos efeitos, nível e atributos no save
- [x] Sequência animada: ajoelhar, despertar da Âncora (1ª vez) ou pulso da chama, menu surgindo, levantar
- [x] Gerar as artes R1 (ajoelhar) e R2 (despertar) e integrar (desenvolvedor gera; `prompts_arte_ancora.md`)
- [x] Memórias: espaços de memória (magias/relíquias de 1–3 espaços; capacidade por INT + FTH e itens raros)
- [x] Lança Cristalina e as 3 primeiras relíquias; coletáveis na fase; R troca a magia
- [x] Arte das memórias: ícones, coletável e Lança Cristalina (`prompts_arte_memorias.md`)
- [x] Ritos (FTH): Luz Reconfortante e Lâmina Sagrada (GDD 6.3), vendidos pela Liriel

---

## P2 — Slice inicial (Ruínas Cinzentas)
- [x] Planejar layout inicial das Ruínas Cinzentas (`docs/01_game_design/layout_ruinas_cinzentas.md`, decisões de 14/12)
- [x] Rascunho jogável das 8 salas + arena (tileset atual, chefe provisório) — `scenes/world/ruinas/`, "Novo jogo" começa na sala 1
- [x] Junções do tileset (degraus, quinas, cantos de dentro) sem emendas — sombra por shader
- [x] Oco sem brilho laranja no aviso de golpe (só a pose)
- [x] **Layout versão 2** aprovado (`layout_ruinas_cinzentas.md`): áreas maiores e verticais, Mariposa de Cinza como inimigo novo
- Tileset v2 (junções pintadas pela IA a partir de moldes, `prompts_arte_tileset_v2.md`)
  - [x] Moldes (`tools/art/terrain_templates.py` → `assets/source/moldes/`) e prompts M1–M3
  - [x] Gerar as imagens M1 (junções), M2 (variações), M3 (beirais, laje com correntes, plataforma)
  - [x] Cortar em peças "dual grid" (16 combinações + variações) e trocar o `RuinTerrainArt`
  - [ ] Beiral com suporte: a IA pintou o suporte sobre os tijolos da parede (não encaixa no grid); pedir de novo como peça separada quando as áreas da v2 precisarem
- [x] Mecânicas da v2: parede rachada, portinha de um lado só, dash travado até ganhar (tudo no save)
- [x] Mariposa de Cinza (IA com placeholder; `scenes/enemy/enemy_moth.tscn`, uma na `test_level`)
- [x] Arte da Mariposa (MA1–MA5, `assets/sprites/enemy/mariposa_sheet.png`)
- [x] IA da Mariposa no estilo dos voadores do Hollow Knight (persegue, mira que acompanha, não volta para casa entre ataques)
- [x] Áreas 1–4 da v2 (mapas ASCII em `tools/levels/ruinas_v2/` + gerador; falta você jogar e ajustar)
- [x] Áreas 5–9 da v2 (Ponte das Correntes, Poço da Galeria, Âncora do Colosso, Arena, Câmara da Visão; falta você jogar e ajustar)
- [x] **Sala 5 era beco sem saída** (coluna do patamar ao teto): refeita com dois caminhos (principal → porta; opcional → galeria de cima com o Coração de Âmbar) e teste de rota de porta a porta (`ruinas_critical_path_check`)
- [x] Parede rachada não sumia da tela depois de quebrar (só a colisão) — corrigido
- [x] Menos itens no 1º nível: só o Fôlego do Colosso (sala 5); Coração de Âmbar e Olhar Faminto para áreas futuras
- [x] Nichos das salas 6 (parede rachada) e 7 (nicho do teto com dash): fechados (decisão do desenvolvedor)
- [x] Conferir as salas 6–9 com o teste de porta a porta (passam; caminhos opcionais também)
- [x] Dash ganho na sala 6 (trava até ganhar, vai no save) e gate de dash na sala 7
- [x] Atalho sala 7 → sala 3 (poço no último patamar da sala 7 → corredor da sacada da sala 3, porta que só abre por um lado, no save)
- [x] Trilha sonora do chefe (Guardião das Sombras): "Laments of the War", em 2 fases
- [ ] Sussurros em latim gravados pelo dev (o sistema já toca; guia em `docs/05_ai_handoffs/sussurros_latim.md`)
- [x] **Cutscenes do nível 1** (roteiro em `docs/01_game_design/roteiro_cutscenes.md`): motor de cutscene de imagens (`CutscenePlayer`), intro "O que o Abismo lembra" (11 quadros), sala 0 "Leito de Cinzas" com o despertar, visão "A Memória do Colosso" na sala 9 — tudo jogável com artes substitutas
- [ ] Você revisar o texto da intro e da visão (`roteiro_cutscenes.md`; editar em `data/cutscenes/*.tres`)
- [x] Gerar as 9 imagens da intro e a tira do despertar (`prompts_arte_cutscenes.md`) — integradas
- [x] Animação `wake` com os quadros da tira `ecovagante_despertar`
- [x] Gerar as 5 camadas da visão (`prompts_arte_visao.md`); recortadas por `build_vision_layers()` e integradas
- [x] Fundo em camadas com parallax (sistema pronto, `ruin_backdrop.tscn`), névoa (shader) e partículas de cinza e eco
- [x] Gerar a arte das camadas do fundo (C0–C4) e integrar
- [ ] Sujeira/vinheta na tela (opcional, depois da arte das camadas)
- [x] Sons CC0 ligados no jogo: passos, correntes, entulho, estalo de pedra, laje virando, camada de ambiente
- [x] Trilha do chefe (Laments of the War, em 2 fases) e música do 1º nível (Ruinous Laments)
- [x] Controle de volume (menu de pausa > Som: geral, música, efeitos, ambiente; salvo) e som abafado na pausa
- [x] Sons de combate gravados: corte, acerto, dano, pogo, Oco e Mariposa
- [x] Ajustes do dev (15/12): placa da sala 3 fora do aviso da Âncora, morte da Mariposa, menos névoa na arena, espinhos com dano fixo (85), Guardião com mais dano e vida
- [x] Fogo do Abismo nos buracos que machucam (shader + chamas animadas CC0)
- [x] Lore: lápides de runa com "E Ler" (7 textos em `data/lore/`), lore nas memórias e no Dash
- [ ] Revisar os textos de lore (rascunhos) — dev
- [x] Inventário no menu de pausa, com a lore dos itens, habilidades e memórias
- [x] Lápides: 3 no caminho das Ruínas (salas 5, 7 e 9) + 1 secreta no nicho da parede falsa da sala 7 (aviso sobre o Guardião; dev, 21/12); textos tirados em `docs/01_game_design/lore_reserva.md`
- [x] Inimigos morrem no abismo e nos espinhos (chefe imune) — `tests/hazard_kill_check.gd`
- [x] Sala 5: aviso das chamas (Estela da Borda) na entrada
- [x] Controle: Start = pausa, Select = inventário (tela própria; o mapa vai entrar aqui), botões para todas as ações
- [x] Placas de tutorial mostrando o botão do controle quando o jogador estiver usando controle (também Âncora, porta, lápide, tela de habilidade e de lore) — `tests/input_glyph_check.gd`
- [x] Animação da parede falsa desmoronando (`WallDebris`)
- [x] Dash depois do chefe (sala 9); Lança Cristalina no nicho secreto da sala 6; sala 7 com fossos de pogo no lugar dos vãos de dash
- [x] Chefe: corte ascendente em quem fica parado na laje da arena
- [x] Fechar o atalho 7→3 (chegava a uma sacada vazia); +3 inimigos em áreas vazias (salas 2, 6 e 7)
- [x] Sala 7 (21/12): piso selado com runas no antigo poço (só abre com a Queda do Colosso, no futuro), antessala do chefe (luz fria, cinza, armas quebradas, tremor), Mariposa sobre o fosso 2, Oco do bloco alto longe da beirada, parede falsa com o aviso sobre o Guardião (4ª lápide, secreta) e o rosto do colosso enterrado
- [x] Sala 8 (21/12): Guardião ajoelhado como uma estátua (acorda a 300 px), grade na porta da esquerda durante a luta, arena que reage (medalhão e riscos no chão, lajes tremendo na investida, céu, cinza e olhos teal na fase 2), glaive cravada e lida depois da vitória, sacada com Fragmento de Memória para o Pulo Duplo
- [x] Sala 9 (21/12): altar do Colosso Veloz (runas que acendem), visão depois de pegar o Dash, eco do Colosso mostrando o pulo + dash, subida ao poço que pede o dash, segredo no alto à esquerda (parede falsa com véu, lápide)
- [ ] Backtracking: usar a sacada da sala 3 (atrás da porta trancada) e o antigo poço da sala 7 para algo que se alcança com o Dash (dev, 17/12: a sala 7 continua fechada; nada de reabrir salas prontas sem um plano)
- [x] Tela de créditos no jogo (obrigatória para as músicas CC-BY; lista em `CREDITS.md`): botão no título + fim do level 1 (passagem à direita da sala 9)
- Tileset
  - [x] Prompts de arte do tileset (`docs/05_ai_handoffs/arquivo/prompts_arte_tileset.md`)
  - [x] Gerar as imagens (T1–T6, D1, D2)
  - [x] Integrar num `TileMapLayer` (colisão na Layer 5, plataforma one-way) e trocar o chão da `test_level`
- [x] Definir tiles provisórios coerentes com art_bible
- [x] Transição entre salas (`RoomExit` / `RoomEntry`, tela preta, renascimento na sala da Âncora, save por sala)
- [x] Criar primeiro fluxo tutorial (placas de tecla `TutorialHint` nas salas 1, 2, 5, 6 e 7)
- [x] Posicionar primeiro inimigo funcional com IA simples (patrulha + ataque)
- [ ] Criar primeiro encontro guiado
- Guardião das Sombras (chefe; golpes, fases e avisos em `docs/05_ai_handoffs/prompts_arte_guardiao.md`)
  - [x] Prompts de arte G1–G12 (cavaleiro com glaive; golpe largo, investida, corte ascendente anti-pogo, 2 fases, passo de sombra; 4–10 quadros por golpe)
  - [x] Gerar as artes G1–G12 (desenvolvedor) — a G3b (2ª metade do andar) chegou em 21/12: o andar tem 8 quadros
  - [x] Recortar a folha e montar a cena do chefe com a IA (avisos longos, castigo largo, regra anti-pogo) — `scenes/enemy/boss_guardiao.tscn`, teste `tests/boss_guardiao_check.gd`
  - [x] 1ª rodada de ajuste (dev: "fácil demais"): mais vida, alcance maior, sorteio de golpes, golpe carregado com onda, investida dupla, passo de sombra que sai golpeando
  - [x] 2ª rodada: ~20% mais rápido (andar, avisos, recuperações, investida)
  - [ ] Jogar de novo e ajustar números (vida, dano, tempos dos avisos) com o desenvolvedor

---

## P0 — Mapa do mundo (proposta em `docs/01_game_design/mapa_mundo.md`)
- [x] Proposta v1 do mapa: 14 áreas (8 do GDD + 6 novas), ~96 salas, rotas, travas, backtracking, desenho gerado de `tools/map/mapa_mundo.json`
- [x] Mapa sala a sala (estilo mapa de metroidvânia) na página `mapa_mundo.html`: 98 salas, portas com trava, passo a passo, clique e zoom
- [x] Escopo e áreas novas: as 14 áreas entram (dev, 16/12)
- [ ] Desenvolvedor decide (seção 10 do documento): habilidades, fragmentos, chefes, mapa no jogo
- [ ] Passar o mapa aprovado para o GDD (3.x, 8.x, 9)
- [x] (23/12: a Alcova do Colosso, sala 4) Teasers nas Ruínas: nicho visível e inalcançável na sala 4 (Investida) e piso selado na sala 7 (Queda) — o piso da sala 7 já existe (`SealedFloor`, 21/12); falta a sala 4
- [x] Como o mapa aparece no jogo (dev, 16/12): rascunho automático + Cartógrafo + marco de destino da visão (`mapa_no_jogo.md`)
- [x] Posição das salas no mundo: montada sozinha pelas portas (`tools/map/build_world_map.gd`), em vez de acertar o `mapa_mundo.json` à mão
- [x] Tela de mapa no jogo (aba do inventário, Select) com o rascunho automático das salas visitadas (`MapPanel`, `data/world_map.tres`)
- [x] Marco de destino da visão (sala 9 marca a Praça do Santuário)
- [ ] Cartógrafo **Cálamo** (nome e história aprovados 16/12: a irmã Lira, e no fim da trilha resta só a lanterna dela) → ✅ arte e presença na banca (`scenes/npc/calamo.tscn`) → ✅ conversa (DialogBox) e os mapas grátis → loja (ainda não existe sistema de NPC nem de loja). Proposta: `mapa_no_jogo.md` seção 3
- [x] Arte do mapa no jogo (Gemini): papel, traço a tinta (rascunho), pintura (passada a limpo), moldura e ícones
- [x] Mapa do Cálamo: as salas que ele percorreu aparecem apagadas (`CartographerMaps`, sala de fora em `skip`)
- [x] Mapa do Cálamo: passagens ainda não exploradas, travas, Âncoras apagadas e as anotações na margem (23/12)
- [x] **Santuário das Almas**: layout sala a sala (`layout_santuario.md`) → salas S1–S5 → teste de rota (`tests/santuario_route_check.gd`); a demo acabou (sala 9 sobe para o Santuário)
- [x] Santuário: arte A1–A7 integrada (tileset próprio, fundo de 6 camadas, elevador, painéis, trava, alçapão, sino, lugares dos NPCs, altar da Âncora principal)
- [x] Santuário: decoração própria (A8)
- [ ] Santuário: jogar as salas com o dev
- [x] Santuário: música própria (Cathedral in the forest)
- [x] Santuário: Liriel na Capela e Elowen no Leitoril (conversa)
- [x] Lojas de Liriel (ritos) e Elowen (arcana; pergaminhos)
- [x] Santuário: anotações do Cálamo nas margens do mapa
- [x] Cálamo: novo visual (capuz, lanterna da Lira)
- [x] Santuário: vida no ambiente (velas acesas, mariposas, poeira nos fachos)
- [x] Áudio: trocas de música e de ambiente misturadas (sem corte)
- [x] Santuário: sinos de decoração que tocam quando acertados
- [x] Lojas do Santuário: proposta aprovada (17/12; `lojas_santuario.md`, seções 9 e 10)
- [x] Tipos de dano (físico, mágico, sagrado) e afinidade dos inimigos (fraco, resistente, imune), com feedback
- [x] Tela de loja + Liriel (Luz Reconfortante, Lâmina Sagrada)
- [x] Ícones de verdade da Luz Reconfortante, Lâmina Sagrada, Agulhas e dos dois sebos (`process_art.py loja`)
- [x] Ícones de verdade do Leque de Eco, Dardo Errante e sprite da agulha em voo
- [x] Ícone de verdade do Gume de Eco
- [x] Sebo Consagrado na loja da Liriel
- [x] Cinto de consumíveis (F troca, Q usa; Âmbar é o primeiro) + Elowen (Agulhas de Cristal, Sebo de Lampadário, Gume de Eco)
- [x] Inventário v2 (abas estilo Souls, autoload `Inventory`, cinto equipável de 5 espaços, Mapa em branco sem mapa): `docs/02_technical/inventario.md`; passos 1.2–1.6 (17/12)
- [x] Guia de escrita (tom poético, vocabulário, vozes, proibidos, exemplos): `docs/guia_de_escrita.md`, rascunho para o dev aprovar (17/12)
- [x] Roteiro do subtexto (4.1): `docs/01_game_design/roteiro_subtexto.md`, revisado com o dev (17/12): Cálamo, Liriel, Elowen, Oziel, Ilma e esboços de encontros pelo caminho; mecânicas discretas; decisões em aberto D1, D2, D4, D5, D6
- [x] Finais bons e ruins aprovados (17/12): GDD 2.4 e roteiro do subtexto, seção 5.1
- [x] Reescrita dos textos em lotes (3.2–3.6, guia de escrita): itens, memórias, falas de NPC, estelas e cutscenes (17/12)
- [x] Conversas por fase (4.2, passo 1): `NpcTalks`/`TalkPhase`, `data/talks/`, aprofundamento de Liriel, Elowen e Cálamo (17/12)
- [x] Condições do aprofundamento (4.2, passo 2): marca `guardiao_vencido` (com migração de saves antigos), marco de cada NPC na fase 1, itens Frasco de Cristal (vazio e cheio) e Cinza do Incensário (17/12)
- [x] Arcos longos de Elowen, Liriel e Cálamo (roteiro, 3.8): aprovados pelo dev (17/12)
- [x] Arco da Elowen, etapas 1–2, preparado (17/12): falas, itens e a água parada (`StillWater`) prontos; a água fica no **Pântano** (fonte da academia dos Oráculos) e o pedido só entra na roda quando o Pântano existir
- [x] Pântano: ligar o pedido da Elowen e pôr a `StillWater` na fonte da academia (26/12)
- [x] Fenda Leste revisada (17/12): o pergaminho foi para a Torre do Sino (lance D, depois do vão do Dash), o alçapão aparece (a câmera sobe embaixo dele), a Fenda ganhou beiradas quebradas e vento
- [ ] Arte: o frasco fechado ao lado dos livros da Elowen depois da entrega
- [x] Arco da Liriel, etapas 1–2 (ver a seção da branch `feat/santuario-polish` no fim)
- [x] Arco do Cálamo, etapas 1–2 (17/12): marcas da Lira na sala 9 das Ruínas e no fundo da Fenda Leste (`LiraMark`), conversas `calamo_marca_1`/`_2`, anotações no mapa dele
- [ ] Arcos: etapas 3–6 junto com cada área nova (Pântano, Cavernas, Fortaleza, Cidade Afundada, Abismo Ígneo)
- [ ] Sistema de conquistas (platina): proposta de lista, save e tela para o dev aprovar
- [ ] Ícones de verdade do Frasco de Cristal (vazio e cheio) e da Cinza do Incensário (hoje reusam os das Agulhas e do Sebo)
- [ ] Etapa 2: conferir no jogo o mapa em branco até o Cálamo + save (o grosso entrou no passo 1.5)
- [ ] Animação própria de arremesso / passar sebo (hoje usa a pose de conjurar)
- [x] Elowen: Leque de Eco, pergaminho na Fenda Leste, Dardo Errante
- [ ] Dev: jogar e calibrar o Leque de Eco (de perto, 3 acertos = ~2× o Dardo de Eco por 6 de mana a mais)
- [x] Cálamo: menu Conversar / Comprar / Sair; Comprar dá a fala de "nada à venda" até a Vila
- [x] Saudação dos NPCs antes do menu (Liriel, Elowen, Cálamo; 4 falas cada, em roda) e animação de entrada das telas (`UiAnim`: menu de NPC, conversa, loja, pausa, inventário/mapa)
- [x] Animação de saída da pausa e do inventário/mapa
- [x] Ruínas com fundo de 6 camadas (C1b "muito longe": penhascos, o brilho do Abismo e a torre do Santuário)
- [ ] Santuário S6: viagem do elevador da Fenda (animação) quando a Cidade Afundada e a Chave do Elevador existirem
- [x] Abrir as saídas fechadas do Santuário quando as áreas existirem: Pântano na S3 ✅ (26/12), Cavernas na S4 ✅ (19/12), Vila na S5 ✅ (18/12)
- [x] Inimigos da Vila Cerrada (dev, 16/12): Vagante Partido, Lanterneiro Oco e o Carrasco (`inimigos_vila.md`)
- [ ] Vila Cerrada: layout sala a sala → salas
- [ ] Vila: aprovar os números de `inimigos_vila.md` → prompts de arte (Partido, Lanterneiro, Carrasco) — **depois de terminar o Santuário** (dev, 16/12)
- [x] **Pântano da Podridão integrado na `master` (26/12):** M1–M9 jogáveis com passagem aberta pela S3 do Santuário (`santuario_03_passagem.tscn` ↔ `pantano_01_margem.tscn`), 4 inimigos comuns, elite A Primeira da Turma, chefe Rei dos Esporos, Pulo Duplo, Fragmento da Chama I, Cálamo (`mapa_pantano`), sons PA1–PA7 + voz/folha do Ivo (detalhes no fim deste arquivo)
- [ ] **Vale dos Colossos** (este chat, `master`): layout e inimigos em `layout_vale.md` e `inimigos_vale.md`. **C1 a C7 jogáveis** (23–26/12): C1/C2 com a Passada e 19 artes do dev, C3 com o Cerco das costelas e arte do peito, os 4 inimigos comuns no jogo (Gralha, Carniceiro, Seguidor, Eco de Colosso), C4 com o Eco do Colosso Veloz em duas fases, Investida e Fragmento VI (VL1–VL10), **artes `VW1–VW2` da Investida (Machado e Lâminas) integradas na linha 22**, cristais quebráveis pela Investida (C2, K4, Alcova e Ponte Partida; `tests/vale_cristais_check.gd`), C5 Rosto de Pedra com chaminé da C2, Âncora escondida, **Gorm + Técnica Impacto** (`tests/vale_gorm_impacto_check.gd`) e **Titã Remanescente** (`tests/vale_tita_check.gd`), C6 Ombro + C7 Mirante com laje-atalho `ValeDropSlab` caindo na C1, Lasca de Eco, Fragmento de Memória na C7 e saída ligada à Ponte Partida V5 (`tests/vale_ombro_mirante_check.gd`), **elite O Sedento + Sede da Lâmina na cova da C6** (`tests/vale_sedento_check.gd`), e **Cálamo na C3 + folhas na C2 + mapa do Vale no mapa do mundo** (`data/world_map.tres` com 35 salas, `CartographerMaps`, `CalamoRoute`, loja `calamo_vale`, `tests/vale_calamo_check.gd` e `tests/world_map_check.gd`). **Prompts de todos os assets faltantes organizados** em `docs/05_ai_handoffs/prompts_assets_faltantes_vale.md`. Falta: a Escuta e o Último Eco da C3; as Três Batidas da mão, o Último Eco atrás do cristal e a Escuta da C2 (textos esperam o dev); texto dos Vestígios do Veloz e do Sedento; artes/áudios pendentes em `prompts_assets_faltantes_vale.md`. No mapa do mundo (`tools/map/mapa_mundo.json`) as salas ainda têm a numeração antiga

---

## P0 — Pacote Hollow Knight (`docs/01_game_design/diretrizes_hollow_knight.md`, aprovado em 21/12)
Uma fase por sessão, nesta ordem. Fases 1 e 2: bateria completa antes do commit.
- [x] Diretrizes escritas e ligadas ao CLAUDE.md, ao protocolo e aos prompts dos chats (21/12)
- [x] Prompts de arte da Sombra do Eco (`docs/05_ai_handoffs/prompts_arte_sombra.md`) — dev gera a arte
- [x] Fase 1: dano por faixa (`tier`/`threat`, `CombatCalculator.enemy_damage`, tabela 4.4 em todos os inimigos, `difficulty_check.gd`) — 21/12; valores na seção 4.6 das diretrizes
- [x] Fase 2: cura híbrida (30%, 0,9 s, carga por dano causado, HUD da carga) — 21/12
- [x] Fase 3: Sombra do Eco que luta (`EcoShade`, mana máxima −1/3, HUD rachada; com a arte do dev, SB2–SB9) — 21/12; `eco_shade_check.gd`
- [x] Fase 4: perigos (~~dano dos espinhos por faixa, `HazardRespawn`~~ feito 22/12; ~~cristal que cai, cristais cortantes~~ feito 22/12, com a arte e os sons do dev; ~~Cavernas~~ feito 22/12; Santuário fica **sem perigos**, só o desafio do sino (dev, 22/12); a Vila fica com os da Ponte)
- [x] Fase 5: corridas até os chefes (Âncoras novas nas Ruínas, Vila e Cavernas; ponte-atalho `DropBridge` na sala 7) — 22/12; `boss_run_check.gd`
- [x] Fase 6: vida nova (fórmula com retorno menor; Últimos Ecos: item, cerimônia, save, inventário, loja e os 4 primeiros lugares) — 22/12; `vitality_check.gd`. Arte (E1–E4) e sons (C19) do dev no jogo; falta só o ícone próprio (E5)
- [x] Fase 7B: As Velas da Liriel (`EchoCandles` na Praça, uma vela por Último Eco; `echo_candles_check.gd`) — 22/12
- [x] Fase 7D, parte 1: **Três Batidas** (aprovada 22/12): 4 Vagantes perdidos (Ruínas, Vila, Criptas, Poço), casas 4, 9, 12 e 21, presentes, resgatados na Praça (`lost_vagantes_check.gd`) — 22/12
- [x] Fase 7D: arte definitiva (B1, B2), som da batida (C20) e textos aprovados pelo dev — 22/12
- [ ] Fase 7D: os outros 8, um ou dois por área nova; o 12º é o filho da Dália (casa 17) e, com ele, a Vila abre o portão
- [x] Vozes dos NPCs: as 8 no jogo (22/12). Dev: ouvir e dizer se alguma está alta, longa ou abafada demais
- [x] Fase 7A: Quem Eles Foram, agora **Vestígios**, com objetivos (22/12) — 12 lembranças, aba no inventário e 3 comentários da Elowen
- [ ] Fase 7C: O Chamado do Sino (aprovado 22/12) — depois do Pântano, com a arte da Ilma
- [x] Build mágica: Sede da Lâmina (22/12). Pronta, mas **fora das áreas de hoje** (dev, 23/12: cedo demais)
- [x] Descansar é seguro: Prisma do Laboratório e inimigos dos Portões longe da Âncora — 22/12; `anchor_safe_check.gd`
- [x] Vila: Âncora do Carrasco na V1 e beirais que flutuavam depois de quebrar a parede (V2, V4) — 22/12; `breakable_walls_check.gd`
- [x] Build mágica: Âmbar Arcano (22/12), 700 de Eco na Elowen
- [x] Build mágica: Prece Breve (22/12), 900 de Eco na Liriel
- [x] Cálamo dentro das áreas (22/12): Capela (V3) e Descida Fria (K8), folhas no chão, vai embora no descanso, bilhete, mapa à venda no Santuário
- [x] Pogo do Machado (22/12): golpe para baixo com preparo de 0,06 s; todo desafio de pogo passa com as três armas (`weapon_pogo_check.gd`)
- [x] Elites das áreas prontas, Vila e Cavernas (23/12); as próximas vêm com cada área. Elite por área (diretrizes 1.9): uma versão maior e mais rara de um inimigo, guardando um prêmio. Proposta escrita em `docs/01_game_design/proposta_elites.md` (22/12): Última Vigília (Vila, V5) e Golem Espelhado (Cavernas, K6). **Aprovadas pelo dev (22/12).** Prompts em `prompts_arte_elites.md`; falta gerar a arte e programar
- [x] Cutscenes, parte 1 (22/12): sons, silêncio, texto por linha, profundidade e impacto na intro e nas duas visões (`proposta_cutscenes.md`)
- [x] Elite da Vila: Última Vigília na V5 (22/12); prêmio Olhar Faminto; `vila_vigilia_check.gd`
- [ ] Dev: jogar a Última Vigília (dano, ritmo) e revisar as 2 lembranças dela nos Vestígios
- [x] Volta até a Vigília depois de morrer (23/12): dava ~69 s; com o alçapão da ronda, ~26 s (meta 20–40 s)
- [x] Elite das Cavernas: Golem Espelhado (K6), no jogo com arte e sons provisórios (23/12)
- [x] Golem Espelhado: arte EG no jogo (23/12)
- [x] Golem Espelhado: sons EG1–EG5 no jogo (23/12)
- [ ] Golem Espelhado: dev joga, ouve e revisa as 2 lembranças dele
- [x] Cutscenes: primeira cena animada, intro quadro 8 (22/12), modelo para as outras
- [x] Teste da abertura sem texto com a arte que já temos (`abertura_teste.tres`, 22/12)
- [x] Vídeos V5 (ritual) e V6 (queda) do dev, tratados, no lugar das silhuetas (22/12)
- [x] Sons da abertura gravados pelo dev (AB1–AB13; `tools/audio/build_abertura.py`); o coração ficou como estava (22/12)
- [x] Visão das Ruínas refeita: proposta em `docs/01_game_design/proposta_visao_ruinas.md` (história aprovada: a corrida do Veloz)
- [x] Dev: gerar as imagens R1 e R2, os vídeos R1–R4 (`prompts_arte_cutscenes_v2.md`, parte R) e os sons AR1–AR5
- [x] Registro de jogo (tempo por área, mortes, tentativas por chefe) no save e em `relatorio_0N.txt` (23/12)
- [ ] Dev: 2 ou 3 testadores que nunca jogaram, do começo e sem ajuda; juntar os relatórios (`exportar.md`)
- [x] Visão das Cavernas refeita (23/12), "a última lição": proposta em `docs/01_game_design/proposta_visao_cavernas.md` (aprovada, 22/12)
- [x] Dev: visão das Cavernas aprovada (23/12)
- [x] Dev: gerar as imagens C1 e C2, os vídeos C1–C6 (`prompts_arte_cutscenes_v2.md`, parte C) e os sons AC1–AC5
- [x] Intro trocada pela abertura sem texto, com o "Desperte." e o despertar da sala 0 saindo do escuro (22/12)
- [x] Dev: ver a abertura com os 6 vídeos e os sons novos e decidir se troca a intro (F1–F10 suspensas)
- [ ] Cutscenes, parte 2: dev gera F1–F10 (arte) e Q1–Q13 (sons); o agente integra
- [x] Cutscenes, parte 3: cenas dentro da sala (aprovada, 23/12), uma por vez: [x] Guardião; [x] entrada da visão das Ruínas; [x] Carrasco; [x] Cristal Vivo; [x] chegada às áreas
- [x] Dev aprovou a cena do Guardião e o texto novo dele (23/12)
- [ ] Demo no itch.io: [x] créditos, textos, capa e capturas (`docs/04_production/itch/`); [ ] dev: licenças da ElevenLabs e do Google; [x] fim da demo depois da visão das Cavernas; [x] site animado (`site/`); [ ] dev: publicar o site e pôr o link em `site/config.js`; [x] versão em inglês (falta a leitura do dev e de um falante nativo); [ ] testar o `.exe` em outro computador; [ ] publicar
- [x] Recuo de lado ao acertar golpes no ar (1.13, 23/12): dev, jogar e dizer se fica
- [x] Silêncio nos segredos (10.4, 23/12): `SecretHush`
- [x] Escuta (1.24, 23/12): parar 2 s para ouvir, 11 conversas nas 4 áreas (`docs/01_game_design/proposta_escuta.md`)
- [x] Sussurros próprios da Escuta (ES1 a ES3, do dev, 23/12)
- [x] Sobrecarga de Memórias (1.7, 23/12): 1 espaço além do limite, dano recebido ×1,5
- [ ] **Suspenso (dev, 23/12: nenhuma música de hoje é trocada; música nova só para área nova).** Temas musicais que voltam (1.23): temas novos, a gerar pelo dev (`docs/05_ai_handoffs/prompts_capa_e_temas.md`); momentos em `docs/01_game_design/proposta_temas_musicais.md`
- [x] Capa nova da tela inicial (23/12): dev gera e escolhe (`prompts_capa_e_temas.md`, CP1 a CP3); depois, menu à esquerda e a pintura com movimento
- [ ] Dev: revisar os 4 bilhetes do Cálamo (`data/dialog/bilhete_*.tres`)
- [x] Build mágica, o resto da família (22/12): Fôlego Arcano (K8), Coração de Eco (K6), Promessa do Parry (Cálamo da Vila); Sede Voraz e Eco Transbordante prontas, sem lugar ainda
- [ ] **Releituras da Elowen** (enfrentar os chefes de novo): **guardada para o fim do jogo** (dev, 23/12), não começar antes; `docs/01_game_design/proposta_releituras.md`
- [x] **Sede da Lâmina no Vale dos Colossos** (25/12: prêmio da elite **O Sedento** na cova da C6 Ombro; `vale_sedento_check.gd`). O Coração de Eco fica nas Cavernas (dev)
- [ ] Cripta do Limiar (Ruínas, Pulo Duplo): escolher outro prêmio; o Coração de Âmbar foi para as Cavernas (K6)
- [ ] Dar lugar à Sede Voraz (elite ou chefe opcional, F3) e ao Eco Transbordante (Vale ou Fortaleza)
- [ ] Dev: Voz Firme não tem efeito hoje (as magias saem na hora): escolher outro efeito ou deixar para depois
- [x] Ícones I4 a I8 (23/12, arte do dev)
- [x] Revisar as áreas prontas com os pilares 1.16–1.25 (22/12): `docs/01_game_design/revisao_areas_prontas.md`; cristais na S4 e coisas da Vila na S5
- [x] Âncora escondida da Vila (22/12): Capela, no fundo da câmara do sino; `hidden_anchor_check.gd`
- [ ] Com o Pântano: S3 mostra o Pântano antes da porta; sinal único do Pulo Duplo nos 4 lugares antigos

---

## P0 — Repaginada do som (`docs/03_art_animation/audio_bible.md`, pedida pelo dev em 21/12, antes da Fase 3)
- [x] Levantamento, bíblia de som e prompts de música (Gemini) e de efeitos (IA) — `docs/05_ai_handoffs/prompts_audio.md`
- [x] S1: inimigos e chefes da Vila e das Cavernas com sons próprios (gravações CC0), mortes próprias, teste no `audio_check`
- [x] Prompts de efeitos reescritos para o ElevenLabs (21/12): S1–S9, C1–C13 (combate), G1–G8 (Guardião), U1–U4 (interface), V1–V6 (vozes)
- [ ] S2: cerimônias (pegar item, nova habilidade, nova arma, âmbar, Âncora, Eco recuperado) — **esperando o dev gerar S1–S9**
  - [x] S1 pegar item: recorte de "The Glass Offering" (`ia_pickup.wav`, `tools/audio/build_ia_sfx.py`) — trocado em 21/12 pela 2ª tentativa no ElevenLabs (prompt ajustado: sino redondo em ~300 Hz)
  - [x] S2 item importante: ElevenLabs, aprovado pelo dev (`ia_item_get.wav`)
  - [x] S5 queimar âmbar: ElevenLabs "_2" (`ia_amber_burn.wav`): sopro no arco, o fogo pega na ignição (0,6 s) e assenta
  - [x] S4 nova arma: ElevenLabs "_3" (`ia_weapon_get.wav`): estalo, raspagem e a lâmina soltando em 0,8 s; a pedra treme 0,8 s
  - [x] S3 nova habilidade: ElevenLabs "un_3", aprovado (`ia_ability_get.wav`; some quando a tela fecha). O "un_2" ficou guardado (`audio_bible.md` 2.4)
  - [x] S6 descansar na Âncora: ElevenLabs, 2ª tentativa com prompt curto (`ia_anchor_rest.wav`, 4,2 s): o joelho batendo na pedra, um suspiro e o coro que cresce junto com a chama (dois trechos do arquivo emendados)
  - [x] S7 recuperar o Eco: ElevenLabs "_1" (`ia_eco_recover.wav`, 2,9 s): fim do sopro, baque grave ao encostar na Sombra e tom de vidro sumindo
  - [x] S8 âmbar recarregado: as gerações vieram como bipe; montado com o fogo pegando do S5 + o sino do S1 uma quinta acima (`ia_amber_recharge.wav`, 0,55 s)
  - [x] S9 curar: ElevenLabs "_2" (`ia_heal.wav`, 1 s): estalo e esfarelar da lasca, tocando por cima do tom quente antigo (o tom que sobe não veio)
- [ ] S3: o Vagante e o combate (trocar os sintetizados por gravações) e o conjunto do Guardião
  - [x] Lote C1–C13 do ElevenLabs (21/12): **entraram** pulo, aterrissar (e a pesada), esquiva, aparar, não aparável (2ª), ataque forte (preparo, golpe, acerto), postura quebrada, conjurar, parede falsa e porta de pedra (`ia_*.wav`, cortes em `build_ia_sfx.py`)
  - [x] 2ª tentativa de C8 misericórdia, C9 acertar a magia, C10 morte (5,7 s, com o silêncio do meio cortado) e C11 volta do espinho (o pé cai quando o Vagante reaparece): **combate completo**
  - [x] Guardião (21/12): G3 golpe no chão, G5 onda, G6 troca de fase, G7 afundar e G8 morte (`ia_guardiao_*.wav`)
  - [x] 2ª tentativa de G1 preparo (pedra rangendo) e G4 carregar energia (vidro subindo); o G2 golpe no ar veio grave de novo e foi montado com o golpe forte do Vagante (C6) uma quarta abaixo + o grave do G2: **conjunto do Guardião completo**
  - [x] Últimas 3 tiras de `prompts_faltando.md` (21/12): andar do Guardião completo (G3b), misericórdia própria contra o
    Carrasco (M1, só a espada; machado e Lâminas seguem com a do Guardião) e a Sombra desfazendo-se (SB8, guardada para a Fase 3)
  - [x] C14 ataque leve, C15 pogo e C16 Mariposa (aviso, mergulho, morte) e C17 laje que vira (aviso, virar, voltar) pelo ElevenLabs (21/12; a volta da laje ganhou som, `slab_return`)
  - [x] Vozes V1–V6 (21/12), por cima do preparo que já existia (`with`): Carrasco (esforço; a morte troca a gravação), Lapidário, Cristal Vivo (despertar e troca de fase), Eco Retido, Golem; a Sombra (V6, voz e desfazer) fica guardada em `sombra_voice`/`sombra_dissolve` até a Fase 3
- [ ] S4: músicas (Cavernas, Lapidário, Cristal Vivo, Carrasco, tema do Eco, Pântano, Vale) — **esperando o dev gerar M0–M6**
  - [x] Tela **Extras → Trilha sonora** no título (capa, título, onde toca, tempo; toca inteira e passa para a próxima) — `extras_check`
  - [x] Pedido de 21/12, M9–M15 (todas geradas e no jogo). O que falta gerar (sons e imagens): `docs/05_ai_handoffs/prompts_faltando.md`
    - [x] M9 tela inicial: "Iron Toll in the Twilight" (60 BPM; introdução 0–38 s, laço 41–102 s), ambiente `titulo` (o vento das Ruínas + a música), nos Extras com capa
    - [x] M10 visão das Ruínas: "Letters to a Buried King" (sem laço; a explosão cai no quadro "...e gritou", depois baixa e some com a cena); a música da área volta no fim da visão
    - [x] M12 Ruínas: "Where Giants Slept" troca "Ruinous Laments" (introdução 0–56,85 s, laço de 72,75 s, baixa por baixo do vento)
    - [x] M11 visão das Cavernas: 2ª tentativa "Beneath the Still Stone" (a 1ª, só grave e bumbo, foi descartada); corte de 23 s com a nota aguda final no último quadro
    - [x] M15 Abertura: "Kingdom of Stilled Stone" (sem laço; 1,9 s de silêncio antes: a volta forte cai no clarão da Chama se partindo, 73 s; quase silêncio no "Desperte.")
    - [x] M14 Guardião: "Oath of the Stone Guard" troca "Laments of the War" (105 BPM; fase 1 = introdução grave + laço da parte que cresce; fase 2 = a parte cheia em laço de 12 compassos, entra no tempo forte)
    - [x] M13 Santuário: "Beneath the Stone Hearth" troca "Cathedral in the forest" (60 BPM; introdução 0–36 s, laço 39–100 s, −18 dB por baixo do vento)
  - [x] M0 Tema do Eco: "Longing in the Nave" (nos Extras; **onde toca no jogo: decisão do dev**)
  - [x] M11 visão das Cavernas, 3ª tentativa: "When Stone Meets Glass", sombria (22/12)
  - [x] M1 Cavernas: "A Well of Silent Glass" — música das Cavernas de Cristal (intro uma vez + laço 32–110,5 s)
  - [x] M2 Lapidário: "Clash of Clockwork Steel" — fase 1 (tensão em laço) e fase 2 (da explosão ao clímax), troca no tempo forte
  - [x] M3 Cristal Vivo: "Liturgy of the Pierced Light" — fase 1 (parte sombria + respiração) e fase 2 (da explosão), troca no tempo forte
  - [x] M4 Carrasco: "The Chainbound King" — fase 1 (marcha) e fase 2 (da entrada brutal), troca no meio-ciclo da bateria
  - [x] M5 Pântano: "Beneath the Dripping Bough" — pronta no `AudioManager` (`&"pantano"`) e nos Extras
  - [ ] **Ligar a M5 quando a área existir** (`feat/pantano`): no `AMBIENCE[&"pantano"]`, `"music": &"pantano"` (o `extras_check` confere)
  - [x] M6 Vale: "Beneath Withered Crowns" — pronta no `AudioManager` (`&"vale"`) e nos Extras
  - [ ] **Ligar a M6 quando a área existir**: no `AMBIENCE[&"vale"]`, `"music": &"vale"` (o `extras_check` confere)
  - [x] Capa da M6: capa definitiva `ZT2` integrada em `assets/ui/extras/capas/beneath_withered_crowns.png` (26/12)
  - [ ] Capa da M2 com o título errado escrito pela IA ("In-ash of…"): trocar quando o dev refizer as capas
- [ ] S5: interface e cutscenes
  - [x] U1–U4 do ElevenLabs (21/12): andar no menu (tique de pedra), confirmar (tom de vidro), abrir o diário (pergaminho); o voltar veio só uma pancada de 65 Hz e foi montado com o tique do U1 + o vidro do U2 uma quinta abaixo

---

## P1 — Planejamento futuro (`docs/01_game_design/planejamento_futuro.md`, aprovado em 16/12)
- [ ] Regra (dev, 16/12): toda área tem inimigos em que o parry é útil **e** inimigos em que outra mecânica é melhor
- [ ] Ritmo dos inimigos: golpe segurado, lento que bate rápido, finta, agarrão (seção 2) — `EnemyBase` com aviso sorteado e estado HOLD
- [x] Armas novas: arte pelo caminho B; misericórdia por arma (chão, voadores, uma por chefe) — dev, 16/12
- [ ] Refatorar a espada para `WeaponData` (sem mudar o jogo; renomear as misericórdias para chão/voador/chefe)
- [ ] Machado do Carrasco (Vila, com o mini-chefe Carrasco) e Lâminas Gêmeas (Cavernas, com o Lapidário): prompts de arte, integração
- [ ] Magias que não são tiro (seção 4): uma por escola para começar
- [x] Relíquia Sede da Lâmina: golpe físico devolve mana (seção 5) — 22/12
- [x] Marta, a Afinadora (23/12; `npcs_interativos.md` §1.5): encontro e quest nas Cavernas (Mina dos Lapidários), lugar no Santuário, afinação +1..+5 (`WeaponData` + `CombatCalculator`), item Lasca de Eco espalhado em lugares de backtracking
- [x] Dev aprovou a Marta e os textos (23/12)
- [x] Marta: arte, forja, voz e sons próprios (dev, 23/12)
- [x] Capa da tela inicial: CP1 (água) e CP2 (cálice) tratadas e animadas no jogo (23/12)
- [x] Capa: a água abre o jogo, o cálice aparece para quem terminou (dev, 23/12)
- [ ] Quando existir a cena final do jogo: chamar `GameEnding.mark_seen()` antes de voltar ao título
- [x] Fornalha da Marta (MF1): fria antes dela, acesa depois (23/12)
- [ ] Lascas de Eco e Lascas Puras nas próximas áreas: hoje há 3 Lascas (uma por área) e nenhuma Pura; uma arma em +5 pede 10 e 1. Manter poucas e espalhadas; **Lasca Pura só no fim do jogo** (dev, 23/12)
- [x] Decidir a proposta de NPCs que participam (`docs/01_game_design/npcs_interativos.md`): aprovada em 19/12
- [x] Cássia: teste nas Cavernas (`CassiaBoss`, `CassiaVisuals`, `cassia_sheet.png`, K8 Descida, luta interrompida aos 50% HP, flag `cassia_teste_cavernas`, prêmio `Eco Transbordante`, `tests/cassia_check.gd`) — 31/12
- [x] Fala da Dália que liga o porão do Carrasco ao filho (fase `carrasco_vencido`): já existe em `vila_dalia_pedido` ("O Coletor levou as coisas do meu menino")
- [x] Brás: aparições cômicas (Vila V2, Cavernas K1, Pântano M2 + Praça do Santuário) e Preceitos de Brás no inventário (`BrasEncounter`, `data/items/preceitos_de_bras.tres`, `tests/bras_check.gd`) — 31/12
- [ ] Aliado roteirizado (Teo na Arquivista, Brás na Mãe-Mariposa): cena `ally`, AttackArea Layer 2/Mask 8, HurtBox Layer 4, cai e levanta
- [ ] Sineta do Chamado: um NPC fixo (`ally_id`) por chefe com relação; Liriel no Senhor da Lótus, Cássia no Titã

---

## Regras do backlog
- Não jogar ideias soltas aqui sem prioridade.
- Todo item deve ser acionável.
- Itens grandes devem ser quebrados antes de entrar em execução.
- Ao concluir algo relevante, atualizar também roadmap e changelog quando necessário.

## Frentes em paralelo (17/12) — cada branch marca só os seus itens
Ver `docs/05_ai_handoffs/trabalho_paralelo.md`.

### Santuário (`feat/santuario-polish`)
- [x] Arco da Liriel, etapas 1–2 (a cinza; o Rito do Alívio): `RiteOfRelief`, fases em `data/talks/liriel.tres`, `tests/liriel_arc_check.gd`
- [x] Polimento do Santuário (atmosfera, chama da Âncora, som, acabamento): chama nova da Âncora, vento e pássaros, pedra envelhecida, luzes quentes, vagalumes, estandartes ao vento
- [x] Ícones de verdade da Cinza do Incensário e dos dois frascos (`assets/ui/objetos/`)
- [x] Vila: passagem aberta no alto da Torre do Sino (S5) e mapa do mundo gerado de novo (18/12; `tests/vila_passage_check.gd`)
- [x] Depois do merge das Cavernas: abrir a saída da Fenda Leste (S4) e gerar de novo o mapa do mundo (19/12)

### Vila Cerrada (`feat/vila`)
- [x] Layout da Vila (aprovado pelo dev) e as 5 salas
- [x] Inimigos da Vila (Vagante Partido, Lanterneiro Oco) e o Carrasco; a Chave do Elevador cai dele
- [ ] Arte da Vila (prompts prontos em `prompts_arte_vila.md`) (a música da Vila já entrou; o Carrasco ganhou música própria em 21/12, M4; a arte do Carrasco entrou, 21 animações)
- [x] `WeaponData` (a espada vira dados, sem mudar o jogo) e troca de arma na Âncora ("Arma", abaixo de Memórias; `tests/weapon_check.gd`)
- [x] Machado de Ásper: a pedra (Olhar/Puxar, cerimônia, "NOVA ARMA"), o item, a arma jogável (combo de 2, preparo com armadura, pesado com onda, parry forte, pogo alto, parede em 1 golpe); chave do elevador. Arte do player com o machado integrada (folha de 20 linhas, ícone, emblema, misericórdia contra inimigo grande) e os sons do machado

- [x] Vila sem volta em 2 pontos (portão da V1 e guarita da V5) + vale da Ponte com névoa: poterna na V1, plinto one-way da torre, beirais esquerdos da guarita na V5, `KillZone.fire = false`, `vila_route_check` com ida e volta até a Torre do Sino (`feat/vila-dalia`)
- [x] Arco da Dália, acabamento e mais inimigos na Vila: arco completo (`VilaDaliaDoor`, `VilaCaixa17`, `cavalinho_de_madeira`, `tests/vila_dalia_check.gd`), prompts P1c/P2b, lampiões/atmosfera viva e 9 novos inimigos + Mariposas (`feat/vila-dalia`)
- [x] Equilíbrio das armas (`mercy_multiplier`, `enchant_flat_scale`, Machado calibrado), legibilidade do Carrasco (hitboxes encostadas na arte, rastros, brasas/faíscas orgânicas e corrente forjada em 3 tons) e portais com profundidade lateral 3D (`DoorDepth` em todos os portais da Vila) (`feat/vila-dalia`)

### Cavernas de Cristal (`feat/cavernas`)
- [x] Layout das Cavernas (aprovado pelo dev) e as salas
- [x] Inimigos das Cavernas, o Lapidário e o Cristal Vivo (Garra: lado do chefe, cerimônia e save)
- [x] Garra no player (agarrar parede lisa, escorregar, pular dela): `PlayerClaw`, teste `garra_check` (as subidas da K1, K3, K7 e do Salão das Ruínas)
- [x] Pose própria do Vagante agarrado na parede: tiras G1–G3 do dev (espada, machado, Lâminas), linha `cling` no fim das folhas (`processar_garra.py`), animações `cling`/`cling_loop`
- [x] Frases dos cristais de eco (aprovadas pelo dev em 18/12)
- [x] Arte final das Cavernas (prompts: `docs/05_ai_handoffs/prompts_arte_cavernas_cenario.md`, `prompts_arte_cavernas_inimigos.md` e `prompts_arte_laminas.md`; moldes em `assets/source/moldes/cavernas/`)
- [x] Fundo das Cavernas com as 6 camadas de arte (C0, C1b, C1, C2, C3, C4): repetem na horizontal e somem em cima e embaixo nas salas altas
- [x] Terreno (T1), plataformas e beiral (T3), ícones da Garra e do Fragmento II, visão quadros 1–3 com a arte do dev
- [x] Golem, Eco Retido, Prisma Vigia e Lapidário com a arte das tiras (folhas + `CavernasSpriteVisuals`)
- [x] Cristal Vivo (mão, corpo, núcleo), Lâminas no túmulo (A3), visão quadro 4 e Lapidário exposto com a arte do dev
- [x] Tira do corte do Eco Retido (2.3, `eco_retido_cut_tira.png`)
- [x] Ícone das Lâminas (A1) no jogo; prompts das Lâminas refeitos no fluxo do machado (`prompts_arte_laminas.md`: A2, LX1–LX8, LM1–LM8)
- [x] Integrar as travas (T4), as decorações (D1–D6), o portão (D7) e o túmulo (D8–D10) (`processar_cenario.py`; quadro 4 da visão já estava no jogo)
- [x] T2 (mais variação no terreno: 75 peças a mais; o fundo do buraco veio um tile alto e essas peças ficaram de fora) e o bloco de gelo do K8 numa peça só
- [x] Amostras de rocha soltas para o terreno (3: camadas, 4: parede; prompts em `docs/05_ai_handoffs/prompts_arte_cavernas_refazer.md`): trocar os recortes da T0 no `processar_terreno.py` quando chegarem
- [x] Mapa do mundo com as Cavernas (`AREAS` do `build_world_map.gd`) quando a S4 tiver a `porta_dir` (19/12)
- [x] Lâminas Gêmeas: o túmulo da aprendiz (lore aprovada), "Tomar", cerimônia, item e save
- [x] Lâminas Gêmeas como arma: `data/weapons/laminas_gemeas.tres` (combo de 5, pesado que avança 2 tiles, dash que corta a recuperação, parry que quebra menos), tela "Nova arma" e troca na Âncora (teste `laminas_check`)
- [x] Folha do Vagante com as Lâminas (LX1, LX2, LX4–LX8, LM1–LM8) e emblema (A2) no jogo
- [x] Tira do pesado das Lâminas (LX3)
- [x] Garra numa área antiga: torre lisa + nicho com Fragmento de Memória no Salão das Ruínas (dev aprovou em 18/12)
- [x] Arte da parede lisa da Garra (P1–P4; prompts em `docs/05_ai_handoffs/prompts_arte_parede_lisa.md`): no jogo, o terreno da sala com os riscos de garra recortados das lajes (aprovado pelo dev, 19/12). Cavernas e Salão das Ruínas ligados; Vila com a folha pronta; Santuário só a original (área do chat A)
- [x] Lugares das quests (dev, 19/12): cristal da Nara na alcova do K3, 2º lugar do Cálamo no alto do K8 e a marca torta da Lira (`lira_marca_4`) no fundo; Elowen do Santuário não aparece mais na K6
- [ ] Chat A: falas/fases da Nara (K4 + cristal do K3), Elowen etapa 4 (K6, id `elowen_espelhos`), Cálamo no K8 (`calamo_descida`) com a reação à `lira_marca_4`
- [ ] Depois (fora desta rodada): melhoria da Garra que deixa escalar qualquer parede (dev, 17/12; onde, a decidir)


### Pântano (`feat/pantano`)
- [x] Layout, inimigos e proposta do Pulo Duplo (21/12)
- [x] Revisão do dev (23/12) passada para os mapas, o `layout_pantano.md` e o `inimigos_pantano.md`, com os checklists e o alcance conferido na física de hoje — respostas do dev gravadas (seção 12)
- [x] Prompts de arte e som (`prompts_arte_pantano.md`, seção PA do `prompts_audio.md`, 23/12) — o dev gera quando puder
- [x] Salas M1 a M4 com a respiração, arte provisória (24/12) — **o dev joga antes de seguir**
- [x] Textos aprovados e integrados (25/12): lápides da M1 (`pantano_margem`, col. 62) e da M3 (`pantano_academia`, col. 4), Último Eco 2 (`pantano_chamine`, chaminé da M4)
- [x] Inimigos comuns (24/12): Fungo Cuspidor, Sapo Saltador, Aluno Enlouquecido e Folhas Soltas, com a arte do dev e sons provisórios (teste `tests/pantano_enemies_check.gd`); Fungos e Sapos já nas salas M1–M4
- [x] A Primeira da Turma (24/12): elite na galeria da M3, com a arte do dev, sons provisórios e o prêmio (Memória Lição Decorada); teste em `tests/pantano_enemies_check.gd`
- [x] Lore da Lição Decorada aprovada pelo dev (24/12)
- [x] O Rei dos Esporos (chefe, M8): três fases, arena inteira a partir de 2/3 da vida (26/12). Falta a corrida no `tests/boss_run_check.gd`
- [ ] Corrida da Âncora da M4 até o Rei no `tests/boss_run_check.gd`
- [x] Entradas de Vestígios dos 5 inimigos prontos do Pântano (25/12) e do Rei (26/12): textos em `fallen_memories.gd`, retratos em `assets/ui/quem_eles_foram/` e `tests/fallen_memories_check.gd`
- [x] Salas M5 (Torre dos Alunos) e M6 (Brejo Profundo) (25/12): estreia do Aluno e das Folhas Soltas, monta-cargas travado, lápide da cripta, Escuta do dormitório, chapéus de cogumelo com pogo (`PantanoCap`), Sopro do Eco de volta à M4, parede falsa com Fragmento de Memória e cova sob névoa permanente (`pantano_cova`, só depois do Rei)
- [x] Salas M7 (Lagoa dos Sapos) e M9 (Canal Velho) (25/12): círculo fechado (M4 → M6 → M7 → cripta da M5 → monta-cargas → M4), Cálamo na M7 com trilha desde a M6 e `mapa_pantano` (`CalamoRoute` + `CartographerMaps`), Âncora escondida atrás da parede falsa + Escuta da comporta e Lasca de Eco no túnel da grade da M9
- [x] Pulo Duplo (`PlayerDoubleJump`, habilidade `pulo_duplo`, item `data/items/pulo_duplo.tres`, teste `tests/pulo_duplo_check.gd`) e voz do Ivo (`VN10_ivo` → `ivo_1..6.wav` no `NpcVoice`) integrados (26/12)
- [x] Tiras animadas do Ivo (`IV2` lendo + `IV3` falando → folha 4×3 `assets/sprites/npc/ivo.png` + `IvoSheet`) integradas e documentos de prompts de áudio limpos para listar somente os faltantes (26/12)
- [x] Sala M8 (Trono dos Esporos) + Rei dos Esporos (`PantanoRei`, `PantanoEsporo`, `pantano_auditorio_backdrop.tscn`, `fragmento_chama_1.tres`, recompensas Pulo Duplo + Fragmento I, teste `tests/pantano_rei_check.gd`) (26/12)
- [x] Ivo na M5, com o caderno, e pedido do frasco da Elowen no Santuário (26/12). A Elowen da etapa 3 continua reservada na mesa da M3
- [x] Libélula do Brejo no Charco, no Brejo e na Lagoa, com prompts de arte e som (26/12)
- [x] Arte da Libélula (voo, aviso, mergulho, morte), do cuspe e da poça, e o Vestígio dela (26/12)
- [x] Sons próprios dos inimigos, da elite e do Rei, e a música do Rei em duas fases (26/12). A morte do Rei ainda pode trocar pelo som guardado, se o dev aprovar
- [x] Mapa do mundo com as 9 salas do Pântano (26/12; `tests/world_map_check.gd`)
- [x] Monta-cargas da M5: porta no salão para sair da plataforma (26/12; `tests/pantano_rooms_check.gd`)
- [x] Pântano: decoração apoiada no chão nas 9 salas (26/12; `tests/pantano_rooms_check.gd`)
- [x] Pântano: raiz, onda do Rei e língua do Sapo com arte, no lugar do retângulo e da linha (27/12)
- [x] Pântano: a Libélula voa em volta, com as asas batendo em todas as ações (27/12; `tests/pantano_libelula_check.gd`)
- [x] Pântano: o aviso da Libélula é o brilho nos olhos, sem o anel laranja (27/12)
- [x] Pântano: animações misturam os quadros e as poses, e o Aluno solta uma faísca de longe (27/12; `tests/pantano_enemies_check.gd`)
- [x] Playtest 27/12: Fungo com o chapéu fechado fica invulnerável de frente (`notas_playtest_pantano.md`)
- [x] Playtest 27/12: Fungo cuspindo no beiral da M2 e no quarto do alto da M5 (`notas_playtest_pantano.md`)
- [x] Playtest 27/12: cama e estante saíram do terraço da Academia; a terceira cama foi para o dormitório da Torre (`notas_playtest_pantano.md`)
- [x] Playtest 27/12: a fonte mostra só a água da pintura (`notas_playtest_pantano.md`)
- [x] Playtest 27/12: caderno do Ivo no túnel do Canal, longe dele (`notas_playtest_pantano.md`)
- [x] Playtest 27/12: mapa do Pântano com a pintura (`notas_playtest_pantano.md`)
- [x] Playtest 27/12: mais encontros e um Veio no quarto do alto; sugestões do que falta em `sugestoes_pantano.md`
- [x] Pântano: as 8 sugestões do playtest entraram (fôlego de 6 s, Ivo procura o caderno, Escuta da biblioteca, Fungo com o Sapo, anéis mais claros, volta quieta depois do Rei)
- [x] Pântano: as sugestões novas entraram, e a galeria da Primeira pede o Pulo Duplo (`sugestoes_pantano.md`)
- [x] Playtest 27/12: chaminé alcançável, Fungo cospe de cima, reservatório de Eco, Aluno sem pogo, gaiola nas Estufas e as 8 sugestões (`notas_playtest_pantano.md`)
- [x] Playtest 27/12: pogo no Aluno sem spam, pátio de pogo com o Veio, gaiola como prova fechada, luta do Rei e as correções de porta, corrente e ícone
- [x] Playtest 27/12: porta do Pátio volta à Lagoa, reservatório de Eco aos golpes e gaiola larga com arte própria
- [x] Corrida da Âncora da M4 até o Rei no `tests/boss_run_check.gd` (18,1 s com atalho do monta-cargas, 0 falhas — 29/12)
- [x] Pente-fino final Hollow Knight do Pântano (29/12): névoa pós-Rei limpa em todas as salas (parallax + bocas), Cálamo aproximado para a M3 Academia (trilha desde M2), props reativos/destrutíveis (`ReactiveProp`/`BreakableProp`), iluminação atmosférica (`light_shaft` + `PointLight2D`), esporos/luz na porta do Trono, respingos na água rasa (`PantanoWater`) e prompts dos 3 SFX únicos (`PA-R12`, `PA-AGUA`, `PA-PROP`) em `prompts_pantano_faltando.md`. A visão do Pântano continua para depois, com proposta própria.
- [x] Queda de Impacto (`S + K` no ar — Ground Pound com onda de choque pintada) + Cripta Subterrânea sob o `PisoSelado` da sala 7 das Ruínas recompensando a relíquia `Sede Voraz` (`tests/impact_dive_check.gd`, `tests/ruinas_v2_route_check.gd`, `tests/vale_gorm_impacto_check.gd`: 0 falhas).
- [x] Plano Mestre de Level Design (`plano_mestre_level_design.md`) + **Onda 1 — Vila Cerrada Vertical (`V2` + `V3`)**: telhados com arcos góticos pintados, chuva fina, **Oficina do Sineiro** (interior pintado a óleo + alçapão `PisoSeladoOficina` para flanqueamento com Queda de Impacto + `vila_sineiro.tres`), mirante contemplativo com `FragmentoDosTelhados`, laço alto `V3 Coro ↔ V2 Telhados` e suporte a múltiplas portas paralelas no `build_world_map.gd` (`world_map_check`, `bras_check`, `vila_dalia_check`, `vila_passage_check`: 0 falhas).
- [x] **Mapa do Cálamo da Vila atualizado** (`mapa_vila_completo.jpg`, `mapa_vila_tinta.png`) + **Onda 2 — Ruínas Cinzentas (`R3` + `R4`)**: Cripta do Limiar no alto da `R3` destrancando a `PortaTrancada1` por dentro + Catedral Vertical e **Relicário dos Colossos** pintado a óleo (`ruinas_interior_relicario.png`) na `R4` com `PisoSeladoRelicario` (`ruinas_v2_route_check`, `world_map_check`: 0 falhas).
