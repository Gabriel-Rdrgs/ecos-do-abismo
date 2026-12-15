# Auditoria do estado atual — 14/12/2026

> Pausa de features. Nada aqui foi implementado: é diagnóstico + proposta, aguardando aprovação.
> Base: código do repositório, cenas das Ruínas (áreas 1–4 no layout v2, salas 5–9 ainda no rascunho 1),
> o screenshot enviado (topo da **sala 6, Galeria**, janela maximizada 1366 × 698) e simulações headless.

---

## Etapa 1 — Auditoria

### 1. Visual / câmera

#### 1.1 Faixa cinza na parte de baixo da tela — **causa confirmada**
**O que acontece:** o `project.godot` não tem nenhuma configuração de *stretch* (seção `[display]` ausente).
Sem isso, o Godot usa o modo `disabled`: a área do jogo passa a ter **o tamanho da janela**, em pixels.
Na sua janela maximizada o jogo ficou com **1366 × 698** (reproduzi aqui: `viewport (1366, 698)`).

O fundo (`Background` → `FarRuins`, um `Sprite2D` num `CanvasLayer`) foi posicionado e escalado para cobrir
exatamente **1152 × 648**. Abaixo de y = 648 não há nada desenhado no fundo, então aparece a **cor de limpeza
padrão do Godot (cinza)**. O cenário (tiles) aparece normalmente nessa faixa, porque é desenhado no mundo,
e não no `CanvasLayer`. Por isso as paredes atravessam a faixa.

**Efeitos colaterais do mesmo problema:**
- Com a janela maior, o jogador **vê mais mundo do que as salas foram desenhadas para mostrar**: os limites da
  câmera e as bordas das salas ficam aparentes. É também por isso que a corrente do screenshot parece "pendurada
  no nada": o enquadramento muda.
- A HUD não escala (fica pequena em telas grandes).

**Correção (passo a passo):**
1. *Projeto → Configurações → Display → Window*:
   - `Viewport Width/Height` = 1152 × 648 (é o tamanho de referência atual);
   - `Stretch → Mode` = **canvas_items**: o jogo inteiro escala junto com a janela;
   - `Stretch → Aspect` = **keep**: barras pretas se a proporção for diferente. Alternativa: **expand**, que mostra um
     pouco mais de mundo, mas aí as salas precisam de margem.
2. *Rendering → Environment → Default Clear Color* = um cinza-azulado bem escuro (ex.: `#15171b`): se algo
   falhar, aparece "escuridão", e não um cinza de editor.
3. Trocar o `Sprite2D` do fundo por um nó que **sempre cobre a tela**: `TextureRect` com âncoras "Full Rect" e
   `stretch_mode = Keep Aspect Covered`. No passo de parallax (item 3.c) ele vira um `Parallax2D`.
   Como as 9 salas têm o mesmo fundo, o ideal é uma cena reutilizável `scenes/world/room_background.tscn`.

#### 1.2 Beirais e bordas pouco acabados
**Diagnóstico:**
- O `RuinTerrainArt` desenha as 16 combinações "dual grid", mas o **topo** de todo bloco é a mesma fiada de tijolo
  reta, sem cornija, pedras soltas ou musgo.
- As **quinas** são cortes secos.
- A **parte de baixo** de beirais e lajes termina num corte liso, sem tijolo quebrado, raiz ou pingente.
- As lajes atravessáveis (`-`) são uma placa solta, sem apoio.
- A peça "beiral com suporte" (mísula) ainda está pendente no backlog.
- Achei mais um problema: a sombra do shader (`terrain_shade.gdshader`) cria uma **faixa escura horizontal no meio
  de chãos grossos** (bem visível nas vistas gerais das áreas 1 e 4). Ela parece uma listra, e não profundidade.

**Proposta: uma camada de acabamento automática por cima do terreno, sem pintar à mão em cada sala.**
1. O `RuinTerrainArt` já sabe, para cada canto, quais dos 4 tiles são pedra. Com isso ele pode descobrir sozinho:
   - borda de cima (pedra com ar em cima);
   - quina externa e quina interna;
   - borda de baixo (pedra com ar embaixo);
   - face lateral.
