# Changelog

## [Unreleased]

### Profundidade 2.5D Global (Sombras no Chão + Primeiro Plano) + Prompts da Cássia (02/01)
- **Sistema Global de Sombras Projetadas no Chão (`GroundShadow`):**
  - Criado [`ground_shadow.gd`](file:///home/antigravity/Gabriel-Rdrgs/ecos-do-abismo/scripts/systems/ground_shadow.gd) com `RayCast2D` (`collision_mask = 16`, Layer `"World"`), textura pintada suave (`vfx_nevoa_rastro.png`) e `LIGHT_MODE_UNSHADED` (zero cintilação). A sombra acompanha a superfície do piso abaixo, encolhe/suaviza proporcionalmente à altura no pulo e aplica leve inclinação direcional coerente com a iluminação da `art_bible`.
  - Integrado automaticamente no **Eco-Vagante** (`PlayerVisuals`), em **100% dos inimigos e chefes** (`EnemyBase`) e em **todos os NPCs** (`TalkingNpc` e `BrasEncounter`).
- **Camada de Primeiro Plano Inferior 2.5D (`FrontBottom`):**
  - Gerada a faixa pintada a óleo [`frente_ervas_25d.png`](file:///home/antigravity/Gabriel-Rdrgs/ecos-do-abismo/assets/vfx/ambiente/frente_ervas_25d.png) (`1280×175` RGBA — silhueta de ervas escuras e pedras em primeiro plano com parallax `1.28x`) e aplicada em [`vila_foreground.tscn`](file:///home/antigravity/Gabriel-Rdrgs/ecos-do-abismo/scenes/world/vila/vila_foreground.tscn) e [`santuario_foreground.tscn`](file:///home/antigravity/Gabriel-Rdrgs/ecos-do-abismo/scenes/world/santuario_foreground.tscn).
  - Validado visualmente via screenshots reais (`xvfb-run`) em `V2` (Vila) e `S2` (Santuário) + suíte completa (`world_map_check`, `bras_check`, `sanctuary_npcs_check`, `vila_dalia_check`, `cassia_check` — **`FALHAS: 0`**).
- **Documento Completo de Prompts da Rival Cássia (`prompts_arte_cassia.md`):**
  - Criado [`prompts_arte_cassia.md`](file:///home/antigravity/Gabriel-Rdrgs/ecos-do-abismo/docs/05_ai_handoffs/prompts_arte_cassia.md) com o Style Guide oficial, hiperlinks de referência do GitHub, folha base (`C1`), 7 tiras completas de animação (`idle`, `walk`, `dash`, `slash`, `parry`, `hurt`, `defeat` — `C2–C8`), quadro de vozes ElevenLabs e checklist de integração.

### Balanceamento de Curas + Chefe Cristal Vivo + Sistema de Quests (30/12)
- **Padrão Global de Fluidez — Onda 1 (`PlayerVisuals`, `TalkingNpc`, `Calamo`):**
  - **Eco-Vagante:** *frame-blending* sutil entre quadros (`FrameBlend`, elimina o salto seco da folha), respiração sutil no `IDLE`, inclinação dinâmica suave ao correr/pular/levar golpe, corrida com arrancada/frenagem + balanço de passo + poeira rítmica, arco aéreo dinâmico (*stretch* ao subir/cair + flutuação no ápice), Garra com *squash* e poeira ao escorregar na parede, micro-avanço (*lunge* visual) nos golpes e recuo na magia, *squash & stretch* direcional em todas as ações e rastros translúcidos no dash, pulo duplo, Investida, wall-jump, pogo, golpe pesado e parry.
  - **NPCs (`TalkingNpc` e `Calamo`):** respiração orgânica ancorada nos pés (mais viva durante conversas) e *pop* elástico ao notar o jogador, levar susto, falar e bater na bigorna (Marta).
- **Padrão Global de Fluidez — Onda 2 (`EnemyBase`, `CavernasSpriteVisuals`, `PantanoSpriteVisuals`, `EnemyBasicVisuals`, `EnemyMothVisuals`, `VilaLanterneiroVisuals`):**
  - **`EnemyBase` (100% dos inimigos e chefes):** *squash & stretch* elástico ao levar golpe, tranco de parry, quebra de postura, peso no pouso e giro suave ao mudar de direção.
  - **Cavernas e Pântano (`CavernasSpriteVisuals`, `PantanoSpriteVisuals`):** crossfade suave entre poses (`POSE_FADE` nas Cavernas), respiração orgânica ancorada nos pés e inclinação dinâmica proporcional à velocidade.
  - **Ruínas, Vila e Vale (`EnemyBasicVisuals` / `ValeSheetVisuals`, `EnemyMothVisuals`, `VilaLanterneiroVisuals`):** respiração orgânica, inclinação ao correr/preparar/atacar, *squash & stretch* de antecipação e golpe, rastros translúcidos em ataques do Oco/Partido/Vale e no mergulho da Mariposa.
- **Padrão Global de Fluidez — Onda 3 (Estilo Ori 60 FPS no Eco-Vagante e Chefes Iniciais):**
  - **Física de movimentação estilo Ori (`Player`):** aceleração/frenagem/virada sedosas no chão e no ar (sem `0 → 100` seco num frame), saída suave do embalo do dash, *apex hang-time* no topo do pulo (`apex_gravity_mult = 0.68`) e queda ágil (`fall_gravity_mult = 1.22`, `max_fall_speed = 680`).
  - **Assets VFX pintados à mão (zero geométrico):** geradas `assets/vfx/vfx_onda_pintada.png`, `vfx_faisca_pintada.png` e `vfx_nevoa_rastro.png` em estilo pincelada a óleo/Ori, substituindo 100% dos `draw_arc`/`draw_circle`/`draw_line` no Eco-Vagante, Guardião, Carrasco, Última Vigília e Lapidário, além de `VfxDust` (adeus quadradinhos geométricos na poeira de passos/pouso) e `FrameBlend` posicionado à frente do sprite para crossfade suave real entre quadros.
  - **Câmera sedosa + aura viva estilo Ori (`GameCamera`, `PlayerVisuals`):** *look-ahead* exponencial sem parada seca, antecipação suave da velocidade/queda (`_vel_lead`), `position_smoothing` sedoso (`7.5`), luz radial suave (`EcoAuraLight`) deslizando pelo cenário em 60 FPS acompanhando o Eco-Vagante e mola elástica (`TRANS_BACK`) nas deformações.
  - **Eco-Vagante (`PlayerVisuals`):** camada contínua 60 FPS (`OriTrailFX`) com rastro etéreo pintado seguindo o manto no ar/dash/corrida rápida, fagulhas pintadas com física no dash/pulo duplo/pouso pesado/magia/parry e ondas pintadas nos impactos; corrida corrigida para 2 passos perfeitamente simétricos sincronizados à fase da animação (compensando desnível de `f7`/`f9` e calibrando `speed_scale` para `move_speed=180`); ataques com rotação em arco alternada no combo, faíscas pintadas acompanhando a lâmina e abertura elástica + fade suave no `VfxSlash`.
  - **Guardião das Ruínas (`BossGuardiaoVisuals`):** *frame-blending* entre quadros, respiração pesada, inclinação dinâmica, rastros contínuos na Investida e camada 60 FPS de ondas/fagulhas pintadas no despertar, golpes, onda carregada, poça de sombras e Fase 2.
  - **Carrasco & Última Vigília (`VilaCarrascoVisuals`, `VilaVigiliaVisuals`):** *frame-blending* suave, respiração/inclinação orgânica, *squash & stretch* de impacto, ondas e faíscas pintadas de brasa ao cravar machado/lanterna/trocar de fase e faíscas contínuas quando a lâmina da Vigília está acesa.
  - **Lapidário (`CavernasLapidarioVisuals`):** rastros translúcidos na estocada/recuo/X, ondas pintadas convergentes nos avisos (`X_HOLD` e `THRUST_WINDUP`) e estilhaços cristalinos 60 FPS em cada corte.
- **Vila Cerrada Refeita no Padrão Cidade das Lágrimas + Dark Souls 1 (`V6` Oficina do Sineiro + Parallax de 5 Camadas + QA Visual Real):**
  - **Limpeza estrutural total de `V2` e `R4`:** removidos todos os blocos suspensos no céu, pilares cortando casas e fundos colados em retângulos (`vila_arco_ponte`, `vila_interior_oficina`, `ruinas_interior_relicario`). A `V2` voltou a ter o céu aberto limpo e monumental com a fachada da Oficina do Sineiro no Terraço A (`col 84`) e o Brás no Terraço B (`col 76`).
  - **Nova sala interna dedicada `vila_06_oficina.tscn` (Oficina do Sineiro — 3 andares verticais):** criada camada de parallax pintada à mão [`oficina_perto.png`](file:///home/antigravity/Gabriel-Rdrgs/ecos-do-abismo/assets/sprites/world/vila/parallax/oficina_perto.png) (`2000×1125` RGBA com janelas góticas vazadas sem halo magenta) em [`vila_oficina_backdrop.tscn`](file:///home/antigravity/Gabriel-Rdrgs/ecos-do-abismo/scenes/world/vila/vila_oficina_backdrop.tscn), mostrando o céu nublado, a torre da Capela e os Colossos lá fora em parallax real através dos vitrais!
  - **Laço vertical estilo Dark Souls 1 (`V2 Terraço A ↔ V6 Oficina (3 andares) ↔ V3 Coro Alto da Capela`):** Andar 1 com Vagante Partido e *Caderno do Sineiro*, Andar 2 (Mezanino dos Sinos) com Lanterneiro Oco e rotas de flanqueamento pelos dois lados, e Andar 3 (Campanário) com pausa contemplativa, velas, `FragmentoDaOficina`, alçapão `PisoSeladoOficina` (Queda de Impacto `S+K`) e saída direta para o Coro Alto da Capela (`V3`).
  - **QA Visual Real implantado:** todas as 5 vistas (`V2` Terraço A/B e `V6` Andares 1–3) foram renderizadas no Godot via `xvfb-run` e inspecionadas pixel a pixel antes do commit. `world_map_check` (46 salas), `ruinas_v2_route_check`, `bras_check` e `vila_dalia_check` passaram com **`FALHAS: 0`**.
- **Refatoração completa do Brás, o Invicto + Guia de Prompts no Style Guide oficial (`BrasEncounter`, `prompts_arte_bras.md`, `vila_02_ruas.tscn`):**
  - Criado [prompts_arte_bras.md](file:///home/antigravity/Gabriel-Rdrgs/ecos-do-abismo/docs/05_ai_handoffs/prompts_arte_bras.md) com o **Style Guide oficial** do *Ecos do Abismo* (proporção sombria de 4,5 cabeças, zero chibi/cartoon), hiperlinks de referência do GitHub, folha de referência (`B1`), 4 tiras completas de animação (`idle`, `talk`, `trapped`, `free` — `B2–B5`), 3 props de armadilha pintados (`B6a–c`), ícone refeito (`B7`) e quadro de vozes ElevenLabs.
  - Reescrito [`BrasEncounter`](file:///home/antigravity/Gabriel-Rdrgs/ecos-do-abismo/scripts/world/bras_encounter.gd) eliminando todos os bugs do encontro: pés firmes no chão (nunca flutuando nem girando), prop real de armadilha (adeus mancha de névoa), recomposição completa no chão com poeira antes de abrir o diálogo (nunca congela no ar) e suporte automático às 4 novas tiras de 4 quadros.
  - Reposicionado o Brás na Vila (`V2`) da `col 50` para `col 76, row 17` (longe da `VozDaFamilia` na `col 48`, eliminando sobreposição de prompts). Verificado em `bras_check.gd`, `vila_dalia_check.gd` e `world_map_check.gd` (`FALHAS: 0`).
- **Correção definitiva de cintilação na neblina + composição visual da Vila (`V2`) e Ruínas (`R4`):**
  - **Causa raiz do piscar na neblina eliminada:** removida a passagem de `TEXTURE` built-in para função auxiliar em [`fog.gdshader`](file:///home/antigravity/Gabriel-Rdrgs/ecos-do-abismo/assets/shaders/fog.gdshader) (que gerava erro de sampler customizado no compilador do Godot 4.8 em todas as salas), forçado `CanvasItemMaterial(LIGHT_MODE_UNSHADED)` + `light_mask = 0` em todas as partículas de neblina/vento (`RuinParallax`, `VilaWindGust`, `ChuvaFinaVila`) e restringida `EcoAuraLight` do Eco-Vagante para `range_z_max = -1` (ilumina o cenário atrás sem cintilar sobre o jogador, inimigos ou névoa da frente).
  - **Vila `V2` limpa e bem composta:** removidos os arcos recortados flutuantes que cortavam na frente das casas e do Veio de Âmbar; elevados os Telhados/Oficina do Sineiro para `rows -11..-3` com respiro total acima das casas do Terraço A; movidos todos os pilares contínuos e fundos internos (`TelhadosVisual` em `V2` e `RelicarioVisual` em `R4`) para o índice `0` de `DecorBack` (sempre atrás das fachadas, varais e props).
- **Onda 2 do Plano Mestre de Level Design — Ruínas Cinzentas (`R3` Cripta do Limiar + `R4` Relicário dos Colossos) + Mapa do Cálamo da Vila:**
  - **Mapa pintado do Cálamo da Vila Cerrada atualizado (`assets/ui/mapa/mapa_vila_completo.jpg`, `mapa_vila_tinta.png`):** redesenhado em pergaminho/nanquim/aquarela alinhado ao molde novo com os Telhados da `V2`, a Oficina do Sineiro e o Coro Alto da `V3`.
  - **Catedral Vertical em `R4` (Salão dos Colossos, `row -34..12`):** expandida a sala para ~3,7 telas de altura com passarelas altas ligando os dois extremos, o novo **Relicário dos Colossos** (interior pintado a óleo exclusivo `assets/sprites/world/ruinas/ruinas_interior_relicario.png`), `LoreData` [ruinas_relicario.tres](file:///home/antigravity/Gabriel-Rdrgs/ecos-do-abismo/data/lore/ruinas_relicario.tres), `FragmentoDoRelicario`, depósito de Eco e laje `PisoSeladoRelicario` quebrável com **Queda de Impacto (`S + K`)** para despencar entre os dois Colossos.
  - **Laço estilo Dark Souls 1 em `R3` (Âncora do Limiar):** aberta a **Cripta do Limiar** (`row -10`) acessível com Pulo Duplo/Garra a partir do topo da torre leste, guardando `FragmentoDaCripta` + [ruinas_cripta_limiar.tres](file:///home/antigravity/Gabriel-Rdrgs/ecos-do-abismo/data/lore/ruinas_cripta_limiar.tres) e descendo por trás da `PortaTrancada1` para destrancar o atalho permanente até a Âncora.
  - Regerados `data/world_map.tres` e `assets/source/moldes/mapa_ruinas_molde.{png,json}`; `ruinas_v2_route_check.gd` e `world_map_check.gd` passaram com **`FALHAS: 0`**.
- **Onda 1 do Plano Mestre de Level Design — Vila Cerrada Vertical (`V2` Ruas de Lótus + `V3` Capela da Lótus):**
  - **Escala estilo Cidade das Lágrimas + Undead Burg (`V2` expandida de `row 0` para `row -18`):** criado todo um distrito elevado de telhados sobre as ruas da Vila com **arcos góticos pintados à mão** (`assets/sprites/world/vila/vila_arco_ponte.png`), pilares estruturais, chuva fina inclinada ao vento (`ChuvaFinaVila`, textura pintada) e múltiplas rotas de acesso conforme habilidades (Pulo Duplo pela Sacada do Veio de Âmbar, Garra, ou pelo Coro Alto da Capela).
  - **Contraste Exterior ↔ Interior — Oficina do Sineiro:** câmara interna pintada a óleo (`assets/sprites/world/vila/vila_interior_oficina.png`) suspensa sobre o Terraço B com luz quente de velas + facho frio da janela gótica, `LoreData` [vila_sineiro.tres](file:///home/antigravity/Gabriel-Rdrgs/ecos-do-abismo/data/lore/vila_sineiro.tres), Lanterneiro Oco patrulhando o interior e **alçapão rachado no telhado (`PisoSeladoOficina`)** quebrável por cima com **Queda de Impacto (`S + K`)** para flanqueamento.
  - **Pausa contemplativa & recompensa:** Mirante no topo da Oficina (`row -10`) com facho de luz, lampião, pássaros pousados e `FragmentoDosTelhados`.
  - **Laço vertical estilo Dark Souls 1 (`V3` Coro Alto ↔ `V2` Telhados):** aberta passagem do Refúgio Secreto da Irmã na Capela (`V3`) até o Coro Alto (`row 1`) saindo diretamente na Passarela Oeste dos Telhados da `V2` (`row 4`); atualizado `build_world_map.gd` para alinhar múltiplas portas paralelas entre duas salas (`world_map_check`, `bras_check`, `vila_dalia_check`, `vila_passage_check`: 0 falhas).
- **Queda de Impacto (`S + K` no ar — Ground Pound) + Cripta Subterrânea nas Ruínas (`PlayerCombat`, `Player`, `PlayerVisuals`, `ruinas_07_ancora_colosso.tscn`):**
  - Ampliada a **Técnica Impacto** com versão aérea estilo *Desolate Dive / Stomp*: segurar **`S + K`** no ar (inclusive cancelando dash) pausa brevemente em carga dourada, mergulha reto para baixo (`960 px/s`), quebra qualquer `SealedFloor` sob os pés, libera **ondas de choque pintadas à mão** (`vfx_onda_pintada.png` + `vfx_faisca_pintada.png`), aplica dano em área (`1,35×` pesado + `2,0×` postura) em inimigos e paredes rachadas próximos e concede janela curta de invulnerabilidade no pouso (`0,24 s`).
  - **Backtracking nas Ruínas (`R7` Âncora do Colosso):** ativado o `PisoSelado` da antessala do Guardião (`required_ability = &"impacto"`) e cavada a **Cripta Subterrânea** abaixo (com beiral ancorado na parede para saída limpa e luz carmesim), recompensando a relíquia **`Sede Voraz`** (`data/memories/sede_voraz.tres`).
  - Substituída a partícula sem textura `CinzaAntessala` por `vfx_nevoa_rastro.png`. Coberto por `tests/impact_dive_check.gd`, `tests/ruinas_v2_route_check.gd` e `tests/vale_gorm_impacto_check.gd` (0 falhas).
- **Cássia, a Que Voltou Antes — Duelo-Teste nas Cavernas (`CassiaBoss`, `CassiaVisuals`, `assets/sprites/enemy/cassia_sheet.png`, `cavernas_08_descida.tscn`):**
  - Gerada arte pintada à mão de 4 poses da duelista (guarda, estocada, mergulho aéreo, embainhar lâmina) com camada 60 FPS (`FrameBlend`, rastros translúcidos, ondas convergentes e faíscas pintadas teal/laranja).
  - **Duelo ágil estilo Hornet no fundo da K8 Descida:** estocada veloz e corte duplo aparáveis (recompensando parry), salto-mergulho diagonal não-aparável e reação anti-pogo em leque; ao atingir **50% HP**, Cássia interrompe a luta, embainha o sabre, avisa o jogador, grava `cassia_teste_cavernas`, libera a relíquia **Eco Transbordante** (`VilaBossDrop` escutando `test_passed`) e desaparece (`tests/cassia_check.gd`: 0 falhas).
- **Brás, o Invicto (`BrasEncounter`, `assets/sprites/npc/bras_sheet.png`, `data/items/preceitos_de_bras.tres`):**
  - Geradas artes pintadas à mão para o Brás (pose heroica metida + pose se debatendo preso) e o ícone do caderninho **Preceitos de Brás** (`assets/ui/objetos/preceitos_de_bras.png`).
  - **3 salvamentos cômicos nas áreas já prontas:** preso em cordas na **Vila (`V2` Ruas)**, preso num cristal nas **Cavernas (`K1` Galeria, 2 golpes)** e atolado em raízes no **Pântano (`M2` Charco)** — golpear a armadilha solta explosão de faíscas pintadas, faz Brás saltar para a pose heroica, negar precisar de ajuda, ditar um Preceito e liberar **Preceitos de Brás** na aba Objetos do inventário.
  - **Aparição no Santuário (`santuario_02_praca.tscn`):** após o 1º salvamento, Brás aparece se gabando na Praça com falas que evoluem conforme quantas vezes (1, 2 ou 3) você o salvou (`tests/bras_check.gd`: 0 falhas).
- **Correção de cintilação sobre personagens na névoa (`fog.gdshader`, `PantanoMist`, `RuinParallax`):** adicionado `render_mode unshaded` em `fog.gdshader` e `light_mask = 0` / `LIGHT_MODE_UNSHADED` em `PantanoMist` e nas camadas de névoa/partículas do `RuinParallax`, impedindo que luzes dinâmicas (`EcoAuraLight` e luzes com *flicker*) façam o Eco-Vagante e os inimigos cintilarem ao atravessar névoas.
- **Polimento Global Pré-Playtest ("Fator Encanto" + Mapa Mundial 100%):**
  - **Mapa Mundial sincronizado (`data/world_map.tres`):** regerado via `tools/map/build_world_map.gd` com todas as 45 salas e a passagem `M4 ↔ C1` aberta (`world_map_check.gd`: 0 falhas, 0 sobreposições).
  - **Camera Punch elástico (`GameFeel.punch_zoom` + `GameCamera`):** micro-zoom cinematográfico elástico (`TRANS_BACK`) sem conflitar com zooms de cena/misericórdia, disparado em **parry perfeito** (`0.045`), **quebra de postura** (`0.045`), **golpe pesado** (`0.028`), **Técnica Impacto** (`0.05`) e **morte de chefes** (`0.065`).
  - **Partículas pintadas no ambiente global (zero quadradinhos):** substituídos os `CPUParticles2D` sem textura pela névoa/faísca pintadas (`vfx_nevoa_rastro.png` / `vfx_faisca_pintada.png`) nos fachos de luz (`LightShaft`), Escutas de lore (`ListeningSpot`), correntes de eco nas chaminés (`EchoDraft`), respingos na água rasa (`PantanoWater`) e brilho da Técnica Impacto (`PlayerCombat._impact_glow`).
- **Quests expandidas de Ivo e Elowen (`sistema_quests.md` §§3.3–3.4 — Investigação, Silêncio, NPC Viajante e Rede de NPCs):**
  - **Investigação (`ListeningSpot.mark_flag`):** ouvir a Carteira da Elowen na Academia Afundada (`M3`, `Escuta_pantano_carteira_elowen`) agora grava `carteira_elowen` no save sem precisar carregar objeto físico, destravando a reação `elowen_carteira_elowen` no Santuário.
  - **Elowen — Etapa 4 (Companhia / Silêncio na `K6` — `ElowenSilenceSpot`):** após entregar a Água Parada (`elowen_agua_parada`), Elowen viaja até `LugarElowen` no Salão dos Espelhos (`K6`). Ficar parado em silêncio ao lado dela por `3 s` sobe névoa calma pintada e dispara `elowen_espelho_silencio` (gravando a flag sem luta nem item).
  - **Elowen — Etapa 5 (NPC Viajante no Mirante `C7`):** após o Colosso Veloz parar (`veloz_mao_dada`), Elowen aparece no Mirante do Vale (`LugarElowenMirante`, diálogo `elowen_mirante`).
  - **Ivo — Etapas 2 e 3 (Viajante `M5 → M3 → Santuário` + Rede de NPCs):** após a queda do Rei dos Esporos (`rei_dos_esporos_vencido`), Ivo sai do esconderijo da `M5` (`gone_flag`) e aparece estudando na Academia (`M3`, `LugarIvoAcademia`). Se o jogador já ouviu a Carteira da Elowen (`carteira_elowen`), pode convidá-lo (`ivo_carteira_elowen` → grava `ivo_no_santuario`); Ivo então se muda para o Leitoril do Santuário (`LugarIvo` em `santuario_02_praca.tscn`, fala `ivo_santuario`) ao lado da Elowen, que reage à sua chegada (`elowen_ivo_no_santuario`).
  - **Teste:** `tests/ivo_elowen_quests_check.gd`, `npc_talks_check.gd` e `sanctuary_npcs_check.gd`.
- **Porta de atalho pintada do Pântano (`OneWayDoor`, `assets/sprites/world/pantano/pantano_porta_raiz.png`):** gerada e integrada arte pintada à mão de madeira gótica úmida amarrada por raízes e esporos teal, substituindo 100% o desenho geométrico (`draw_rect`/`draw_line`/`draw_circle`) no Pântano e trocando a poeira de abertura de todas as `OneWayDoor` por `vfx_nevoa_rastro.png`.
- **Vale dos Colossos — Passo 2 (Anti-pogo temático + Estilhaços pintados + Corrida do Veloz):**
  - **Anti-pogo no Carniceiro e no Sedento (`ValeCarniceiro`, `ValeSedento`):** ataques vindos de cima agora disparam reação ascendente não-aparável em leque (lascas de pedra no Carniceiro e jato de âmbar fervente no Sedento), impedindo pogo infinito.
  - **Estilhaços pintados (`GolemCrystalShard`):** substituído o polígono geométrico por `vfx_faisca_pintada.png` com cor configurável (`tint`), eliminando polígonos crus nos anti-pogos das Cavernas e do Vale.
- **Vale dos Colossos — Passo 1 (Passagem M4 ↔ C1 aberta + Iluminação Atmosférica + VFX pintados 60 FPS):**
  - **Passagem bidirecional Pântano ↔ Vale (`build_vale.gd`, `vale_01_pe.tscn`):** removida a parede temporária na esquerda da `C1` (`close_passage`) e ligada a saída `ParaOPantano` → `pantano_04_estufas.tscn` (`do_vale`), fechando a ida e volta completa pelo Pântano.
  - **Iluminação atmosférica nas 7 salas (`C1–C7`):** adicionados fachos de luz solar (`light_shaft`) e luzes pontuais suaves (`_vale_light`) destacando marcos de exploração — boca do poço da `C6` vista da `C1`, Âncora e chaminé lisa da `C2`, fachos no esterno partido + Cálamo + Veio/Coração na `C3`, antecipação no portão do Veloz e joelho do Fragmento VI na `C4`, oficina do Gorm + Olho do Titã + Âncora secreta no ouvido na `C5`, laje-atalho + cova âmbar do Sedento + bolso da Lasca na `C6`, e fachos dourados contemplativos no Mirante (`C7`).
  - **Chefe Colosso Veloz (`ValeVelozVisuals`):** substituídos `draw_circle`/`draw_arc` geométricos da sombra de aviso por texturas pintadas (`vfx_nevoa_rastro.png` + `vfx_onda_pintada.png`); adicionada camada 60 FPS (`VelozFX`) com ondas e fagulhas pintadas em `STEP`, `SWEEP`, `PALM`, `SHRINK`, `SKID`, `CRASH`, `PUNCH` e poeira contínua na corrida (`RUN`/`SKID_RUN`).
  - **Elite O Sedento (`ValeSedentoVisuals`):** adicionada camada 60 FPS (`SedentoFX`) com ondas pintadas convergentes nos avisos não-aparáveis (`POUNCE`/`SNIFF`), explosões de faíscas âmbar nos botes/2ª mordida e gotas/ondas luminosas ao lamber poças e curar.
  - **Pedra que Rola & Gorm (`ValeRollingStone`, `ValeGorm`):** substituído o halo `draw_arc` geométrico da pedra por `vfx_onda_pintada.png` girando e a poeira untextured (`ValeRollingStone.dust`) por `vfx_nevoa_rastro.png` com fade orgânico; Gorm ganhou respiração orgânica suave e poeira pintada ao golpear com o cinzel na demonstração do Impacto.
- **Correção de recuo aéreo ao atacar no salto (`Player`):** corrigido bug em que `combat.take_recoil(delta)` acumulava `velocity.x +=` a cada quadro junto da aceleração suave (`move_toward`), arremessando o Eco-Vagante para longe ao acertar ataques laterais no ar contra chefes (como Rei dos Esporos e Guardião). Agora `_last_recoil_vx` é isolado a cada quadro sem acumular.
- **Padrão Global de Fluidez — Onda 4 (Chefes Finais + Zero Geométrico no Cristal Vivo):**
  - **Rei dos Esporos (`PantanoReiVisuals`):** camada 60 FPS com ondas e fagulhas pintadas em `PHASE_CHANGE`, `STOMP_IMPACT`, `SCEPTER_FLASH`, `SCEPTER_STRIKE`, `RAIN_CAST`, `SHAKE`, `TEAL_CAST` e `BREATH_EXHALE`, além de rastros translúcidos contínuos durante o salto aéreo (`JUMP_AIR`).
  - **A Primeira (`PantanoPrimeiraVisuals`):** ondas e faíscas pintadas nos avisos e impactos (`RULER_WINDUP`, `RULER_STRIKE`, `CHARGE`, `COUNTER`, `DROP_BOOK`, `TRIP`) e rastros translúcidos durante a investida (`CHARGE`).
  - **Eco do Colosso (`ValeEcoColossoVisuals`):** *frame-blending* frontal (`FrameBlend`), respiração monumental, partículas pintadas de eco subindo continuamente, onda pintada convergente no `WARN` e onda + 14 estilhaços pintados no impacto da queda (`FALL`).
  - **Cristal Vivo, Mão de Cristal e Reflexos (`CavernasCristalVivoVisuals`, `CavernasCrystalHand`, `CavernasReflexoVisuals`):** substituídos 100% dos desenhos geométricos restantes (`draw_arc`/`draw_circle`/`draw_line`) pelas texturas pintadas `vfx_onda_pintada.png` e `vfx_faisca_pintada.png`.
- **Cutscenes e Visões em tinta a óleo (`assets/shaders/oil_paint.gdshader` + `CutscenePlayer`):** adicionado filtro Kuwahara + impasto + trama sutil de tela a óleo acima do palco de todas as cutscenes e visões (mantendo legendas nítidas).
- **Ruínas Sala 9 e Santuário S1 (`09_visao.txt`, `build_ruinas_v2.gd`, `01_escada.txt`):** removida a parede quebrável sem saída no alto à esquerda da Sala 9 e fechado o buraco sem sentido no topo da parede direita da `S1` Escada (onde ficava o Veio removido).
- **Cavernas — Anti-pogo real e Cristais do Teto (`CavernasGolem`, `CavernasEcoRetido`, `GolemCrystalShard`, `FallingCrystal`, `build_cavernas.gd`):**
  - **Golem de Cristal:** ao sacudir as costas (`SHAKE`), dispara um **leque de 3 estilhaços de cristal para cima** (`GolemCrystalShard`, não aparáveis), `pogo_height` ajustado (`28 px`) e `DetectionArea` ampliada (`420×100 → 760×220`) para reagir de longe.
  - **Eco Retido (fantasma):** golpes vindos de cima agora disparam um **pulso ascendente de 3 estilhaços de eco** anti-pogo.
  - **Lapidário (mini-chefe `K2`):** golpes vindos de cima agora disparam um **corte ascendente em leque de 3 lascas de cristal** (não aparável) + recuo evasivo, impedindo pogo infinito.
  - **Cristais que caem do teto (`FallingCrystal`):** remapeamento total de cor (base + corpo) para azul-ardósia/ciano das Cavernas (zero vermelho/marrom), aviso mais ágil (`0,38 s`), área de disparo mais larga (`42 px`), queda mais rápida (`2400`) e novos pontos estratégicos em `K4` e `K5`.
  - **Cálamo mais perto da entrada (`K4` Laboratório):** movido da `K8` Descida para o cruzamento central da `K4` (`col 58`), com trilha de papéis desde a `K1`.
  - **Nara mais sutil e integrada:** diálogos (`nara_espera`, `nara_falta_ecos`) sem instruir o jogador a quebrar os cristais (descoberta orgânica); visual mineral azul-violeta discreto encaixado no chão com ondas sutis só ao se aproximar; cristais escondidos em cantos de exploração (`K1` canto esquerdo atrás do Golem, `K5` ponta extrema da galeria alta, `K6` fundo do beco do Golem Espelhado).
- **Ruínas Cinzentas (`build_ruinas_v2.gd`, `07_colosso.txt`):** lápide `ruinas_leito_abismo` movida para cima do degrau do abismo (`cx(8.0), fy(6)`) na Sala 0; antessala do Guardião na Sala 7 limpa — removido o Oco, entulho, cristais e pórtico duplicado que brigava com a porta, separando `PisoSelado` (`cx(57.5)`) e `ArmasQuebradas` (`cx(61.5)`).
- **Teto global de 15 curas + máx. 1 Veio de Âmbar por área (`PlayerAmber` + `build_cavernas` / `build_vila` / `build_santuario`):** adicionado `MAX_SHARDS = 15` em `PlayerAmber`; removidos os 6 Veios duplicados/excedentes (`S1`, `S5` no Santuário; `V4`, `V5` na Vila; `K3`, `K8` nas Cavernas), deixando **5 Veios nas 6 áreas atuais** (`Ruínas 1`, `Vila 1`, `Cavernas 1`, `Pântano 1`, `Vale 1`, `Santuário 0` → `3 + 5 = 8` curas agora, sobrando 7 para fechar 15 no fim do jogo).
- **Rework do chefe Cristal Vivo (`CavernasCristalVivo`, `CavernasReflexo`, `CavernasCrystalPillar`, `CavernasBeam`):**
  - **Fim do cheese atrás dos pilares:** `CavernasReflexo` agora atravessa os pilares de cristal da arena sem travar (velocidade `120 → 165`), e cada pilar **trinca com fissura quente no 1º feixe bloqueado e estoura no 2º** (cobertura temporária, não bunker infinito).
  - **Luta menos esponja e mais ritmada:** `max_hp` ajustado de `1800 → 1250`, pausas menores (`0.78 s` F1 / `0.55 s` F2), **onda progressiva de espinhos em cascata** (4 na F1, 5 na F2, atravessa pilares) e **abertura curta do núcleo (`1.6 s` + 45 postura)** mesmo quando o jogador derrota o Reflexo sem parry (`3.0 s` no parry perfeito).
  - **Animações fluidas (`CavernasCristalVivo`, `CavernasCristalVivoVisuals`, `CavernasCrystalHand`, `CavernasReflexoVisuals`):** abertura/fechamento do núcleo com tween elástico (`TRANS_BACK`), crossfade + rotação de desabrochar, fagulhas teal voando em arco do Reflexo quebrado até o núcleo, aviso visual nos últimos `0,55 s` antes de fechar e reação ao dano; corpo com respiração orgânica, despertar luminoso, carga/recuo do feixe e transição dramática de Fase 2; Mão com levitação, inclinação, antecipação no `WARN`, *squash & stretch* + rastros no `SLAM` e estilhaços no impacto; Reflexos com emergência suave, rastros ao correr e anel condensando no golpe segurado.
- **Sistema de Quests (`docs/01_game_design/sistema_quests.md`):** catalogados 8 padrões não-repetitivos de quests (NPC viajante, ação física no mundo, silêncio/presença, investigação, prova de habilidade, entrega com restrição, escolha e rede de NPCs) e regras de espaçamento de exploração.
- **Marta (Ferreira, `K2`):** `DiapasaoDaMarta` removido da `K3` (que ficava na sala ao lado da Marta e dividia sala com o Cristal da Nara) e movido para o fundo direito das **Criptas Cristalinas (`K5`, atrás dos cristais cortantes e do Prisma)**; fala de `marta_encontro.tres` atualizada.
- **Nara (`K4`):** redesenhada com mecânica mista — quebrar os **3 Cristais Dissonantes** (`CavernasNaraEcho`, com ondas sônicas pulsantes e sussurros cruéis) espalhados em `K1` (Galeria), `K5` (galeria alta das Criptas) e `K6` (Salão dos Espelhos) **+** encontrar o único **Cristal Gentil** sozinho no alto do Poço (`K3`, atrás da parede lisa da Garra). Diálogos intermediários (`nara_falta_ecos.tres`, `nara_falta_cristal.tres`) adicionados.
- **Testes:** `cavernas_bosses_check`, `nara_quest_check`, `marta_check`, `cavernas_rooms_check` e `santuario_route_check` (0 falhas).

### Pântano: pente-fino final estilo Hollow Knight (29/12)
- **Névoa pós-Rei 100% limpa (`PantanoBreath` + `PantanoMist`):** após derrotar o Rei dos Esporos (`pantano_respiracao_parada`), os fios de névoa das bocas no chão param completamente e as camadas de névoa espessa do parallax (`FogMid` oculto e `FogBack` suavizado) se dissipam em todas as salas do Pântano.
- **Cálamo mais perto da entrada (M3 Academia):** movido da Lagoa (M7) para o canto leste da Academia Afundada (`col 73`, área segura logo no começo do bioma), com trilha de papéis desde a saída do Charco (`M2`) até a entrada da `M3` (estilo Cornifer).
- **Mundo vivo (`ReactiveProp` + `BreakableProp` em `build_pantano.gd`):** todos os `pantano_juncos` da frente e `pantano_cogumelos` balançam ao passar/golpear, e as pilhas de `pantano_livros` da frente se desfazem em partículas ao golpear.
- **Iluminação atmosférica + antecipação do Trono:** fachos de luz (`light_shaft`) e `PointLight2D` na Fonte limpa e no Cálamo (`M3`), na Âncora dentro da estufa (`M4`), no canto do Ivo e na porta do Trono (`M5`, com esporos vazando para o salão), sobre o Trono do Rei (`M8`) e sobre o Veio de Âmbar (`M10`).
- **Água rasa com respingos (`PantanoWater`):** correr ou pousar na água rasa solta gotículas leves.
- **Corrida do chefe validada (`tests/boss_run_check.gd`):** adicionada a corrida do Rei dos Esporos (`M4 Âncora → M5 monta-cargas → M8 Trono`, **18,1 s**, meta ≤ 31 s, 0 falhas) e checagem de nenhuma Âncora vizinha à `M8`.
- **3 efeitos sonoros finais integrados (`AudioManager`, `PantanoWater`, `BreakableProp`):** sintetizados e integrados `ia_pantano_rei_morte.wav` (`pantano_rei_death`, morte do Rei dos Esporos), `ia_pantano_agua_passo.wav` (`pantano_agua_passo`, respingos leves na água rasa) e `ia_pantano_prop_quebra.wav` (`pantano_prop_quebra`, pilhas de livros úmidos quebrando com material `"books"` e partículas de pergaminho/musgo).
- **História do Pântano + Visão ("O Primeiro Edito"):** criada a proposta aprovada em `docs/01_game_design/proposta_visao_pantano.md` (frase final: *"Quem salta sobre o que pesa, sobe mais alto."*) e os prompts de imagem/vídeo/áudio (`VP1–VP5`, `VPV1–VPV5`, `VPA1–VPA5`) em `docs/05_ai_handoffs/prompts_pantano_faltando.md`; adicionadas a **Carteira da Elowen** em `M3` (`escuta_pantano_carteira_elowen.tres`) e a **fala pós-Rei do Ivo** (`ivo_pos_rei.tres` em `data/talks/ivo.tres`).
- **Testes:** `pantano_rooms_check`, `pantano_enemies_check`, `pantano_rei_check`, `pantano_libelula_check`, `pulo_duplo_check` e `ONLY_AREA=pantano boss_run_check` (0 falhas).

### Pântano: ritmo e diversão estilo Ermos Fúngicos (28/12)
- **Controle e cancelamento imediato estilo Hollow Knight (`Player`, `PlayerDash`, `PlayerJump`, `PlayerDoubleJump`, `PlayerClaw`, `PlayerCombat`):**
  - **Dash → Pulo / Pulo Duplo / Parede / Golpe leve (e Pogo):** apertar pulo, pulo duplo, agarrar parede lisa ou atacar no meio do dash cancela o dash na hora (`dash.cancel()`), devolve o controle horizontal imediato e executa a nova ação sem esperar a animação acabar.
  - **Pulo Duplo / Golpe leve → Dash:** apertar dash no meio do pulo duplo ou de um golpe leve cancela a ação anterior na hora e dispara o dash (`cancel_light_for_dash()`); golpe pesado mantém seu compromisso.
  - **Dash reto sem gravidade + buffer curto (`0,10 s`):** durante o dash, `velocity.y = 0` sem cair no meio da trajetória; apertar dash poucos quadros antes do cooldown terminar dispara assim que libera; pogo e Garra (`claw.clung`) restauram o dash (`dash.restore()`).
  - **Testes:** `pulo_duplo_check`, `mechanics_check` e `pogo_stamina_check` (0 falhas).
- **Artes integradas (caule dos cogumelos + antessala completa do chefe das Ruínas) + limpeza da M4:**
  - Integrado `pantano_chapeu_caule.png` (`512×67`) nos caules curvos de `PantanoCap` com `z_index = 0` (na frente do parallax/DecorBack — não some mais ao pular nem atrás de árvores do fundo) e início vertical (`p0 = (0, -16)`) encaixado sob o colarinho do chapéu sem costura.
  - Integrados `ruinas_portico_chefe.png` (`210×240`), `ruinas_piso_selado.png` (`256×39` em `SealedFloor`, com pulso de brilho ao pisar/bater) e `ruinas_armas_quebradas.png` (`200×104` em `BrokenWeapons`) na antessala do Guardião (`ruinas_07_ancora_colosso.tscn`).
  - Removida a lápide (`pantano_estufas`) do meio da arena de desafio das Estufas (`pantano_04_estufas.tscn`).
- **Cogumelos presos na parede/chão com caules texturizados (`PantanoCap` + `build_pantano.gd`):** trocados os traços geométricos por `Line2D` curvo com textura orgânica pintada (fallback `pantano_gaiola_raiz.png` tingido até a entrada do asset próprio `pantano_chapeu_caule.png`, cujo prompt já foi adicionado na Seção 5 de `prompts_pantano_faltando.md`) e ancoragem diagonal/lateral mais próxima para nenhum cogumelo flutuar ou esticar no vazio.
- **Pátio dos Chapéus (M10) refeito como desafio real de pogo estilo Hollow Knight:** removidas todas as plataformas de descanso (`---`) e as mariposas frustrantes; a sala cresceu para 48 colunas com **3 trechos encadeados** (Travessia do Lodo sob pilares suspensos + ilha de espinhos → Chaminé vertical em zigue-zague com Fungo no topo → Segundo andar de teto aberto e ritmo fluido alto-baixo com chapéus de caule longo, torre central de espinhos para saltar por cima ou quicar no topo e degrau final de espinhos até o Veio de Âmbar à esquerda), com barreira de espinhos separando os andares (evita pular etapas e serve de checkpoint limpo) e queda direta de volta à entrada após pegar o prêmio. Mapa do mundo (`world_map.tres`) regenerado.
- **Gaiola de Desafio das Estufas (`PantanoCage` + `BellChallenge` + M4):** música de batalha (`rei_esporos_1`) toca assim que a prova começa e volta para `pantano` ao vencer/sair/morrer; **5 ondas crescentes e apertadas estilo Hollow Knight** com aggro imediato (`target = player`) e surgimento concentrado no miolo da arena (`cols 42..54`, `first_delay = 0.35`, `wave_gap = 0.45`): Sapo + Libélula → Fungo + Folhas Soltas + Sapo → Aluno + Libélula → Aluno + Fungo + Sapo → 2 Alunos + Libélula; raiz esquerda em `cx(36)` com animação e poeira (`z_index = 1`), `force_hostile = true` nos Alunos da prova e reset automático em `GameManager.player_respawned`.
- **Transparência corrigida (baú aberto e selo da prova):** removido o fundo quadrado rosa/vermelho semitransparente de `pantano_reservatorio_eco_aberto.png` e `pantano_gaiola_selo.png`.
- **Prompt do pórtico da entrada do chefe:** adicionado o prompt completo (`PORTAL_CHEFE_RUINAS.png`) com Style Guide embutido em `docs/05_ai_handoffs/prompts_pantano_faltando.md`.
- **Rei dos Esporos mais desafiador (`PantanoRei` + `PantanoReiVisuals`):** ritmo mais firme (menos tempo parado, velocidade maior nas Fases 2 e 3), **onda de esporos expansiva** que viaja pelo chão da arena obrigando o salto no tempo certo, pressão de esporo teal no meio da expiração nas Fases 2/3, chuva ampliada (2 bolas na Fase 2, 3 na Fase 3), salto de aproximação à distância e, na Fase 3, **duplo esporo teal** e combo **Cetro → Pisão com onda** — tudo mantendo a tabela de dano da faixa F2.
- **Aluno Livre pós-Rei (`AL1` e `AL2` integrados):** após derrotar o Rei dos Esporos (`pantano_respiracao_parada`), os Alunos perdem os cogumelos nas costas, as olheiras e a adaga — trocando automaticamente para a folha `pantano_aluno_livre_sheet.png` (`PantanoSheets.DATA["aluno_livre"]`), andando em paz enquanto leem e parando para estudar/anotar sem atacar o jogador (`HurtBox` desligada).
- **Chapéus de cogumelo como brinquedo elástico (`PantanoCap` + `PlayerCombat`):** quicar no chapéu agora dá **super-quique (`-490`)**, devolve **100% da stamina do golpe**, reseta dash/pulo duplo e solta uma explosão de esporos luminosos com esmaga-e-estica. Um chapéu antecipado entrou sobre o lodo do meio do **Charco (M2)** para o jogador descobrir a diversão do quique logo no começo da área.
- **Fim do acúmulo superficial de inimigos (M2, M6, M7, M10):** removidos os amontoados que misturavam 3–4 inimigos no mesmo trecho (`f.s` no Charco, Fungo duplicado lado a lado e Sapo colado na cova no Brejo, Sapo ao lado do Cálamo e Libélula sobreposta às pedras na Lagoa, Libélula inferior no Pátio). O canto do Cálamo na Lagoa agora é um oásis pacífico.
- **Reação pós-chefe (estilo Vila dos Louva-a-Deus):** depois de derrotar o Rei dos Esporos (`pantano_respiracao_parada`), os **Alunos Enlouquecidos** deixam de atacar à vista e continuam lendo em paz — só duelam se forem golpeados primeiro.
- **Promessa visível no Pátio dos Chapéus (M10):** brilho dourado de partículas (`BrilhoDoVeio`) descendo do alto para mostrar a promessa do Veio de Âmbar já da entrada.
- **Testes:** `pantano_rooms_check`, `pantano_enemies_check`, `pantano_rei_check` e `pogo_stamina_check`.

### Pântano: a porta do Pátio, o cofre e a prova larga (27/12)
- A porta da esquerda do Pátio dos Chapéus volta para a Lagoa. Antes ela abria o Brejo, e a sala dos dois chapéus parecia a continuação.
- O reservatório de Eco é um cofre: cada golpe solta uma parte, e o último abre o resto. A arte é própria.
- A gaiola das Estufas tem selo e raízes próprios. E começa a prova. As raízes fecham do poço até antes da Âncora, e as ondas misturam Sapo, Fungo, Folhas, Libélula e Aluno.
- Testes: `pantano_rooms_check` e `world_map_check`.

### Pântano: pogo, prova fechada e a aula do Rei (27/12)
- O pogo volta a quicar no Aluno uma vez. O segundo seguido não quica, e ele responde com a estocada. A vida dele subiu de 160 para 220. O dano continua o da F2.
- A gaiola das Estufas fecha a sala, traz quatro ondas e, vencida, deixa a raiz seca no chão. O Ivo comenta se o jogador venceu.
- A Lagoa abre o Pátio dos Chapéus: chapéus para quicar, espinho, lodo, Libélula e Fungo. No alto fica o único Veio de Âmbar da área. A cripta não guarda mais o Veio.
- O Rei, em 2/3 e em 1/3 da vida, chama o ritual. Cortar o ritual impede a cura. Sentado, a raiz do trono abre o dano. A luta ganhou o segundo tempo do cetro, a galeria que cai e a névoa mais alta na fase 3.
- A porta da cripta usa raiz do Pântano. As correntes do monta-cargas sobem até o teto. O ícone do Pulo Duplo perdeu o fundo preto.
- O reservatório de Eco soa baixo antes de ser pego. O Fungo fecha o chapéu quando o jogador chega no mesmo andar. A chaminé ganhou o risco da Garra. O fundo do Canal ganhou a lápide do canaleiro.
- Testes: `pantano_rooms_check`, `pantano_enemies_check`, `pantano_rei_check` e `world_map_check`. O mapa do mundo passou a ter 45 salas.

### Pântano: a chaminé se alcança e a escola cobra a subida (27/12)
- Nas Estufas, duas floreiras sobem até a boca da chaminé. O nicho e a saída do Vale continuam pedindo a Garra.
- O Fungo no alto vê quem está embaixo e cospe. Golpe de quem está no chão de baixo não alcança; no mesmo andar, o pogo vale.
- O beiral do Charco e o quarto do alto da Torre pagam um reservatório de Eco (320 cada), no lugar do Veio de Âmbar. O Veio da cripta ficou.
- O Aluno não deixa o pogo quicar. A lição continua sendo o parry.
- Nas Estufas há uma gaiola opcional: três ondas e 400 de Eco. Longe da Âncora e fora do caminho do Rei.
- Entraram as 8 sugestões: fonte baixa depois da Elowen, caderno cita a galeria, a Primeira já está de frente, a grade pinga só com o brejo respirando, o mapa esconde a galeria até vê-la de baixo, o fôlego do Rei chega mais perto na Torre e no Brejo, a Escuta da biblioteca muda depois da Primeira, e a página do dormitório tem verso depois do Rei.
- Testes: `pantano_rooms_check`, `pantano_enemies_check` e `world_map_check` (0 falhas). O mapa do mundo foi gerado de novo porque a chaminé mudou.

### Pântano: a galeria espera o Pulo Duplo (27/12)
- A Primeira da Turma só se alcança com o Pulo Duplo. A tábua do meio da biblioteca saiu; os dois anéis ficaram na beira da galeria. De baixo, ela vai até a beira e olha quando o jogador passa.
- Se o caderno chega antes da primeira fala, o Ivo reconhece a letra na hora.
- O monta-cargas soa na Torre inteira ao destravar. A Escuta da fonte muda depois da água entregue à Elowen.
- O Canal ganhou um Fungo na passarela do alto. A cova da M6 avisa quando a névoa some. As Folhas do dormitório deixam uma página de aula.
- O mapa do Cálamo mostra uma nota no túnel do Canal só com o Pulo Duplo. A nota da Margem agora diz para contar até seis.
- Testes: `pantano_rooms_check`, `pantano_enemies_check` e `world_map_check` (0 falhas). O mapa do mundo foi gerado de novo porque a galeria mudou.

### Pântano: o fôlego aperta e a escola fala baixo (27/12)
- O calmo da respiração caiu de 9 s para 6 s. O maior trecho de névoa ainda se cruza, sem folga.
- O Ivo procura um caderno e desconfia que a letra era dele. A fala antiga da vela saiu: o caderno não está mais no quarto de cima.
- A biblioteca da Academia ganhou uma Escuta na lousa. No Charco, um Fungo ficou ao lado do Sapo do meio.
- Os anéis do Pulo Duplo brilham mais. A respiração soa mais longe na Margem e na Academia.
- Com o Rei morto, os esporos rareiam e o leito do brejo baixa.
- Teste: `pantano_rooms_check` (0 falhas).

### Pântano: playtest, mapa pintado e mais risco (27/12)
- O Fungo com o chapéu fechado não leva golpe de frente. Por cima, o pogo continua valendo. O pesado de frente só abre o chapéu.
- O beiral do Pulo Duplo no Charco e o quarto do alto da Torre têm um Fungo cuspindo. O quarto paga um Veio de Âmbar. O caderno do Ivo foi para o túnel do Canal, junto da Lasca.
- A cama e a estante saíram do terraço da Academia. O dormitório da Torre ficou com três camas.
- A fonte mostra a água da pintura. O retângulo do `StillWater` ficou desligado; "Encher" continua no mesmo lugar.
- A aba Mapa usa a pintura do Pântano, como as outras áreas.
- Mais Fungos, Sapos e um Aluno nos trechos longos. A Academia segue sem luta no caminho. O dano não mudou.
- Testes: `pantano_enemies_check`, `pantano_rooms_check`, `world_map_check` (0 falhas). Alcance conferido com `conferir_alcance.py`.

### Pântano: animações mais contínuas e a faísca do Aluno (27/12)
- Fungo, Sapo, Aluno, Folhas, Primeira, Rei e Libélula misturam um quadro no seguinte. Quando a ação muda, a pose antiga some em 0,12 s enquanto a nova entra.
- Aluno, Primeira e o Rei na fase 2 entram e saem do passo com inércia. O avanço da Primeira continua seco: é o golpe.
- O aviso do Rei deixa o círculo chapado e vira o mesmo brilho dos outros. O agachar do Sapo também: fica o brilho no chão, sem a linha.
- O tremor das Folhas ficou mais lento, e elas aceleram no ar, no mergulho e na volta ao chão. O desequilíbrio do Sapo balança mais devagar. As duas batidas do Aluno percorrem a tira inteira.
- O Aluno, de longe, abre o livro (brilho teal, 0,5 s) e solta uma faísca de 61, com um rastro curto. Dá para aparar ou sair da linha. Perto, a lição da estocada continua igual. O aviso e o disparo ainda usam som provisório (prompts PA-U5 e PA-U6).
- Teste: `pantano_enemies_check`.

### Pântano: a Libélula voa de verdade (27/12)
- Sem ver o jogador, ela faz um oito em volta de onde nasceu, uns 128 px para cada lado, e nunca fica parada no ar. Vê o jogador de mais longe (até 320 px) e passa a circular acima dele.
- A velocidade entra com inércia: o corpo inclina na direção do voo, o mergulho ganha velocidade aos poucos e, na morte, ela cai.
- As asas batem no voo, no aviso, no mergulho e na morte. O dano do mergulho continua 77.
- O aviso do mergulho deixa o anel laranja. O corpo esquenta, os olhos acendem e um brilho cresce na cabeça, no mesmo laranja dos golpes que não se aparam. O som do aviso continua.
- Teste: `pantano_libelula_check` (0 falhas).

### Pântano: raiz, onda e língua deixam o desenho de código (27/12)
- A raiz do Rei avisa com uma rachadura teal no chão, o lampejo clareia a rachadura e o golpe sobe a raiz pintada. A onda do pisão é uma crista de esporos laranja para os dois lados. A língua do Sapo é a língua pintada, esticada até onde chegou.
- As hitboxes não mudaram. Sem o PNG, o retângulo e a linha antigos continuam. Originais em `assets/source/pantano/`; recorte em `tools/art/process_pantano_golpes.py`.
- Testes: `pantano_rei_check` e `pantano_enemies_check` (0 falhas).

### Pântano: sons próprios e música do Rei (26/12)
- Fungo, Sapo, Aluno, Folhas, Libélula, A Primeira da Turma e o Rei deixam os sons emprestados. Cada golpe continua com o aviso, e cada um morre com o som dele. Originais em `assets/source/audio_ia/efeitos/pantano/` (duas tomadas de cada; o jogo usa uma).
- O Rei ganha chuva, esporo teal, raiz, cetro, voz e a neve de esporos na morte. A morte ainda não usa o som guardado `S3_ability_get_v2_reserva.wav`: isso espera o ok do dev.
- Música do Rei (Gemini, `M7_rei_esporos`): fase 1 sentado, fase 2 quando ele levanta. Cortes em `tools/audio/build_music.py`. A faixa inteira entra nos Extras com a capa do Pântano, provisória.
- O ElevenLabs não desce de 0,5 s: os avisos pedidos mais curtos foram gerados em 0,5 s e cortados no jogo.

### Pântano: decoração apoiada no chão (26/12)
- Varredura nas 9 salas: livros, tocos, juncos, cogumelos, camas e carteiras que estavam no lodo, no vão do monta-cargas, dentro do degrau ou na bacia da fonte voltaram para o chão livre.
- Teste: `tests/pantano_rooms_check.gd` confere o pé de cada peça (mesma regra das Ruínas).

### Pântano: arte da Libélula, do cuspe e da poça (26/12)
- A Libélula do Brejo deixa a silhueta de código: folha com voo, aviso (borda laranja), mergulho e morte. O cuspe do Fungo e a poça de esporos também ganham desenho; sem o arquivo, o código antigo continua.
- Ela entra nos Vestígios, com retrato. O monta-cargas da Torre já saía no salão; o teste da sala continua conferindo isso.
- Os sons próprios entraram depois, no lote de 26/12.

### Pântano: o monta-cargas da Torre deixa sair no salão (26/12)
- Embaixo, a parede esquerda do poço fechava a saída: quem descia ficava preso na plataforma, e ela só volta depois que o player sai. A parede abre nas duas linhas acima do chão do salão, na altura do corpo.
- Teste: `tests/pantano_rooms_check.gd` desce o monta-cargas e confere que dá para andar até o salão.

### Pântano: Ivo, Libélula, Rei em três fases e mapa do mundo (26/12)
- **Ivo** está no 2º andar da Torre (M5). O caderno dele é um objeto: devolver abre a conversa de depois. A Elowen, no Santuário, passa a pedir o frasco agora que o Pântano existe; a fonte da Academia já enche a água parada.
- **Libélula do Brejo:** inimigo comum que voa (mergulho 77, aviso de 0,5 s). Uma no Charco, uma no Brejo e uma na Lagoa. Sem a folha ainda, o desenho é a silhueta em código. Prompts LB1–LB5 e sons PA-B1–B3.
- **Rei:** fase 1 no trono até 2/3 da vida; daí anda pela arena inteira; abaixo de 1/3 fica mais rápido, com três raízes no mesmo lampejo. O portão da arena fica visível, fechado ou aberto. Sons próprios com reserva nos efeitos que já existem. Vestígios do Rei entram no inventário.
- **Salas:** peças a mais nas salas vazias, letreiro das Estufas, juncos na fronteira da S3. O mapa do mundo inclui as 9 salas (44 no total). A chaminé da M4 e o poço M6→M7 não empurram as salas vizinhas; a câmera da cova e a do Canal continuam inteiras no jogo.
- **Testes:** `pantano_rei_check`, `pantano_libelula_check`, `pantano_rooms_check`, `world_map_check`, `npc_talks_check`, `item_catalog_check`, `fallen_memories_check` (0 falhas).

### Pântano: a luta do Rei deixa de ficar muda (26/12)
- A luta chamava `boss_guardiao`, que não existe: a música da área saía e nenhuma entrava. Até a faixa própria chegar, a fase 1 usa `guardiao_1` e a fase 2 usa `guardiao_2`. Na morte, a música da área volta.
- `AudioManager` não tem `stop_music`: a morte agora chama `resume_area_music`.

### Pântano: câmera da cova, Sapo fora do toco, peças no chão e véu das paredes falsas (26/12)
- **M6:** a câmera desce até a cova (`limit_bottom` 571); o Sapo do toco de espera foi para o chão (col. 30); a parede falsa do Fragmento ganhou `secret_rect`.
- **M7 e M9:** cogumelos e juncos que estavam 34 px dentro da pedra voltaram ao topo do chão.
- **M9:** a parede falsa da Âncora escondida ganhou `secret_rect` (véu e silêncio).
- **Teste:** `tests/pantano_rooms_check.gd` (0 falhas).

### Vale dos Colossos: sons do Sedento (`Z1–Z8`) e música do Colosso Veloz (`M8`) (26/12)
- **Sons definitivos do Sedento (`assets/audio/sfx/ia_sedento_*.wav`):** normalizados os 8 efeitos `Z1–Z8` (mono 44,1 kHz; `Z5` aparado em 0,65 s para o aviso de farejar e `Z6` normalizado para igualar o volume) e ligados em `AudioManager.SOUNDS` (`sedento_warn`, `sedento_mordida`, `sedento_bote_warn`, `sedento_bote`, `sedento_farejar_warn`, `sedento_lamber`, `sedento_cura`, `sedento_morte`).
- **Música do Eco do Colosso Veloz (`M8`, 128 BPM):** cortada em duas fases com laço em compasso inteiro por `tools/audio/build_music.py` (`veloz_fase1.ogg` 71,25 s, laço em 18,75 s; `veloz_fase2.ogg` 75,02 s a partir da entrada intensa em 78,75 s) + versão completa em `assets/audio/music/extras/veloz.ogg`, ligada em `AudioManager.MUSIC` (`veloz_1` / `veloz_2`) e na cena `scenes/enemy/vale_veloz.tscn` (`bar_seconds = 1,875`).
- **Testes:** `tests/audio_check.gd` e `tests/vale_sedento_check.gd`.

### Vale dos Colossos: artes definitivas de Gorm (`ZG1–ZG2`), Olho do Titã (`ZT1`) e Capa M6 (`ZT2`) (26/12)
- **Gorm (`assets/sprites/npc/vale_gorm_sheet.png`, `ValeGorm`):** processadas `ZG1` e `ZG2` (`processar_arte.py npcs`) numa folha 4×2 em 3× (1344×648), ligada em `ValeGorm` com loop de respiração e animação de demonstração do Impacto (martelada com brilho teal + som de pedra) ao ensinar a técnica.
- **Olho do Titã (`assets/sprites/world/vale/tita_olho_sheet.png`, `ValeTita`):** processada `ZT1` em 4 quadros (1920×304, borda inferior do quadro 4 limpa), ligada em `ValeTita` com abertura animada (fechado → fresta → meio aberto → aberto com brilho teal pulsante) após `veloz_mao_dada`.
- **Capa definitiva da música M6 (`ZT2`):** substituída a capa provisória em `assets/ui/extras/capas/beneath_withered_crowns.png` (512×512). **Todas as artes visuais do Vale dos Colossos estão 100% integradas.**
- **Testes:** `tests/vale_gorm_impacto_check.gd`, `tests/vale_tita_check.gd` e `tests/vale_rosto_check.gd`.

### Vale dos Colossos: arte definitiva do Sedento (`ZS1–ZS8`) (26/12)
- **Folha 6×6, poça e retrato (`tools/levels/vale/processar_arte.py sedento`):** processadas todas as 8 artes enviadas pelo dev (`ZS1–ZS8`) para `assets/sprites/enemy/vale_sedento_sheet.png` (2880×2304, 6×6 em 3×), `assets/sprites/world/vale/sedento_poca_ambar.png` (192×64) e `assets/sprites/enemy/sedento_retrato.png` (512×512).
- **Visual definitivo ligado (`vale_sedento.tscn`, `ValeSedentoVisuals`, `ValeSedento`):** trocada a folha provisória do Carniceiro pela folha própria com todas as animações (andar, mordida dupla com pausa e brilho teal nos dentes, bote/farejar, lamber âmbar, dano/atordoado e morte apagando o âmbar) e a poça de âmbar provisória pelo sprite pintado.
- **Testes:** `tests/vale_sedento_check.gd` e `tests/vale_ombro_mirante_check.gd`.

### Vale dos Colossos: Cálamo (C3), rastro de folhas (C2) e Mapa do Vale (26/12)
- **Cálamo na C3 e rastro de folhas (`build_vale.gd`):** folhas do Cálamo (`CalamoPaper`) espalhadas na C2 (`col. 30 e 12`) e entrada da C3 (`col. 86`), levando até o **Cálamo** sentado na costela alta da C3 (`col. 67, linha 6`).
- **Loja, item e bilhetes:** criados `data/items/mapa_vale.tres`, `data/shops/calamo_vale.tres` (160 Eco no Vale; fallback de 230 Eco na banca do Santuário e demais lojas após `calamo_vale_saiu`), `bilhete_vale.tres` e `bilhete_banca_vale.tres`.
- **Mapa do mundo com o Vale (`CartographerMaps`, `CalamoRoute`, `MapPanel`, `build_world_map.gd`):** todas as 7 salas do Vale agora entram em `data/world_map.tres` (35 salas no total, sem sobreposições; poço longo `C6 ↔ C1` tratado em `LONG_SHAFTS`), com cor e nome próprios na aba Mapa, 6 anotações do Cálamo e a pista do Veloz (`C4`) oculta até ser visitada.
- **Testes:** `tests/vale_calamo_check.gd` e `tests/world_map_check.gd`.

### Vale dos Colossos: arte da Investida com Machado e Lâminas (`VW1–VW2`) (26/12)
- **Tiras integradas (`tools/levels/vale/processar_investida.py`):** as artes da Investida do **Machado de Ásper** (`ecovagante_machado_investida_tira.jpg`) e das **Lâminas Gêmeas** (`ecovagante_laminas_investida_tira.jpg`) foram recortadas e inseridas na linha 22 de `ecovagante_machado_sheet.png` e `ecovagante_laminas_sheet.png` (`sheet_rows = 23` nos `.tres` das duas armas). Agora todas as três armas têm a animação própria de carga, corrida e freada na Investida.
- **Testes:** `tests/weapon_check.gd` e `tests/laminas_check.gd`.

### Vale dos Colossos: O Titã Remanescente (C5) (26/12)
- **Titã Remanescente (`scripts/world/vale_tita.gd`, nó `TitaRemanescente` na C5):** o olho colossal na altura da col. 31 começa fechado (`[E] Olhar`, pedra morna em silêncio) e desperta com íris teal pulsante depois que o jogador segura a mão do Eco do Colosso Veloz (`veloz_mao_dada`).
- **Recompensa:** na primeira conversa desperto (`[E] Falar`), concede **+2 de Força (`STR`) permanente** em `PlayerStats`, exibe banner, toca som de conquista e grava `tita_bencao_str` no save. Visual provisório em `_draw()` até chegar `ZT1` (`tita_olho_tira.png`, em `prompts_assets_faltantes_vale.md`).
- **Reação do Gorm (`scripts/world/vale_gorm.gd`):** quando o Titã desperta (e o jogador já aprendeu o Impacto), o Gorm larga o cinzel e comenta o olho aberto acima dele.
- **Teste:** `tests/vale_tita_check.gd`.

### Vale dos Colossos: Gorm, o Quebra-Pedra, e Técnica Impacto (25/12)
- **Gorm (`scripts/world/vale_gorm.gd`, C5 Rosto de Pedra):** na boca do Colosso, ensina a **Técnica Impacto** sem custo de Eco (marca `gorm_ensinou_impacto`), com falas para antes, durante e depois do teste na garganta. Visual provisório em código (prompts `ZG1–ZG2` em `prompts_assets_faltantes_vale.md`).
- **Técnica Impacto (`PlayerCombat`):** no chão, segurar o golpe pesado (`L` / `RT`) além do preparo carrega o golpe (partículas douradas + som) e soltar desfere o **Impacto** (1,35× dano do pesado, 2× postura e quebra paredes rachadas em 1 golpe). Um toque curto em `L` continua disparando o golpe pesado normal sem atraso.
- **Pisos rachados quebráveis (`SealedFloor`):** pisos com `required_ability = "impacto"` agora quebram com o Impacto, apagam o chão, soltam entulho e ficam abertos no save — liberando os **3 pisos da garganta da C5** (teste do Eco de Colosso + porta de atalho) e o **bolso da Lasca de Eco na C6**.
- **Teste:** `tests/vale_gorm_impacto_check.gd`.

### Vale dos Colossos: elite O Sedento (C6), Sede da Lâmina e guia de prompts faltantes (25/12)
- **O Sedento (`scenes/enemy/vale_sedento.tscn`, C6 Ombro):** elite opcional da cova da clavícula (faixa F3: 780 de vida, postura 130, 350 de Eco). Mordida dupla com pausa (106 / 133, aparável), bote laranja (133), **farejar o âmbar** (usar Lasca perto dele dispara bote imediato de 106), roubo de vida de 8% em cada acerto, e poças de âmbar abaixo de 50% que ele lambe para curar 5% (bater interrompe).
- **Prêmio:** vencido, não volta (`vale_sedento_vencido`) e libera a relíquia **Sede da Lâmina** (`VilaBossDrop`).
- **Visual e sons provisórios:** usa a folha do Carniceiro em escala maior com brilho âmbar e ids próprios `sedento_*` no `AudioManager`.
- **Guia central de prompts faltantes do Vale:** criado `docs/05_ai_handoffs/prompts_assets_faltantes_vale.md` reunindo todos os prompts de arte (O Sedento `ZS1–ZS8`, Gorm `ZG1–ZG2`, Titã `ZT1`, capa `ZT2`, referência a `VW1–VW2`), SFX (`Z1–Z8` + índice dos blocos de `prompts_audio.md`) e música (`M8` do Veloz).
- **Teste:** `tests/vale_sedento_check.gd`.

### Vale dos Colossos: salas C6 (Ombro), C7 (Mirante), laje-atalho e ligação com a Ponte Partida (25/12)
- **C6 Ombro (`vale_06_ombro.tscn`):** ligada à testa da C5. Traz um Seguidor, três Gralhas, o segundo vão de 10 com a Passada e pedras rolando, o bolso da **Lasca de Eco** sob piso rachado (Impacto) e a cova da clavícula preparada para o Sedento e a Sede da Lâmina.
- **Laje-atalho (`ValeDropSlab`):** em cima da laje na C6, `[E]` a empurra para baixo (marca `vale_laje_ombro` salva), abrindo o poço até a **C1 (Pé do Colosso)** e formando lá a escada de pedra até a boca do ombro.
- **C7 Mirante (`vale_07_mirante.tscn`):** sala de respiro sem inimigos, com o **Fragmento de Memória** no beiral de baixo (vão de 10 com Passada).
- **Grande laço fechado:** a saída direita da C7 agora liga direto à ponta esquerda da **Ponte Partida** (`vila_05_ponte.tscn`, ida e volta), conectando o Vale dos Colossos à Vila Cerrada.
- **Teste:** `tests/vale_ombro_mirante_check.gd`.

### Vale dos Colossos: sala C5, Rosto de Pedra, e Âncora escondida (25/12)
- **Ligação C2 ↔ C5:** a chaminé de pedra lisa da C2 agora sobe com a Garra para a C5 (`vale_05_rosto.tscn`, com Sopro do Eco), e cair pelo buraco da base devolve à C2.
- **Subida vertical:** barba e andaime apoiado até a boca (lugar do Gorm), nariz e maçã do rosto com parede lisa (Garra), olho (lugar do Titã) e testa (saída fechada até a C6).
- **Garganta:** três pisos rachados (`SealedFloor`, aguardando a Técnica Impacto), Eco de Colosso no fundo e porta de um lado só devolvendo ao pé do andaime.
- **Âncora escondida:** na dobra da orelha (parede lisa para sair), uma parede falsa com véu esconde a câmara do ouvido com a Âncora de Eco.
- **Teste:** `tests/vale_rosto_check.gd`.

### Vale dos Colossos: cristais quebráveis pela Investida (25/12)
- **Cristais grossos (`CavernasTileArt` com `kind = "cristal"`):** agora quebram ao atravessar com a **Investida do Colosso** (estilhaços, som `crystal_break`, hitstop, tremor e persistência no save). Golpes comuns continuam sem efeito.
- **Os 4 lugares da Investida testados e jogáveis (`tests/vale_cristais_check.gd`):**
  - **C2 Braço Estendido (Vale):** cristal sobre a porta da direita quebra vindo do alto da mão fechada.
  - **K4 Laboratório (Cavernas):** cristal atrás da Nara abre o nicho do Fragmento de Memória.
  - **Alcova do Colosso (Ruínas, sala 4):** 3 lajes fixas adicionadas na subida até a linha −12 (col. 48–51) para alcançar o cristal com a Investida de 18 tiles e pegar o Fragmento de Memória.
  - **Ponte Partida (Vila, V5):** validada a travessia do vão de 14 tiles com a Investida até o outro lado.

### Pântano (integrado na master, 26/12)
- **Sala M8 (Trono dos Esporos), Rei dos Esporos, tiras do Ivo (IV2–IV3) e limpeza dos prompts de áudio (26/12):**
  - **Rei dos Esporos (`PantanoRei` + `PantanoReiVisuals` + `PantanoEsporo`):** folha completa de 21 animações (`assets/sprites/enemy/pantano_rei_sheet.png`, `PantanoSheets`), vida 1300 / postura 150 / Eco 700 (faixa F2). Fase 1 sentado no trono (Chuva de 3 esporos com poças, Esporo teal aparável que devolve 1/3 da postura, Respirar com névoa no chão da arena, Raiz segurada com lampejo branco de 0,2 s, Sacudida anti-colagem). Fase 2 a 50% (arranca raízes invulnerável por 2 s, racha o trono, anda atrás do jogador, Cetro segurado aparável, Pisão com onda de esporos, Salto até as galerias). Ao morrer: grava `rei_dos_esporos_vencido`, para a respiração do Pântano para sempre (`pantano_respiracao_parada`), abre o portão da arena e revela o **Pulo Duplo** (`AbilityPickup`) + **Fragmento da Chama I** (`data/items/fragmento_chama_1.tres`).
  - **Sala M8 (`pantano_08_trono.tscn` + `pantano_auditorio_backdrop.tscn`):** todas as 9 salas do Pântano (M1–M9) agora existem e a porta esquerda da M5 leva à M8. Teste novo: `tests/pantano_rei_check.gd`.
  - **Ivo (`IV2` e `IV3`):** tiras lendo e falando recortadas na folha 4×3 `assets/sprites/npc/ivo.png` + `scripts/npc/ivo_sheet.gd` (pronta para `TalkingNpc`).
  - **Prompts de áudio limpos:** `PA1–PA7` e `VN10` removidos da lista de faltantes em `docs/05_ai_handoffs/prompts_audio.md` (seção PA) e `docs/05_ai_handoffs/prompts_pantano_faltando.md` (visuais do Pântano = 0 faltando).
- **Pulo Duplo e voz do Ivo integrados (26/12):** nova habilidade `pulo_duplo` (`PlayerDoubleJump` em `scripts/player/player_double_jump.gd`, item `data/items/pulo_duplo.tres` com medalhão `habilidade_pulo_duplo.png` no `ItemCatalog`, traduções em `en.po` e teste `tests/pulo_duplo_check.gd`). Mesma força (`jump_velocity`), altura variável (`PlayerJump.began_rising()`) e custo de stamina (`jump_stamina_cost`) do 1º pulo; volta ao pousar, ao fazer pogo (`combat.pogo_bounced`) ou ao agarrar parede (`claw.clung`), e não volta com dash no ar. Voz do NPC Ivo (`VN10_ivo.mp3`) cortada em 6 murmúrios normalizados (`assets/audio/voz/ivo_1.wav`..`ivo_6.wav`) e ligada no `NpcVoice` e em `tools/audio/build_npc_voices.py`. Prompts das tiras `IV2` (lendo) e `IV3` (falando) do Ivo com Style Guide embutido e links de download adicionados em `docs/05_ai_handoffs/prompts_pantano_faltando.md`.
- **Sons da área do Pântano integrados (PA1–PA7, 26/12):** respiração (`ia_pantano_inspira`, `ia_pantano_expira`), lodo (`ia_pantano_mud`), chapéu de cogumelo (`ia_pantano_cap`), anéis do Pulo Duplo (`ia_pantano_aneis`), monta-cargas (`ia_pantano_lift`) e o leito ambiente do brejo em laço (`assets/audio/ambience/pantano_leito.wav`) ligados no `AudioManager`. Quadro de voz do NPC Ivo (`VN10_ivo`, Voice Design + Text to Speech) adicionado em `docs/05_ai_handoffs/prompts_pantano_faltando.md`.
- **Salas M7 (Lagoa dos Sapos) e M9 (Canal Velho) (25/12):** o círculo do Pântano está fechado (`M4 → M6 → M7 → cripta da M5 → monta-cargas → M4`). Na **M7** (`pantano_07_lagoa.tscn`): lagoa de lodo com 4 pedras e 2 Sapos, **Cálamo** na margem oeste (com trilha de folhas desde a M6, loja `calamo_pantano.tres`, bilhete `bilhete_pantano.tres` e `mapa_pantano` no `CalamoRoute`/`CartographerMaps`), descida para o Canal e porta esquerda ligando à cripta da M5. Na **M9** (`pantano_09_canal.tscn`, com fundo interno `pantano_canal_backdrop.tscn`): passarelas em zigue-zague com Folhas Soltas, Sopro do Eco de volta à M7, túnel da grade da Cidade Afundada (`pantano_grade.png`, fechada) guardando a única **Lasca de Eco** da área (só com Pulo Duplo), Escuta da comporta (`escuta_pantano_comporta`) e a **Âncora escondida** atrás da parede falsa com a casa do canaleiro. Índice consolidado de assets faltantes em `docs/05_ai_handoffs/prompts_pantano_faltando.md`.
- **Salas M5 (Torre dos Alunos) e M6 (Brejo Profundo) (25/12):** as duas saídas da M4 agora estão abertas. Na **M5** (`pantano_05_torre.tscn`, com fundo interno `pantano_torre_backdrop.tscn`): estreia do **Aluno Enlouquecido** (entrada e cripta) e das **Folhas Soltas** (dormitório, agrupadas num único nó de 3 folhas), monta-cargas preso em cima com trava no salão de baixo, Escuta do dormitório, lápide da cripta (`pantano_cripta`), Veio de Âmbar, porta de um lado só da cripta (`open_side = +1`) e o armário das Três Batidas (visual pronto; 5º Vagante entra no merge com a Vila). Na **M6** (`pantano_06_brejo.tscn`): **chapéus de cogumelo** (`PantanoCap`, arte `pantano_chapeu.png`) que aceitam pogo com qualquer arma sobre o lodo largo, Sopro do Eco (`EchoDraft` + `shaft_up`) para subir de volta à M4, parede falsa com Fragmento de Memória e a **cova sob névoa permanente** (`NevoaDaCova` + Último Eco 1 `pantano_cova`, que só aparece depois de vencer o Rei).
- **Textos de M1–M4 e Vestígios do Pântano (25/12):** lápides de lore na M1 (`pantano_margem`, col. 62) e na M3 (`pantano_academia`, col. 4), Último Eco 2 na chaminé da M4 (`pantano_chamine`, só com a Garra) e as 5 entradas de Vestígios (`FallenMemories`) com retratos próprios (`build_fallen_portraits.py`) para Fungo Cuspidor, Sapo Saltador, Aluno Enlouquecido, Folhas Soltas e A Primeira da Turma — todos traduzidos em `en.po` e ligados no `build_pantano.gd` e nas cenas M1, M3 e M4.
- **A Primeira da Turma (24/12):** a elite do Pântano, na galeria do alto da biblioteca (M3). Anda de um lado para o outro e escolhe o golpe pela distância: a régua (aviso teal, dá para aparar; o parry tira 1/4 da postura), a página arrancada e arremessada (laranja, de longe) e o avanço com o livro (laranja). A regra dela: o mesmo tipo de golpe três vezes seguidas (leve, pesado, para cima, para baixo, magia) é aparado e devolvido (74), e marcas de giz em cima da cabeça contam os iguais. Abaixo da metade da vida larga o livro: perde a regra, avisa 0,1 s mais devagar e tropeça depois do avanço. Vencida, não volta e deixa a Memória **Lição Decorada** (parry 40% maior, golpes 15% mais fracos), com o ícone do dev. Sons provisórios, emprestados.
- **Peças do cenário, frente e Estufa por dentro (24/12):** chegaram a fonte, a estufa de vidro, o trono, o portão da arena, o armário, a casa do canaleiro, os tocos e floreiras, oito decorações e os quatro fundos de dentro (`tools/levels/pantano/processar_pecas.py`). Nas salas: a fonte da Elowen na M3 (a água parada fica na frente dela), estantes, carteiras e lousas na biblioteca, juncos, livros afogados e cogumelos (sempre atrás e mais escuros, para não parecerem um Fungo) pelo caminho, um toco de árvore em todo lugar alto de 2 e, na M4, a estufa de vidro em volta da Âncora, floreiras de pedra e a parede de vidro quebrado (CI1) no fundo. A frente (C5) entrou: juncos, uma raiz e um cogumelo quase pretos presos à borda de baixo da tela, que somem quando passam por cima do player (`PantanoFront`). O trono, o portão, o armário, a casa e os fundos da Torre, do Auditório e do Canal esperam as salas M5–M9.
- **Fundo de fora com a arte do dev (24/12):** céu baixo verde-cinza, o livro de pedra com a torre da academia ao longe, o livro maior com cogumelos, os arcos afundados na água e os troncos com orelhas-de-pau, em parallax e com névoa entre as camadas (`tools/levels/pantano/processar_fundo.py`). As camadas do livro ganharam brejo vazio, para o livro não aparecer duas vezes na mesma tela, e os troncos foram empurrados para a névoa, para não parecerem chão.
- **Tiras do Rei dos Esporos guardadas (24/12):** todas menos o esporo teal (R5) e atordoado no trono (R20), mais a coroa solta.
- **Os quatro inimigos comuns do Pântano (24/12), com a arte do dev:** o **Fungo Cuspidor** cospe esporos em arco quando vê o player (mais rápido com a névoa no pé) e o cuspe estoura numa poça; de perto fecha o chapéu: de frente tira metade, de cima o normal, o golpe forte abre. O **Sapo Saltador** salta até perto do player (nunca pousa no lodo) e pousar em cima dói; de perto incha o papo e solta a língua, que agarra e puxa; errou, a língua fica presa e golpe nela tira o dobro de postura; pogo no ar o desequilibra. O **Aluno Enlouquecido** anda lendo e não sai do seu trecho; de perto dá a lição (batida, batida, estocada, sempre igual): parry na estocada atordoa na hora; três estocadas no vazio e ele vira a página. As **Folhas Soltas** dormem no chão, acordam juntas, pairam e mergulham uma de cada vez; aparada, a folha vira pó; quando a área expira, voltam ao lugar e dormem. Nenhum cuspe, língua ou pouso é aparável; todo golpe tem aviso de cor (laranja = desvie, teal = apare) e som. Fungos nas M1, M2 e M4; Sapos na M2. Sons emprestados com os ids próprios de cada um (provisórios até a seção PA).
- **Tiras da Primeira da Turma guardadas (24/12):** todas menos em guarda, aviso da régua e a régua descendo.
- **Cenário do Pântano refeito para ficar coeso (24/12):** o chão agora é pintado como nas Cavernas: a forma vem dos moldes e um shader pinta musgo, turfa, barranco com raízes e o miolo escuro alinhados ao mundo, sem a grade de 32 px. Capim e cogumelinhos crescem por cima de todo chão e raízes pendem de todo teto (`PantanoFringe`). O lodo, a boca da névoa e os dois anéis usam a arte do dev (T4/T5). Fundo provisório de pântano: céu e serras tingidos de verde, árvores mortas e juncos em silhueta na névoa (até a arte "Fundo de fora" chegar).
- **Tiras do Sapo (completo), das Folhas (falta acordar) e do Aluno (completo) guardadas (24/12).**
- **Chão natural nas salas M1 a M4 (24/12):** a pedra das Ruínas tingida de verde saiu; agora é turfa, raízes e musgo (skin `pantano`, tirada das imagens T1 e T2), com troncos caídos nas plataformas atravessáveis e a estante de madeira nos beirais (T3). Processador: `tools/levels/pantano/processar_arte.py`.
- **Tiras do Fungo (completo) e do Aluno guardadas (24/12):** fecha o chapéu, levou golpe, atordoado e morte do Fungo; andar, batidas, relendo, vira a página, levou golpe e morte do Aluno. Entram no jogo junto com cada inimigo. Faltam do Aluno: a estocada, o atordoado e refazer as batidas (saíram com caneta em vez da adaga).
- **Mapas novos com a revisão aprovada (23/12; nada construído ainda):** a Âncora sai da Academia e vai para as Estufas, na única estufa de vidro inteiro; a Academia vira um respiro, com A Primeira da Turma (elite) numa galeria no alto da biblioteca.
- **O Pântano respira:** bocas de névoa no Charco (a aula, sem inimigo), nas Estufas, no Brejo e na Lagoa, com tocos e floreiras de 2 para esperar no alto.
- **Lodo e chapéus:** o lodo não aceita pogo; no Brejo, dois chapéus de cogumelo levam pelo lodo largo.
- **Segredos e caminhos:** porta de um lado só da Lagoa para a cripta da Torre (o círculo), Âncora escondida e Lasca de Eco no Canal, Último Eco no nicho da chaminé (Garra) e na cova sob a névoa (depois do Rei), armário das Três Batidas no dormitório, os dois anéis do Pulo Duplo no Charco.
- `conferir_alcance.py` agora simula o pogo nos chapéus; a física do player é a mesma de 21/12.
- **Prompts de arte e som:** `prompts_arte_pantano.md` (gerado por `tools/levels/pantano/gerar_prompts_arte.py`: materiais, fundo com o livro de pedra, peças, os seis inimigos com o Rei e a coroa solta, ícones e o Pulo Duplo nas três armas, cada um dizendo o que anexar) e a seção PA do `prompts_audio.md` (respiração, lodo, chapéus, inimigos, Rei e a música M7).
- **Salas M1 a M4 jogáveis, com arte provisória** (a pedra das Ruínas tingida de musgo; névoa, lodo, água e anéis desenhados em código): Margem (letreiro "Pântano da Podridão / Margem"), Charco Raso, Academia Afundada (a fonte com a água parada da Elowen e a Escuta do banco) e Estufas de Esporos (a Âncora). Geradas por `tools/levels/build_pantano.gd`.
- **A respiração funciona:** um relógio só para a área inteira (calmo 9 s, inspira 2 s, expira 4 s; não recomeça na porta). Ao inspirar, um som grave e os esporos do ar correm para o oeste; ao expirar, a névoa sobe 2 tiles das bocas. Dentro dela o 1º segundo é de graça e depois dói 46 a cada 1,2 s. Com a marca do Rei (`pantano_respiracao_parada`), para para sempre e os esporos caem como neve.
- **O lodo podre:** 77 de dano (um golpe comum da F2) e volta ao último chão seguro, como os espinhos; não aceita pogo.
- Ainda não entram: os inimigos (etapa 4, um por vez), as lápides, o lugar da Elowen e o Último Eco da chaminé (esperam o texto aprovado). As passagens para a Torre (M5) e o Brejo (M6) ficam fechadas com pedra até essas salas existirem. A do Vale (alto da chaminé lisa, só com a Garra) já leva ao `vale_01_pe`, entrada `do_pantano`; o lado de lá ainda está fechado no gerador do Vale. Sons de inspirar, expirar e do lodo são provisórios (PA1–PA3).
- Teste novo: `tests/pantano_rooms_check.gd`; o `anchor_safe_check` passa a olhar o Pântano.
- **Prompts de arte reorganizados (24/12):** um arquivo por grupo em `docs/05_ai_handoffs/prompts_arte_pantano/` (terreno, cada inimigo, o Rei, fundos, peças, ícones, efeitos, Pulo Duplo), só com o que falta; o `prompts_arte_pantano.md` virou o índice. **O chão do Pântano passa a ser natural** (dev): turfa, raízes, musgo e lodo, sem a alvenaria das outras áreas. A T1 e a T2 voltam para a fila, e a boca da névoa ganha uma peça própria no chão natural (T5).

### Vale dos Colossos: sala C4, o Eco do Colosso Veloz e a Investida (24/12)
- **A sala:** uma antessala com pegadas cada vez mais juntas e uma pista de 48 tiles, sem nada onde se esconder. A porta da esquerda da C3 leva a ela.
- **O chefe, fase 1:** um gigante que corre pelo fundo; só os pés e as mãos entram na pista. Três passos, a mão que varre, a palma (aparada, fica presa 3 s) e as pedras.
- **Fase 2, na metade da vida:** ele encolhe até o tamanho do Vagante. Arrancada, ida e volta, punho e freada. Atraído para o joelho ou para o portão, bate e fica tonto.
- **O fim:** sem golpe de misericórdia. Ele tropeça, ajoelha e estende a mão. Segurar a mão dá a habilidade, apaga as pegadas do Vale e abre o portão. Quem sai antes o encontra esperando.
- **Investida do Colosso** (habilidade nova): baixo + segurar dash e soltar. Corre 18 tiles em linha reta, cruza vãos e atravessa inimigos.
- **Fragmento da Chama VI** em cima do joelho, por um degrau que só cai depois da luta.
- **Arte do dev (VL1 a VL10):** o pé, a mão e a palma do gigante; ele pequeno em pé, sem fôlego, correndo, agachado, no punho, na freada e tonto; o fim (tropeça, ajoelha, estende a mão para o lado do jogador); o medalhão da Investida, o Fragmento VI e o Eco-Vagante carregando, correndo e freando (com a espada).
- A ventania da área para durante a luta: o pó passava na frente dele e escondia os avisos.
- **Provisório:** sons e música emprestados; com o machado e as Lâminas, a Investida usa a pose do dash.

### Vale dos Colossos: os quatro inimigos de verdade e a arte do peito (24/12)
- **Gralha de Cal:** fica pousada, mergulha uma por vez e levanta voo quando uma pegada é pisada, antes de o gigante passar.
- **Carniceiro de Pedra:** duas mordidas, uma pausa rosnando e a terceira. Aparar a terceira o atordoa na hora.
- **Seguidor:** agora com o corpo dele.
- **Eco de Colosso** (novo, C3, embaixo à esquerda): não ataca até apanhar; depois, braço laranja e um tremor que se pula.
- **C3:** o fundo de costelas com o coração, a costela-ponte, as costelas do Cerco e a decoração, com as artes do dev.
- O arquivo de prompts de arte do Vale mostra só o que falta (a VZ3). Prompts de som novos: VS, VE e VK.

### Vale dos Colossos: sala C3, Peito Aberto, e o Cerco das costelas (24/12)
- **A sala:** o esterno partido no meio, a queda para dentro do peito, a subida pelas vigas da esquerda e a costela pendurada que se solta e vira ponte para sempre. A porta da esquerda da C2 agora leva a ela.
- **O Cerco:** tocar no Veio de Âmbar faz o coração do Colosso disparar, a música sumir e as costelas fecharem a passagem. Três ondas, 500 de Eco e o Veio no fim. Morrer no meio recomeça.
- **Seguidor** (inimigo novo): raspa o pé, corre reto até bater na parede e fica tonto. Atropela até os outros inimigos.
- As vigas da subida mudaram do meio da sala para a parede (nada solto no ar).
- **Provisório:** sons emprestados.

### Vale dos Colossos: a arte de verdade da C1 e da C2 (24/12)
- As 19 pinturas do dev estão no jogo: o Colosso Veloz correndo, a pegada (adormecida, acesa e gasta), a pedra que rola e se parte, a mão fechada, os dedos do pé, a correia da sandália, a decoração, o terreno e as seis camadas do fundo.
- O chão do Vale agora é pele de pedra contínua: as rachaduras seguem de um bloco para o outro e somem no fundo.
- O capim é o pintado, e continua deitando quando a Passada vem.

### Vale dos Colossos: as duas primeiras salas e a Passada (23/12)
- **C1 Pé do Colosso** e **C2 Braço Estendido** jogáveis, com arte provisória. Ainda não se chega a elas pelo jogo (a entrada é o Pântano): abra `scenes/world/vale/vale_01_pe.tscn` e aperte F6.
- **A Passada:** pisar numa pegada chama o eco de um Colosso que corre pelo fundo. O vento que ele deixa empurra por 3 s: o dash para aquele lado vai muito mais longe. Na C2 há um vão que só passa assim.
- **Pedra que rola**, o perigo do Vale: 120 e volta ao chão seguro. Aceita pogo, quebra com o pesado e mata o inimigo que estiver na frente.
- O capim deita para o lado da corrida.
- Sala do Vale aberta sozinha no editor já vem com Dash, Garra e atributos dessa altura do jogo, e grava num arquivo à parte: não mexe nos saves de verdade.
- Regra nova para as próximas áreas: os **Cercos**, salas que se fecham e soltam ondas de inimigos (diretrizes, 8.3).

### Escuta: parar para ouvir (23/12)
- Em 11 lugares das quatro áreas, quem fica **parado por 2 segundos** ouve um pedaço de conversa que ficou ali. A música abaixa, entra um sussurro e as falas aparecem uma a uma. Andar, atacar ou apanhar corta; dá para ouvir de novo.
- Sons próprios (ES1 a ES3, gerados pelo dev): o ar que para, a conversa ao longe e, na janela, na muralha da Vila e na Mina, o cochicho com medo.
- Sem botão e sem tutorial: a pista é uma poeira lenta e teal no ar. Com inimigo vivo por perto, nada se ouve.
- Três conversas apontam segredos que já existem (Ruínas 2, Vila 1 e Cavernas 8).
- O estandarte da Passagem Oeste agora balança quando se passa, como os das outras salas (a sala estava atrasada em relação ao construtor).

### Sede da Lâmina fica para depois (23/12)
- A **Sede da Lâmina** saiu das Cavernas: devolver mana a cada golpe é forte demais para o começo do jogo. Ela entra no Vale dos Colossos, que só abre depois do Pântano e das Cavernas (dev). Quem já a tem no save continua com ela.
- No lugar dela, atrás da parede do Golem Espelhado, está o **Coração de Âmbar** (cada Lasca de Âmbar cura 40% mais, 2 espaços), que estava pronto e sem lugar no jogo.

### Sobrecarga de Memórias (23/12)
- Na Âncora dá para passar do limite de Memórias em **1 espaço**. Em troca, **todo dano recebido é ×1,5** (inimigos, magias e perigos) enquanto durar.
- O jogo não ensina: ao tentar equipar sem espaço, o 1º aperto avisa e o 2º força. O espaço extra aparece laranja e partido, e a moldura da barra de vida racha. Tirou a Memória, tudo volta.

### Capa da tela inicial (23/12)
- Duas pinturas do dev, tratadas e vivas (`TitleCover`): **a água** (a cidade se acende no reflexo) e **o cálice** (a luz enche a taça entre os dois rostos). A água abre o jogo; o cálice aparece **só para quem terminou** (`GameEnding`, vale para todos os saves). No editor, **F2** espia a outra.
- Letreiro novo (Cormorant SC, gasto e rachado; na água, em negrito, com o céu mais escuro atrás) e menu só de letra, sem placas: em coluna na água, em linha no pé do cálice.
- Pôsteres 2560 x 1440 para a loja: `assets/source/titulo/poster_agua.jpg` e `poster_calice.jpg`.

### Marta, a Afinadora (23/12)
- **Encontro:** vencido o Lapidário, ela está na Mina (K2). Pede o diapasão dela, num nicho no alto do Poço Cristalino (K3), só com a Garra. Entregue, passa a afinar e, na próxima visita, está na Praça do Santuário, no lugar que esperava por alguém. Lá a lanterna fica acesa.
- **Afinação:** cada arma vai de +1 a +5; cada nível soma 10% ao dano base (leve, pesado, onda e misericórdia). Preços: 1, 2, 3 e 4 Lascas de Eco e, no +5, uma Lasca Pura; em Eco, 600, 1500, 2600, 4200 e 6500 (dev: mais caro que na 1ª versão). Tela própria; o nível aparece no nome da arma e vai no save.
- **3 Lascas de Eco**, uma por área e só com a Garra (dev: poucas e espalhadas, para a arma não ficar forte cedo): Ruínas (sala 2), Capela da Vila e Galeria das Cavernas (K1). Dão no máximo uma arma +2. **Lasca Pura**: nenhuma por enquanto; fica para os chefes opcionais do fim do jogo (dev), então ninguém chega ao +5 antes disso.
- O Rito do Alívio também apaga a Marta.
- **Arte, voz e sons próprios (dev, 23/12):** uns trinta anos, braço de cristal emendado com ouro, manto de lascas. Ela tem **forja**: na Mina, uma roda de fogo e uma laje de cristal; na Praça, um abrigo com bigorna, tina, armas quebradas e âmbar, e a lanterna no gancho.
- Longe do jogador ela **martela**, com faísca e som que se ouve antes de vê-la; ao chegar perto ela para, vira-se e conversa. A Lasca de Eco tem som próprio ao ser pega.
- **Fornalha (dev, 23/12):** apagada e sem dono na Praça desde o começo; acende quando a Marta se muda para lá.

### Diretrizes Hollow Knight: o que ainda faltava (23/12)
- **Silêncio nos segredos** (10.4): dentro de toda câmara atrás de parede falsa a música some devagar e volta na saída, de onde estava.
- **Recuo ao bater no ar** (1.13): o golpe de lado que acerta um inimigo no ar empurra o Vagante ~13 px para trás. Ajuste em `PlayerCombat`, grupo "Recuo no ar".
- **Alcova do Colosso** (1.5, 1.17): na sala 4 das Ruínas, um Fragmento de Memória à vista atrás de cristal grosso. Só a Investida vai abrir.
- **Golem Espelhado** (1.9), a elite das Cavernas (K6), no lugar do Golem do beco: devolve magia pela frente, levanta fileiras de cristal, perde as placas na metade da vida e abre a parede da Sede da Lâmina com a maça. Vencido, não volta. Sons próprios (EG1–EG5): reflexo, fileira, cristal, placas e maça.
- **Arte do Golem Espelhado** (23/12): folha própria, placas que estouram em cacos, fileira de cristais com brilho laranja e retrato em "Quem Eles Foram". Sem as placas, ele usa a folha do Golem comum, aumentada.
- **Ícones pintados** (23/12) de Fôlego Arcano, Coração de Eco, Promessa do Parry, Sede Voraz e Eco Transbordante, no lugar dos provisórios.
- **Atalho da ronda** (seção 7): a corrida do refúgio da Capela até a Última Vigília levava ~69 s (meta: 20–40 s). Um alçapão perto dela, que só abre daquele lado, liga por dentro da ponte até a guarita.

### O mapa mostra o que falta explorar (23/12)
- **Mapa do Cálamo completo**: uma porta marca cada passagem por onde você ainda não foi; cadeados, alçapões e elevadores marcam o que está trancado; as Âncoras ainda apagadas aparecem em cinza. Passou ou abriu, a marca some. Segredos não aparecem. Usa os ícones que o dev já tinha gerado.
- Fundo do mapa em tom de papel no lugar do preto, e as anotações do Cálamo ficam legíveis em cima dos desenhos.

### A primeira chegada a cada área (23/12)
- Santuário, Vila e Cavernas (última das 5 cenas de sala): na primeira vez, a música e a HUD somem, ouve-se só o lugar (o sino, o vento, os sussurros) e a **câmera se abre para a paisagem** por 3 s; então vêm o letreiro e a música da área, e a câmera volta. O player anda à vontade; atacar, esquivar ou levar dano encerra na hora.
- As Ruínas continuam com o despertar, que já é a chegada delas.
- O entulho da Escada do Peregrino agora quebra, como o da Fenda (a sala estava atrasada em relação ao construtor).

### A sala do Cristal Vivo se apaga (23/12)
- **Cristal Vivo vencido** (cena de sala 4 de 5), em dois tempos. Na morte (8 s, o player continua solto): o núcleo cai do corpo e rola pelo chão, e os cristais da sala se apagam um a um, dos mais longe para os mais perto; por último o corpo dele, das pontas para o meio. Só o núcleo fica aceso, e a Garra aparece.
- Depois da Garra (5 s, Esc/Start pula): o núcleo bate mais fraco e se apaga; do escuro, a visão nasce dele.
- O corpo e os cristais **ficam apagados para sempre**. Antes ele sumia depois de 3 s.

### O Carrasco solta a corrente (23/12)
- **Carrasco vencido** (cena de sala 3 de 5, 10 s, o player continua solto): silêncio, o porão escurece, ele fica de joelhos e a corrente se arrasta sozinha pelo chão, aos puxões, até parar, enquanto a frase dele aparece; ele vira cinza, e só então as grades sobem e a chave aparece. A vitória é salva na hora do golpe final.
- O capuz, o machado e a corrente **ficam no chão para sempre**, onde ele caiu.
- As grades sobem de verdade (antes sumiam de uma vez). Corrigido: ao voltar à sala, a moldura da grade levantada sumia.

### Os colossos olham para você (23/12)
- **Entrada da visão das Ruínas** (cena de sala 2 de 5): fechou a tela do Dash, o vento e a música se calam, a sala escurece e só o altar fica aceso; o colosso de perto surge do escuro e vira a cabeça, aos trancos, para o Vagante ajoelhado; depois os três que estavam ao longe; os olhos acendem juntos numa batida de coração e vem o clarão. 8 s, Esc/Start pula. A visão em vídeo não mudou.
- As cabeças **ficam viradas para sempre**, sem aviso. A sala 9 ganhou três colossos ao longe, em silhueta.
- A névoa agora escurece junto com a sala (antes continuava clara no escuro; vale também para a cena do Guardião).

### Site do jogo (23/12)
- Perfil do itch.io (`docs/04_production/itch/perfil/`): os Ecos escrevem o nome do dev e um olho se abre para o jogo (`tools/art/build_itch_perfil.py`).
- Pacote para rodar o site dentro da página do itch.io (`tools/site/build_itch_zip.py`) e abertura corrigida em janelas menos largas.
- Campo Details do itch.io em HTML (`docs/04_production/itch/detalhes.html`), com GIFs em que a luz devolve a cor.
- Publicação no GitHub Pages por disparo manual (`.github/workflows/site.yml`), com imagem para links compartilhados.
- `site/`: página animada (WebGL) em português e inglês. O mundo está cinza; a luz do visitante devolve a cor, e ela se perde de novo. O Vagante anda pelas Âncoras conforme a página rola (J golpeia, K lança o Dardo). Quatro áreas, quatro chefes com música, memórias, controles e créditos.

### Jogo em inglês (23/12)
- Todos os textos (836) em `assets/i18n/en.po`. O jogo abre no idioma do computador (português ou inglês) e o botão no canto do título troca; a escolha fica guardada.
- Ferramenta `tools/i18n/textos.py` (mostra o que falta traduzir) e teste `tests/lang_check.gd` (percorre as telas em inglês procurando português).
- Corrigido no caminho: a Lasca de Âmbar dizia curar 150 (cura 30% da vida máxima); as listas de Memórias e de músicas saíam da tela quando cresciam e agora rolam.

### Fim da demonstração (23/12)
- Depois da visão das Cavernas: "Fim da demonstração", créditos (Esc pula) e volta ao mesmo lugar, com o jogo salvo. Uma vez por jogo. Teste: `tests/demo_ending_check.gd`.

### Descrições dos atributos em dia (23/12)
- Os seis textos da Âncora dizem o que cada atributo faz hoje (armas diferentes, magias, ritos). A prévia mostra o dano da **arma na mão**, não mais sempre o da espada.

### Demo no itch.io: créditos e página (23/12)
- Créditos refeitos: direção e melodias de Gabriel Rodrigues, ferramentas de IA (Gemini, Flow, ElevenLabs, Claude) e os autores dos sons e da música da Vila que faltavam.
- Duas músicas aposentadas não vão mais no jogo exportado.
- Textos, capa, faixa e capturas da página em `docs/04_production/itch/`.

### Guardião vencido: ele volta a ser estátua (23/12)
- Primeira cena dentro da sala: silêncio, a arena escurece, ele se ajoelha onde caiu, encosta a testa na glaive e vira pedra dos pés ao elmo; os olhos dos colossos se apagam e o facho de luz entra em cima dele. O jogador continua solto.
- A estátua fica na arena para sempre, no lugar em que ele caiu, e guarda o texto que era da glaive cravada (as duas primeiras linhas mudaram). A glaive que caía do teto saiu.

### Visão das Cavernas refeita: a última lição (23/12)
- Oito planos quase sem palavras (cerca de 1 min): a aprendiz do Lapidário perde o ofício, o cristal que o guardou cresce e a primeira forma dele é a mão dela.
- Vídeos do dev tratados em `tools/cutscene/grade_licao.py`; sons AC1–AC5. Uma frase só, no fim.
- Ajustes do dev: a cena da lâmina se apaga antes de ela tocar a mesa (o som vem no escuro); ela e a do Lapidário viraram poucas poses paradas, com pincel, que só a luz mostra; a M11 toca bem ao fundo e se cala quando o fio é cortado.

### Registro de jogo: tempo e mortes (23/12)
- O jogo conta sozinho o tempo por sala e área, as mortes e as lutas de chefe (`PlayLog`, `GameManager.play_log`), dentro do save.
- A cada save grava `relatorio_0N.txt` ao lado dele, para o testador mandar. O cartão do save no título mostra o tempo de jogo.
- Teste: `tests/play_log_check.gd`.

### Arte — últimas tiras (21/12)
- **O Guardião anda de verdade:** chegou a 2ª metade do andar (G3b). O andar tem agora 8 quadros (duas linhas da folha,
  `walk` + `walk_b`); antes a 1ª metade repetia em laço, com a mesma perna sempre na frente.
- **Misericórdia própria contra o Carrasco (M1):** com a espada, o Vagante sobe no joelho do gigante, agarra o capuz e
  crava a lâmina (linha 21 da folha, quadros 126–131; `tools/levels/vila/processar_misericordia_carrasco.py`). O
  Carrasco usa `mercy_kind = carrasco`; o machado e as Lâminas, que não têm essa cena, usam a do Guardião
  (`PlayerVisuals.MERCY_FALLBACK`). A folha da espada tem 22 linhas (a 20 fica vazia de propósito).
- **Sombra do Eco desfazendo-se (SB8):** tira guardada em `assets/source/sombra/` para a Fase 3.
- `processar_garra.py` agora mantém as linhas que vêm depois da "cling".

### Visão das Ruínas refeita: a corrida do Veloz (22/12)
- `data/cutscenes/visao_ruinas.tres` é outra: 7 planos quase sem texto, com os vídeos R1–R4 e os sons AR1–AR5 do dev, sem música.
  Direção em `tools/cutscene/direct_visao_ruinas.gd`; tratamento dos vídeos em `tools/cutscene/grade_veloz.py`.
- `VisionTrigger`: visão sem música cala o ambiente da sala e o devolve no fim (a cena tem silêncios).

### Abertura sem texto (22/12)
- **A intro do jogo é outra** (`data/cutscenes/intro.tres`): a história em 10 planos escuros, duas frases e o "Desperte.", sem música.
- **O despertar da sala 0 sai do escuro:** só a brasa no preto, depois a cinza, e a luz do corpo se formando revela o cenário, com o
  fundo por último. A brasa do "Desperte." termina no mesmo ponto da tela em que acende na sala. O despertar ficou 2,4 s mais longo.
- `CutsceneLayer` ganhou deslize com hora marcada (`slide_at`, `slide_time`) e aceita vídeo gerado por IA (`video`).
- Seis vídeos do dev na abertura (palma, rosto, ritual, queda, estátua, Vagante), tratados por `tools/cutscene/grade_videos.py`;
  as silhuetas saíram. Sons próprios gravados pelo dev (AB1–AB13), preparados por `tools/audio/build_abertura.py`.

### Última Vigília e a primeira cena animada (22/12)
- **Elite da Vila, na Ponte Partida:** a Última Vigília, com a arte e os 8 sons do dev. Fica de costas até você chegar; corte segurado,
  lanterna que faz o fogo correr pelo chão, e a lâmina acesa na metade da vida. Vencida, não volta, e deixa o **Olhar Faminto**.
  Entrou no lugar de um Lanterneiro. Página nova nos Vestígios. Teste: `vila_vigilia_check.gd`.
- **Intro, quadro 8, agora é animado:** um Vagante atravessa a Vila e as casas se fecham à passagem dele. As cutscenes aceitam
  personagens em folha de quadros e cenários em camadas.

### Cutscenes com som, ritmo e profundidade (22/12)
- **Todo quadro soa:** a intro e as duas visões ganharam sons no instante do que acontece (cinzel, lembrança arrancada, oração,
  portas batendo, coração acelerando, grito) e um fundo próprio de cada lugar. Os sons novos são sintetizados, provisórios.
- **Ritmo:** o texto entra uma linha por vez, não mais letra a letra; o fundo se cala nos momentos certos.
- **Impacto e profundidade:** trancos de câmera, tremores, névoa e luzes vivas; nas pinturas inteiras, o que está perto se mexe mais.
- **Consertos:** a explosão da Chama só aparece no clarão (antes já estava na tela); os Colossos não caem mais em pleno dia claro;
  três artes provisórias saíram de cima das pinturas da visão das Cavernas.

### Âncora escondida da Vila (22/12)
- Na **Capela da Lótus**, o fundo da câmara do sino é uma parede falsa: atrás dela, o refúgio da irmã que "subiu para a torre e
  levou as velas", com uma Âncora. Serve à Ponte Partida e encurta a corrida até o Carrasco.
- **Paredes falsas mais discretas, em todas as áreas:** o vão secreto tem agora a cor e a sombra da pedra em volta (antes
  aparecia como um retângulo mais claro, muito visível no Porão e na Capela), a rachadura é mais fraca e as luzes de dentro só acendem ao abrir.
- O mapa não mostra mais o vão das paredes falsas.

### Pogo com o Machado (22/12)
- **O golpe para baixo do Machado sai em 0,06 s** (era 0,22 s, o preparo dos outros golpes dele, que não mudam). Antes, no
  fosso da sala 3, era preciso apertar 0,29 s antes de encostar; a espada aceita de 0,05 a 0,26 s. Agora ele aceita de 0,11 a 0,35 s.
- `WeaponData.down_windup` e o teste `weapon_pogo_check.gd`: os 11 desafios de pogo do jogo passam com as três armas.

### O Cálamo anda pelo mundo (22/12)
- **Dentro das áreas, não na entrada:** na Vila, ao pé da torre do sino da Capela (V3); nas Cavernas, só no alto da Descida
  Fria (K8). Folhas de papel no chão levam até ele (V2, V3, K4, K6).
- **Vai embora:** ao descansar com o mapa comprado, ou depois de avançar muito (chefe vencido, 4 salas da Vila, 6 das
  Cavernas), ou ao entrar em outra área. No lugar fica um bilhete; ele volta para a banca e vende o mapa que ficou para trás.
- Enquanto ele está numa área, a banca do Santuário tem só um bilhete.
- Mapas mais caros no Santuário: Vila 170 (120 na área), Cavernas 215 (150). A Promessa do Parry também vai para a banca.

### Revisão das áreas prontas (22/12)
- **Fronteiras:** na Fenda Leste (S4) nascem cristais que crescem até a porta das Cavernas; na Torre do Sino (S5), perto da
  porta da Vila, a carroça, o barril e a lenha de quem fugiu. O jogador percebe a área nova antes de entrar.
- `docs/01_game_design/revisao_areas_prontas.md`: o que cumpre, o que mudou, o que fazer com o Pântano e "se travar aqui, ele pode...".

### Build mágica — o resto da família (22/12)
- **Fôlego Arcano** (1 espaço): conjurar não gasta stamina. Cavernas, Descida Fria (K8), atrás de uma parede rachada.
- **Coração de Eco** (3 espaços): magias +30% de dano e projéteis 25% maiores; golpes de arma −10%. Cavernas, Salão dos
  Espelhos (K6): subida nova no alto da direita, que termina num vão que só se passa com pulo + dash.
- **Promessa do Parry** (1 espaço): parry certo devolve 10 de mana. 400 de Eco, no Cálamo da Vila.
- **Sede Voraz** (3 espaços, 7 / 14 / 26 de mana por golpe com a espada, não soma com a Sede) e **Eco Transbordante** (2 espaços, onda de
  eco no golpe leve com a mana cheia): prontas, esperando o lugar delas em áreas futuras. As cinco estão na sala de teste.
- **Voz Firme ficou de fora:** nossas magias saem na hora, e um golpe não tem o que interromper. O dev decide.
- O espelho do Prisma devolve a magia com o dano reforçado pelas relíquias. Teste: `magic_family_check.gd`. Ícones provisórios (I4 a I8).

### Build mágica — Âmbar Arcano (22/12)
- Relíquia nova, 2 espaços, 700 de Eco na loja da Elowen: **cada Lasca que cura devolve também 20 de mana**. Cura
  interrompida não devolve. Ícone definitivo do dev.
- Ícones definitivos (dev) da Sede da Lâmina e da Prece Breve.

### Música da visão das Cavernas (22/12)
- A música depois do Cristal Vivo era alegre demais (veio em tom maior). Agora toca **"When Stone Meets Glass"** (dev), em
  Lá menor: aperta quando o cristal cresce e se desfaz em "Ainda está guardando". Nos Extras, inteira e com a capa.

### Âncoras seguras (22/12, apontado pelo dev)
- **Laboratório (K4):** o Prisma atirava em quem levantava da Âncora. Foi para o degrau de trás da bancada (col. 74): ela
  serve de cobertura, e ele só vê quem já subiu e passou do meio.
- **Portões da Vila (V1):** a Mariposa e os dois Partidos também alcançavam a Âncora nova; ficaram perto do portão, e os Partidos têm limite de
  patrulha (`patrol_range`, novo no `EnemyBasic`; antes andavam a rua inteira).
- Teste novo `anchor_safe_check.gd`: em toda sala com Âncora, 40 s de jogo parado de cada lado, e ninguém ataca.

### Vila — Âncora do Carrasco e beirais soltos (22/12, apontados pelo dev)
- **Âncora:** saiu das Ruas de Lótus (V2), que é a sala da porta do porão, e foi para a rua dos Portões (V1), entre as
  casas. A corrida até o Carrasco passou de ~22 para ~36 s jogando. Um dos Partidos da V2 foi para a V1.
- **Beirais:** na V2 (Três Batidas) e no porão (V4), o beiral se apoiava no tile de cima da parede quebrável e ficava no ar
  depois dela cair. A parede agora tem 2 tiles e a pedra de cima fica.
- Testes: `breakable_walls_check.gd` (novo: nenhuma parede do jogo deixa beiral solto) e, no `boss_run_check.gd`, nenhuma
  Âncora em sala com porta para uma arena.

### Build mágica — Prece Breve (22/12)
- Relíquia nova, 2 espaços, 900 de Eco na loja da Liriel: **todas as magias custam 25% menos mana** (o Dardo, 18 em vez de
  24). A Âncora e a loja mostram o custo já com o desconto. Ícone provisório (I2 em `prompts_faltando.md`).
- Na loja, relíquia mostra "Relíquia" em vez de "0 de mana".

### Build mágica — Sede da Lâmina (22/12)
- Relíquia nova, 2 espaços: **cada golpe de arma que acerta um inimigo devolve mana**. Espada: 4 no leve, 8 no pesado,
  15 na misericórdia. Lâminas Gêmeas 3 / 6 / 15 e Machado 7 / 11 / 15, para render parecido por segundo de luta.
- Uma vez por golpe, mesmo acertando vários; boneco de treino e Sombra do Eco não dão. A barra de mana brilha.
- Fica no **Salão dos Espelhos** (Cavernas, K6), no fim do beco do Golem, atrás de uma parede rachada (dev: um pouco mais
  para frente no jogo).
- Ícone provisório, à espera do definitivo (I1 em `prompts_faltando.md`).

### Vozes de todos os NPCs e ícone do Último Eco (22/12)
- Elowen, Cálamo, Nara, Dália, Vigia, moradores da Vila e os Vagantes das Três Batidas agora murmuram, seis sons cada.
  Dália, Vigia e moradores soam **abafados**, porque falam atrás de portas.
- Ícone próprio do Último Eco (loja da Liriel e inventário): a figura ajoelhada dentro de uma chama.

### Vestígios: objetivos, e a voz da Liriel (22/12)
- A aba "Quem Eles Foram" agora se chama **Vestígios**, e cada inimigo tem um **objetivo** (vencer 30 Ocos, aparar 15
  golpes do Partido...). Cumprido, abre uma segunda lembrança e uma segunda dica. A contagem vai para o save.
- Vencer o Cristal Vivo garante a lembrança do Reflexo (antes dava para perdê-la para sempre).
- **A Irmã Liriel tem voz:** seis murmúrios (`assets/audio/voz/liriel_1..6.wav`, `tools/audio/build_npc_voices.py`).

### Fase 7A — Quem Eles Foram (22/12)
- **O golpe de misericórdia revela a última lembrança do inimigo**, embaixo na tela, uma vez para cada um. Chefes, Prisma
  Vigia e Reflexo falam ao cair.
- Aba nova no inventário, **Quem Eles Foram**: vencer mostra figura, nome e área; ouvir a lembrança abre a frase e uma dica de luta.
- A Elowen comenta quando as lembranças de uma área estão completas (Ruínas, Vila, Cavernas).
- Frases longas na tela agora quebram em duas linhas (vale também para os Últimos Ecos e as Três Batidas).

### Arte das Três Batidas e vozes dos NPCs (22/12)
- Três Batidas com a arte e o som do dev: o Vagante batendo, percebendo e de pé; quatro figuras diferentes descansando na
  Praça; cinco batidas gravadas que se revezam.
- **Vozes dos NPCs:** a cada fala, um murmúrio numa língua inventada (`NpcVoice`). Pronto no jogo, mudo até os arquivos
  chegarem (prompts VN1–VN8).

### Fase 7D — Três Batidas, a quest de resgate (22/12)
- Quatro **Vagantes perdidos** batem atrás de paredes (Ruínas, Vila, Criptas e Poço das Cavernas). O som e a poeira guiam;
  de perto, "Bater" responde, ele abre por dentro, diz uma frase e vai para o Santuário. Golpes não abrem essas paredes.
- Na Vila, as casas 4, 9, 12 e 21 têm número; a de quem foi achado fica com **uma janela acesa e um presente na porta**.
- Na Praça do Santuário aparecem os que já chegaram.
- Nichos escondidos nas Cavernas usam o material da rocha (antes sairiam rosa).

### Fase 7B — As Velas da Liriel (22/12)
- Ao lado do altar da Liriel, na Praça, há um degrau com 16 velas apagadas. **Cada Último Eco que você traz acende uma**,
  ao chegar perto. Parado diante de uma vela acesa, a frase daquele Vagante aparece. Fica no save (`vela_<eco>`).
- A Liriel comenta com 1, 4, 8, 12 e 16 velas (`data/dialog/liriel_velas_<n>.tres`).
- Fase 7: propostas A, B e C aprovadas; a quest de resgate "Três Batidas" está escrita em `proposta_fase7.md`.

### Últimos Ecos com a arte e os sons do dev (22/12)
- **Figuras próprias** (E1–E4, `tools/art/build_last_echoes.py`): na Vila ele está de testa na parede do fundo e se vira;
  nas Ruínas, sentado, aponta o caminho; nas Cavernas, oferece a corda. A figura ajoelhada fica para as próximas áreas
  e virou o ícone, até o E5 chegar.
- **Sons** (C19): a presença dele se ouve de perto (ajuda a achar o nicho), o suspiro ao se levantar e a batida do
  coração quando a luz entra em você. As quatro frases foram aprovadas pelo dev.

### Diretrizes HK, Fase 6 — vida nova e Últimos Ecos (22/12)
- **Fórmula da vida:** o Vigor rende +20 até 20, +10 de 21 a 35 e +4 depois (`PlayerStats.vigor_hp`). Com o Vigor
  inicial (12) a vida continua 340. Saves com Vigor acima de 20 perdem um pouco de vida.
- **Último Eco:** o que ficou de um Vagante que parou no caminho, um vulto teal ajoelhado. Ao tocar, ele se levanta,
  vira luz e entra em você: **+10 de vida máxima** e uma frase dele, sem pausar o jogo. Cada um tem o próprio espaço em
  Objetos, no inventário, e vai no save (`stats.last_echoes`). Substitui o "Estilhaço de Casca" (4 pedaços = +40), que
  o dev achou parecido demais com o Hollow Knight; o total de vida é o mesmo. Quem salvou com estilhaços não os leva.
- **Os 4 primeiros lugares** (aprovados pelo dev): Ruínas sala 1, nicho no alto da parede (Garra); Santuário, com a
  Liriel, por 800 de Eco para as velas; Vila V1, dentro da muralha (parede rachada); Cavernas K6, prateleira alta (pulo + dash).
- A sala 1 das Ruínas ganhou 8 linhas de céu em cima. 
- Teste novo: `tests/vitality_check.gd`.

### Diretrizes HK, Fase 5 — corridas da Âncora até os chefes (22/12)
- **Medido com um robô** (só o tempo andando; uma pessoa leva ~1,3x): Guardião 11 s, Carrasco 8 s, Cristal Vivo 10 s,
  Lapidário 73 s na 1ª visita. A meta é 20 a 40 s jogando. Mudanças aprovadas pelo dev:
  - **Ruínas:** a Âncora saiu da sala 7 e foi para o topo do Poço da Galeria (sala 6). 17,5 s com o atalho.
  - **Atalho novo, a ponte que se solta** (`DropBridge`): na sala 7, duas lajes pendem no alto. Depois do 3º fosso,
    [E] solta a corrente e elas descem sobre os fossos 2 e 3, para sempre. O 1º fosso continua pedindo o pogo.
  - **Vila:** a Âncora subiu para o terraço do meio das Ruas de Lótus. 17,3 s até o Carrasco.
  - **Cavernas:** a Âncora das Criptas (K5) foi para o Laboratório (K4) e serve aos dois chefes: 19,2 s até o Cristal
    Vivo e 16,6 s até o Lapidário.
- O bilhete do Cálamo sobre descansar antes do Guardião acompanhou a Âncora no mapa. Mapa do mundo refeito.
- Teste novo: `tests/boss_run_check.gd` (falha se uma corrida sair da meta).
- **Corrigido:** os sete Vagantes Partidos das salas da Vila ainda batiam 55 (valor antigo salvo dentro das salas); agora
  batem 77, o da tabela aprovada (F2 comum). O `difficulty_check.gd` passou a conferir isso.

### Diretrizes HK, Fase 4c — os perigos entram nas Cavernas, com a arte e os sons do dev (22/12)
- **Arte definitiva** (P1, P2) dos cristais cortantes e do cristal que cai, e **sons próprios** (C18: aviso, queda,
  quebra). Saíram os provisórios.
- **Onde estão** (layout aprovado pelo dev): Galeria (K1), um que cai no degrau da entrada, lugar seguro para aprender;
  Laboratório (K4), um sobre o Golem (dá para derrubar nele) e um no caminho das Criptas; Criptas (K5), cortantes no
  chão da direita e um que cai na galeria alta; Espelhos (K6), um trecho curto de cortantes. Arenas de chefe sem perigos.
- **Correção:** ao abrir uma sala, o cristal procurava o chão antes de a física do mapa existir, e cairia através dele.
- O caixão das Criptas andou 2 blocos para a direita (encostava nos cristais). `cavernas_hazards_check` confere as salas.

### Correção — preso à direita do altar, na Câmara da Visão (22/12)
- Sala 9 das Ruínas: o altar do Dash tem 4 blocos de altura e o pulo sobe ~3,5. À esquerda há um degrau, mas quem caía
  à direita não tinha por onde sair, nem com o Dash. Agora há um degrau de 1 bloco de largura desse lado. É estreito
  de propósito: a saída (o beiral da direita) continua pedindo o Dash. Teste: `ruinas_v2_route_check` (sala 9).

### Diretrizes HK, Fase 4b — perigos das Cavernas (22/12)
- **Cristais cortantes** (`scenes/world/cutting_crystals.tscn`): os espinhos das Cavernas, em vermelho-alaranjado
  (cor de perigo, diferente dos cristais teal do cenário). Mesma regra: dano da faixa, volta ao chão seguro, pogo.
- **Cristal que cai** (`scenes/world/falling_crystal.tscn`, sugestão do dev): pende do teto; quando você passa
  embaixo, treme 0,6 s (poeira e rachadura) e cai. Fere com um golpe comum da faixa, mata o inimigo que pegar e quebra
  em lascas no chão. Volta ao descansar. Um golpe seu (o para cima) derruba na hora: dá para jogar em inimigos.
- Arte e sons **provisórios** (os cristais teal recoloridos, sons de cristal de outros inimigos). Prompts da versão
  definitiva (P1, P2, C18) em `docs/05_ai_handoffs/prompts_faltando.md`. Teste: `tests/cavernas_hazards_check.gd`.

### Diretrizes HK, Fase 4a — dano dos perigos pela faixa e ponto de volta fixo (22/12)
- Espinhos e fundo de abismo tiram **um golpe comum da faixa da área** (Ruínas 49, Santuário/Vila/Cavernas 77,
  Pântano/Vale/Fortaleza/Cidade 120, Abismo 164) no lugar dos 85 fixos. A faixa vem da pasta da sala; dá para fixar
  à mão (`tier` com `auto_tier` desligado, ou `hazard_damage`).
- **`HazardRespawn`** (`scenes/world/hazard_respawn.tscn`): zona sobre um desafio de perigo com um ponto de volta
  fixo antes dele, para o jogador não voltar a um lugar ruim no meio do desafio.

### Correção — texto das lápides saindo da placa (22/12)
- A placa de leitura tinha altura fixa: o texto da Glaive do Guardião e do aviso do Guardião passava da borda. Agora a
  placa cresce na altura até caber (no máximo 560 px; se nem assim couber, a letra do texto diminui até 15). O
  `lore_check` abre todos os textos de `data/lore/` e confere que cabem.

### Diretrizes HK, Fase 3 — a Sombra do Eco luta (21/12)
- **Morrer deixa a Sombra do Eco** no último chão seguro, com todo o Eco (mesmo 0; com o Rito do Alívio ela nasce
  vazia). Ela dorme até você chegar a ~250 px, desperta e luta: **Corte de Cinza** (aviso de 0,7 s, a lâmina acende) e
  **Avanço** (aviso de 0,5 s, atravessa você). Atravessa paredes, mas não sai de ~300 px de onde nasceu.
- **Vida de 4 golpes leves** da arma equipada (3 pesados); dano de 50% de um inimigo comum da área. O parry desfaz o
  golpe e a atordoa 0,8 s. Vencida, ela se desfaz em cinza e devolve o Eco.
- **Enquanto ela existe, a mana máxima fica em 2/3**: a barra continua do tamanho cheio, com o último terço em vidro
  rachado (arte SB9). Vencida, o máximo volta (a mana atual não enche). Descansar não tira a Sombra; morrer de novo
  troca a Sombra (o Eco da antiga se perde).
- Arte do dev (SB2–SB8) numa folha só: `tools/art/processar_sombra.py`. O quadrado provisório (`eco_shadow`) saiu.
- `room_transition_check` volta a passar (esperava 2,3 s pela volta à Âncora; com a tela de carregamento leva ~2,4 s).

### Testes — falhas antigas corrigidas (21/12)
- `posture_check`: o Guardião agora começa ajoelhado e, ao acordar, levanta do joelho (PHASE_UP, `wake_time`), quando
  ignora golpes; o teste golpeava nesse meio-tempo. Agora espera ele ficar de pé.
- `cavernas_bosses_check`: a vida do Lapidário (920) e do Cristal Vivo (1800) subiu com as faixas de dano e o dano fixo
  do teste não passava da metade. Agora o teste põe o chefe logo acima da metade e dá um golpe pequeno.

### Correção — lápides das salas 0 e 1 (21/12)
- As lápides do Leito de Cinzas e do Despertar não abriam: o texto delas tinha sido criado como diálogo
  (`data/dialog/`), e a lápide procura em `data/lore/`. Os dois textos viraram `LoreData` ("Estela do Leito" e "Estela
  dos Colossos"); o `lore_check` deixa de contar só 3 lápides.
- **Sons novos do ElevenLabs (C14–C17):** golpe leve (3 alturas do mesmo som), pogo preciso e fraco, Mariposa (aviso,
  mergulho e morte) e laje que vira (aviso, virar e, som novo, `slab_return` quando ela volta ao lugar). Volume igualado
  ao dos antigos; o golpe leve e a morte da Mariposa ganharam menos do que a regra pedia, para não estourar. O
  `audio_check` aceita som gravado ou de IA (nunca sintetizado) nos sons do player e da Mariposa
  (`prompts_faltando.md`).
- **Andar do Guardião, G3b refeita:** a 2ª metade agora segura a glaive na diagonal, como a 1ª (a emenda não pula mais).

### Som — Extras e trilha sonora (21/12)
- **Tela "Extras" no título:** a Trilha sonora do jogo, com a capa de cada música, o título, onde ela toca e o tempo. Escolher toca do começo; apertar de novo pausa e continua; no fim passa para a próxima. Esc/B volta.
- **Primeira música gerada pelo dev:** "Longing in the Nave" (M0, tema do Eco; catedral em ruínas, 53 s), com a capa tirada do vídeo. Por enquanto só nos Extras.
- **As Cavernas de Cristal ganharam música própria:** "A Well of Silent Glass" (M1). A introdução calma toca uma vez ao entrar; depois um laço de 78 s com 5 s de fusão na emenda (`tools/audio/build_music.py`). Antes as Cavernas usavam a música das Ruínas. Nos Extras, as músicas de área somem nos últimos 4 s.
- **O Lapidário ganhou música própria em duas fases:** "Clash of Clockwork Steel" (M2, 144 BPM). Ao acordar, a introdução contida e a tensão crescendo (laço de 14 compassos); na metade da vida, a música entra na explosão **no próximo tempo forte** e repete até o fim do clímax (laço de 48 compassos). Antes ele usava a fase 1 do Guardião. `CavernasBossMusic` ganhou `bar_offset` (onde cai o tempo forte) e `phase2_fade`.
- **O Cristal Vivo ganhou música própria em duas fases:** "Liturgy of the Pierced Light" (M3, 120 BPM). Fase 1: coro grave, órgão e taikos (laço de 30 compassos, com a respiração antes da explosão); na fase 2 entra a parte intensa no próximo tempo forte (laço de 33 compassos, sem o final calmo). Antes ele usava as músicas do Guardião.
- **O Carrasco ganhou música (muda a decisão de 18/12):** "The Chainbound King" (M4). Ao acordar, a marcha lenta e a marcha (laço de 27 s); na metade da vida, quando ele solta a corrente, entra a parte brutal (laço de 39 s, com a pausa seca antes da última investida). As correntes continuam por cima. Ele agora usa o mesmo nó de música dos chefes das Cavernas.
- **Música do Pântano pronta:** "Beneath the Dripping Bough" (M5, 66 BPM). Laço de 84 s, emendado onde o ritmo e o timbre repetem os do começo (96 batidas depois), com 3 s de fusão. A área ainda não está na master: o id `pantano` já existe no `AudioManager` e a música já toca nos Extras.
- **Música do Vale pronta:** "Beneath Withered Crowns" (M6, 72 BPM). A introdução cresce uma vez (0–41 s); depois um laço de 77 s cujas pontas ficam a 96 batidas uma da outra, com 3 s de fusão. O id `vale` já existe no `AudioManager`; a área ainda não está no repositório. Nos Extras, com capa provisória (o vídeo não tinha capa).
- **Som de pegar item (S1) gerado pelo dev:** o gerador devolveu uma faixa de 57 s; recortado o único ataque com brilho de sino (8,08 s), sem o grave do tambor e com decaimento de 0,75 s (`tools/audio/build_ia_sfx.py`). O som antigo continua só na recarga da lasca de âmbar.
- **Som de pegar item (S1) definitivo, do ElevenLabs:** um sino de vidro redondo e quente (~300 Hz, quase o Ré do tom do jogo) que toca e some em 0,95 s. Substitui o recorte provisório da faixa do Gemini.
- **Som de item importante (S2) novo, gerado pelo dev no ElevenLabs e aprovado:** um baque fundo de livro fechando numa catedral e cristal com cordas graves subindo e sumindo na reverberação (6,5 s). Toca na tela de item e no desafio dos sinos.
- **Som de queimar âmbar na Âncora (S5), do ElevenLabs:** um sopro que cresce enquanto o âmbar voa, o fogo pegando com estalos de brasa no instante da ignição e a chama assentando (2,8 s).
- **Som de nova arma (S4), do ElevenLabs:** puxar o machado da pedra agora tem som próprio: um estalo no "Puxar", a lâmina raspando na pedra e, quando ela sai, uma batida metálica e o anel da lâmina sumindo (1,85 s). Antes eram o preparo do ataque forte e a parede quebrando. A pedra treme 0,8 s (era 0,7) para a batida cair junto com o machado saindo.
- **Som de nova habilidade (S3) novo, do ElevenLabs:** inspiração lenta, coro sem palavras e vidro que sobem e somem (12,4 s). Ao fechar a tela da habilidade, o som desce em 2,5 s (`AudioManager.fade_sound`), para o ápice não tocar alto por cima do jogo. A outra versão que o dev gostou (com um baque grave enorme) ficou guardada para um momento grande (`audio_bible.md`, seção 2.4).
- **Som de descansar na Âncora (S6), do ElevenLabs (2ª tentativa):** o joelho batendo na pedra, um suspiro cansado e um coro sem palavras que cresce enquanto a chama incha e some no fogo baixo (4,2 s). A 1ª tentativa só tinha o coro.
- **Som de recuperar o Eco (S7), do ElevenLabs:** ao encostar na Sombra, o fim de um sopro de vidro, um baque grave no peito e um tom de vidro frio sumindo (2,9 s).
- **Som de curar (S9), do ElevenLabs:** a lasca de âmbar estala e se esfarela (1 s), por cima do tom quente que já existia (um pouco mais baixo). O arquivo novo não trouxe o tom quente.
- **Som da lasca de âmbar recarregada (S8):** o ElevenLabs só devolveu bipes; o som foi montado com pedaços já aprovados: o estalo e o crepitar do fogo pegando (S5) e o sino quente de pegar item (S1) uma quinta acima, curto (0,55 s). Deixou de usar o som de pegar item antigo.
- **A visão das Cavernas ganhou música:** "Beneath the Still Stone" (M11, 2ª tentativa): cordas e vidro que escurecem e terminam numa nota aguda sozinha, que cai em "Ainda está guardando". Toca uma vez só; no fim volta a música das Cavernas. Também nos Extras.
- **Últimos sons do ElevenLabs:** o Guardião ganhou o preparo (pedra rangendo) e a energia (vidro subindo); o golpe no ar veio grave de novo e foi montado com o golpe forte do Vagante uma quarta abaixo. Menus com sons novos: tique de pedra ao andar, tom de vidro ao confirmar, pergaminho ao abrir o diário e um "voltar" que desce (montado). Os chefes e inimigos ganharam voz por cima do preparo: Carrasco (esforço e morte nova), Lapidário (chiado de vidro), Cristal Vivo (despertar e troca de fase), Eco Retido (sopro invertido que chega ao máximo no corte) e Golem. As duas vozes da Sombra do Eco ficam guardadas para quando ela lutar.
- **Novo documento `docs/05_ai_handoffs/prompts_faltando.md`:** só os prompts do que ainda falta gerar, prontos para copiar: sons do Guardião (G1, G2, G4), interface (U1–U4), vozes (V1–V6) e três tiras de imagem (2ª metade do andar do Guardião, a Sombra se desfazendo, a misericórdia contra o Carrasco).
- **A abertura ganhou música:** "Kingdom of Stilled Stone" (M15), suave e melancólica, toca uma vez com a cena "Houve um tempo em que nada se perdia…". Ela entra 1,9 s depois do começo para que a volta forte, depois de um respiro, caia no clarão da Chama se partindo; no "Desperte." ela já quase sumiu. Também nos Extras, com capa.
- **Música nova do Guardião:** "Oath of the Stone Guard" (M14, 105 BPM) troca "Laments of the War". Fase 1: a introdução grave (tambores, coro baixo) toca uma vez e depois a parte que cresce, em laço. Fase 2: quando ele ajoelha, no tempo forte do próximo compasso entra a parte cheia (cordas, tambores, coro subindo), num laço de 12 compassos. Também nos Extras, com capa.
- **Música nova no Santuário:** "Beneath the Stone Hearth" (M13, 60 BPM) troca "Cathedral in the forest". Harpa, cordas e coro baixo, abrigo com tristeza antiga; a introdução (36 s) toca uma vez e depois um laço de 61 s. No mesmo volume da antiga, por baixo do vento. A parte mais cheia (112–142 s) só na versão inteira, nos Extras, com capa.
- **Música nova nas Ruínas:** "Where Giants Slept" (M12) troca "Ruinous Laments". Textura calma e contínua, sem picos; a introdução toca uma vez e depois um laço de 73 s. Fica baixa, por baixo do vento e dos sussurros, como a antiga. Também nos Extras, com capa.
- **A visão das Ruínas ganhou música:** "Letters to a Buried King" (M10, Ré menor). Começa terna com harpa e cordas; a explosão cai junto com "...e gritou com todas as bocas que lembrava"; depois baixa nos quadros de luto e some com a cena. Toca uma vez só (sem laço) e, quando a visão acaba (ou é pulada), a música das Ruínas volta. Também nos Extras, com capa.
- **A tela inicial ganhou música própria:** "Iron Toll in the Twilight" (M9, 60 BPM): violoncelo com o tema do Eco, sino de ferro rachado e harmônica de vidro, por cima do vento das Ruínas. A introdução (38 s) toca uma vez e depois um laço de 61 s. Ao começar o jogo nas Ruínas, o vento continua sem emenda e só a música troca. Também nos Extras, com capa.
- **Guardião com sons novos, do ElevenLabs:** golpe no chão (estrondo de pedra), onda de choque (ronco com pedras chacoalhando), troca de fase (rugido da casca rachando), afundar no chão e morte (o gigante desabando). Preparo, golpe no ar e carregar energia esperam uma 2ª geração.
- **Sons de combate novos, do ElevenLabs (C1–C13):** pulo, aterrissar (e a aterrissagem pesada, mais grave), esquiva, aparar, aviso do golpe que não se apara, preparo/golpe/acerto do ataque forte, postura quebrada, conjurar, parede falsa desabando e porta de pedra. Cada um cortado para o momento forte cair na hora da ação e com o volume igualado ao som antigo. A parede falsa agora traz o próprio entulho; os cristais pequenos que quebram (`BreakableProp`) ganharam o id `crystal_break`, com o estrondo antigo. Misericórdia, acerto da magia, morte e volta do espinho entraram na 2ª geração: estocada com estalo de pedra; baque com cacos de vidro; suspiro, corpo caindo e cinzas se esfarelando (5,7 s); e o sopro de volta com o pé tocando o chão na hora em que o Vagante reaparece.
- **Extras tocam a música inteira** (`assets/audio/music/extras/`), como o dev ouviu ao gerar; o jogo usa os cortes em laço.
- O menu do título ficou mais baixo (6 botões com save) para caber na tela; os botões de lista com placa compacta voltam à placa compacta ao perder o foco.

### Frentes em paralelo (17/12): cada branch escreve só na sua seção
#### Santuário (`feat/santuario-polish`)
- **A chama da Âncora principal refeita**: o foguinho pequeno da Praça virou um fogo feito no código (shader com ruído: base dourada, corpo teal do eco, miolo claro, duas camadas que não se repetem), com halo que pulsa, brasas subindo, uma luz que treme no cenário e o crepitar do fogo baixinho por perto. Aparece, some e cresce no descanso como antes. **Som do Santuário**: um vento aberto por baixo do vento de sempre e pássaros bem longe no céu da Praça (sons CC0, ver CREDITS.md).
- **Santuário mais vivo**: a pedra das salas ganhou desgaste (manchas, escorridos e um pouco de líquen, diferentes em cada ponto); velas e lampiões iluminam o cenário em volta com uma luz quente que treme; vagalumes piscam na Praça, na Passagem e no poço da Fenda; os estandartes pendurados balançam devagar ao vento.
- **Arco da Liriel, etapas 1 e 2**: depois do aprofundamento, a Irmã Liriel entrega a **Cinza do Incensário** ("Não sei por que guardei. Leve. Aqui ela me olha.") e ganha duas conversas novas. Na primeira área nova depois disso (Pântano, Vila...), ela oferece o **Rito do Alívio**: o menu dela ganha a opção e, aceito, na próxima queda o Eco não cai. O preço vem sem aviso: as salas desde o último descanso somem do mapa e Liriel, Elowen e Cálamo começam a conversa seguinte sem conhecer o jogador ("Ah. Um Vagante. Só um Vagante."). Dois usos com o arco aberto: ela esquece a cinza e volta às conversas do encontro. Teste novo: `tests/liriel_arc_check.gd`.

#### Vila Cerrada (`feat/vila`)
- **As 5 salas da Vila Cerrada** (layout aprovado em `docs/01_game_design/layout_vila.md`): V1 Portões Fechados (sobe a torre de vigia, passa pela muralha e abre o portão por dentro), V2 Ruas de Lótus (três terraços, a Âncora, a sacada que pede Pulo Duplo), V3 Capela da Lótus (a torre da capela e a câmara do sino com um Fragmento de Memória), V4 Porão do Coletor (a arena do Carrasco e um nicho secreto atrás da parede rachada) e V5 Ponte Partida (13 telas de vãos, guarita, pilares e a quebra que só a Investida vai passar). Ligadas à Torre do Sino do Santuário pela V1. Arte provisória.
- **Inimigos novos:** o **Vagante Partido** (golpe segurado com tempo sorteado: espere a lâmina e apare; às vezes um segundo corte; recua depois de apanhar duas vezes) e o **Lanterneiro Oco** (joga frascos de óleo que não se aparam e deixam o chão em chamas; foge de perto).
- **O Carrasco**, mini-chefe do porão: machado segurado, varredura rápida e baixa, agarrão se você ficar colado e, na metade da vida, o machado na corrente. Vencido, deixa a **Chave do Elevador** (liga o elevador da Fenda Leste) e abre a câmara da pedra.
- **A Vila fecha as portas:** as janelas fecham em onda quando você chega; atrás de algumas portas dá para **Escutar** os moradores. Na quebra da Ponte a câmera mostra o outro lado.
- **Arte da Vila (dev):** fundos em camadas (fora, capela e porão), terreno próprio, fachadas que fecham em onda com a arte pintada, capela (altar, bancos, sino), porão (caixas, correntes), decoração das ruas e o ícone da Chave do Elevador. Recorte e montagem: `tools/levels/vila/process_vila_art.py` e `make_vila_backdrops.py`.
- **Menos neblina e ventania:** a neblina da Vila ficou bem mais fraca; nas salas abertas, de 9 a 18 s, uma rajada levanta um véu de poeira, fios de areia e pó (`VilaWindGust`).
- **Vagante Partido e Lanterneiro Oco com arte própria:** folhas `vila_partido_sheet.png` (andar, aviso e o aviso SEGURADO tremendo, golpe, segundo corte, recuo com fumaça, dano, morte em cinzas, atordoado e misericórdia; da altura do player) e `vila_lanterneiro_sheet.png` (curvado, com a lanterna acesa: acende o frasco na lanterna e arremessa, golpe de lanterna, e na morte a lanterna fica no chão e apaga). O frasco gira no ar e o fogo no chão agora é pintado: o frasco quebra e as chamas ficam em laço. Tudo gerado por `tools/levels/vila/process_enemy_art.py`; foto das poses no jogo com `shot_enemies.gd`.
- **Música da Vila:** "Medieval: The Bard's Tale" (RandomMind, CC0), camponesa e melancólica, baixa por trás do vento (`vila_bardo.ogg`). **O Carrasco luta sem música** (decisão do dev): ao acordar a música some e ficam as correntes; ela volta quando ele cai.
- **Correções do primeiro teste do dev:** o frasco do Lanterneiro atravessava o chão e só deixava fogo quando acertava o player (agora um raio entre um quadro e outro acha o chão); a casa do terraço B ganhou o degrau do lado oeste (a parede de 4 tiles não se pulava na volta para a V1); a voz da família saiu do ar e foi para a porta da casa dela.
- **Revisão da V1 e da V4 (peças de lado e encaixadas):** a muralha virou o portão pintado com ameias (sem as colunas das Ruínas) e o adarve ganhou a face própria; a torre de vigia é a arte de madeira, com a colisão nas tábuas desenhadas (3,0 / 5,5 / 8,1 tiles e a cabine); no porão, o terreno escureceu para o tom do fundo e os portões viraram a grade de ferro (desce quando o Carrasco acorda); a lanterna da frente saiu das salas abertas (pendia do céu).
- **O Carrasco ganhou a arte final** (21 animações, K2–K20): anda com o machado no ombro, ergue e segura tremendo, crava o machado e o arranca do chão, varre rente ao chão, agarra, gira e arremessa o machado pela corrente e o puxa de volta mão sobre mão; cai de joelhos atordoado, tomba na misericórdia e vira cinzas ao morrer. Na metade da vida ele para um instante, ajoelha e solta a corrente (a fase 2 agora se anuncia).
- **Casas no nível da rua:** as peças atrás do terreno (fachadas, casa do Coletor, portas) afundam um pouco na calçada (`BACK_SINK` + a sobra de cada arte abaixo da base da parede, `ART_FOOT`): pareciam equilibradas em cima do muro; a casa do Coletor flutuava ~20 px.
- **Casa do Coletor em vez da boca do porão:** a rua da Âncora não tem mais buraco. Entra-se no porão pela porta arrombada da casa do Coletor ("Entrar") e volta-se pela escada no alto do poço ("Subir"), num patamar com a porta de madeira (`VilaPassage`).
- **Armas como dados (`WeaponData`):** a Espada Longa Cinzenta virou o primeiro arquivo de arma (`data/weapons/espada_longa_cinzenta.tres`); o combate, o parry e a misericórdia leem a arma equipada (com a espada, tudo igual). A Âncora ganhou **Arma**: a lista das formas que o eco lembra, com dano, postura e stamina; escolher troca e salva. A arma vai no save (saves antigos ficam com a espada).
- **O Machado de Ásper:** atrás do Carrasco, na pedra. Com ele vivo, só dá para **Olhar**; depois, **Puxar**: a pedra treme e racha, o machado sobe e entra no eco, e a tela de **NOVA ARMA** avisa que a troca é na Âncora. Na volta a pedra está vazia. Com o machado: dois golpes largos (o 2º volta pelo outro lado), preparo curto em que golpes leves não te tiram do golpe, pesado que afunda no chão e solta uma onda curta, 2,5× a postura da espada, parry mais justo que quebra mais postura, quique mais alto, e parede rachada abre num golpe. Escala com Força. Arte do player com o machado: o Eco-Vagante segura o machado espectral em tudo (parado, correndo, pulando, dash, magia, cura, descanso, dano e morte), com golpes próprios: dois golpes de lado (o 2º volta pela diagonal), para cima, para baixo e o quique, o pesado que crava no chão, o parry com o cabo e as misericórdias. Ícone novo (o machado de ferro e madeira) e o emblema espectral na tela de NOVA ARMA. Misericórdia contra inimigo grande com o machado: salta e crava no elmo. Sons próprios: o golpe corta o ar mais grave e lento, e o acerto é um baque seco de ferro em madeira. Na tela de nova habilidade/arma, um nome comprido não é mais riscado pelos traços dourados.
- Testes novos: `tests/vila_route_check.gd`, `tests/vila_carrasco_check.gd`, `tests/enemy_rhythm_check.gd`, `tests/vila_wind_check.gd`, `tests/weapon_check.gd`.
- **Caminhos de volta e névoa da Ponte (`feat/vila-dalia`, 18/12):** na V1, o adarve virou passarela sobre uma **poterna** de 4 tiles livres (`VilaPoternaArch`, com prompt P2b em `prompts_arte_vila.md`) e o plinto da torre de vigia passou a `one_way_collision`, permitindo voltar pelo portão aberto até a Torre do Sino; na V5, a guarita ganhou beirais espelhados na face esquerda e o vale desligou o Fogo do Abismo (`KillZone.fire = false`, só névoa escura). `tests/vila_route_check.gd` agora testa também toda a volta até a Torre do Sino.
- **Arco da Dália ("A xícara a mais"):** arco curto em 5 etapas (`VilaDaliaDoor`, `VilaCaixa17`, `data/talks/dalia.tres`, falas `vila_dalia_*`). Depois do encontro e de vencer o Carrasco, ela pede para olhar a **Casa 17** no porão; a caixa 17 em V4 libera o **Cavalinho de Madeira** (item `KEY` com ícone 64×64 recortado de `caixa_17.png`, em `ItemCatalog.ORDER`); na porta em V2, "Deixar na soleira" consome o item (`gone_flag`) e, ao sair de V2 e voltar, marca `dalia_desfecho` (laço para os finais), entreabre a porta com luz quente e duas xícaras em pé (provisório em código + prompt P1c) e troca a fala. Teste novo: `tests/vila_dalia_check.gd`.
- **Acabamento e atmosfera viva:** lampiões da Vila (`lampiao_poste.png`), lanternas de parede e fitas que balançam ao vento (`VilaSway`, também nas correntes do porão), poeira ao bater das venezianas (`VilaShutters`), pulso suave de vela na janela acesa e na fresta da Dália, e gotas de umidade lentas no porão.
- **Mais inimigos e Mariposas:** 9 novos posicionamentos nas 5 salas — Lanterneiro Oco em cima da cabine da torre de vigia da V1, 3 novos Vagantes Partidos (terraço B da V2 e dois trechos longos da V5) e 5 Mariposas de Cinza (`enemy_moth.tscn`) perto das janelas acesas, capela, torre do sino e pilares da Ponte.
- **Equilíbrio entre armas:** `WeaponData` ganhou `mercy_multiplier` (padrão 2,5) e `enchant_flat_scale` (padrão 1,0) para equilibrar Espada, Machado e futuras Lâminas Gêmeas; o **Machado de Ásper** foi calibrado para `1,45×` de dano (era 1,8×), postura `24` (era 30), stamina `22/34` (era 20/30), misericórdia `2,0×` e sebo `1,4×` — mantendo impacto, alcance e quebra de postura sem superar a Espada em DPS contínuo e economia de stamina.
- **Carrasco — legibilidade e hitboxes justas (`VilaCarrasco` / `VilaCarrascoVisuals`):** alcances reduzidos e hitboxes encostadas na arte (`chop_range` 68, `sweep_range` 74, `grab_distance` 54; dano, vida e preparos inalterados); rastros pintados (aço frio + fio de brasa do Abismo) desenhados estritamente dentro de cada hitbox (`FxLayer` acima do sprite); animação do agarrão sincronizada com a mão estendida na janela ativa; aviso não aparável trocado do círculo chapado por calor de brasa no sprite + brilho metálico + partículas reais de faísca (`BrasasForja`); corrente da fase 2 redesenhada como corrente forjada em 3 tons com elos alternados, catenária física e faíscas. `tests/vila_carrasco_check.gd` ganhou testes de precisão fora/dentro do novo alcance.
- **Portais com profundidade lateral 3D (`DoorDepth`):** novo nó reutilizável `scripts/world/door_depth.gd` (documentado em `tech_design.md`) com lateralidade 3/4 (`near_side`): o personagem passa pela frente do batente distante, entra na sombra do vão escuro (com espessura interna da parede em perspectiva) e passa por trás do batente próximo. Aplicado nos portões da arena e da pedra (V4), portão da muralha e poterna (V1), porta arrombada da casa do Coletor (V2), escada do porão (V4) e saídas em arco da Capela (V3), sem alterar a mecânica das portas.

#### Cavernas de Cristal (`feat/cavernas`)
- **As 8 salas das Cavernas de Cristal** (K1 Galeria → K8 Descida), geradas por `tools/levels/build_cavernas.gd` a partir dos mapas de `tools/levels/cavernas/`; porta da K1 para a Fenda Leste (entrada `porta_dir`, que o Santuário ainda vai abrir). Cenário desenhado em código (tiles, fundo em camadas, escuridão, cristal que quebra com investida, parede lisa da Garra) e ambiente sonoro próprio.
- **Inimigos:** Golem de Cristal (lento, golpe que prende no chão, costas expostas), Eco Retido (um corte falso antes do verdadeiro: só o verdadeiro se apara) e Prisma Vigia (feixe laranja que quica no teto espelhado; devolve magia).
- **Lapidário** (mini-chefe da Mina): cortes rápidos, estocada que deixa as costas abertas, X segurado (parry atordoa), lascas do teto; a arena tranca.
- **Cristal Vivo** (chefe do Coração Refletido): núcleo fechado que resiste à espada e devolve magia; abre com parry no reflexo do Vagante ou com o chefe atordoado; mão gigante que fica presa no chão, espinhos, feixe; fase 2 com dois reflexos e feixe que quica.
- Recompensa do chefe: **Garra** (tela de nova habilidade), **Fragmento da Chama II** e uma visão curta de 4 quadros.
- Testes novos: `cavernas_rooms_check`, `cavernas_enemies_check`, `cavernas_bosses_check`, `cavernas_route_check` (da porta do Santuário até a arena do Cristal Vivo, e de volta).
- Prompts de arte em três documentos (`docs/05_ai_handoffs/prompts_arte_cavernas_cenario.md`, `prompts_arte_cavernas_inimigos.md` e `prompts_arte_laminas.md`), um prompt por imagem ou tira. O terreno da caverna tem **moldes novos** (`assets/source/moldes/cavernas/`, `tools/levels/cavernas/moldes_cavernas.py`): rocha irregular por dentro das peças, exata nas bordas, com o chão quase reto.
- **Cristais que repetem vozes** (K1, K2, K4, K5, K6, K8): perto deles, um sussurro e uma frase curta, uma vez por visita.
- **Túmulo das Lâminas Gêmeas** (Mina, K2): coberto de cristal até o Lapidário cair; depois, a lápide da aprendiz ("Ler") e as lâminas na laje ("Tomar", com cerimônia). Vão para o save e aparecem no Inventário.
- **Lâminas Gêmeas** (arma, `data/weapons/laminas_gemeas.tres`): tomar no túmulo ensina a arma e abre a tela "Nova arma"; a troca é na Âncora, em Arma. Rápidas e leves: até 5 cortes seguidos (7 de stamina cada, preparo 0,03 s, recuperação 0,15 s; o 5º, 0,35 s), dano 0,55× o da espada, escala com Destreza, 0,35× a postura, alcance curto. O pesado é uma estocada que avança 2 tiles; o dash na recuperação corta a espera; parry 0,14 s que quebra menos postura (o inimigo recupera 30%); pogo mais baixo. Teste novo: `laminas_check`.
- **Arte do Vagante com as Lâminas:** folha própria (`ecovagante_laminas_sheet.png`, montada por `tools/levels/cavernas/processar_laminas_player.py` a partir das tiras do dev): parado, corrida, pulo, dash, magia, dano/morte, cura, descanso, os dois cortes alternando as mãos, para cima, para baixo e pogo, parry e as três misericórdias, a estocada dupla do pesado; e o emblema da tela "Nova arma".
- Compartilhados (mudança mínima): `WeaponData` ganhou `heavy_lunge` e `dash_cancels_recovery`; `CombatCalculator.calculate_parry_posture_refund`; `PlayerCombat` (avanço do pesado, `on_dash_started`), `PlayerDash` avisa o combate, `PlayerParry` devolve a postura (parry fraco), `player.gd` aplica o avanço.
- **Garra no player:** no ar, encostado numa parede lisa e segurando a direção dela, o Vagante agarra (fica de costas para a parede) e escorrega devagar; o pulo da parede gasta a stamina do pulo normal e empurra para longe. Segurando para a parede, ele volta e agarra mais acima; segurando para o outro lado, vai para a parede da frente. Parede comum não agarra. Sem stamina, só escorrega (as vigas das subidas longas são o descanso). Teste novo: `garra_check` (sobe da arena do Cristal Vivo até as Criptas, a chaminé da K1 até o Fragmento, a alcova e o alto da K3, a torre do Salão das Ruínas). Compartilhado: `PlayerClaw` (`scripts/player/player_claw.gd`, criado no `_init` do player como as armas), `player.gd` (chama a Garra antes do pulo, o empurrão manda um instante na velocidade, não vira agarrado) e `PlayerJump.began_rising()`.
- **K3 (Poço) acertado para a Garra:** as duas pedras salientes (blocos de 4 linhas grudados nas paredes lisas) bloqueavam a subida; viraram vigas atravessáveis de uma linha (linhas −24 e −38), que se atravessam subindo e servem de descanso. A parede lisa da esquerda, antes fora de alcance, agora se alcança: um degrau de pedra no chão (2 linhas, ao lado da porta da Mina) leva a uma viga presa no batente da porta, que ficou liso.
- **Pose do Vagante agarrado na parede** (tiras G1–G3 do dev, espada, machado e Lâminas): ao agarrar, um quadro de impacto (encolhido, garra cravada acima do ombro) e depois dois quadros escorregando em laço; ao largar volta à animação do ar. Linha nova `cling` no fim das três folhas (`tools/levels/cavernas/processar_garra.py`; a ponta da arma que passava da célula é cortada). Compartilhado: `WeaponData.cling_frames` (espada 114–116; machado e Lâminas 120–122, porque as folhas deles têm a linha `attack_2` a mais), `sheet_rows` 20→21 no machado e nas Lâminas, `vframes` 19→20 no `Sprite2D` do `player.tscn`, sinal `released` no `PlayerClaw` e as animações `cling`/`cling_loop` no `PlayerVisuals`. Testes `heavy_attack_check`, `weapon_check` e `laminas_check` atualizados para as linhas novas; `garra_check` confere a pose.
- **Parede lisa das Cavernas com arte** (P1 do dev): 8 lajes de pedra cinza polida com três riscos de garra, uma sorteada por célula (`tools/levels/cavernas/processar_parede_lisa.py` → `assets/tilesets/cavernas/cavernas_parede_lisa.png`; `CavernasTileArt.smooth_sheet`). Primeira tentativa de integrar (o dev achou que ainda parecia colada): o jogo escurece e esfria as lajes (`smooth_tint`), não desenha a moldura chanfrada de cada uma (`smooth_inset`, a parede vira uma superfície contínua) e troca o contorno preto por uma sombra onde ela encosta na rocha e um traço fino onde dá para o ar. **Agora a parede lisa é o próprio terreno da sala com os riscos de garra por cima:** os riscos são recortados das lajes do dev (`<área>_parede_lisa_riscos.png`, transparentes, mais escuros que na arte) e a face que dá para o ar ganha um brilho leve de pedra polida; as lajes inteiras ficam como alternativa (`smooth_scratches` vazio). **Salão das Ruínas:** a torre lisa ganhou a arte das Ruínas (P2, mármore do templo, um pouco mais escuro que a arte), com mudança mínima na cena (um recurso e duas propriedades no `TravaLisa`; o `build_ruinas_v2.gd` faz o mesmo). A da Vila (reboco de cal encardido) já está cortada em `assets/tilesets/vila/vila_parede_lisa.png`, para quando uma sala da Vila tiver parede lisa (basta pôr no `smooth_sheet`). A do Santuário (calcário branco com filete dourado) está só como original em `assets/source/parede_lisa/` (a área é do chat A).
- **Corrigido:** a Elowen da biblioteca do Santuário aparecia no Salão dos Espelhos (K6) desde o começo do jogo: o lugar dela lá usava o id `elowen`, que o `NpcSpot` preenche com a cena do Santuário. O lugar agora é `elowen_espelhos` (vazio até a etapa 4); o `cavernas_rooms_check` confere que os três lugares de NPC das Cavernas ficam vazios.
- **Lugares das quests nas Cavernas (aprovados pelo dev):** o cristal escondido da Nara fica na alcova alta do K3, que só se alcança com a Garra (`Decor/LugarCristalNara`, um `Marker2D` no grupo `lugar_quest`; o chat A põe o cristal e a voz). O 2º lugar do Cálamo é o alto da Descida Fria, no K8 (`NpcSpot` `calamo_descida`, vazio), e logo depois de onde ele para, no fundo, fica a marca torta da Lira (`LiraMark` `lira_marca_4`, etapa 4 do arco dele; já dá para olhar). O `cavernas_rooms_check` confere os três.
- **Cenário das Cavernas com a arte do dev** (D1–D10 e T4, recortados por `tools/levels/cavernas/processar_cenario.py` para `assets/sprites/world/cavernas/`; a linha de chão desenhada é apagada e a base do PNG é o chão): os tufos de cristal sorteiam pequeno, médio ou grande pelo `seed_value` (e o pendurado no teto; no K8 tingidos de azul frio); o cristal que fala troca da arte "calado" para "falando" enquanto a frase está na tela; os pilares do Cristal Vivo (inteiro/quebrado), o portão de cristal (a coluna repetida na largura; ao abrir, o quadro "desfazendo" some) e o túmulo das Lâminas (coberto, aberto com as lâminas na tampa, vazio com a tampa caída; o coberto treme e some ao se partir). Travas: o cristal grosso é um bloco só; o espelho e o gelo, a faixa de 4 células repetida (no gelo, as linhas de dentro espelhadas para não virar listras). Decorações novas: a Mina (carrinho, escora, minério, lanternas), o Laboratório (bancada, frascos, lente, cuba) e as Criptas (caixões de cristal, vaso, atril). Os cristais pendurados da Mina estavam dentro do teto (linha −1): agora na 0. Sem arte, os scripts voltam ao desenho em código.
- **Últimas artes das Cavernas:** o Eco Retido ganhou a tira do corte (linha `cut` na folha: o braço desce no golpe, fica estendido até o eco, e volta no começo da recuperação; a cópia teal repete a tira no eco). O bloco de gelo do fundo do K8 virou uma peça só (`trava_gelo_bloco.png`, esticada como o cristal grosso; gelo de uma linha continua com a faixa do T4). O T2 entrou no terreno: mais 75 formas de peça para o chão, o teto e as paredes variarem (as do fundo do buraco, pintadas um tile acima do molde, ficaram de fora).
- **Garra numa área antiga:** no Salão das Ruínas, uma torre desce do teto sobre a passagem da sacada; a face esquerda é lisa e leva a um nicho com um Fragmento de Memória (só com a Garra).
- **Fundo das Cavernas com a arte do dev** (6 camadas: parede, vazio, cristais, mina, rochas e estalactites na frente). As camadas repetem na horizontal e somem aos poucos em cima e embaixo, então o Poço e a Descida (salas altas) não mostram borda cortada; a mina do meio saiu desfocada e mais escura para não parecer plataforma. Processadas por `tools/levels/cavernas/processar_fundo.py`; originais da 1ª rodada em `assets/source/cavernas/`. Para refazer só o terreno T1 e o portão de cristal (`docs/05_ai_handoffs/prompts_arte_cavernas_refazer.md`).
- **Terreno, plataformas, ícones e visão das Cavernas com a arte do dev:** o terreno usa as peças do T1 que bateram com o molde (51 de 68; a forma vem do molde, então as peças sempre encaixam), com o teal apagado e o miolo em rocha de camadas da amostra, igual em todas as peças (`tools/levels/cavernas/processar_terreno.py`, skin `cavernas` do `RuinTerrainArt`; o tom azulado provisório saiu). A prancha e a viga com escora da mina viram plataforma e beiral. Medalhão da Garra e Fragmento da Chama II novos (`processar_icones.py`); a visão ganhou os quadros 1 a 3 (o 4 continua provisório). Compartilhado: uma entrada nova `cavernas` em `SKINS` de `scripts/world/ruin_terrain_art.gd`.
- **Terreno das Cavernas com a textura da amostra T0:** as peças do T1 agora guardam só a forma (distância até a borda e para onde ela aponta), e um shader (`assets/shaders/cavernas_terrain.gdshader`) pinta por cima três texturas tiradas da amostra, alinhadas ao mundo, sem emenda entre os tiles: a faixa de terra marrom com pedrinhas e veios teal no chão, os estratos de pedra embaixo dele e a rocha da parede nas laterais e no teto. A borda ganha uma linha escura e o miolo afunda no escuro, como na amostra. Nada fora das Cavernas muda (o material fica só no nó `Art` das salas das Cavernas).
- **Rocha do terreno com as amostras soltas do dev** (`assets/source/cavernas/cavernas_rocha_camadas.jpg` e `cavernas_rocha_parede.jpg`, prompts 3 e 4 de `prompts_arte_cavernas_refazer.md`): o miolo do chão usa os estratos e as paredes e o teto usam os blocos com cristais, no lugar dos recortes pequenos da T0. Acabaram as fileiras repetidas e a simetria espelhada; a faixa de terra do chão continua vindo da T0.
- **Golem, Eco Retido, Prisma Vigia e Lapidário com a arte do dev:** as tiras (`assets/source/cavernas/<inimigo>_<ação>_tira.jpg`) viram uma folha por inimigo (`assets/sprites/enemy/cavernas_<inimigo>_sheet.png`, gerada por `tools/levels/cavernas/processar_inimigos.py`, que também escreve o índice `scripts/enemy/cavernas_sheets.gd`). Nova base `CavernasSpriteVisuals`: escolhe o quadro pelo estado da IA e cuida de morte, atordoado e "levou golpe" para os quatro. Os avisos que a arte não mostra continuam em código (arco e cópia do eco no Eco Retido, anel do alcance do pulso no Prisma). Os quatro passam a tocar a animação de morte em vez de ficarem translúcidos (`fade_on_death = false`). Falta a tira do corte do Eco Retido (2.3): até ela chegar, o corte usa o quadro de flutuar + o arco.
- **Lapidário exposto** com a tira nova: curvado depois da estocada, costas à mostra e lâminas caídas (o prompt 4.9 foi reescrito).
- **Cristal Vivo com a arte do dev:** corpo inteiro, rachado (fase 2) e quebrado (vencido); núcleo fechado, aberto e atordoado por cima do buraco do corpo; mão com as tiras de seguir, avisar (pontas laranja), bater e ficar presa. Recortes e escala em `tools/levels/cavernas/processar_cristal_vivo.py`, que escreve o encaixe em `scripts/enemy/cavernas_cristal_vivo_art.gd`.
- **Lâminas Gêmeas no túmulo** com a arte A3 (`tools/levels/cavernas/processar_laminas.py`), no lugar dos traços; **visão das Cavernas com o quadro 4** ("Um de nós não soube mais parar").
- **Ícone das Lâminas Gêmeas** com a arte do dev; **prompts das Lâminas refeitos no mesmo fluxo do Machado** (`docs/05_ai_handoffs/prompts_arte_laminas.md`): emblema da tela "NOVA ARMA", ataques gerados do zero (LX1–LX8; o combo de 5 alterna duas tiras, como o machado alterna `attack` e `attack_2`) e movimento editado das tiras da espada (LM1–LM8).


### Added
- **Sala 7 das Ruínas (Âncora do Colosso) revisada:** no fim da sala, sobre o antigo poço, um **piso selado com runas** (`SealedFloor`, `scripts/world/sealed_floor.gd`): pisar ou dar pogo nele mostra "Runas firmes: o golpe não basta" e a pedra responde, mas não quebra (o pogo quica; `required_ability = &"queda_colosso"` já preparado, por enquanto nunca abre; o atalho para a sala 3 continua fechado). **Antessala do chefe** (colunas 58–64): luz fria azulada, cinza caindo, entulho e armas quebradas cravadas no piso (`BrokenWeapons`) e um tremor leve na entrada, uma vez por visita (`TremorZone`). **Combate:** uma Mariposa paira sobre o fosso 2 e o Oco do bloco alto foi para a coluna 39, longe da beirada da queda (nenhum inimigo a menos). **Segredo:** a beirada alta à esquerda (sobe-se do degrau de pedra) encosta numa parede falsa; atrás, num nicho, uma lápide com o aviso sobre o Guardião (`data/lore/ruinas_guardiao_aviso.tres`), sem luz nem brilho entregando. **Marco:** o rosto de um colosso meio enterrado no bloco alto, no fundo.
- **Sala 8 das Ruínas (Arena do Guardião) revisada:** a luta e os números do chefe são os mesmos; muda o que está em volta. **Entrada:** o Guardião começa **ajoelhado entre as duas estátuas**, parado, em cor de pedra, com poeira caindo dele ("ele não dorme, só espera"). Ele nota o player de longe, mas só **levanta quando o player chega a 300 px**: dá para vê-lo ajoelhado na tela antes. Ao acordar: tremor, a pedra vira armadura com um clarão teal, ele levanta (1,4 s, sem golpe e sem levar dano) e a barra de chefe aparece. **Tranca:** uma grade de ferro desce na porta da esquerda quando ele acorda e sobe quando ele cai (a mesma do Carrasco, `VilaArenaGate`); se o player morre, a sala volta aberta. **Arena que reage** (`GuardiaoArena`, só visual e som): o chão tem um medalhão de runas gasto e riscos de lâmina (`ArenaFloorMarks`); quando a investida acaba na parede, as lajes das correntes tremem e cai poeira do teto; na **fase 2** o céu escurece, começa a cair cinza e os olhos das estátuas acendem teal. **Depois da vitória:** a cinza para, o céu clareia, o estandarte do meio cai, um facho de luz entra pela fresta do teto e a **glaive do Guardião** desce e se crava no centro da arena ("Ler": `data/lore/ruinas_glaive_guardiao.tres`, rascunho). Voltando à sala, ela está assim, quieta. **Teaser:** uma sacada quebrada no alto da parede direita (linha -5; subiu da -3 porque dava para chegar quicando no Guardião) com um **Fragmento de Memória**, à vista e alcançável só com o **Pulo Duplo** (Pântano).
- **Repaginada do som, etapa S1 (pedido do dev):** a **bíblia de som** (`docs/03_art_animation/audio_bible.md`) com o levantamento de todos os sons (62 de 84 eram sintetizados, vários reaproveitados entre inimigos e chefes), a identidade por área e por inimigo, regras para inimigo novo e as etapas S1–S5; e os **prompts** de música para o Gemini (tema do Eco, Cavernas, Lapidário, Cristal Vivo, Carrasco, Pântano e Vale) e de efeitos para IA (cerimônias e vozes de chefe) em `docs/05_ai_handoffs/prompts_audio.md`. **Cada inimigo e chefe da Vila e das Cavernas agora tem os próprios sons**, montados de gravações CC0 (`tools/audio/build_rec_enemies.py`): o Vagante Partido treme a lâmina no preparo; o Lanterneiro destampa e acende o frasco, que quebra em vidro e fogo; o Carrasco bufa, racha a pedra e tem despertar e morte próprios; o Eco Retido suspira e o eco do corte é o mesmo som, abafado e invertido; o Prisma carrega um tom de vidro que sobe; o Golem range e desmorona; o Reflexo estilhaça; o Lapidário saca e corta com lâminas finas; o Cristal Vivo desperta, racha na troca de fase e se desfaz em cascata de vidro; a Mão de Cristal range antes de bater. Ninguém morre mais com o som do Oco, e o Guardião e o Carrasco deixaram de tocar a morte do Oco por baixo da deles. O `audio_check` confere isso.
- **Cura híbrida (Fase 2 das diretrizes Hollow Knight):** cada Lasca de Âmbar agora cura **30% da vida máxima** (102 no começo, antes 150) e leva **0,9 s** (antes 0,45 s; a animação acompanha). E as lascas **voltam lutando**: todo dano causado a inimigos enche a próxima lasca gasta (15 golpes leves da espada = 1 lasca, contado em dano, então vale igual para machado e lâminas; magia conta metade; parry dá um golpe de bônus; o golpe de misericórdia conta inteiro). Um tubinho de âmbar ao lado das lascas, na HUD, enche enquanto você bate e pisca com um som quando a lasca volta. Boneco de treino, sinos e paredes não contam. A carga passa de sala e some ao descansar. Teste novo: `tests/amber_charge_check.gd`.
- **Dano por faixa (Fase 1 das diretrizes Hollow Knight):** cada inimigo declara a faixa da área (`tier`: F1 Ruínas, F2 Santuário/Vila/Cavernas...) e o papel (`threat`: fraco, comum, forte, chefe), e o dano dele sai da meta de **golpes para morrer**. Nova tabela `DifficultyTiers` (`scripts/systems/difficulty_tiers.gd`) e `CombatCalculator.enemy_damage(faixa, classe, peso)`. Ruínas: Oco 40 → 49, Mariposa 30 → 38 (Guardião sem mudança). Vila e Cavernas (F2) bem mais perigosas: Partido 77, Lanterneiro 77 (frasco 61), Carrasco 83–110, Eco Retido 77/61, Prisma 61/46, Golem 92/55, Reflexo 77, Lapidário 55–110, Cristal Vivo 74–92; as mariposas da Vila dão 58. Tabela completa na seção 4.6 das diretrizes. Teste novo: `tests/difficulty_check.gd`.
- **Diretrizes "Hollow Knight"** (`docs/01_game_design/diretrizes_hollow_knight.md`, decisões do dev em 21/12): o que faz o HK ser amado, pilar por pilar, e como entra no Ecos do Abismo. Inclui a meta de **golpes para morrer** por faixa do jogo e o dano-alvo dos inimigos (com a auditoria dos atuais), a **cura híbrida**, a **Sombra do Eco que luta**, as **corridas até o chefe**, os **perigos** por área (com os cristais que caem), a **vida com retorno menor** e os **Fragmentos de Casca**, checklists de sala, inimigo, chefe e área, e o plano em 7 fases (no backlog). Ligado ao `CLAUDE.md`, ao `chat_protocol.md`, aos prompts dos chats do Pântano e do Vale e ao GDD (4.1, 7.1, 7.4). **Prompts de arte da Sombra do Eco** em `docs/05_ai_handoffs/prompts_arte_sombra.md`. Depois, mais pesquisa (entrevistas da Team Cherry, análises de mapa, chefes, movimento e trilha): pilares 1.16–1.26 (controle total, mundo que se anuncia, liberdade para não travar, confiar no jogador, ataques legíveis, chefes reativos × proativos, escala, música com temas que voltam, "Escuta", recompensas que se encaixam, fim de jogo), a **build mágica** (seção 13: Sede da Lâmina e a família de Memórias de apoio à magia) e a lista de referências.
- **Sala 9 das Ruínas (Câmara da Visão) revisada:** **Altar do Colosso Veloz:** o bloco liso virou um altar com degrau, com runas entalhadas (a do avanço, ">>" num anel) que acendem em teal quando o player chega perto (`ColossoAltar`). O Dash fica no topo. **Visão no lugar certo:** ela não toca mais na entrada; toca quando a tela de "Nova habilidade" do Dash fecha (a memória vem com o poder). No fim da visão, os olhos da estátua acendem e um **eco do Colosso** faz o pulo + dash do altar até o beiral da direita, mostrando o caminho. **Subida que ensina:** do chão o beiral da direita (linha 0) é alto demais; do altar, só com pulo + dash (vão de 7). Errar só faz cair no chão. Depois, um beiral de uma via sobe ao poço do Santuário (linha -3; quem desce do Santuário pousa nele). **Segredo:** um beiral alto na parede esquerda (linha -2), a 5 tiles do altar e 2 linhas acima, só com pulo + dash; nele, uma parede falsa com o véu de tijolos e, atrás, a lápide "Marcas de Corrida" (`data/lore/ruinas_corrida_colosso.tres`, rascunho). `VisionTrigger` ganhou `starts_on_touch`/`play()` e `AbilityPickup` o sinal `ceremony_finished`.
- **Cavernas K5 (Criptas): dava para ficar preso no chão da direita.** Quem descia da cripta 3 para o chão da direita só podia seguir pelo poço do chefe (a cripta tem 6 tiles; o pulo, 3,5). Uma cripta empilhada nova (cols 36–38, 3 tiles) encostada nela deixa voltar em dois pulos. O depósito de Eco da K5, que estava enterrado na cripta 2, foi para cima dela. O `cavernas_route_check` agora faz a volta.
- **Arco do Cálamo, etapas 1 e 2 (as marcas da Lira)**: um círculo com uma flecha, riscado na pedra, na **sala 9 das Ruínas** (na pedra do pedestal, a flecha aponta para o poço de luz) e no **fundo da Fenda Leste** (na parede, depois de onde ele voltou). Com E ("Olhar") a marca fica no save. Depois do aprofundamento, o Cálamo fala de cada marca achada, na ordem, e anota o lugar no mapa dele ("Ela passou daqui. Eu não." / "Ela foi mais um pouco. Só um pouco."). Quem achou a marca antes não perde nada. Teste novo: `tests/lira_marks_check.gd`.
- **Fenda Leste revisada e o pergaminho na Torre do Sino** (pedido do dev): o **Pergaminho Selado** saiu do fundo da Fenda e fica agora na **Torre do Sino**, no lance logo depois do vão que pede o Dash, com velas acesas ao lado (um escriba do Conclave o largou com pressa). Quem já tinha pego não vê outro. Na Fenda, o **alçapão** do teto finalmente aparece: a placa "Não abre deste lado" falava de uma porta fora da tela; agora a câmera sobe um pouco embaixo dele e a laje com o selo da Lótus fica à vista. A Fenda continua como teste de Dash, com beiradas quebradas e vento subindo do fundo. A Elowen comenta que o pergaminho "veio da torre".
- **Arco da Elowen, etapas 1 e 2 (preparadas)**: as falas do pedido do frasco, a reação à água e as conversas do frasco guardado, os itens e a água parada (`StillWater`) estão prontos, mas a água fica no **Pântano** (fonte da velha academia dos Oráculos) e o pedido só entra no jogo quando a área existir. A sala 7 das Ruínas **continua fechada** (a reabertura de 17/12 foi desfeita). O construtor de salas aceita `ONLY_ROOMS` para gerar só algumas.
- **Aprofundamento com condições** (roteiro, 3.7): a camada mais funda de cada NPC agora pede um marco da história além das três conversas curtas. Cálamo: vencer o Guardião. Elowen: entregar o Pergaminho Selado. Liriel: ter ouvido o Cálamo falar da irmã. Nova marca `guardiao_vencido` (saves antigos com o Guardião vencido ganham a marca ao carregar). Itens novos das próximas sidequests, ainda sem jeito de pegar no jogo: Frasco de Cristal, Frasco com Água Parada e Cinza do Incensário (ícones provisórios).
- **Conversas por fase**: Liriel, Elowen e Cálamo passam a ter conversas que se abrem com a história (`NpcTalks`, `data/talks/<npc>.tres`). Conversa ainda não ouvida vem primeiro; depois, todas em roda. Quem volta para conversar com eles e ouve as três conversas curtas abre uma camada mais funda: a vela da Liriel, a venda da Elowen, a irmã do Cálamo (duas falas novas de cada). Conversas ouvidas vão para o save. Teste novo: `tests/npc_talks_check.gd`.
- **Roteiro do subtexto** (`docs/01_game_design/roteiro_subtexto.md`, proposta): o coração narrativo do jogo em cinco arcos de personagem (Cálamo, Liriel, Elowen e dois novos, Oziel e Ilma), cada um com falas de encontro, aprofundamento e desfecho; mecânicas discretas (a névoa que os laços aliviam, o Rito do Alívio, o Eco Distorcido, o sino tocado por alguém) e as decisões que ficam com o dev.
- **Guia de escrita** (`docs/guia_de_escrita.md`): o tom poético do jogo (frases curtas, uma imagem por frase, lacunas), o que fica sempre claro (efeitos, dicas, onde ir), o vocabulário recorrente (eco, névoa, abismo, peso, silêncio, água parada, luz), a voz de cada personagem, o que é proibido escrever e exemplos. Base para reescrever os textos em lotes.
- **Inventário v2 concluído** (passo 5, documentação): `tech_design.md`, `inventario.md`, backlog e CLAUDE.md descrevem a tela nova, a bolsa e o cinto; README reescrito com o estado atual do jogo.
- **Inventário v2, passo 4 (tela nova)**: abas **Consumíveis · Memórias · Objetos · Habilidades · Mapa** (F / R no teclado, RB / LB no controle). Grade de ícones com a quantidade e, ao lado, nome, tipo, descrição e lore. Na aba Consumíveis dá para montar o cinto em qualquer lugar: E (ou J, Espaço, Enter / A) põe no 1º espaço vazio ou tira; com o cinto cheio, ← / → escolhe o espaço a trocar. A Lasca de Âmbar fica sempre em primeiro. A aba Mapa fica em branco ("Você ainda não tem nenhum mapa.") até o Cálamo dar o primeiro mapa. O direcional do controle não troca mais de aba: anda na grade. Teste novo: `tests/inventory_screen_check.gd`.
- **Inventário v2, passo 3 (cinto equipável)**: o cinto tem 5 espaços escolhidos pelo jogador; o âmbar começa no 1º e pode sair; comprar equipa sozinho se houver espaço; F gira só pelos equipados; item que acabou fica no espaço e o giro pula. Com o cinto vazio, Q não faz nada e a HUD fica vazia. A tela para equipar vem no próximo passo.
- **Inventário v2, passo 2 (bolsa)**: autoload `Inventory` guarda as quantidades de consumíveis e do Âmbar de Colosso, com o sinal `changed`. Save versão 3 (`"inventory"`); saves da versão 2 abrem e são convertidos. Nada muda para o jogador.
- **Inventário v2, passo 1 (dados)**: todo item tem categoria (Consumível, Objeto, Habilidade...) e limite; os consumíveis viram um tipo de item; `ItemCatalog` lista os itens por aba. Itens novos para a aba Objetos: os dois mapas do Cálamo e o Pergaminho Selado (somem/aparecem pelas marcas da história). Nada muda no jogo ainda.
- **NPCs cumprimentam antes do menu**: Liriel, Elowen e Cálamo dizem uma fala curta (4 por NPC, uma por visita) no alto da placa; as opções entram depois, em cascata (E pula a fala).
- **Telas animadas** (`UiAnim`): menu de NPC, conversa, loja, pausa (e Som) e inventário/mapa aparecem com fade e um deslize curto para cima; listas entram em cascata; ao fechar, todas somem descendo (na pausa e no inventário o jogo volta na hora, a tela termina de sumir por cima).
- **Cálamo: "nada à venda"**: depois de dar os mapas, falar com ele abre o mesmo menu da Liriel e da Elowen (Conversar / Comprar / Sair). Conversar repete as conversas curtas; Comprar dá a fala "Ainda não comecei nenhum outro. Volte quando eu tiver criado coragem." (`calamo_nada_a_venda`). A loja de mapas de verdade entra com a Vila.
- **Arte de verdade dos ícones da loja**: Luz Reconfortante, Lâmina Sagrada, Agulhas de Cristal, Sebo Consagrado, Sebo de Lampadário, Gume de Eco, Leque de Eco e Dardo Errante trocam os provisórios, e a agulha arremessada ganhou sprite pintado. Novo comando `python3 tools/art/process_art.py loja` (recorte para fundo liso cinza, que deixa o brilho semitransparente); `placeholder_icons.py` não sobrescreve mais esses.
- **Arcanas da Elowen e o pergaminho da Fenda** (proposta aprovada):
  - **Leque de Eco** (450 Eco, INT 12, 30 de mana, 1 espaço): três dardos menores saem em leque (para cima, reto, para baixo). Pega inimigos no alto e no chão; de perto, os três acertam o mesmo alvo.
  - **Dardo Errante** (600 Eco, INT 16, 32 de mana, 2 espaços): um dardo mais lento que faz a curva atrás do inimigo mais perto à frente. Só aparece na loja depois do **Pergaminho Selado**, escondido no fundo da Fenda Leste, ao lado da lápide. Ao levar o pergaminho, a Elowen comenta uma vez e o Dardo Errante entra na loja.
  - Ícones provisórios. Teste novo: `tests/arcana_check.gd`.
- **Cinto de consumíveis** (proposta aprovada): **Q / X** usa o item escolhido e **F / direcional ← →** troca. A Lasca de Âmbar é sempre o primeiro item; depois vêm os consumíveis que você tem (até 4 no total). Acabou um consumível, o cinto volta ao âmbar. A HUD mostra o ícone e a quantidade do item escolhido, com a tecla de trocar ao lado. Os consumíveis não voltam ao descansar e não somem ao morrer; vão no save.
  - **Agulhas de Cristal** (Elowen, 15 Eco cada, até 10): arremesso reto, 18 de dano físico, sem mana.
  - **Sebo de Lampadário** (Elowen, 150, até 3) e **Sebo Consagrado** (Liriel, 150, até 3): 30 s com +12 de dano mágico / sagrado por golpe, sem pedir atributo.
- **Loja da Sábia Elowen**: Gume de Eco (500, INT 12, 25 de mana: a espada ganha dano **mágico** por 20 s, 20% do golpe + INT × 0,5), Agulhas de Cristal e Sebo de Lampadário. Na loja, consumíveis se compram um por aperto, sem confirmação. Ícones provisórios. Teste novo: `tests/belt_check.gd`.
- **Loja da Irmã Liriel** (proposta aprovada pelo dev): depois do primeiro encontro, falar com ela abre **Conversar / Comprar / Sair**. Na tela de compra aparecem os ritos com preço em Eco, a descrição e o aviso do requisito; comprar pede confirmação (aperta duas vezes). O que você compra vira Memória: equipe numa Âncora de Eco.
  - **Luz Reconfortante** (350 Eco, FÉ 12, 20 de mana): cura 60 de vida aos poucos, em 6 s, com faíscas âmbar subindo do corpo. Dá para lutar enquanto cura.
  - **Lâmina Sagrada** (500 Eco, FÉ 12, 25 de mana): por 20 s a espada solta faíscas branco-douradas e cada golpe ganha dano **sagrado** (20% do golpe + FÉ × 0,5). Fere inimigos imunes a físico.
  - Os dois efeitos passam de uma sala para outra e acabam ao morrer. Ícones provisórios (prompts em `docs/05_ai_handoffs/prompts_arte_loja.md`). Teste novo: `tests/shop_check.gd`.
- **Tipos de dano e afinidade dos inimigos** (proposta aprovada pelo dev): todo golpe agora tem tipo (físico, mágico ou sagrado) e cada inimigo pode ser fraco (× 1,5), resistente (× 0,5) ou imune (× 0) a cada tipo. Dá para ouvir e ver: fraqueza faz faísca maior e um som mais fundo; resistência, faísca menor e som abafado; imune, um "tinido" seco com faísca cinza, sem dano e sem recuo. Os inimigos de hoje continuam neutros (nada muda no jogo atual); os novos já nascem com afinidade. O golpe de misericórdia ignora a afinidade. Teste novo: `tests/damage_types_check.gd`.
- **Sinos que tocam** (ideia do dev): a sineta pendurada e o sino grande da Torre balançam, e o sino caído da Fenda treme, quando acertados com a espada ou com magia, cada um com o seu som (sintetizado: `python3 tools/audio/gen_sfx.py sinos`). O golpe para baixo quica neles. Só enfeite: não dá Eco. Teste novo: `tests/bell_check.gd`.
- **Troca de música sem corte** (pedido do dev): ao mudar de área (ou do título para o jogo salvo noutra área), a música nova entra enquanto a velha sai, durante uns 6 s, sem o "buraco" de silêncio no meio. O vento continua de uma área para a outra sem recomeçar, e as gotas da masmorra saem devagar ao subir para o Santuário.
- **Vida no ambiente do Santuário**: as velas e os lampiões estão acesos e as chamas tremem, com um brilho quente em volta. Mariposas voam em volta das luzes e se espalham quando você chega perto. Nos fachos de luz flutua poeira dourada. Com a Liriel na Capela, as velas do altar ficam acesas. As Ruínas não mudaram. Teste novo: `tests/santuario_life_check.gd`.
- **Liriel e Elowen no Santuário** (arte do dev, 17/12): a Irmã Liriel reza ajoelhada diante do altar da Capela e a Sábia Elowen lê ao lado do atril. Quando você chega perto, Liriel se levanta e Elowen fecha o livro; com E / Y elas conversam (encontro + três conversas curtas cada). Quando você se afasta, voltam a rezar e a ler. As lojas vêm depois. Teste novo: `tests/sanctuary_npcs_check.gd`.
- **Cálamo com visual novo**: capuz, óculos redondos, capa cinza e a lanterna da Lira no cinto, no estilo escuro do jogo. A arte antiga ficou em `assets/source/calamo/v1/`.
- **Liriel, Elowen e o novo Cálamo (preparação)**: prompts de arte em inglês (`docs/05_ai_handoffs/prompts_arte_npcs_santuario.md`), com o diagnóstico do Cálamo (limpo e marrom demais; o novo tem capuz, óculos trincados e a lanterna da Lira no cinto). Conversas de Liriel e Elowen já escritas em `data/dialog/` (encontro + 3 cada). Elas entram na Praça quando a arte chegar.
- **Anotações do Cálamo no mapa**: com os mapas dele, aparecem frases escritas à mão nas margens (dez, nas Ruínas e no Santuário): avisos, lembranças da Lira e a Fenda onde ele não teve coragem de entrar. No zoom "área" a letra fica pequena (ou só o ícone de nota); no zoom "mundo" somem.
- **Música do Santuário** (escolha do dev, 16/12): "Cathedral in the forest", de congusbongus (CC0), no lugar da música das Ruínas. No Santuário fica só o vento, sem as gotas da masmorra nem os sussurros. "Wendale Abbey" e "Dark Shrine Loop" ficaram guardadas para um chefe melancólico ou uma área que incomode (`assets/source/musica_futura/`).
- **Santuário das Almas** (o hub), salas S1–S5 com arte provisória, geradas por `tools/levels/build_santuario.gd`: **Escada do Peregrino** (sobe da sala 9; vão de dash; Veio de Âmbar num desvio; letreiro da área), **Praça da Âncora** (Âncora principal aos pés de um Colosso sentado, quatro lugares vazios para NPCs, lápide, ponte), **Passagem Oeste** (nicho com Fragmento de Memória que pede Pulo Duplo), **Fenda Leste** (elevador parado e trancado, alçapão selado que só abre de cima, a Fenda com lápide no fundo) e **Torre do Sino** (cinco lances até o andar da Vila; **elevador interno** que se destrava lá em cima e vira atalho; o sino e o Portão Branco à vista, fora de alcance). As saídas para áreas que ainda não existem estão fechadas por entulho.
- **Poços de ida e volta** (ideia do dev, como no Hollow Knight): quem cai por um poço sobe de volta pulando nele. Toda passagem que dá para subir tem o **Sopro do Eco**: uma coluna de fagulhas teal subindo, com uma rajada em volta do player quando ele pula para dentro. Queda sem volta não tem sopro.
- Teste `tests/santuario_route_check.gd`: rota de porta a porta (sala 9 → S1 → S2 → S3/S4/S5, elevador da Torre, descidas e o vão que não passa sem Dash).
- **Tela de mapa** (Select / Tab, aba "Mapa"; troca de aba com F, ← / → ou LB / RB): desenha o rascunho das salas por onde você já passou, com você (ponto teal) e as Âncoras acesas. Arraste com o analógico ou as teclas de andar. As salas visitadas vão para o save. A sala nova aparece fraca (rascunho) e fica firme quando você **descansa numa Âncora** (passada a limpo). A posição de cada sala no mundo é montada sozinha pelas portas (`tools/map/build_world_map.gd`). Teste novo: `tests/world_map_check.gd`.
- **Zoom no mapa** (R; controle: direcional ↑ / ↓; ou a roda do mouse): perto → a área inteira → o mundo (tudo o que já está no seu mapa, Ruínas e Santuário juntos, cada área na sua folha). A tela abre sempre no zoom de perto.
- **Marco de destino**: a visão do fim das Ruínas deixa uma estrela dourada no mapa, na Âncora da Praça do Santuário (para onde ir). Ela some quando você chega lá.
- **Elevador** (dev, 16/12): elevador de uma viagem não tem mais alavanca. Basta subir nele: ele afunda um pouco com o peso e parte sozinho. Ao chegar, só volta depois que você sair e subir de novo. Os painéis só chamam o elevador de longe ("Chamar"), destravam ou avisam o que falta. As correntes agora vão da plataforma até uma roldana no alto: não ficam mais soltas no ar. Elevador de vários andares terá a alavanca dentro dele (ainda não existe nenhum). Teste novo: `tests/elevator_check.gd`.
- **Santuário**: saiu a coluna escura que passava na frente do personagem (ficam só a lanterna e os panos pendurados no alto da tela).
- **Conversa com NPC** (E / Y perto do Cálamo, placa "Falar"): caixa embaixo da tela com o nome e a fala aparecendo letra a letra; E / J / Espaço completa ou passa, Esc fecha. Na 1ª conversa o Cálamo dá o **mapa do Santuário e o das Ruínas**: o mapa passa a mostrar, mais apagadas, as salas que ele desenhou e você ainda não visitou (menos as que ele não teve coragem de visitar: a Fenda Leste, a arena do Guardião e a sala da visão). Depois ele tem três conversas curtas. Falas em `data/dialog/`.
- **Cálamo no Santuário**: na banca da praça (S2). No 1º encontro está sentado desenhando e leva um susto quando você chega perto; depois disso espera em pé e gesticula quando você se aproxima. Ainda não fala nem vende (falta o sistema de conversa e loja). As marcas da Lira já estão recortadas para a missão.
- **Mapa com arte pintada**: papel velho com ilustrações nas margens; a sala por onde você passou aparece no traço a tinta e, depois de descansar numa Âncora, pintada. Moldura de ferro e ouro, nome da área numa cartela, rosa dos ventos e ícones (alfinete "você", Âncora acesa). Decisões: a irmã do Cálamo se chama **Lira** e dela resta só a lanterna; o mapa do Cálamo não terá todas as salas.
- **Moldes e prompts para a arte do mapa** (Gemini): o mapa cru do Cartógrafo e o mapa pintado, com o desenho exato das salas (`docs/05_ai_handoffs/prompts_arte_mapa.md`, moldes em `assets/source/moldes/`). Prompts em inglês.
- **Cartógrafo Cálamo** (dev, 16/12): sem facção, um homem tentando ganhar a vida, que vende mapas inacabados (como o Cornifer). Proposta de personagem e da história dele em `mapa_no_jogo.md`. NPCs e mercadores novos chegam ao Santuário com a história; as sidequests acompanham o backtracking. Ordem: terminar o Santuário antes da Vila.
- **Decisões do dev (16/12) — mapa e inimigos:** o mapa no jogo junta o rascunho das salas visitadas, o mapa limpo do **Cartógrafo** (único NPC do Santuário desde a chegada: dá o mapa do Santuário e o das Ruínas, vende os outros por Eco) e um marco de destino deixado pela visão de cada área (`docs/01_game_design/mapa_no_jogo.md`). Inimigos da Vila Cerrada: **Vagante Partido** (golpe segurado, parry), **Lanterneiro Oco** (frasco de óleo e chão em chamas, dash) e o **Carrasco** no porão (`docs/01_game_design/inimigos_vila.md`). Ideia guardada: o Conclave invade o Santuário perto do fim. Ainda só no papel.
- **Decoração do Santuário** (A8): velas derretidas, lampião, peregrino ajoelhado de pedra, bacia de lótus, cajados com lápide, um sino caído da torre, estandarte da Lótus e uma sineta pendurada, no lugar das colunas e cristais das Ruínas.
- **Fundo das Ruínas com 6 camadas**: a nova, bem ao longe, mostra penhascos, o brilho laranja do Abismo e, no alto, a torre do Santuário (para onde o jogador vai).
- **Arte do Santuário no jogo**: piso, parede, teto, lajes e beirais próprios (pedra clara com a Lótus; o beiral tem um suporte entalhado em vez da escora das Ruínas), **fundo de 6 camadas** (céu de amanhecer, montanhas com a cidade branca, vale de névoa com ruínas, o Santuário, o claustro e silhuetas escuras na frente da tela), elevador, painéis (a fechadura acende quando dá para usar), trava, alçapão, sino, os lugares dos NPCs e o altar grande da Âncora principal. O clareamento provisório (`TINT`) saiu. As Ruínas não mudaram. A decoração ainda é a das Ruínas (falta a folha A8).
- Arte do Santuário recebida: elevador e painéis, alçapão, sino, lugares dos NPCs, altar da Âncora, as 6 camadas do fundo e os materiais (piso, parede, teto e beirais) (`assets/source/santuario/`). Prompts dos materiais (piso, parede, teto, beirais) reescritos passo a passo: `docs/05_ai_handoffs/prompts_arte_santuario_materiais.md`.
- Prompts de arte do Santuário: `docs/05_ai_handoffs/prompts_arte_santuario.md`. Regra nova do dev: cada área tem piso, parede e decoração próprios e fundo de **6 camadas** (um prompt por camada): o Santuário ganhou os 6 prompts do fundo, o tileset próprio (lajes gastas pelos peregrinos no piso, blocos com lótus e ouro na parede, rodapé e cornija) e uma folha de decoração (velas, lanterna, peregrino ajoelhado, estandarte de oração, sino). As Ruínas também passam a 6 camadas (dev): prompt da nova camada "muito longe" (penhascos, o brilho laranja do Abismo e a torre do Santuário no alto) em `prompts_arte_parallax.md`.
- Dev aprovou o resto do `planejamento_futuro.md` (ritmos dos inimigos, onde se ganha cada arma, magias, relíquias, ideias de identidade, ordem de trabalho). Regra nova: **toda área tem inimigos em que o parry é útil e inimigos em que outras mecânicas são melhores**. Continuam abertos: habilidades/fragmentos/chefes novos/mapa no jogo (seção 10 do mapa), cartógrafo, armaduras, classes e loja.
- Decisões do dev sobre as armas novas: arte pelo caminho B (linhas de movimento editadas trocando só a arma; ataques gerados do zero) e golpe de misericórdia **por arma**: um para inimigos de chão, um para voadores e um para cada chefe (`planejamento_futuro.md`, seção 3.4).
- **Planejamento futuro** (`docs/01_game_design/planejamento_futuro.md`): tudo o que foi pensado e ainda não foi feito, num lugar só. Novas propostas: inimigos e chefes com ritmos diferentes (golpe segurado, lento que bate rápido, finta, agarrão etc.) para o parry não ser a única resposta; plano completo das duas armas novas (números, ações, onde se ganha, tamanho do trabalho de arte, lista de assets, código); magias e milagres que não são só tiro; relíquia Sede da Lâmina (golpe físico devolve mana). Decisão do dev: as 14 áreas entram; próxima área é o Santuário (prompt do próximo chat em `docs/05_ai_handoffs/prompt_proximo_chat.md`).
- **Mapa de salas** na página `docs/01_game_design/mapa_mundo.html`: as 98 salas desenhadas como no mapa de um metroidvânia (contorno irregular na cor da área, corredores nas portas, bolinha colorida = trava de habilidade, setinha = atalho de mão única, ícones de chefe, habilidade, fragmento, Âncora e segredo). Clique numa sala mostra as portas e o que cada uma pede; o passo a passo acende as salas que o jogador já alcança (busca porta a porta). Zoom e arrastar. Desenho em `tools/map/room_map.py`; `mapa_mundo.json` passou para a v2 (grade de telas, conferida: nenhuma sala sobreposta). O PNG antigo e o `draw_world_map.py` saíram; `mapa_mundo.png` agora é exportado da página (`tools/map/export_map_png.js`). Mudança na proposta: a Cripta do Limiar leva ao Poço da Galeria (sala 6), não ao Santuário; as Fendas viraram dois trechos.
- **Proposta do mapa do mundo** (`docs/01_game_design/mapa_mundo.md` + desenho `mapa_mundo.png`): 14 áreas ligadas no espaço (as 8 do GDD + Vila Cerrada, Vale dos Colossos Caídos, Arquivo Silente, Ninhal de Cinza, Fendas do Abismo e Trilha dos Penitentes), rota principal, rotas opcionais e quebras de sequência, 7 habilidades de movimento e as travas de cada uma, 4 lugares nas Ruínas que só abrem bem depois. O desenho sai de `tools/map/mapa_mundo.json` (`python3 tools/map/draw_world_map.py`). Aguarda as decisões do dev.
- **Placas e avisos mostram o botão do controle**: jogando com controle, as placas de tutorial trocam a tecla pelo botão (Andar = analógico ← →, Pular = A, Atacar = RB, Pesado = RT, Aparar = LB, Âmbar = X, Magia = B, golpe para baixo = analógico ↓ + RB); apertar uma tecla volta ao teclado. O mesmo na Âncora, na porta e na lápide (E / Y), na tela de "Nova habilidade" (Shift / LT, "Continuar" J / A) e no painel de lore. Os ícones são lidos do mapa de controles: se uma tecla mudar, a placa muda junto. Novo autoload `InputDevice`.
- **Parry mais difícil** (o dev achou fácil, sobretudo na Mariposa): janela de 0,15 → 0,12 s; errar prende 0,5 s (era 0,35); acertar devolve só metade da stamina; aparar a Mariposa a empurra e tira 60% da postura, mas não atordoa mais sozinho (falta um golpe). O Oco continua atordoando com um parry.
- **Arte do parry** (tira do dev): guarda, a lâmina desviando o golpe e o desequilíbrio quando erra. Substitui os quadros provisórios do golpe pesado.
- **Parry** (U / LB): apertar no instante do golpe apara: sem dano, a stamina volta e o inimigo perde postura — o Oco e a Mariposa ficam atordoados na hora (aí o golpe pesado é o golpe de misericórdia), o Guardião perde 1/3 da postura e recua. Errar a janela (0,15 s) deixa o Vagante aberto por um instante. A investida, o golpe ascendente e a onda do Guardião não podem ser aparados: o aviso deles brilha em laranja (desvie com o dash). Faísca, som e dica "Aparar" no andar de baixo da Escadaria. Animação provisória até a tira própria (prompt em `prompts_arte_parry.md`).
- **Golpe pesado mais proporcional:** dano 1,35× o leve (era 1,8×). Um Oco que cai com 4 golpes leves agora cai com 3 pesados (antes, 2), para o pesado não virar "spam". A vantagem dele fica na postura (2,5×) e no golpe de misericórdia (agora 97 de dano em vez de 130; ainda derruba um Oco inteiro).
- **Arte do golpe de misericórdia** (9 tiras do dev): o Eco-Vagante tem um golpe próprio para cada inimigo (Oco, Mariposa, Guardião) e cada inimigo tem a sua queda e o seu "levantar" (o Oco cai de costas, a Mariposa cai no chão e levanta voo, o Guardião cai de joelhos e retoma a glaive). Substitui as animações provisórias. Ajustes: o Oco deitado e o Guardião ajoelhado não flutuam mais (a arma caída era tomada como chão), e contra o Guardião o salto do player vai mais alto e mais à frente para a lâmina entrar no peito dele.
- **Golpe de misericórdia encaixado** (como o golpe crítico dos Souls): golpe pesado com um inimigo atordoado perto toca uma cena com os dois (o inimigo é posto na frente, a câmera aproxima, o player fica invulnerável). A lâmina entra, o inimigo cai e, se sobreviver, levanta depois de ~1 s. Uma cena por tipo de inimigo (Oco, Mariposa no ar, Guardião); animações provisórias até as artes próprias (prompts em `prompts_arte_misericordia.md`).
- Animações de atordoamento do Oco, da Mariposa e do Guardião (tranco + cambaleando em laço), das tiras do dev. Dica "Inimigo dourado: golpe de misericórdia" na Escadaria (sala 2), depois do 1º Oco.
- **Postura e golpe de misericórdia**: cada golpe de espada tira postura do inimigo (barrinha dourada sobre a cabeça; no chefe, embaixo da vida). Zerou, ele fica atordoado (para o ataque, fica dourado com faíscas girando, leva +50% de dano) e o **golpe pesado** nele é o golpe de misericórdia (2,5× o dano, som e tremor próprios). A postura volta sozinha depois de ~2 s sem apanhar. O Guardião tem muita postura e cambaleia só 1 s.
- Arte própria do golpe pesado (6 quadros do dev: guarda alta, espada atrás da cabeça, descida, extensão, espada no chão, volta à guarda); a extensão aparece junto com o corte.
- **Golpe pesado** (L / RT): o Eco-Vagante ergue a espada (preparo de 0,28 s, corpo acende em teal), solta um corte maior e mais longe (1,8× o dano, 20 de stamina) com tremor e congelamento mais fortes. No chão quase para durante o golpe; apanhar no preparo cancela. Sons novos (`tools/audio/gen_sfx_pesado.py`). Dica "Golpe pesado" na sala 2, antes do primeiro Oco.
- Ícone do jogo: o Eco-Vagante de olhos acesos dentro do medalhão rúnico, com o capuz saindo do círculo e halo teal (no `.exe` e na janela; versão só com o cristal nos tamanhos pequenos).
- Exportação automática no GitHub (`.github/workflows/exportar.yml`): a cada push na master, o `.exe` do Windows fica para baixar em Actions → Artifacts.
- Exportação pronta: `export_presets.cfg` (Windows e Linux, um arquivo só, sem tests/tools/docs) e o passo a passo em `docs/04_production/exportar.md`. `build/` no `.gitignore`.
- **Tela de créditos**: botão "Créditos" no título e, no **fim do level 1**, uma passagem à direita da sala 9 que salva, mostra "Fim da demonstração" e rola os créditos (autor, músicas com a licença CC-BY, efeitos e sons CC0, fonte, ferramentas e licença da Godot; as ferramentas de imagem entram só nos créditos finais), voltando ao título. Segurar J acelera, Esc volta.
- Artes finais da visão da sala 9 (5 camadas do dev): vale, Colossos, Eco Perfeito, ruptura e Colossos caídos. O Eco Perfeito agora é camada normal (não somada como luz), para não estourar em branco sobre o céu claro.
- Artes finais da intro (9 imagens do dev em `assets/cutscenes/intro/`) e animação própria do despertar na sala 0 (tira de 8 quadros: cinza, redemoinho, caído, apoiado, ajoelhado, olhando a mão, levantando, em pé).

### Added
- **Intro do jogo** ("O que o Abismo lembra"): 11 quadros de imagens com movimento de câmera, partículas, clarões e texto letra a letra contando as eras do mundo até o Eco-Vagante. "Novo jogo" abre a intro; J passa, segurar Esc/Start pula.
- **Sala 0 — Leito de Cinzas**: o Eco-Vagante se forma de um monte de cinza (ecos convergindo, clarão, de joelhos, levanta) e aparece o letreiro "Ruínas Cinzentas". A dica "Andar" veio para cá; a sala 1 ganhou porta de volta à esquerda.
- **Visão da sala 9** ("A Memória do Colosso"): ao entrar depois do chefe, o Eco-Vagante se ajoelha e vê a falha do Eco Perfeito e a queda dos Colossos. Toca uma vez só (fica no save).
- Motor de cutscene reutilizável (`CutscenePlayer`, dados em `data/cutscenes/`): as artes finais entram só soltando o arquivo em `assets/cutscenes/`; até lá, artes do jogo como substitutas.
- Sons das cutscenes e do despertar (`tools/audio/gen_sfx_cinema.py`).
- Roteiro (`docs/01_game_design/roteiro_cutscenes.md`) e prompts das imagens (`docs/05_ai_handoffs/prompts_arte_cutscenes.md`).

### Changed
- Design: proposta de NPCs que participam aprovada (`docs/01_game_design/npcs_interativos.md`): Sineta do Chamado (um NPC fixo por chefe com relação), Cássia, Teo, Brás, mestres das Técnicas (Fortaleza e Vale), Marta, a Afinadora.
- **O fogo e a névoa do abismo ficam atrás do terreno**: na Ponte da Vila, o Fogo do Abismo subia por cima do tabuleiro. Agora a boca do abismo (`AbyssHaze`) entra logo atrás do `Terrain`: só aparece no vão, em todas as salas. A `KillZone` ganhou `fire` (desligado = só a névoa escura, para vales).
- **A Vila Cerrada está aberta** (18/12, depois do merge da Vila): no alto da Torre do Sino, o entulho do andar da Vila saiu e a porta da esquerda leva à Vila (V1, Portões), nos dois sentidos. O mapa do mundo ganhou as 5 salas da Vila (nome "Vila Cerrada", cor própria). A câmera da Capela (V3) desce meio tile a menos, para ela não pisar no Porão no mapa. Teste novo: `tests/vila_passage_check.gd`.
- **As Cavernas de Cristal estão abertas** (19/12, depois do merge das Cavernas): no fim da Fenda Leste (S4), depois do vão, o entulho saiu e a porta da direita leva à Galeria (K1), nos dois sentidos. O mapa do mundo ganhou as 8 salas das Cavernas (nome "Cavernas de Cristal", cor teal). A câmera da Mina (K2) desce um tile e meio a menos (o chão continua à vista), para ela não pisar nas Criptas (K5) no mapa. Teste novo: `tests/cavernas_passage_check.gd`.
- **Ícones de verdade para os objetos dos arcos**: a Cinza do Incensário (um pano de linho com a cinza, onde ainda brilha um nome), o Frasco de Cristal e o Frasco com Água Parada (a mesma ampola, agora com a água escura que não se mexe) trocam os ícones emprestados da loja. Ficam em `assets/ui/objetos/`.
- **Fogo do Abismo refeito** (pedido do dev: as chamas das Ruínas pareciam coladas por cima do jogo): as chamas em pixel art, todas iguais e em fileira, e as brasas quadradas saíram. No lugar, um fogo pintado no mesmo traço da chama da Âncora do Santuário: um leito de brasas no fundo, línguas de alturas diferentes que respiram e se entortam, miolo amarelo e pontas vermelhas, fumaça escura subindo, brasas redondas que balançam no ar quente e uma luz que tremula e pinta de laranja os tijolos em volta do buraco. Salas 0 e 5 das Ruínas.
- **Textos, lote 5 (cutscenes)**: na visão das Ruínas, "Nenhum coração foi feito para carregar tudo sozinho." A intro ficou como estava. Com isso, todos os textos atuais passaram pelo guia de escrita.
- **Textos, lote 4 (estelas e anotações)**: a Estela do Santuário passa a falar com "você", como o resto do jogo; as outras estelas e as anotações do Cálamo já estavam no tom.
- **Textos, lote 3 (falas de NPC)**, pelo guia de escrita: Liriel ("Quando o peso dobrar seus ombros, volte."), Elowen ganha uma fala sobre o que os olhos mostram (primeira semente do reflexo dela) e o encontro do Cálamo ficou mais curto. As outras falas já estavam no tom.
- **Textos, lote 2 (memórias)**, pelo guia de escrita: as descrições das relíquias (Coração de Âmbar, Fôlego do Colosso, Olhar Faminto) ficam só com o efeito (a imagem fica na lore); lore do Dardo de Eco, do Dardo Errante e da Luz Reconfortante (que agora fala de companhia no escuro).
- **Textos, lote 1 (itens)**, pelo guia de escrita: lore do Fragmento de Memória (o vazio é carregado, não é quem você é), do Âmbar de Colosso e do Eco; as descrições do Dash e da Lasca de Âmbar não escrevem mais a tecla à mão (no controle mostravam a errada); a do Eco diz que a sombra fica no lugar da queda.
- **A demonstração acabou** (dev, 16/12): a passagem "Fim da demonstração" da sala 9 saiu; um facho de luz desce de um poço no teto e a sala sobe para o Santuário. A tela de créditos com o letreiro fica para o fim do jogo.
- Os geradores de sala dividem uma base, `tools/levels/level_builder.gd` (as Ruínas saem iguais).
- **Novo layout de controle** (estilo Souls): A pula, RB ataca, LT dash, B magia, X âmbar, Y interage, direcional ↑/↓ troca magia (↓ volta). O direcional não move mais (só o analógico). Reservados para as próximas mecânicas: RT/L ataque forte, LB/U parry, direcional ←/→ e F troca de item.
- Textos da intro e da visão reescritos: mais poéticos, tensos e melancólicos (roteiro em `docs/01_game_design/roteiro_cutscenes.md`).
- Dica "Pular" adiantada: agora fica no chão da sala 1, antes do primeiro degrau (o primeiro pulo obrigatório), e não em cima dele.
- Atalho da sala 7 para a sala 3 fechado: a passagem embaixo da porta do chefe chegava a uma sacada vazia. A sacada e a porta trancada da sala 3 ficam guardadas para o backtracking futuro.
- Um pouco mais de inimigos onde estava vazio: um Oco no fundo da Escadaria (sala 2), um no andar 1 do Poço (sala 6) e um no bloco alto da sala 7.

### Changed
- **Dash depois do chefe** (decisão do dev: a luta sem dash é mais desafiadora): a Estátua do Colosso Veloz dá o Dash no pedestal da sala 9. A estátua do topo da sala 6 virou só decoração.
- **Lança Cristalina escondida**: agora fica num nicho secreto na parede direita do andar 2 da sala 6, atrás de uma parede rachada (dá para ver o brilho dela).
- **Sala 7 sem Dash**: os três vãos viraram fossos de espinhos largos demais para pular, atravessados com o golpe para baixo (pogo): reto, subindo até o bloco alto e saindo da laje que vira. Saiu a placa "Pule e dê o dash".

### Changed
- Guardião das Sombras: se o player fica parado numa laje da arena (fora do alcance) por ~1 s, ele vai até embaixo e faz o corte ascendente. A laje deixou de ser um lugar seguro.

### Added
- Parede falsa com a arte do desenvolvedor (`parede_falsa_quebra.png`): o 1º golpe mostra o impacto rachando, o 2º a parede partindo; ao quebrar, ela explode, desaba e vira um monte de entulho que some devagar.
- Tremor de câmera leve a cada golpe na parede falsa e forte ao quebrar.

### Fixed
- Inventário: ícones grandes (como o do Dash) vazavam da célula da grade e cobriam a tela; agora todos ficam do tamanho da célula (também na faixa do cinto).
- Entulhos que pareciam flutuar: os montes de pedra (decoração das salas e o entulho da parede quebrada) agora afundam alguns pixels no piso (`DECO_SINK` no gerador, `RUBBLE_SINK` no `WallDebris`). Salas 1–7 regeradas; cenas de teste ajustadas.

### Removed
- Os blocos cinza gerados em código que voavam da parede falsa (ficou só a arte do asset).

### Added
- Suporte a controle (layout Xbox): analógico/direcional move, A pula, X ataca, Y magia, B interage, RB/RT dash, LB âmbar, LT troca magia. **Start** abre o menu de pausa; **Select** abre o inventário (no teclado: Tab ou I).

### Changed
- O inventário virou uma tela própria (Select / Tab), separada do menu de pausa. O menu de pausa (Start / Esc) voltou a ter só Continuar, Som, Voltar ao título e Sair.

### Changed
- Inimigos que encostam no fogo do Abismo ou nos espinhos morrem na hora (o player ganha o eco). O Guardião das Sombras é imune (`immune_to_hazards`).
- Sala 5: a lápide da entrada agora é a **Estela da Borda** (aviso das chamas), antes do 1º buraco. A Estela Rachada (fim da galeria de cima) foi para a reserva de lore.
- Guardião das Sombras mais rápido (~20%): anda mais rápido (95/120), pensa menos entre golpes, avisos mais curtos (golpe largo 0,65 s, investida 0,6 s, corte ascendente 0,5 s), investida a 480 e recuperações menores. Continua dando para punir depois de cada golpe.

### Fixed
- Fogo do Abismo: a chama mais alta não aparece mais "recortada por um quadrado" — as pontas apagam antes do topo da faixa (`top_fade` no shader).

### Added
- Inventário no menu de pausa: Itens (Eco, Lascas de Âmbar, Âmbar de Colosso, Fragmentos de Memória), Habilidades e Memórias, cada um com o que faz e a sua lore (`data/items/`, `InventoryPanel`).

### Changed
- Menos lápides com lore nas Ruínas: 2 no caminho (salas 5 e 7) e 1 depois do chefe (sala 9). As outras saíram (a runa azul agora sempre quer dizer "dá para ler"); os textos ficaram guardados em `docs/01_game_design/lore_reserva.md`.
- Menu de pausa: título e botões um pouco mais acima para caber o botão "Inventário".

### Added
- Lore nas lápides de runa azul: perto delas aparece "E  Ler"; a inscrição abre numa tela própria (o jogo pausa e o som abafa). 7 textos, um por lápide, em `data/lore/` (rascunho a partir do GDD, para o dev revisar). A runa pulsa devagar.
- Lore em magias e relíquias (tela de Memórias, abaixo da descrição) e no Dash (tela de Nova habilidade).

### Added
- Fogo do Abismo: os buracos que machucam agora têm chamas de verdade subindo do fundo (faixa de fogo por shader + chamas animadas "Fire FX" de Mikodrak, CC0), brilho laranja tremulando nas paredes, fundo escuro e mais brasas.

### Changed
- Espinhos e queda no abismo tiram **85 de vida fixos** (antes 25% da vida máxima): quem sobe Vigor aguenta mais.
- Guardião das Sombras mais perigoso: 1000 de vida (era 800) e golpes de 55–70 (eram 40–45).
- Arena do chefe com menos névoa (`RuinParallax.fog_amount`), para a luta ficar legível.
- Som de morte da Mariposa refeito: sem guincho; asas batendo cada vez mais fracas e o corpo se desfazendo em cinza.

### Fixed
- Sala 3: a placa do golpe para baixo ficava em cima do aviso "Descansar" da Âncora; agora fica sobre o fosso de espinhos.

### Added
- Controle de volume: menu de pausa > **Som**, com Geral, Música, Efeitos e Ambiente (←/→ ajusta, Esc volta). Fica salvo em `user://configuracoes.cfg` e vale para todos os jogos salvos (`AudioSettings`, `VolumePanel`).
- Com o jogo pausado, o som do jogo baixa e fica abafado (bus `Jogo` com passa-baixa); os sons do menu continuam limpos (bus `UI`).

- Sons de combate gravados (CC0, OpenGameArt) no lugar dos sintetizados: corte da espada, acerto em inimigo, dano no jogador, pogo (preciso e fraco), Oco (gemido, golpe, morte) e Mariposa (chiado, mergulho e morte própria). Montados por `tools/audio/build_rec_combat.py`. Inimigos podem ter som de morte próprio (`EnemyBase.death_sound`).

### Changed
- Música das Ruínas mais baixa (−13 → −19 dB, e o canal Música começa em 60%).

### Added
- Música: "Ruinous Laments" (el-corleo, CC-BY 3.0) baixinha em todo o 1º nível, atrás do vento; "Laments of the War" (Cethiel, CC0) na luta do Guardião, cortada em duas partes: a fase 1 só com percussão e o zumbido, a fase 2 com a orquestra, entrando no compasso seguinte à troca de fase. Na morte do chefe a música some e, depois de um silêncio, volta a das Ruínas. Novo bus `Music`, `AudioManager.play_music` e `BossMusic`.
- Outras trilhas guardadas para o futuro em `assets/source/terceiros/musica/`.

### Added
- Sons gravados (CC0, OpenGameArt): passos na pedra, correntes, entulho quando a parede rachada quebra (junto com o estrondo), estalo de pedra ao golpear parede, pedra arrastando quando a laje vira. Ambiente das Ruínas ganha uma 2ª camada em laço (vento grave de masmorra e gotas) por baixo do vento. `AudioManager`: chave `"with"` (tocar um som junto com outro) e camada de ambiente `.ogg`.

### Changed
- Névoa que passa na altura do jogador, em manchas que vêm e vão (`FogMid`).
- Névoa das salas com a textura "Thick Fog" (CC0, OpenGameArt) no lugar do ruído; rolos de névoa ("Smoke Vapor", CC0) flutuando devagar.

### Removed
- Silhuetas da frente (coluna e cabeça de estátua): presas à base da tela, pareciam flutuar e seguir o jogador.

### Added
- Assets CC0 do OpenGameArt em `assets/source/terceiros/` (névoa, partículas do Kenney e sons candidatos: ambiente de masmorra, gotas, espadas, pedras, criaturas). Créditos em `docs/creditos.md`.

### Added
- Ambientação das salas das Ruínas: fundo em camadas com **parallax** (`scenes/world/ruin_backdrop.tscn`: céu, ruínas ao longe que andam devagar, névoa de trás, vagas para as camadas do meio e de perto), **névoa** feita por shader (`assets/shaders/fog.gdshader`, sem imagem) atrás e rente ao chão na frente, e **partículas** de cinza caindo e fagulhas de eco subindo (`scenes/world/ruin_foreground.tscn`). Uma cena para as 9 salas. Teste `tests/atmosphere_check.gd`.
- Prompts das camadas do fundo para gerar a arte: `docs/05_ai_handoffs/prompts_arte_parallax.md`.
- Arte das camadas do fundo (céu, ruínas ao longe, do meio e de perto) e silhuetas da frente (coluna, cabeça de estátua) integradas; substituem o fundo provisório. Processadas por `build_parallax()` (`tools/art/process_art.py`).

### Fixed
- Parede rachada: depois de quebrar, a colisão sumia mas o desenho da parede ficava. O `RuinTerrainArt` não se redesenha sozinho quando um tile é apagado no jogo; a parede agora pede o redesenho (`RuinTerrainArt.refresh_for`).

### Changed
- Menos itens nas Ruínas (pedido do dev): a única relíquia do nível é o **Fôlego do Colosso**, agora na galeria de cima da sala 5 (onde estava o Coração de Âmbar). O Coração de Âmbar e o Olhar Faminto saem do nível (ficam para áreas futuras); os nichos das salas 6 e 7 foram fechados (a parede rachada do Poço e o beiral do teto da Âncora saíram).

### Changed
- Guardião das Sombras mais difícil (pedido do dev: "fácil demais"):
  - vida 450 → 800; anda mais rápido (70/90 px/s) e pensa menos entre golpes;
  - golpe largo com mais alcance: no aviso ele vai chegando, no golpe dá um passo longo à frente e a lâmina cobre ~6 tiles. Andar para trás não escapa mais; pular por cima ou dash através, sim. Um arco de corte (`assets/vfx/guardiao_corte.png`, desenhado por código) mostra o alcance;
  - sorteio de golpes: perto = golpe largo / golpe largo carregado / investida; longe = carregado / investida; nunca o mesmo golpe 3 vezes seguidas. O corte para cima fica só para quem abusa do pogo;
  - investida mais rápida, com aviso mais curto; na fase 2, às vezes vira e investe de novo (investida dupla);
  - passo de sombra: a poça persegue o player por um instante, trava perto dele (o aviso) e o Guardião sai dela já golpeando.

### Added
- Golpe largo carregado do Guardião: aviso próprio (fica parado, a armadura pulsa em teal, o eco converge na glaive, coro subindo) e uma onda de energia (`scenes/projectiles/guardiao_wave.tscn`, arte `assets/vfx/guardiao_onda.png`) que corre rente ao chão pela arena. Sons novos `guardiao_energy` e `guardiao_wave`.

### Fixed
- Sala 5 (Ponte das Correntes) era beco sem saída: uma coluna do chão ao teto fechava o patamar da saída. A coluna saiu; do patamar se anda até a porta. O patamar ganhou 1 coluna à esquerda (o pulo da laje que vira até ele estava no limite do alcance).

### Changed
- `docs/05_ai_handoffs/` limpo: os prompts de arte já integrados e os handoffs antigos foram para `docs/05_ai_handoffs/arquivo/` (com índice).
- Sala 5 com dois caminhos: o principal (a ponte, até a porta) e um opcional mais difícil — subida pelas lajes do 2º pilar até um alçapão, galeria de cima com fosso de espinhos (pogo), Mariposa e parede rachada guardando o **Coração de Âmbar**; a galeria desce no patamar da saída. O túnel que voltava até a entrada saiu.

### Added
- **Guardião das Sombras**, o chefe de verdade da arena (sala 8), no lugar do Oco grande provisório:
  - folha `assets/sprites/enemy/guardiao_sheet.png` (+ `.json`) recortada das 21 tiras do desenvolvedor por `tools/art/process_art.py` (`build_guardiao_sheet`): 20 animações, pés alinhados numa linha de base comum; o recorte separa quadros que se encostam (glaive de um no manto do vizinho);
  - IA `scripts/enemy/boss_guardiao.gd`: golpe largo (perto, lâmina crava ~1 s), investida (longe, freia de costas), corte ascendente (anti-pogo: 2 quiques na cabeça em 2 s ou 0,6 s em cima dele), troca de fase com 50% (ajoelha invulnerável), fase 2 com combo golpe largo + revés e passo de sombra (a poça aparece onde ele vai sair);
  - visual `scripts/enemy/boss_guardiao_visuals.gd`: cada aviso segura a última pose até o golpe sair; fase 2 com tom teal, animações 15% mais rápidas e fumaça;
  - barra de vida do chefe embaixo da tela (`scripts/ui/boss_health_bar.gd`), aparece quando ele acorda;
  - 6 sons novos e graves em `gen_sfx.py` (aviso, golpe, lâmina no chão, troca de fase, afundar na sombra, morte);
  - teste `tests/boss_guardiao_check.gd`.
- Prompts de arte do chefe Guardião das Sombras (`docs/05_ai_handoffs/prompts_arte_guardiao.md`): conceito, tabela de golpes com aviso/fuga/castigo, duas fases, corte ascendente que impede o pogo infinito, 22 tiras com 3–5 quadros cada.
- Teste `tests/ruinas_critical_path_check.gd`: anda a rota crítica de porta a porta (salas 1→9, sem teletransporte, Dash só depois de ganhá-lo na sala 6) e cada caminho opcional até a recompensa (Fragmentos das salas 2 e 4, Coração de Âmbar, Olhar Faminto, Fôlego do Colosso, atalho 7→3).
- Áreas 5–9 no layout v2 (geradas por `build_ruinas_v2.gd`): Ponte das Correntes (abismo, ponte em pilares, lajes, atalho pelo túnel do teto), Poço da Galeria (4 andares, Dash no topo, nicho do Olhar Faminto), Âncora do Colosso (3 vãos com dash, Fôlego só com dash, Veio de Âmbar), Arena (lajes para fugir da investida) e Câmara da Visão.
- Atalho sala 7 → sala 3: poço no último patamar da Âncora do Colosso → corredor da sacada do Limiar, atrás da porta que só abre por esse lado.
- Som (antes o jogo era mudo): autoload `AudioManager` com canais em rodízio, som posicional (some longe da câmera), variação de tom e intervalo mínimo por som; buses `SFX` (reverberação de ruína) e `Ambience`.
  - 45 efeitos placeholder gerados por síntese em `tools/audio/gen_sfx.py` (`assets/audio/sfx/`): corte, acerto em criatura e em pedra, morte de inimigo, dano e morte do player, passos, pulo, pouso leve/pesado, dash, magia e impacto, pogo (sino teal; mais fraco se fora do tempo), cura, Âncora (acender/descansar), coleta, memória, habilidade, âmbar queimado, parede caindo, correntes, rangido da laje, porta de pedra, Mariposa e Oco (aviso e ataque), eco recuperado, volta dos espinhos, menus e o vento das Ruínas em laço.
  - `PlayerAudio` (nó `Audio` do player) só escuta sinais; passos por Timer enquanto corre.
  - Teste `tests/audio_check.gd`.
- Sussurros dos ecos: `AmbientWhispers` toca falas gravadas (pasta `assets/audio/ambience/sussurros/`) de um lado da câmera, num bus abafado com eco longo. Por enquanto, 3 sussurros provisórios; guia de gravação e frases em latim em `docs/05_ai_handoffs/sussurros_latim.md`.
- Estrutura inicial do projeto
- Protótipo inicial do player
- HUD inicial
- Dash horizontal
- Magia simples
- Cena de teste
- CombatCalculator (dano físico e mágico centralizados, usado por PlayerCombat e EcoProjectile)
- HurtBox (`scripts/systems/hurt_box.gd`): área reutilizável que recebe dano e emite o sinal `hurt(amount)`

- Renascer ao morrer: player renasce no `PlayerSpawn` da fase após 1,5 s, com HP e stamina cheios e eco zerado (o eco fica na sombra)
- KillZone: área de morte instantânea para quedas em buracos
- Sinais `died` e `respawned` no player; `player_respawned` no GameManager

- Prompts de geração de arte do Player Feel Pass 1 (`docs/05_ai_handoffs/arquivo/prompts_arte_player_feel_1.md`)

- Artes do Player Feel Pass 1: folha do Eco-Vagante (idle, run, jump, attack, dash, cast, hurt, death), VFX (slash, dash, dardo de eco, hit), chão e fundo das Ruínas Cinzentas
- `tools/art/process_art.py`: remove o fundo das artes geradas, separa quadros, normaliza escala e monta a folha do player; originais em `assets/source/` (ignorado pelo Godot)

- Máquina de estados do player (`enum State`, sinais `state_changed` e `facing_changed`) e `player_visuals.gd` tocando as animações
- Animação de dano (HurtTimer) e de morte (`player_corpse.tscn`)

- Cena de teste com chão de pedra das Ruínas Cinzentas e fundo distante

- VFX: corte da espada, faísca de acerto, rastro do dash, dardo de eco animado e explosão de impacto (`SpriteVfx` genérico com Timer)

- HurtBox do player (Layer 3) com i-frames no dash e 0,6 s após levar dano (sprite pisca) e knockback para longe de quem bateu (`player_defense.gd`)
- Layer 6 (valor 32) "EnemyAttack" para ataques inimigos
- `EnemyBase` (HP, gravidade, flash, knockback, morte) e primeiro inimigo `EnemyBasic`: patrulha sem cair de bordas, persegue o player, avisa o golpe ficando laranja (0,45 s), ataca (40 de dano) e fica vulnerável por 0,6 s; colocado na cena de teste
- `CombatCalculator.calculate_enemy_damage()`
- Câmera `GameCamera`: segue o player com suavização, antecipa na direção do olhar, respeita limites da fase, fica parada na morte e salta para o spawn ao renascer
- Cena de teste maior: buraco entre dois chãos, plataforma atravessável por baixo, paredes nas pontas; inimigo básico movido para o segundo chão
- Checkpoint (altar de descanso): tecla **E** (ação `interact`) recupera HP e stamina, vira o ponto de renascimento e traz todos os inimigos da fase de volta (`EnemyRespawner`); chama acende no primeiro descanso
- `GameManager.rest_at()` e sinal `player_rested`; `Player.rest()` e sinal `rested`
- Tela de título (cena principal do jogo): logotipo, ecos teal subindo, botões "Começar" e "Sair" na placa de pedra, com mouse e teclado
- Save em disco (`SaveManager`, `user://saves/save_01.json`): salva ao descansar, morrer, recuperar o eco e fechar a janela; guarda fase, último altar, eco, eco perdido (sombra) e altares acesos
- Tela de título: "Continuar" (só com save válido), "Novo jogo" no lugar de "Começar"
- Eco como recurso próprio: inimigos dão eco ao morrer (`EnemyBase.eco_reward`, Oco 40); HUD mostra "Eco: N"
- Prompts de arte da HUD (`docs/05_ai_handoffs/arquivo/prompts_arte_hud.md`)
- Cura com Lascas de Âmbar (`PlayerAmber`, tecla Q): 3 no começo, 150 HP após 0,45 s (+0,3 s de recuperação), dano antes da cura interrompe; recarregam ao descansar e ao renascer; contador na HUD com ícone cheio/gasto
- Artes da cura: animação `heal` do Eco-Vagante (linha 7 da folha), efeito de veias de luz âmbar, ícones da lasca e Veio de Âmbar
- Conceito da cura: **Âmbar dos Colossos** (GDD 7.4) e prompts de arte (`docs/05_ai_handoffs/arquivo/prompts_arte_ambar.md`)
- Menu de pausa (Esc): Continuar, Voltar ao título e Sair do jogo; salva antes de sair
- Âncora de Eco (novo nome do checkpoint): descansar com E abre o menu da Âncora (`RestMenu`) com "Subir de nível", "Memórias" (em breve) e "Levantar"
- Subir de nível gastando Eco (`Leveling`, curva Souls: 80 × 1,1^(nível−2)); escolha os pontos com ↑↓ e ←→ (ou −/+), veja vida, stamina, mana e dano antes de confirmar; nível e atributos vão no save
- `PlayerStats.level`, `to_dict()`/`from_dict()`; `Player.apply_stats()`
- Sequência do descanso na Âncora: o Eco-Vagante se ajoelha (`PlayerRest`, estado `REST`, sem dano), na primeira vez a Âncora desperta (luz se junta, a chama nasce, letreiro "Âncora de Eco desperta"), nas outras a chama pulsa; o menu surge animado e ao sair o personagem levanta
- Prompts de arte da Âncora (`docs/05_ai_handoffs/arquivo/prompts_arte_ancora.md`): ajoelhar/descansar (R1) e despertar da chama (R2)
- Tela de **Memórias** na Âncora de Eco: equipar magias e relíquias com espaços de memória (capacidade 3 + INT/FTH + Fragmentos), requisito de atributo, detalhes e aviso; salva na hora
- `MemoryData` (`data/memories/*.tres`), `MemoryCatalog`, `PlayerMemories`; magias conjuradas a partir da memória ativa; tecla **R** (`switch_spell`) troca a magia; HUD mostra a magia ativa
- Lança Cristalina (perfura), relíquias Olhar Faminto (+25% Eco), Fôlego do Colosso (+40% regen de stamina), Coração de Âmbar (+40% cura do âmbar)
- Artes das memórias integradas: ícones (lista, detalhes e HUD), projétil da Lança Cristalina e coletável "memória perdida"
- Memórias perdidas e Fragmento de Memória coletáveis na `test_level` (vão no save), com letreiro "Nova memória"
- Artes R1 e R2 integradas: linha 8 da folha do player (ajoelhar, respirar, levantar) e `vfx_ancora_despertar` (luz se juntando e chama nascendo); saem as partículas provisórias
- Eco Residual (`PlayerResidual`): a vida perdida fica 2 s como rastro na barra; cada golpe de espada nesse tempo devolve 25% do dano causado
- Veio de Âmbar (`AmberVein`): +1 lasca máxima, coletado uma vez só (fica no save junto com `collected_items`)
- HUD com arte: medalhão com cristal (apaga com eco perdido), barras de vida/stamina/mana com moldura de pedra, rastro de dano e comprimento proporcional ao máximo, ícone e contador de eco (`scenes/ui/hud_bar.tscn`)
- Estilo de botão no `tema_padrao.tres`
- Arte do altar de descanso, chama de eco animada e anel de luz ao descansar
- Aviso "[E] Descansar" com placa, tecla desenhada e fonte Alegreya SC
- Fonte Alegreya SC (licença OFL) e tema `assets/ui/tema_padrao.tres`, usados na HUD e no aviso do altar
- Ícones das teclas (E, J, K, A, D, Espaço, Shift), placa de texto e logotipo "Ecos do Abismo" em `assets/ui/`
- `process_art.py`: opção `solid_core` (o miolo do desenho mantém a cor original; evita cinza-azulado virar verde)
- Prompts de arte do altar e das letras do jogo (`docs/05_ai_handoffs/arquivo/prompts_arte_altar_e_letras.md`)
- Arte do Oco Cinzento (inimigo básico): folha `assets/sprites/enemy/oco_sheet.png` com andar, aviso, golpe, recuperação, dano e morte; `enemy_basic_visuals.gd` toca as animações pelos sinais da IA (`ai_state_changed`)
- Arte do boneco de treino (`assets/sprites/enemy/dummy_treino.png`) no lugar do ícone do Godot
- `tools/art/process_art.py` remove qualquer cor de fundo lisa (antes só magenta) e gera a folha do Oco e o dummy
- Prompts de arte do primeiro inimigo, com proposta de conceito "Oco Cinzento" (`docs/05_ai_handoffs/arquivo/prompts_arte_inimigo_basico.md`)
- Prompts de arte do tileset das Ruínas Cinzentas: miolo, chão, parede, teto, quinas, plataforma atravessável e decoração (`docs/05_ai_handoffs/arquivo/prompts_arte_tileset.md`)
- Transição entre salas: `RoomExit` (porta/borda) leva a outra cena e põe o player na `RoomEntry` certa, com tela preta (`ScreenFade`, no GameManager). Vida, stamina, mana, lascas, eco, atributos e memórias vão junto
- Script padrão de sala (`scripts/world/room.gd`) e duas salas de teste (`scenes/world/test_rooms/`)
- `Player.enter_transition()`, `Player.restore_vitals()`, `PlayerAmber.set_current_shards()`
- Tileset das Ruínas Cinzentas: `TileMapLayer` com tile sólido e plataforma one-way (Layer 5) e `RuinTerrainArt`, que monta chão, parede, teto, quinas e miolo pelos vizinhos, com a arte alinhada ao mundo (`assets/tilesets/`)
- Decoração das Ruínas (colunas, entulho, rosto de colosso, corrente, estandarte, estela, cristais) e estátua grande de fundo (`assets/sprites/world/ruinas/`); `build_tileset()` e `build_decor()` no `process_art.py`
- Teste automático `tests/room_transition_check.gd` (roda headless; guarda e devolve o save)
- Prompts de arte da primeira visão (`docs/05_ai_handoffs/prompts_arte_visao.md`) e decisões do layout das Ruínas
- Transição entre salas mais suave: o player sai andando sozinho da tela antes do escuro (0,15 s de espera) e entra andando na sala nova enquanto ela clareia (`PlayerTransition`, `RoomEntry.walk_in_time`)
- Rascunho jogável das Ruínas Cinzentas: 8 salas + arena + sala da visão em `scenes/world/ruinas/` (geometria, portas, 2 Âncoras, Ocos, veio, memórias); "Novo jogo" começa em `ruinas_01_despertar.tscn`
- `TutorialHint`: placa de teclas que aparece quando o player chega perto
- `BossGate`: bloqueio da saída da arena que some quando o chefe morre (vai no save)
- Chefe provisório na arena: Oco grande (escala 1,5, 450 de vida) até o Guardião das Sombras ficar pronto
- `GameManager.current_player()`
- Moldes para a IA pintar o tileset v2 já com as junções (`tools/art/terrain_templates.py`, `assets/source/moldes/`) e prompts em `docs/05_ai_handoffs/prompts_arte_tileset_v2.md`
- **Dash como habilidade ganha:** o jogo começa sem Dash; ele fica na estátua do Colosso Veloz, no topo da Galeria (sala 6), e vai no save (`PlayerAbilities`, `AbilityPickup`)
- **Parede rachada** (`BreakableWall`): tiles do Terrain que quebram com 3 golpes (ataque ou magia) e continuam abertos ao voltar
- **Porta de um lado só** (`OneWayDoor`): atalho que abre com E só pelo lado certo; do outro, "Não abre deste lado"
- `tests/mechanics_check.gd`: Dash travado/ganho/salvo, parede rachada e porta de um lado só
- `tests/magic_balance_check.gd`: mana máxima, custo do Dardo, quantos disparos cabem e alcance dos projéteis
- `tests/ruinas_layout_check.gd`: portas das Ruínas, pulos da rota (topo da Galeria, buraco do Corredor, vão do dash) e porta do chefe

- **Golpes para cima e para baixo:** W/↑ + ataque bate para cima; S/↓ + ataque no ar bate para baixo e, acertando algo, o player quica (pogo) e recupera o dash. Ações novas `move_up`/`move_down` (W/S e setas). O corte gira para a direção do golpe; a arte própria do corpo vem depois (`prompts_arte_ataques_direcionais.md`)
- `tests/directional_attack_check.gd`: golpe para cima, S no chão é golpe de lado, golpe para baixo acerta e quica uma vez, sem alvo não quica
- Proposta de combate v2 e repertório de desafios de plataforma (`docs/01_game_design/combate_v2.md`), com as decisões do desenvolvedor (seção 6) e o Ground Pound em S + K no ar
- Prompts da arte do pogo (quique e anel de ressonância) em `prompts_arte_ataques_direcionais.md`
- **Arte dos golpes direcionais:** animações `attack_up`, `attack_down` e `pogo` do Vagante (linhas 9–11 da folha) e o anel de ressonância do pogo (`vfx_pogo_ressonancia`), criado no ponto do acerto

- **Pogo preciso devolve stamina:** acertar o golpe para baixo até 0,08 s depois de apertar devolve 10 de stamina em obstáculo e 6 em inimigo (só o 1º quique em cada inimigo por salto); fora do tempo não devolve. Anel inteiro no preciso, pequeno e apagado no atrasado. Conta em `CombatCalculator.calculate_pogo_refund`; contas de design em `combate_v2.md` (seção 7)
- `tests/pogo_stamina_check.gd`: conta da devolução e os quatro casos no jogo

- **Pulo mais responsivo** (`scripts/player/player_jump.gd`, nó `Jump`): soltar o espaço na subida corta o pulo (toque ~40 px, segurando ~110 px, como antes); tempo de coiote (0,1 s depois de sair da beirada) e buffer (aperto até 0,12 s antes de tocar o chão). Pogo, dash e empurrão de dano não são cortados ao soltar o espaço
- `tests/jump_feel_check.gd`: toque curto, segurar inteiro, meio-termo, buffer, coiote (e coiote vencido) e pogo sem corte

- **Mariposa de Cinza** (`scenes/enemy/enemy_moth.tscn`, `EnemyMoth`): inimigo voador. Flutua em onda perto de casa; ao ver o player (área de 200 px e sem parede no meio) ergue as asas e recua (aviso, 0,55 s), mergulha em linha reta (340 px/s, até ~255 px) e só machuca no mergulho (30); fica tonta 0,5 s e volta para casa. Golpe no aviso/mergulho cancela o ataque; 70 de vida (3 golpes de espada); dá 30 de eco; cai ao morrer. Visual provisório de polígonos; uma na `test_level`
- `tests/moth_check.gd`: flutuar, não atacar sem ver, aviso com recuo, mergulho que machuca, volta, golpe cancela, pogo nela, 3 golpes e queda
- Prompts da arte da Mariposa (`docs/05_ai_handoffs/arquivo/prompts_arte_mariposa.md`)

- **Arte da Mariposa de Cinza** (`mariposa_sheet.png`, gerada por `build_moth_sheet()` no `process_art.py`): flutuar, aviso, mergulho (girado na direção do mergulho), tonta, dano e morte desfazendo em cinzas enquanto cai. Cada tira tem sua escala e o quadro é centrado no corpo a partir do olho
- **IA da Mariposa refeita** (inspirada nos voadores do Hollow Knight): depois de ver o player ela o persegue e fica rondando acima e ao lado dele, sem voltar para casa entre os ataques; no aviso a mira acompanha o player (e prevê a corrida) e só trava no fim; o mergulho sempre sai depois do aviso. Só volta para casa se o player fugir para longe (420 px). Ficar parado ou correr reto leva o golpe; virar, pular ou dar dash na hora certa desvia

- **Espinhos** (`scenes/world/spikes.tscn`, `Spikes`): tiram 25% da vida máxima (mín. 30; 85 no Vagante inicial) e devolvem o player ao último chão seguro: ele some por 0,35 s, reaparece e fica com i-frames. Com pouca vida, matam. Pogo neles quica (obstáculo: devolve 10 de stamina) e não cura pelo Eco Residual. Largura em tiles no Inspector; visual provisório desenhado. Um trecho na `test_level`
- `PlayerHazard` (nó `Hazard` do player): grava o chão seguro depois de 0,15 s no chão firme dos dois lados do corpo e longe (40 px) de qualquer perigo
- `tests/spikes_check.gd`: dano, volta antes dos espinhos, i-frames, pogo sem dano e com stamina, morte com pouca vida
- **Arte dos espinhos**: estacas enferrujadas, lascas de pedra e trapos (`espinhos_tira.png`), repetidas sem emenda visível e alinhadas ao mundo; a área de dano subiu para 26 px para acompanhar o desenho
- **Áreas 1–4 das Ruínas no layout v2**: Despertar (rampa, degrau alto, fosso de espinhos e queda sem volta), Escadaria Partida (descida em zigue-zague, 2 Ocos, parede rachada com Veio de Âmbar), Âncora do Limiar (beirais até as vigas, porta trancada do atalho) e Salão dos Colossos (lajes presas por correntes com Mariposas em cima, Ocos embaixo, desvio alto com Fragmento de Memória). Geradas de mapas em texto (`tools/levels/ruinas_v2/`, `tools/levels/build_ruinas_v2.gd`)
- `RoomExit.walk_out`: saída de queda (o player continua caindo em vez de andar para o lado)
- `tests/ruinas_v2_route_check.gd`: os pulos das áreas 1–4 e a queda do Despertar
- Oco persegue a 110 px/s (antes 90)
- **Correções rápidas da auditoria** (`docs/04_production/auditoria_2026-12-14.md`):
  - tela escala com a janela (stretch `canvas_items`, aspect `keep`) e cor de fundo escura: acabou a faixa cinza embaixo
  - Mariposa ataca debaixo de teto baixo (o mergulho só acaba numa batida de frente; o aviso não empurra contra o teto; o ponto de ataque fica abaixo do teto)
  - `GameFeel` (autoload): hitstop e tremor de câmera no acerto, na morte de inimigo e no dano
  - olhar para baixo/cima segurando S/W parado
  - abismo tira vida e devolve ao último chão seguro (não mata mais)
  - sombra do terreno sem a listra escura no fundo dos chãos grossos
- `tests/game_feel_check.gd`

- Pouso: o player emite `landed(velocidade_da_queda)` e `jumped`; o visual solta poeira (`scenes/vfx/vfx_dust.tscn`, `DustPuff`), achata o corpo (squash) e, em queda alta, treme a tela

- Lajes penduradas (`HangingSlab`): 2 correntes afundam ao pousar; 1 corrente treme, vira e derruba, e volta depois. Letras `=` e `~` no gerador de fases
- Salão dos Colossos (Área 4) refeito: rota de cima só por lajes penduradas até a saída alta, viga com Veio de Âmbar, chão de baixo com fosso de espinhos, nicho secreto atrás de parede rachada e torre para voltar
- Âncora do Limiar (Área 3): o bolsão vazio à direita do pilar virou um poço de lajes penduradas (a laje de uma corrente aparece aqui pela primeira vez, num lugar seguro) com Veio de Âmbar no fundo
- Salão dos Colossos com menos correntes: 7 lajes (antes 10) alternadas com dois arcos de pedra e torre em degraus; correntes mais finas e apagadas para não poluir a tela
- Salão dos Colossos: escadaria de volta à entrada para quem cai, 6 Ocos e 1 Mariposa no chão de baixo, nicho secreto movido para o pé da torre
- Gerador: `hang()` para decoração pendurada; teste que impede decoração flutuando
- Colossos semienterrados (`Colossus`) no lugar dos arcos do Salão: plataformas por cima e morro escalável para quem cai entre eles (arte provisória; prompt e molde em `docs/05_ai_handoffs/arquivo/prompts_arte_colossos.md`)
- Salão dos Colossos: rota de baixo vira só caminho de volta (colossos com costas lisas, torre lisa); um único Veio de Âmbar, na sacada da saída, como prêmio da rota de cima
- Colosso: costas com contorno curvo de manto (antes era um corte reto); molde e prompt atualizados
- Arte do colosso semienterrado integrada (`build_colossus` em `process_art.py`); a colisão do colosso agora segue o contorno da arte
- `tests/hanging_slab_check.gd`
- Abismo com cara de abismo: névoa escura e brasas laranja nos buracos que machucam (`AbyssHaze`, criada pela KillZone); KillZone das salas 5 e 7 mais perto da borda da tela

- Beiral de parede: plataforma presa numa parede de um lado só é desenhada como viga que sai da pedra com escora inclinada (arte recortada da referência do desenvolvedor, `build_ledge()`)
- `SupportPillar`: coluna de sustentação no fundo, sob os andares largos (nada parece solto no ar)
- Variação do 2º colosso do Salão (capuz rachado, espada quebrada)
- Teste: nada de pedra ou plataforma solta no ar nas Áreas 1–4; um único Veio de Âmbar no nível 1

- Cerimônia de item útil (`ItemGetSequence`): Veio de Âmbar e memórias sobem, brilham e entram no Eco-Vagante com o jogo pausado; depois o letreiro. A HUD pulsa o âmbar quando o máximo sobe
- Tela de nova habilidade (`AbilityGetScreen`, estilo Hollow Knight) para o Dash: jogo pausado, raios, medalhão com arte única (`habilidade_dash.png`), nome, descrição e tecla; "J Continuar"
- Teste `tests/item_get_check.gd` (as duas cerimônias)

- Âmbar de Colosso: o Veio de Âmbar agora é coletado com animação comum (sem pausar) e vai para a bolsa (HUD "+1"); a lasca só vem ao queimá-lo na Âncora de Eco (botão "Queimar âmbar", efeito `AmberOffering`)

### Changed
- Sons refeitos mais densos e carregados (pedido do dev): sem agudos limpos, impactos graves e sujos, sinos graves desafinados, coro por formantes nas cerimônias; vento das Ruínas com 24 s, ronco da terra, drone que "bate", gemidos de pedra e desabamentos ao longe.
- Pouso numa laje pendurada: mesmo som do chão, no bus `SFXSeco` (menos reverberação); o tilintar de corrente saiu.
- Eco Residual só cura ao acertar criaturas (parede rachada e espinhos não contam)
- `EnemyMothVisuals` troca o desenho provisório por `Sprite2D` + `AnimationPlayer`
- `tests/ruinas_layout_check.gd` segura o espaço no pulo (soltar cedo agora dá pulo curto)
- Dummy de treino com **vida infinita** (export `infinite_hp`, ligado por padrão): pisca e solta faísca, soma `total_damage_taken`, nunca morre
- Folha do player com células mais altas (299 px, linha de base 287) para caber a espada para cima/baixo; `offset` do `Sprite2D` do player e do corpo passa a −137,5 e `vframes` a 12. O `process_art.py` aceita a opção `"AIR"` (poses no ar alinhadas pelo último quadro)
- **Magia rebalanceada** (ficava de longe disparando sem parar): mana máxima `20 + (INT + FTH) * 4` (era `30 + (INT + FTH) * 8`; o Vagante cai de 182 para 96); Dardo de Eco custa 24 de mana e 8 de stamina (era 8/5) e vai até 280 px (era 750); Lança Cristalina 48/12 (era 16/8), 360 px; intervalo entre magias 0,5 s (era 0,35). No fim do alcance o projétil se desfaz com a faísca. `lifetime` virou `max_range` (px)
- **Tileset v2:** cenário das Ruínas com peças "dual grid" pintadas pela IA sobre moldes (16 combinações de vizinhos, com variações), no lugar das tiras coladas. Degraus, quinas e lajes finas vêm desenhados; plataforma vira laje caída; porta do chefe vira pilar do mesmo material
- Sombra do cenário mais suave (só o fundo dos blocos grandes) e com alcance maior (sem bordas duras)
- `tests/ruinas_layout_check.gd`: o dash do teste sai no alto do pulo (pela velocidade), não por tempo (o teste falhava às vezes)
- Cenário das Ruínas redesenhado em camadas (faixas de 1 tile inteiro, chão por cima) com sombra por shader (`terrain_shade.gdshader`): degraus, quinas, cantos de dentro e encontro de parede com chão sem emendas nem retângulos escuros
- Oco Cinzento não brilha mais em laranja antes de atacar: o aviso é só a pose de preparo (`windup_tint` removido)
- Portas das salas de teste: corredor fora da tela, `RoomExit` encostada no limite da câmera, `RoomEntry` no corredor; `Player.enter_transition()` saiu (agora `player.transition`)
- `test_level` e salas de teste usam o tileset: buraco da `test_level` passa de 120 para 96 px, plataforma em x 1062–1254 (topo y 139)
- Renascimento lembra a **sala** da Âncora: morrer em outra sala carrega a sala da Âncora. A sombra de eco fica na sala onde o player morreu
- Save: `scene` passa a ser a sala da Âncora; `lost_eco.scene`; altares acesos e itens coletados guardados como `cena::caminho` (saves antigos são convertidos)
- `begin_level()` não troca mais o ponto de renascimento ao entrar numa sala (só define o inicial de um jogo novo)
- O antigo "eco" da magia virou **mana** (`current_mana`, `mana_changed`, `spell_mana_cost`, `get_max_mana`); enche ao descansar e ao renascer. O **eco** agora é só o recurso perdido na morte
- Inimigos voltam também quando o player renasce depois de morrer (antes: só ao descansar)
- Save versão 2 (saves da versão 1 são ignorados)
- Fases chamam `GameManager.begin_level(level, player, spawn)` no lugar de `set_respawn_point` (aplica o save ao continuar); a sombra de eco passa a ser filha da fase
- test_level: inimigos agrupados no nó `Enemies` (com `EnemyRespawner`); caminhos viraram `Enemies/EnemyBasic` e `Enemies/EnemyDummy`
- Oco Cinzento: área do golpe ajustada à lâmina desenhada (alcance 48 → 36 px; `attack_range` 44 → 40); corpo e HurtBox do tamanho da arte; morte animada (2,2 s) no lugar de ficar semitransparente
- Dummy: HurtBox 71×62 → 56×62, do tamanho do desenho
- `HurtBox` movida para `scripts/systems/` e passa a informar a origem do golpe: `hurt(amount, source_position)`
- Player usa a folha do Eco-Vagante (64 px de altura no jogo); colisão 16×32 → 20×56; pulo -380 → -460; hitbox da espada um pouco mais alta (y -8)
- Sombra de eco nasce no último chão firme em que o player pisou (antes: exatamente onde morreu, o que podia ser no meio de um buraco)
- Sombra de eco só reage ao `Player` (antes: qualquer `CharacterBody2D`)
- EnemyDummy: raiz virou `CharacterBody2D` (sem layer, não recebe dano) com filho `HurtBox` (Layer 8 / Mask 2) que recebe os golpes; flash branco ao levar dano (nó `HitFlashTimer`); sinal `died`; sprite e colisão centralizados na origem do nó
- test_level: nó do dummy renomeado de `Node2D` para `EnemyDummy`
- Collision: nova Layer 5 (valor 16) "World" para chão/paredes; Player passa a ter Mask 16; layers nomeadas no Project Settings
- test_level: removidas sobrescritas `= null` sem efeito nas propriedades do Player

- EcoProjectile: `await create_timer` trocado por nó `LifetimeTimer`; projétil some ao tocar o cenário; dano só em `HurtBox`; acerta no máximo um alvo; `class_name EcoProjectile`
- Dardo de Eco passa a custar 5 de stamina além de 8 de eco (GDD 6.3); `spell_eco_cost` virou `int`

- Vagante Cinzento: INT inicial 9 → 10 (atende ao requisito INT ≥ 10 do Dardo de Eco). Eco máximo passa de 174 para 182; dano do Dardo de 41 para 42
- `player.gd` ganhou `class_name Player`

- Área 3 (Limiar) refeita: fosso de espinhos que ensina o golpe para baixo (pogo) perto da Âncora, colunata partida com beiral e laje de uma corrente até a torre da saída, abóbada no lugar do vazio de cima
- Área 2 (Escadaria): degraus e bloco soltos no ar trocados por beirais de parede; colunas de sustentação; nicho secreto com Fragmento de Memória
- Área 4 (Salão): desvio alto com laje curta pendurada no beiral, beiral de parede e laje comprida (nada solto)
- Cura rara: um único Veio de Âmbar no nível 1, na Âncora do Colosso (sala 7), depois do vão do dash e antes do chefe

- Colossos: o entulho desce em declive até o chão e o pé da arte encosta no chão (antes: corte reto e uma fresta, parecia flutuar)

### Removed
- Tileset v1 (`ruinas_chao/teto/parede/quinas/miolo/plataforma_*.png` e `build_tileset()`); as pinturas originais continuam em `assets/source/`
- `attack_damage` (não era usado; o dano vem do `CombatCalculator`), nó `Muzzle` sem uso, conceito antigo `Meshy_AI_...png` e `chao.png` (JPEG com extensão .png)

- A HUD continua animando com o jogo pausado (o número de eco conta no menu da Âncora)
- `PauseMenu`: sem o `blocked`; o Esc é ignorado quando outro menu já pausou o jogo
- Tema: estilo e cor de botão desativado (placa escurecida)
### Fixed
- Abismo: laje pendurada não vira mais "chão seguro" (voltar para uma laje que virou fazia cair de novo).
- Estátua flutuando sobre o fosso de espinhos (Área 4) e estandartes mal posicionados (Áreas 2, 3 e 4)
- Os atributos do player eram um recurso compartilhado da cena; agora cada player tem uma cópia (subir de nível não "vaza" para um Novo jogo)
- Logotipo: o miolo das letras (o, d, A) ficava magenta; `solid_core` não preenche mais buracos do desenho
- Descansar depois que um inimigo morto já tinha sumido dava erro ("previously freed instance") e os inimigos não voltavam (`enemy_respawner.gd`)
- Exports `attack_duration`, `attack_cooldown`, `dash_duration`, `dash_cooldown` e `spell_cooldown` não tinham efeito (os Timers usavam valores próprios); agora são copiados para os Timers no `_ready()`
- Ao morrer o player era apagado (`queue_free`) e o jogo travava sem respawn
- Morrer com 0 de eco zerava o valor guardado na sombra anterior, que continuava no mapa
- HUD mostrava valores iniciais fixos escritos na cena; agora lê o estado real do player ao conectar
- Magia lançada para a esquerda nascia do lado direito do player
- Ataque com espada para a esquerda quase não acertava: a forma da hitbox não era espelhada
- Hitbox da espada ficava na altura dos pés (abaixo do chão); agora fica no tronco, alcance de 8 a 60 px à frente
- Ataque físico só causa dano em `HurtBox` (removido o caminho por `body_entered`)

### Security
- Removida chave de API que estava exposta no GDD (precisa ser revogada no serviço emissor)