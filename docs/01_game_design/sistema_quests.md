# Sistema de Quests de NPCs — Ecos do Abismo

> **Objetivo:** acabar com a repetição de *"perdi um item, busque e traga de volta"* (fetch quests) e construir um sistema de quests digno de *Hollow Knight*, *Dark Souls* e *Ori*, onde cada NPC ensina algo sobre o mundo, muda o cenário e usa **mecânicas variadas**.

---

## 1. Os 8 Padrões de Quests (além de buscar item)

Toda quest nova ou revisada em *Ecos do Abismo* deve escolher **pelo menos um** destes verbos principais (e arcos longos devem **alternar** entre eles para nunca parecerem iguais):

| # | Padrão | Referência de mercado | Como funciona no jogo |
|---|---|---|---|
| **1** | **NPC Viajante (Encontros Orgânicos)** | *Quirrel*, *Cloth* (Hollow Knight) | O NPC tem sua própria jornada e muda de sala/bioma conforme o jogador avança — às vezes aparece na porta de um chefe ou se muda para o Santuário. |
| **2** | **Ação Física no Mundo** | *Sinos*, *Drenar água*, *Quebrar selos* | Em vez de carregar um item no inventário, o jogador **altera o cenário** (quebra cristais dissonantes, derruba um atalho, toca um sino, limpa uma passagem). |
| **3** | **Companhia / Presença / Silêncio** | *Sentar com Quirrel no Lago Azul* | O objetivo não é lutar nem coletar: é **permanecer em silêncio ao lado do NPC** ou acompanhá-lo num lugar específico. Casa diretamente com o subtexto de depressão e escuta do jogo. |
| **4** | **Investigação por Pistas** | *Outer Wilds*, *Elden Ring* | O jogador descobre inscrições, carteiras, ecos ou pistas espalhadas no mundo e **volta com o conhecimento** (sem precisar carregar objeto físico), mudando o diálogo do NPC. |
| **5** | **Entrega com Restrição de Travessia** | *Flor Delicada* (HK), *Courier's Rasher* (Silksong) | Quando há entrega de item, o **trajeto** é a mecânica (item frágil que quebra ao levar dano, ou não pode usar atalho/Âncora). Usar com moderação (máx. 1–2 no jogo inteiro). |
| **6** | **Prova de Habilidade** | *Nailmasters* (HK), *Gorm* (Vale) | O NPC observa o jogador executar uma manobra (parry, pogo, Impacto, Pulo Duplo) para provar que entendeu a lição. |
| **7** | **Escolha com Consequência Real** | *Nailsmith* (HK), *Dark Souls* | O jogador decide o destino do NPC (ex.: apagar uma dor ou ajudá-lo a encarar a verdade), mudando permanentemente o visual/estado dele no mundo. |
| **8** | **Rede de NPCs (Quests Cruzadas)** | *Hollow Knight*, *Elden Ring* | Avançar o arco do NPC A destrava ações ou diálogos do NPC B (ex.: Elowen destrava a leitura da cinza da Liriel; Ivo pode ir estudar com a Elowen no Santuário). |

---

## 2. Regras de Ouro de Exploração e Espaçamento

1. **Nunca colocar o objetivo na sala imediatamente ao lado do NPC:** isso mata a sensação de descoberta e transforma a quest em tarefa óbvia. Sempre separar por **pelo menos 2–3 salas** ou por um **desafio claro de exploração/habilidade**.
2. **Nunca agrupar objetivos de duas quests diferentes na mesma sala:** cada canto secreto deve pertencer a uma descoberta própria (evita "matar duas quests no mesmo corredor").
3. **Sem marcadores artificiais no mapa, mas com pistas claras no diálogo:** o NPC descreve o ambiente (ex.: *"nas criptas onde os caixões de cristal se partiram"*, *"no alto do poço de pedra lisa"*) para que o jogador explore com intenção, sem precisar de guia externo.
4. **Progresso parcial sempre reconhecido:** se uma quest tem múltiplas etapas (como quebrar 3 cristais + achar 1 cristal gentil), o NPC comenta **exatamente o que o jogador já fez** ao conversar no meio do caminho.
5. **Sem travamento injusto (anti-lockout):** avançar chefes principais não deve quebrar silenciosamente uma quest opcional sem aviso.

---

## 3. Mapa dos Arcos Atualizados e Planejados