2. Para cada tipo de borda, ele sorteia (sempre o mesmo pelo lugar, como já faz) um **sprite de acabamento**:

   | Tipo | Peças (2–4 variações cada) |
   |---|---|
   | Topo | cornija quebrada, pedrinhas, musgo cinza, fiapo de eco teal raro |
   | Quina externa | bloco lascado, pedra caída |
   | Quina interna | monte de entulho |
   | Embaixo | tijolos pendurados, raízes secas, "estalactite" de pedra |
   | Embaixo de beiral preso à parede | **mísula** (o suporte em forma de cunha) |
3. Arte: um prompt novo com uma folha de ~16 peças de 64 px, fundo magenta (mesmo fluxo do tileset v2).
   O corte seria um `build_edges()` no `process_art.py`.
4. Shader: limitar o escurecimento a uma faixa perto da superfície (ou fazer um degradê contínuo até o fundo).
   Assim some a listra.

### 2. Plataformas

**Situação atual (por sala):**

| Onde | O que é | Problema |
|---|---|---|
| Sala 6 (Galeria, rascunho 1 — o seu screenshot) | 6 lajes `-` soltas no ar | flutuam sem justificativa |
| Área 4 (Salão) | 8 lajes de **pedra sólida** com correntes desenhadas | parecem penduradas, mas não reagem a nada (são tiles) |
| Área 3 (Limiar) | vigas `-` entre o pilar e o bloco | ok (presas nas duas pontas) |
| Áreas 1–4 | beirais presos à parede | sem mísula (item 1.2) |

**A regra proposta está boa. Sugiro fechar assim:**

| Tipo | Visual | Comportamento |
|---|---|---|
| Beiral | preso na parede, com mísula embaixo | fixo |
| Laje de 2 correntes | correntes até o teto/viga | **fixa**: ao pousar, afunda ~3 px e volta (mola), as correntes balançam, sobe poeira |
| Laje de 1 corrente | uma corrente no meio | **instável**: ao pousar, inclina para o lado em que o player está (~12°). Depois de ~0,8 s gira e derruba quem está em cima. Volta à posição depois de ~2,5 s |
| Toda laje | — | poeira e som de pedra/corrente ao pousar |

**Como implementar (resumo para aprovação):**
1. Nova cena `scenes/world/hanging_slab.tscn` + `scripts/world/hanging_slab.gd`:
   - `AnimatableBody2D` na Layer 5 (mundo), com colisão atravessável por baixo (*one way*);
   - export `chain_count` (1 ou 2) e `width_tiles`;
   - um `RayCast2D` para cima acha o teto sozinho e a corrente é desenhada até lá (pedaços de `deco_corrente`, como o gerador já faz).
2. O player ganha o sinal `landed(fall_speed)`, emitido no frame em que ele passa do ar para o chão.
   Ele serve também para a animação de pouso e para a poeira.
   A laje percebe que alguém pousou por uma `Area2D` fina em cima dela (sem polling).
3. Nos mapas ASCII entram duas letras novas: `=` para laje de 2 correntes e `~` para laje de 1 corrente.
   O gerador troca essas letras pela cena.
4. As lajes `-` da sala 6 viram `=`/`~` quando a área 6 for refeita (já está na fila das áreas 5–9).

### 3. Level design

#### 3.1 Espaço vazio sem propósito — **preciso que você confirme qual sala**
Encontrei três candidatos:

| Candidato | Onde | Por que está vazio |
|---|---|---|
| **A — Sala 6, Galeria** (o screenshot) | topo: entre o desvio (colunas 0–4) e a chegada (16–25), ~11 × 8 tiles | só uma laje solta embaixo; o vão não tem desafio, inimigo nem leitura |
| **B — Área 3, Limiar** | bolsão à direita do pilar (colunas 30–39, linhas −5 a 5), ~10 × 11 tiles | só se chega caindo da viga; não tem nada dentro |
| **C — Área 4, Salão** | metade esquerda alta, acima do chão de baixo | é "céu" entre as lajes; tudo bem ter ar, mas é muito ar parado |

