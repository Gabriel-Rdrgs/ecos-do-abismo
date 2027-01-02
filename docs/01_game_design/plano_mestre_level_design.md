# Plano Mestre de Level Design — Ecos do Abismo
> **Padrão-alvo:** Grandeza arquitetônica e ritmo de **Cidade das Lágrimas (Hollow Knight)** + Interconexão espacial de **Lordran (Dark Souls 1)** + Fluidez sensorial e leitura luminosa de **Ori**.
> **Princípio de execução:** **Crescer e elevar sem jogar fora o que já funciona.** Temos 45 salas jogáveis, sistema de combate 60 FPS, artes pintadas e bateria de testes automatizados. Nenhuma remodelação quebra a campanha jogável nem as flags de save — avançamos em ondas testáveis, área por área, atualizando `mapa_mundo.json`, `data/world_map.tres`, os moldes e os mapas do Cálamo juntos.

---

## 1. Anatomia do Padrão-Ouro (Os Microdetalhes que Tornam Esses Jogos Inesquecíveis)

### 1.1. O Segredo da Cidade das Lágrimas (Hollow Knight)
1. **Salas-Catedral (Escala Monumental):**
   - Salas principais não são corredores de `1–2` telas de altura. Elas têm **3 a 6 telas de altura** e **5 a 8 telas de largura**, com vários andares empilhados dentro da *mesma* sala.
   - O jogador olha para cima e vê pontes, janelas góticas/monumentais, elevadores, candelabros e plataformas inalcançáveis que despertam curiosidade imediata.
2. **Alternância Exterior Monumental ↔ Interior Íntimo:**
   - Você atravessa uma ponte aberta sob chuva/névoa vendo torres distantes no fundo → entra por um arco numa construção fechada (torre de guarda, capela, salão de estudo, casa silenciosa) com teto baixo, iluminação quente, acústica abafada e combate tenso → sobe por dentro da construção e sai por uma sacada lá no topo de volta ao exterior, olhando a ponte lá embaixo de onde veio!
   - Esse contraste cria **sensação de lugar real** (arquitetura habitada, não blocos soltos no ar).
3. **Múltiplos Caminhos que se Multiplicam com Habilidades:**
   - Uma mesma sala-catedral tem:
     - **Rota térrea** (acessível na 1ª visita — geralmente mais perigosa ou mais longa);
     - **Rota média** (abre com Dash ou Pulo Duplo — permite flanquear inimigos ou cortar caminho);
     - **Rota alta / telhados / poços** (abre com Garra, Investida ou Queda de Impacto — leva a câmaras secretas, atalhos entre áreas e relíquias poderosas).
4. **Momentos de Respiro Contemplativo ("O Banco com Quirrel"):**
   - Entre dois trechos tensos, existe uma janela gigante, um mirante silencioso ou um banco/Âncora onde nada ataca — apenas chuva, luz atravessando o vidro, música suave e a escala do mundo te lembrando *onde você está*.
5. **Três Camadas de Profundidade Real:**
   - **Fundo distante (parallax lento):** silhuetas gigantes de colossos, torres, arcos e janelas que localizam o jogador no mundo (você vê a Fortaleza de longe da Vila, vê o Vale da Ponte, vê o Abismo lá embaixo).
   - **Plano jogável (contraste nítido):** piso, paredes, beirais e travas com leitura imediata em 60 FPS.
   - **Primeiro plano (silhuetas escuras passando rápido na frente da câmera):** pilares cortados, correntes, grades e folhagem que dão sensação de câmera cinematográfica.

### 1.2. O Segredo de Lordran (Dark Souls 1)
1. **O "Efeito Elevador para Firelink Shrine":**
   - O momento mais amado de Dark Souls 1 é passar 40 minutos subindo *Undead Burg → Undead Parish*, entrar num elevador achando que vai para uma nova área... e **descer de volta no Santuário inicial**, abrindo um atalho permanente que transforma a geografia inteira na sua cabeça.
   - No *Ecos do Abismo*, o **Santuário das Almas** precisa ser esse núcleo vivo: quase toda área precisa eventualmente **dobrar de volta** para ele ou para uma área vizinha por um atalho inesperado (elevador, alçapão, ponte partida, cripta).