### 3.1 Marta, a Afinadora (Cavernas de Cristal `K2` → Santuário)
- **Problema anterior:** Marta ficava na `K2` e o Diapasão ficava na `K3` (sala imediatamente ao lado, dividindo espaço com o Cristal da Nara).
- **Novo design (Exploração real + Mudança no Hub):**
  - O **Diapasão de Cristal** foi movido para o fundo das **Criptas Cristalinas (`K5`, canto direito)**, atrás dos cristais cortantes e guardado por um Prisma — 3 salas distante da Marta (`K2 → K1 → K4 → K5`), fora do caminho obrigatório do chefe.
  - Ao devolver o Diapasão, Marta **se muda para a Praça do Santuário** e abre o serviço definitivo de afinação de armas.

### 3.2 Nara (Cavernas de Cristal `K4`) — **Ação no Mundo + Descoberta**
- **Problema anterior:** simples fetch de 1 cristal na `K3` (na mesma sala do Diapasão da Marta).
- **Novo design (mecânica mista: Quebrar 3 Cristais Dissonantes + Encontrar o único Cristal Gentil):**
  1. **Ação no Mundo (`3 Cristais Dissonantes`):** espalhados por **3 salas diferentes** das Cavernas — `K1` (Galeria Refratária, fundo do chão baixo), `K5` (Criptas Cristalinas, galeria alta) e `K6` (Salão dos Espelhos, corredor espelhado). Cada um pulsa em tom roxo/turvo repetindo a voz cruel da própria Nara; o jogador precisa **golpeá-los com a espada para silenciá-los** (`nara_eco_1`, `nara_eco_2`, `nara_eco_3`).
  2. **Descoberta com Habilidade (`Cristal Gentil`):** o único cristal que guardou a voz gentil de quem chamou por ela continua **sozinho no alto do Poço Cristalino (`K3`, atrás da parede lisa da Garra)**.
  3. **Diálogo dinâmico:** Nara reage ao progresso parcial (só os ecos silenciados / só o cristal gentil / ambos concluídos). O desfecho (`nara_desfecho`) só acontece quando o silêncio dos 3 ecos cruéis abre espaço para ela finalmente ouvir o cristal gentil.

### 3.3 Ivo (Pântano `M5` → Academia `M3` → Santuário) — **Implementado**
- **Etapa 1 *(no jogo)*:** devolver o Caderno do Ivo (`M9 → M5`).
- **Etapa 2 *(no jogo — NPC Viajante pós-Rei)*:** depois da queda do Rei dos Esporos (`rei_dos_esporos_vencido`), Ivo sai do esconderijo da `M5` e aparece estudando na **Academia (`M3`, `LugarIvoAcademia`)** ao lado dos colegas livres.
- **Etapa 3 *(no jogo — Rede de NPCs)*:** se o jogador já ouviu a Carteira da Elowen (`M3`, flag `carteira_elowen`), pode convidar Ivo (`ivo_carteira_elowen` → `ivo_no_santuario`) para o **Santuário**, onde ele passa a estudar no Leitoril (`LugarIvo`) ao lado da Elowen (que reage com `elowen_ivo_no_santuario`).

### 3.4 Elowen (Santuário → Jogo Inteiro) — **Etapas 1–5 implementadas**
Acompanha o jogador por quase todo o jogo, alternando **1 mecânica diferente por área**:
1. **Santuário / Torre do Sino** *(no jogo)*: Pergaminho do escriba.
2. **Pântano — Fonte (`M3`)** *(no jogo)*: Água Parada (ela guarda o frasco fechado sem coragem de olhar).
3. **Pântano — Carteira (`M3`)** *(no jogo — Investigação)*: ouvir a Escuta `Escuta_pantano_carteira_elowen` grava `carteira_elowen`, destravando `elowen_carteira_elowen` no Santuário e o convite do Ivo.
4. **Cavernas — Salão dos Espelhos (`K6`)** *(no jogo — NPC Viajante + Silêncio)*: após `elowen_agua_parada`, Elowen viaja até `LugarElowen` (`K6`), vendada diante do espelho; **ficar parado em silêncio ao lado dela por 3 s** (`ElowenSilenceSpot`) dispara `elowen_espelho_silencio`.
5. **Vale dos Colossos — Mirante (`C7`)** *(no jogo — NPC Viajante)*: após o Veloz parar (`veloz_mao_dada`), Elowen aparece no Mirante (`LugarElowenMirante`, diálogo `elowen_mirante`) olhando o mundo de longe.
6. **Cidade Afundada** *(planejado — Chefe ligado ao NPC)*: encontro antes da **Arquivista Afogada** (sua antiga mestra) e reação ao **Eco Distorcido**.
7. **Santuário** *(parcial — Ivo já acolhido no Leitoril; desfecho da venda/Liriel após Cidade Afundada)*.