**Sugestões:**
- **A:** a sala 6 vai ser refeita como *Poço da Galeria* (vertical, áreas 5–9). Nesse vão entra uma sequência de
  lajes de 1 corrente (instáveis) com uma Mariposa: o vazio vira o desafio.
- **B:** transformar o bolsão num **pequeno santuário de lore**:
  - uma estela com 1 frase sobre o Limiar;
  - uma Lasca de Âmbar;
  - para sair, uma **laje de 1 corrente** que sobe até a viga.
  
  Alternativa mais simples: **encolher** a sala, preenchendo o bolsão com pedra.
- **C:** mantém o ar (é a sala dos colossos), mas com uma estátua colossal **no plano do meio** (atrás do player,
  à frente do fundo), mais o bando de mariposas do item E1. O vazio vira cenário.

#### 3.2 Área 4: o chão de baixo torna as lajes inúteis
**Diagnóstico:** hoje o chão de baixo é plano, seguro e chega à **mesma saída**, pelo degrau da direita.
Quem cai não perde nada, e quem nem tenta as lajes também não. Recomendo combinar três ideias:
1. **As lajes são o caminho curto para a saída.** A porta para o Corredor sobe para a altura das lajes.
   O chão de baixo **não chega** à porta: termina numa sala de Ocos com um **elevador de corrente** que sobe até a
   1ª laje. Cair custa tempo e uma luta, não a vida (princípio 3 do layout v2).
2. **Recompensa só em cima:** um Veio de Âmbar no meio da rota de cima, além do Fragmento no desvio alto que já existe.
3. **Embaixo também tem algo, mas com risco:** um trecho de espinhos e os Ocos em dupla. No fim, um **atalho**
   (a mesma porta de um lado só) que volta para a entrada. Quem explora embaixo ganha o atalho; quem faz a rota de cima ganha tempo e âmbar.

### 4. Buracos e transições

**Diagnóstico:** hoje existem **quatro tipos de buraco que são iguais na tela**:
- abismo com morte (`KillZone`, salas 5 e 7);
- buraco de passagem dentro da sala (Área 2);
- queda para outra sala (fim da Área 1);
- fosso de espinhos (Área 1).

O jogador só descobre qual é pulando.

**Proposta de linguagem visual (ensinar uma vez, usar sempre):**

| Tipo | Leitura visual | Sinal | Resultado |
|---|---|---|---|
| **Abismo** | névoa escura subindo do fundo, cinzas laranja (cor do Abismo), bordas quebradas com estacas tortas | vinheta escura quando o player se aproxima da borda | dano + volta ao último chão seguro (ver pergunta 2) |
| **Passagem sem volta** | luz **teal** fraca vindo de baixo, correntes partidas penduradas na borda | uma estela com runa apontando para baixo na beirada | troca de sala (queda) |
| **Passagem com volta** | o mesmo buraco, mas com **um caminho de subida visível**: corrente para escalar, elevador de corrente ou plataforma que sobe | o próprio objeto de subida | troca de sala ou desce de andar |
| **Buraco de andar** (dentro da sala) | fundo visível (a câmera mostra o chão de baixo) | — | só desce |

Também proponho **olhar para baixo**: segurar S parado por 0,4 s faz a câmera descer ~120 px (como no Hollow Knight).
Nas áreas altas (2 e 4) hoje o pulo em buraco é às cegas.

**Mapa de transições (definição):**

| De → para | Tipo | Volta? |
|---|---|---|
| 1 → 2 | queda | **não** (sem volta, por design) |
| 2 → 3, 3 → 4, 4 → 5 | portas | sim |
| 2 (andares) | buracos de andar | sim, pela própria sala (escada de volta em outro ponto) |
| 4 (chão de baixo → lajes) | elevador de corrente | sim (item 3.2) |
| 7 → 3 | atalho (porta de um lado só) | sim, depois de aberto |

**Animações necessárias:**