2. **Regra dos Laços Fechados (Zero "Corredores de Ida e Volta"):**
   - Se o jogador entra num ramo lateral ou enfrenta um trecho difícil, no final ele não deve ter que caminhar tudo de volta pelo mesmo corredor morto — ele abre uma **porta de mão única**, solta uma **ponte**, ativa um **elevador** ou cai num **alçapão** que fecha um laço de volta à Âncora.
3. **Ver Antes de Alcançar (Teasing Espacial):**
   - Você enxerga a sala, a relíquia, o NPC ou a área vizinha *através de uma grade, de um abismo, de um piso rachado ou de uma sacada alta* horas antes de conseguir chegar lá. Quando finalmente entra naquele lugar, reconhece o outro lado da grade.
4. **Inimigos Coreografados pela Arquitetura (Nunca Enfileirados):**
   - Cada encontro é um pequeno quebra-cabeça espacial:
     - **Combinação de papéis:** 1 inimigo de frente/escudo segurando a passagem + 1 inimigo à distância no mezanino acima (ou voando no vão).
     - **Recompensa por observação:** quase todo encontro difícil tem uma **rota de flanqueamento** (subir pela viga lateral, cair por trás com Queda de Impacto, usar o terreno para isolar um inimigo de cada vez).
     - **Risco × Recompensa claro:** caminho direto = combate honesto; desvio difícil com inimigo de elite = relíquia, Fragmento de Memória ou atalho permanente.

### 1.3. O Segredo Sensorial de Ori
1. **Luz Natural como Bússola Silenciosa:**
   - Sem setas na tela: fachos de luz (`light_shaft`), poeira pintada flutuando, clarões de cor quente em portas/Âncoras e brilhos sutis em caminhos altos guiam o olhar naturalmente.
2. **Mundo Vivo que Reage ao Jogador:**
   - Folhas, raízes, estandartes, poças d'água, cinzas e props destrutíveis (`ReactiveProp` / `BreakableProp`) respondem a cada passo, dash e golpe.
3. **Fluxo de Movimento Contínuo ("Playground de Habilidades"):**
   - Depois de desbloquear **Dash + Pulo Duplo + Garra + Investida + Queda de Impacto**, atravessar áreas antigas deve parecer uma dança acrobática deliciosa — encadeando wall-jump → dash → pogo → pulo duplo → queda de impacto sem travar em tetos baixos ou quinas chatas.

---

## 2. Diagnóstico Real do Mapa Atual (`mapa_mundo.json` — 14 áreas, 45 salas prontas)

A boa notícia: **a macro-estrutura das 14 áreas e suas 22 conexões entre áreas em `mapa_mundo.json` já é excelente** (o jogador nasce no fundo em R0, sobe até o Santuário e depois desce de volta para o Abismo por múltiplos caminhos).

O gargalo atual está **dentro das salas e nas conexões secundárias**:

| Área Pronta | Salas Hoje | Maior Sala Hoje | Diagnóstico Honesto | O que Falta para o Padrão HK + DS1 |
|---|---|---|---|---|
| **Ruínas Cinzentas** | 10 (`R0–R9`) | `R6 (2×5)` | Boa curva de tutorial, mas linear demais (`R0→R9` em linha reta). `R3c/R3g` (Cripta do Limiar) ainda não existem em cena; `R4` (Salão dos Colossos) tem só 2 telas de altura. | Transformar **`R4` (Salão dos Colossos)** numa catedral de `5×4` com rotas altas de retorno (Garra/Pulo Duplo/Investida); construir o **laço `R3 → Cripta do Limiar → R6`** (estilo DS1); melhorar `R2` e `R6` com fachos de luz, interiores de nichos e vistas dos colossos. |
| **Santuário das Almas** | 6 (`S1–S6`) | `S5 (2×6)` | Funciona como hub, mas `S2/S3/S4` parecem corredores planos; ainda não dá o arrepio de *Firelink Shrine* vendo o mundo ao redor. | Elevar **`S2` (Praça)** em profundidade e verticalidade (mirante/sacadas altas acessíveis com Garra/Pulo Duplo, silhuetas da Vila acima e do Abismo abaixo); adicionar **atalho vertical da Vila (`V3/V4 → S5` torre)** e **atalho das Cavernas (`K3 → S4` alto)**; deixar o elevador `S6` visualmente imponente desde a 1ª visita. |
| **Vila Cerrada** | 5 (`V1–V5`) | `V2 (5×3)`, `V5 (13×1)` | **Maior oportunidade imediata de salto!** Hoje é muito curta e baixa (`V1/V3/V4` têm só 2 telas de altura). Parece uma sequência de 4 telinhas antes da ponte. | **Nossa Vitrine "Undead Burg + Cidade das Lágrimas":** transformar `V2` (Praça/Ruas) em **`6×5` telas** com **exteriores chuvosos/cinzentos + interiores de casas/oficinas + telhados escaláveis (Garra/Pulo Duplo)**; transformar `V3` (Capela) numa nave gótica vertical (`4×4`) com campanário e sacada externa; ligar o **Porão (`V4`)** num laço de volta à `V1` / `S5` (efeito DS1!). |
| **Cavernas de Cristal** | 8 (`K1–K8`) | `K3 (2×9)`, `K8 (2×7)` | Bons poços verticais (`K3`, `K8`), mas as salas horizontais (`K1, K2, K4, K5, K6, K7`) são baixas (`2–3` telas) e falta um grande átrio central que conecte tudo. | Elevar **`K4` (Laboratório) ou `K6` (Espelhos)** a uma **Catedral de Quartzo (`6×5`)** com passarelas em 3 andares, espelhos gigantes no fundo, interiores de laboratório dos Oráculos e atalhos verticais que abrem com Garra/Investida/Queda de Impacto; criar laço direto `K6 ↔ K1` (encurtando o retorno). |
| **Pântano da Podridão** | 9 (`M1–M9`) | `M5 (3×7)` | Nossa área mais polida hoje (boa atmosfera, boa verticalidade em `M5`, boa ligação `M4 ↔ C1`). Ainda pode ganhar mais sensação de "academia arruinada habitada". | Enriquecer **`M3` (Academia)** com **interiores fechados de biblioteca/auditório** acessíveis por portas/arcos (chuva de esporos fora, silêncio de velas e estantes dentro), mais rotas altas pelos telhados da estufa (`M4`) com Pulo Duplo/Garra e um laço extra ligando `M7 (Lagoa) ↔ M3`. |
| **Vale dos Colossos** | 7 (`C1–C7`) | `C3 (7×5)` | Escala externa promissora, mas ainda parece protótipo em vários trechos; falta contraste entre o exterior ventoso sobre os corpos dos colossos e **interiores ósseos/mecânicos dentro deles**. | Transformar **`C3` (Torso/Peito)** e **`C5` (Rosto)** com **câmaras internas dentro dos Colossos** (entrando por rachaduras/olhos/boca — silêncio de catedral de pedra lá dentro, vento forte e nuvens lá fora!), encontros coreografados com altura e rotas de retorno rápido entre `C7 (Mirante) ↔ C1`. |

---

## 3. Diretrizes para as 8 Áreas Futuras (Já Nascendo no Padrão-Ouro)

Sem aumentar o número de áreas (continuam as **14 áreas**), cada área futura já será projetada desde o 1º rascunho com sua **Sala-Catedral**, seu **contraste Exterior ↔ Interior** e seus **Laços estilo DS1**:

1. **Cidade Afundada (`U1–U10`) — A Nossa "Cidade das Lágrimas" Principal:**
   - **Escala:** torres submersas até a cintura, chuva eterna escorrendo das Cavernas acima, pontes suspensas em 3–4 andares, janelas colossais com água batendo do lado de fora.
   - **Exterior ↔ Interior:** pontes chuvosas sob céu de caverna ↔ interiores secos de bibliotecas afogadas, salões de escribas, elevadores de bronze e o observatório da Arquivista.
   - **Interconexão DS1:** conecta com **5 lugares** (`S6` elevador do Santuário, `M9` do Pântano, `K8` Descida das Cavernas, `Q7` Calha do Arquivo, `E6` queda das Fendas + `I2` para o Abismo).
2. **Fortaleza da Lótus (`F1–F7`) — A Nossa "Anor Londo":**
   - Salões brancos e dourados de `5×6` telas, vitrais gigantes com fachos de luz inclinados, passarelas altas de contra-ataque sobre cavaleiros de lótus, e o **atalho `F4 → S4`** dobrando direto de volta para o Santuário.
3. **Arquivo Silente (`Q1–Q7`):**
   - Biblioteca vertical abissal (`Q2 5×5`, `Q6 1×13`) onde o som é mecânica; mezaninos de estantes escaláveis em 4 andares + Calha secreta descendo direto na Cidade Afundada.
4. **Ninhal de Cinza (`N1–N5`), Fendas do Abismo (`E1–E6`), Abismo Ígneo (`I1–I9`), Trilha dos Penitentes (`P1–P3`) e Núcleo do Vazio (`Z1–Z4`):**
   - Todas seguindo a mesma regra: zero corredores planos sem propósito, sempre 3 camadas de profundidade, iluminação narrativa e múltiplos caminhos para quem domina as habilidades.

---

## 4. Checklist Obrigatório de Aprovação ("Selo Cidade das Lágrimas / DS1")

Nenhuma sala remodelada ou nova será considerada concluída até cumprir **todos** os itens aplicáveis:

1. **Proporção & Respiro:** Salas principais têm pelo menos `3` telas de altura (e a Sala-Catedral da área tem `4–5+` telas) com múltiplos andares empilhados.
2. **Contraste Arquitetônico:** Pelo menos 2 salas da área misturam **exterior aberto + interior fechado** (mudança de fundo, luz e ambiência sonora).
3. **Múltiplos Caminhos:** Toda sala grande oferece pelo menos **2 caminhos** (1 na chegada + 1 rota alta/baixa de flanqueamento ou retorno com habilidade futura).
4. **Teasing ("Ver Antes de Alcançar"):** Pelo menos 1 item, atalho ou sala vizinha visível antes de ser alcançável.
5. **Laços de Atalho:** Toda área tem pelo menos **2 laços fechados** (porta de mão única, ponte que cai, elevador ou alçapão) encurtando a volta à Âncora em < 25 s.
6. **Coreografia de Inimigos:** Inimigos posicionados em sinergia com a arquitetura (altura, pontes, cobertura, flanqueamento) — nunca 3 inimigos iguais enfileirados em piso plano.
7. **Pausa Contemplativa:** Pelo menos 1 ponto de respiro visual (janela, mirante, Âncora bonita) por área.
8. **Iluminação & Atmosfera:** Fachos de luz (`light_shaft`), `PointLight2D` narrativos e partículas 100% pintadas (zero quadradinhos ou formas geométricas do Godot).
9. **Recompensa Justa:** Todo desvio difícil ou beco sem saída paga algo significativo (relíquia, Fragmento de Memória, Lasca de Âmbar, Lore, atalho ou NPC).
10. **Zero Plataformas Flutuantes:** Toda plataforma tem suporte visual (parede, coluna, corrente, caule/raiz, viga).
11. **Mapa & Cálamo Sincronizados:** `mapa_mundo.json` atualizado → `build_world_map.gd` rodado (`world_map_check` = 0 falhas) → moldes atualizados (`build_map_molds.gd`) → nova arte do **mapa do Cálamo** gerada/atualizada para a área.
12. **Zero Regressão:** Testes de rota, alcance, bosses e quests da área passando com **`FALHAS: 0`**.