| Animação | Quadros | Uso |
|---|---|---|
| `land` (pouso leve) | 2–3, ~0,12 s | toda aterrissagem: agacha e levanta |
| `land_hard` (pouso pesado) | 3–4, ~0,35 s, sem controle | queda maior que ~5 tiles: ajoelha, com poeira e tremor leve de câmera |
| `fall_long` | 2–3 em loop | queda longa: capa esvoaçando (troca do `fall` depois de ~0,4 s caindo) |
| `climb_chain` | 4 em loop + 2 de saída | subir corrente |
| `ride_lift` | reaproveita `idle` | elevador |
| entrada por queda | sem arte nova | a tela clareia com o player já caindo e `land_hard` ao tocar o chão |
| volta do abismo | já existe (fade do `PlayerHazard`) | trocar o fade por "desfazer em eco": partículas teal |

### 5. IA da Mariposa perto do teto — **causa confirmada**
**Teste:** pus o player no corredor de cima da Área 3 (teto baixo) com uma Mariposa ao lado.
Em 400 frames ela fez **4 avisos, cada mergulho durou 1 frame, 0 de dano**. Ou seja: ela "ameaça" e nunca ataca.

**Causa (em `scripts/enemy/enemy_moth.gd`):**
1. No aviso (`WINDUP`) ela **recua**: `velocity = ... - dive_direction * recoil_speed`.
   Como ela mira para baixo (o player está embaixo), recuar é ir **para cima, contra o teto**.
   Então o `move_and_slide()` registra uma colisão.
2. No primeiro frame do mergulho (`DIVE`) o código faz `if get_slide_collision_count() > 0: _start_recover()`.
   Só que esse número é **do movimento anterior** (o `move_and_slide()` roda depois, em `enemy_base.gd:51`).
   Ela lê a batida no teto do aviso e acha que o mergulho bateu em algo: vai para `RECOVER` na hora.
3. **Agravante:** o ponto de ataque fica 120 px acima do player (`attack_offset`). Debaixo de um teto baixo esse
   ponto fica **dentro da pedra**, então ela fica espremida no teto e só ataca quando estoura o `max_chase_time` (1,4 s).

**Correção (passo a passo):**
1. No `DIVE`, só encerrar o mergulho por colisão **de frente**: percorrer as colisões
   (`get_slide_collision(i).get_normal()`) e parar só se `normal.dot(dive_direction) < -0.5`.
   Também ignorar o 1º frame do mergulho.
2. No `WINDUP`, se ela já está encostada no teto ou numa parede (`is_on_ceiling()` / `is_on_wall()`), zerar a
   parte do recuo que empurra contra a superfície.
3. No `CHASE`, limitar o ponto de ataque para ficar **abaixo do teto**: um `RayCast2D` para cima a partir do player.
   Se houver teto a menos de 120 px, o ponto desce para 24 px abaixo dele.
4. Teste novo no `tests/moth_check.gd`: "teto baixo: o mergulho machuca o player parado".

**Outras observações de IA:**
- A Mariposa não tem desvio de obstáculos: persegue em linha reta. Atrás de uma parede ela fica "colada" até
  `max_chase_time`. Proposta barata: se o `SightRay` estiver bloqueado, ela sobe ou desce até ver o player.
- O Oco não reage a cair em outro andar nem a ser pogado. Isso fica para o passe de postura/stagger, já planejado.

### 6. Outros problemas encontrados (além dos seus)

| # | Problema | Por que importa |
|---|---|---|
| 6.1 | **O jogo não tem nenhum som** (zero `AudioStreamPlayer` no projeto) | é o maior ganho de "sensação" possível agora; o Hollow Knight vive do som |
| 6.2 | **Sem *hitstop* nem tremor de câmera** no golpe, no dano e na morte de inimigo | os golpes parecem "de papel" |
| 6.3 | Sem animação de pouso (o player só troca `fall` → `idle`) | ver item 4 |
| 6.4 | Fundo estático: as estátuas do `DecorBack` andam 1:1 com o mundo e parecem coladas no cenário | falta profundidade (parallax já está no backlog) |
| 6.5 | Listra escura do shader dentro de chãos grossos | ver 1.2 |
| 6.6 | Dois Fragmentos de Memória (Área 4 e sala 6 do rascunho 1) | some quando a sala 6 for refeita |
| 6.7 | Sem "olhar para baixo/cima" na câmera | pulos às cegas nas salas altas |
| 6.8 | Os abismos matam (`KillZone`) enquanto os espinhos devolvem | regras diferentes para perigos parecidos (pergunta 2) |

---

## Etapa 2 — Identidade única ("isso é Ecos do Abismo")

| # | Ideia | O que o jogador vive | Esforço | Como se liga ao que existe |
|---|---|---|---|---|
| E1 | **Mariposas de luz** | Bandos de pequenas mariposas de cinza pousam em fontes de luz (Âncoras, veios, a lâmina teal do player). Ao passar, elas levantam voo e se espalham; ao bater, fogem. Elas também **pousam nas paredes rachadas**: a dica do segredo vem do próprio mundo, não de uma placa | médio | boids simples ou `CPUParticles2D` com atração; reaproveita a arte da Mariposa em miniatura; casa com o inimigo e o nome do jogo |
| E2 | **Correntes que ressoam** | Toda corrente reage: balança ao pousar ou bater, e dá uma nota metálica. Golpear uma corrente faz o anel de ressonância do pogo; dá para **pogar em correntes** (quebra-cabeças de plataforma) | médio | `HangingSlab` (item 2), `vfx_pogo_ressonancia`, pogo com devolução de stamina (já calibrado) |
| E3 | **Colossos que observam** | As estátuas gigantes do fundo **viram a cabeça devagar** acompanhando o player. Nas áreas importantes, uma lágrima de luz teal escorre | baixo/médio | `DecorBack`: cabeça em sprite separado com rotação ou 3 quadros; arte da estátua já existe |
| E4 | **Eco perdido como mariposa** | Ao morrer, o eco não vira uma "sombra" genérica, e sim uma **mariposa grande de luz** circulando o local. Recuperar é alcançá-la; se você demorar, ela se afasta um pouco | médio | troca o visual e o comportamento do `eco_shadow`; reforça o tema da luz |
| E5 | **Cinzas que respondem** | O ar tem cinza fina. O dash abre um "rastro" nela, golpes empurram as partículas, o mergulho da Mariposa deixa uma linha de cinza e o pouso levanta um sopro | baixo/médio | partículas globais com um campo de vento simples; poeira do pouso (item 2) |
| E6 | **Golpe com eco** (assinatura de combate) | Cada acerto dá 50 ms de *hitstop*, um anel teal e uma "cópia fantasma" do inimigo deslocada por 0,1 s, como um eco visual | baixo | `player_combat.gd`, VFX existentes, a câmera (6.2) |
| E7 | **Âncoras como faróis** | Cada Âncora acesa solta um fio de luz e mariposas que sobe até o céu, visível no **fundo** de outras salas: navegação sem mapa | baixo/médio | `checkpoint.gd` (`lit_checkpoints` já está no save) + camada de parallax |

---

## Etapa 3 — Plano de ação priorizado

### (a) Correções rápidas
| Problema / melhoria | Categoria | Impacto | Esforço | Arquivos / cenas |
|---|---|---|---|---|
| Faixa cinza: *stretch* `canvas_items` + aspect `keep` + cor de limpeza escura + fundo que cobre a tela | cenário | alto | baixo | `project.godot`, nova `room_background.tscn`, 9 salas + `test_level`, gerador v2 |
| Mariposa travada no teto (colisão de frente, recuo sem empurrar, ponto de ataque abaixo do teto) + teste | IA | alto | baixo | `enemy_moth.gd`, `tests/moth_check.gd` |
| *Hitstop* (50 ms) + tremor leve de câmera no acerto e no dano | animação (feel) | alto | baixo | `player_combat.gd`, `player_defense.gd`, `game_camera.gd` |
| Olhar para baixo (segurar S parado) | layout (câmera) | médio | baixo | `game_camera.gd`, `player.gd` |
| Listra escura do shader nos chãos grossos | cenário | médio | baixo | `assets/shaders/terrain_shade.gdshader` |