---

## 5. Pipeline de Execução Segura (Sem Quebrar Nada) — Ordem das Ondas

Para crescer o jogo sem perder um único teste, NPC, diálogo ou save:
- **Regra técnica:** sempre que remodelarmos uma área, mantemos os mesmos nomes de cena (`vila_01_...`, `ruinas_04_...`), os mesmos `entry_id` nas portas existentes e todas as flags de `GameManager` intactas — apenas **expandindo** o mapa ASCII/builder, adicionando novos andares, interiores, laços e artes pintadas!

### Ordem Recomendada das Ondas
- **ONDA 1 — Vila Cerrada (Área-Vitrine "Undead Burg + Cidade das Lágrimas"):**
  - *Por que primeiro:* tem só 5 salas, é a área que mais vai mostrar o salto de qualidade imediatamente e serve de laboratório perfeito para o nosso novo padrão (exteriores + interiores de casas/capela + telhados com Garra/Pulo Duplo + atalho vertical estilo DS1 ligando ao Santuário + novo mapa do Cálamo da Vila!).
- **ONDA 2 — Ruínas Cinzentas (A Primeira Impressão do Jogo):**
  - Expandir `R4` (Salão dos Colossos) para uma verdadeira catedral de 4 telas de altura com rotas altas de retorno, construir a **Cripta do Limiar (`R3c` + `R3g`)** fechando o laço `R3 → R6` estilo DS1, e atualizar o mapa do Cálamo das Ruínas.
- **ONDA 3 — Santuário das Almas (O Nosso "Firelink Shrine"):**
  - Enriquecer verticalidade, vistas de outras áreas no fundo, atalhos que chegam de cima e de baixo e segredos de backtracking no próprio hub.
- **ONDA 4 — Cavernas de Cristal (Catedral de Quartzo + Laços):**
  - Elevar `K4`/`K6` a um grande átrio vertical de 4–5 telas com interiores de laboratório dos Oráculos, caminhos multi-habilidade e laço `K6 ↔ K1`; atualizar o mapa do Cálamo das Cavernas.
- **ONDA 5 — Vale dos Colossos Caídos (Interiores dentro dos Colossos + Teo):**
  - Criar câmaras internas dentro dos corpos dos colossos em `C3`/`C5`, fechar laço `C7 ↔ C1`, integrar **Teo, o Escudeiro que Fugiu**, e gerar o novo mapa do Cálamo do Vale.
- **ONDA 6 — Pântano da Podridão (Acabamento Final de Interiores + Mapa do Cálamo):**
  - Adicionar interiores fechados na Academia (`M3`), rotas altas na Estufa (`M4`) e atualizar o mapa do Cálamo do Pântano.
- **ONDA 7 em diante — Novas Áreas já no Padrão-Ouro:**
  - Começando pela **Cidade Afundada** (ou **Fortaleza da Lótus**), nascendo desde o 1º dia sob o Selo Cidade das Lágrimas / DS1.

---

## 6. Próximo Passo Prático
Assim que você aprovar este Plano Mestre:
1. Atualizamos `tools/map/mapa_mundo.json` e regeramos `docs/01_game_design/mapa_mundo.html` / `mapa_mundo.png` já refletindo as novas proporções e laços das 6 áreas prontas;
2. Partimos direto para a **ONDA 1 — Remodelação completa da Vila Cerrada** (ruas verticais + interiores de casas/capela + telhados multi-habilidade + laço de volta ao Santuário + novo mapa do Cálamo), para você abrir no Godot e sentir na pele o novo padrão!