### (b) Melhorias importantes
| Problema / melhoria | Categoria | Impacto | Esforço | Arquivos / cenas |
|---|---|---|---|---|
| Sinal `landed` + animação de pouso leve/pesado + poeira | animação | alto | médio (arte: 2 tiras) | `player.gd`, `player_visuals.gd`, `player.tscn`, prompt de arte novo |
| Lajes suspensas (2 correntes fixa, 1 corrente instável, reação ao pouso) + letras `=`/`~` no gerador | mecânica / cenário | alto | médio | nova `hanging_slab.tscn/.gd`, `build_ruinas_v2.gd`, mapas `.txt` |
| Área 4: lajes = caminho curto; chão de baixo = Ocos + elevador de corrente + atalho | layout | alto | médio | `04_salao.txt`, nova `chain_lift.tscn/.gd`, `one_way_door` |
| Linguagem visual dos buracos (abismo × passagem) + estela de aviso | cenário / layout | alto | médio | `kill_zone.tscn`, novo VFX de névoa, mapas, `layout_ruinas_cinzentas.md` |
| Som básico (passos, pulo, pouso, golpe, acerto, dano, Mariposa, corrente, Âncora) | mecânica (feel) | alto | médio | novo autoload `AudioManager`, sons (geração ou banco livre) |
| Acabamento de bordas (camada automática + mísula) | cenário | alto | médio/alto (arte) | `ruin_terrain_art.gd`, `process_art.py`, prompt novo |
| Espaço vazio (depois da sua resposta) | layout | médio | baixo | mapa da sala escolhida |
| Corrente de escalar (volta de passagens) + animação `climb_chain` | mecânica / animação | médio | médio/alto | nova cena, `player.gd` (estado novo), arte |

### (c) Polimento e diferenciais
| Problema / melhoria | Categoria | Impacto | Esforço | Arquivos / cenas |
|---|---|---|---|---|
| E6 Golpe com eco (fantasma + anel) | animação | alto | baixo | `player_combat.gd`, VFX |
| E5 Cinzas que respondem | cenário | médio | baixo/médio | partículas globais, `player.gd` |
| E3 Colossos que observam | cenário | alto (memorável) | baixo/médio | `DecorBack`, arte da cabeça |
| E1 Mariposas de luz (e dicas de segredo) | cenário / mecânica | alto | médio | nova cena de bando, `breakable_wall`, `checkpoint` |
| E2 Correntes que ressoam + pogo em corrente | mecânica | alto | médio | `hanging_slab`, `player_combat.gd` |
| Parallax em camadas (já no backlog) + E7 Âncoras como faróis | cenário | alto | médio | `room_background.tscn`, `checkpoint.gd` |
| E4 Eco perdido como mariposa | mecânica | médio | médio | `eco_shadow.gd/.tscn` |
| `fall_long`, entrada por queda com `land_hard`, volta do abismo "em eco" | animação | médio | médio | `player_visuals.gd`, `player_hazard.gd` |

**Ordem sugerida:** toda a (a) num passe só. Depois, da (b): pouso → lajes → Área 4 → buracos → som. As áreas 5–9
já devem ser construídas com as lajes e a linguagem de buracos novas.

---

## Decisões (14/12/2026)
- **Abismo:** tira vida e devolve ao último chão seguro (como os espinhos; usa o `PlayerHazard`). A `KillZone` deixa de matar nos abismos.
- **Laje de 1 corrente:** gira e derruba o player, depois volta (não cai de vez).
- **Tela:** stretch `canvas_items`, aspect **keep**.
- **Espaço vazio:** é o **B** (bolsão à direita do pilar, Área 3).
- **Aprovado:** seguir com o plano inteiro, mais melhorias de layout em todas as áreas.

## Andamento
- [x] (a) Correções rápidas: tela, Mariposa no teto, hitstop + tremor, olhar para baixo, listra do shader; abismo devolve sem matar.
- [x] (b1) Pouso: sinal `landed`, poeira, squash leve/pesado.
- [x] (b2) Lajes penduradas (2 correntes fixas, 1 corrente vira) e Área 4 refeita (saída alta, chão de baixo com fosso, nicho secreto e torre de volta).
- [x] (b3) Espaço vazio B (Área 3): poço de lajes até a viga de cima, Veio de Âmbar e cristais no fundo.
- [x] (b4) Abismo: névoa escura + brasas laranja automáticas; KillZone perto da borda da câmera. (Falta: luz teal + estela nos buracos de passagem.)
- [x] (b5) Equilíbrio visual (pedido do dev): Área 4 com 7 lajes + 2 arcos + torre em degraus (11 correntes em vez de ~19); correntes mais finas e apagadas. Regra: no máximo ~4 correntes por tela.
- [x] (b6) Quem cai na Área 4 volta pela escadaria até a entrada (ou pela torre até a saída); chão de baixo com 6 Ocos + Mariposa. Decoração nunca flutua (teste automático).
- [x] (b7) Arcos trocados por colossos semienterrados (decisão do dev): escaláveis pelos dois lados. Falta a arte final (prompt + molde prontos).
- [x] (b8) Rota de baixo só volta (colossos assimétricos, torre lisa); um Veio de Âmbar por sala, como prêmio no topo.
- [x] (b9) Arte do colosso integrada; colisão segue o contorno da arte. Variação `_b` (capuz rachado, espada quebrada) no 2º colosso.
- [x] (b10) Pedido do dev: nada solto no ar — beirais de parede com escora (arte da referência do dev), colunas de sustentação sob os andares largos da Escadaria, desvio do Salão refeito; teste automático para pedra/plataforma solta.
- [x] (b11) Área 3 (Limiar) refeita: fosso de espinhos que ensina o golpe para baixo perto da Âncora, colunata partida, beiral, laje de uma corrente, abóbada no lugar do vazio de cima.
- [x] (b14) Pedido do dev: âmbar com coleta comum; a lasca vem ao queimá-lo na Âncora. Colosso sem corte reto nem fresta no pé.
- [x] (b13) Coleta com cerimônia: memória pausa e entra no player; habilidade essencial (Dash) abre a tela de nova habilidade com arte única.
- [x] (b15) Som básico (6.1): autoload `AudioManager`, 45 sons gerados por síntese (`tools/audio/gen_sfx.py`), vento das Ruínas em laço, reverberação de ruína no bus SFX. Inimigos avisam também pelo som. Refeito denso/grave a pedido do dev; pouso na laje seco; sistema de sussurros (falas em latim gravadas pelo dev). Pendente: trilha do chefe.
- [x] (b16) Áreas 5–9 no layout v2: Ponte das Correntes (abismo, ponte partida em pilares, lajes, 2 Mariposas, atalho pelo túnel do teto), Poço da Galeria (4 andares, Dash no topo, nicho secreto do Olhar Faminto), Âncora do Colosso (3 vãos com dash sobre espinhos, Fôlego só com dash, Veio de Âmbar, atalho para a sala 3), Arena (lajes para fugir da investida) e Câmara da Visão. Laje pendurada nunca vira "chão seguro" do abismo.
- [x] (b12) Cura rara: um único Veio de Âmbar no nível 1, na sala 7 (antes do chefe). Os Veios das salas 2–4 saíram (o nicho secreto da Escadaria agora guarda um Fragmento de Memória).

## Perguntas antes de implementar
1. **Espaço vazio:** é o candidato **A** (sala 6, Galeria, o screenshot), o **B** (bolsão à direita do pilar na
   Área 3) ou o **C** (alto da Área 4)?
2. **Abismo:** continua **matando** (perde o eco, volta à Âncora) ou passa a funcionar como os espinhos
   (**dano + volta ao chão seguro**, como no Hollow Knight)? Recomendo dano + volta, deixando a morte para os chefes e
   os inimigos.
3. **Laje de 1 corrente:** além de girar e derrubar, ela deve **cair de vez** (e reaparecer depois), ou só girar e voltar?
4. **Aspect da tela:** `keep` (barras pretas em telas fora de 16:9, enquadramento sempre igual) ou `expand`
   (sem barras, mostra um pouco mais de mundo)? Recomendo `keep` por enquanto.
