# Mapa do Mundo — Ecos do Abismo

> **Status: PROPOSTA v2 (16/12/2026), aguardando o desenvolvedor.** Nada aqui muda o GDD até ser aprovado.
> **Aprovado (16/12):** o mapa de salas como base para as próximas áreas; a Cripta do Limiar levando ao Poço da Galeria (sala 6); as Fendas em dois trechos (embaixo das Ruínas, caindo na Cidade; a Garganta embaixo do Ninhal, para o Abismo); **as 14 áreas entram** (itens 1 e 2 da seção 10); começar pelo Santuário.
> Ideias e pendências fora do mapa (armas, magias, ritmo dos inimigos, relíquias): `planejamento_futuro.md`.
> As áreas marcadas **núcleo** já estão no GDD (3.2); as marcadas **expansão** são novas.
> **Mais fácil de ler:** `mapa_mundo.html` (abra no navegador). Duas vistas: o **mapa de salas** (98 salas, como o jogador vai ver o mapa: clique numa sala para ver portas e travas, aproxime e arraste) e o **mapa de áreas** (uma caixa por área). O passo a passo mostra o que cada habilidade abre. Gerado por `python3 tools/map/build_map_page.py`.
> `mapa_mundo.png` abaixo é o mapa de salas com tudo aberto (`node tools/map/export_map_png.js`).
> Dados: `tools/map/mapa_mundo.json` (v2: grade de telas; o gerador recusa salas sobrepostas e portas entre salas que não encostam).

![Mapa do Abismo](mapa_mundo.png)

---

## 1. O que faz um bom mapa de metroidvânia (as regras deste)

1. **O mundo é um lugar, não uma lista de fases.** Cada área encosta nas vizinhas no espaço: quem sobe da Cidade
   Afundada sai embaixo das Cavernas, porque elas estão em cima. O mapa é desenhado em telas reais (1 unidade = 1 tela).
2. **Cada área tem pelo menos 2 entradas** e um caminho de volta curto até uma Âncora (atalho que abre de um lado só).
3. **Ver antes de alcançar.** Toda área mostra pelo menos 1 coisa inalcançável (marca **?** no mapa): uma sala, um item, uma
   ponte. O jogador guarda na cabeça e volta quando ganhar a habilidade. É o "eu já vi isso!" que faz o backtracking valer.
4. **Cada habilidade abre pelo menos 3 lugares**, e pelo menos 1 deles numa área antiga.
5. **Beco sem saída sempre tem recompensa.** Caminho mais difícil = recompensa melhor (relíquia, Fragmento de Memória,
   Lasca de Âmbar). O caminho fácil leva ao chefe; o difícil, ao poder.
6. **Rota principal clara, ordem flexível.** Sempre há um "próximo lugar óbvio", mas em 3 momentos o jogador escolhe a
   ordem (Pântano ou Cavernas; Fortaleza ou Cidade; áreas opcionais quando quiser).
7. **Quebras de sequência são presentes, não bugs.** Há rotas difíceis que entram cedo em áreas "de depois" (a Cidade pelas
   Cavernas; o Abismo pelas Fendas). Quem acha, ganha vantagem.
8. **Travas legíveis.** Cada trava tem cara própria e sempre a mesma: parede rachada (golpe), cristal (Investida), parede lisa
   (Garra), piso selado (Queda), fogo do Abismo (Véu de Cinza), barreira de luz (Cálice), escuridão (Lamparina).
9. **As áreas de expansão podem ser cortadas sem quebrar o jogo.** A rota principal só usa áreas do núcleo, então dá para
   lançar com menos e acrescentar depois (conferido na seção 6).
10. **Cada área conta uma parte da história** (uma era, uma facção, uma pergunta) e termina com uma visão ou um fragmento.

---

## 2. Escopo

| | GDD hoje | Proposta |
|---|---|---|
| Áreas | 7 biomas + Santuário | **14** (8 núcleo + 6 expansão) |
| Salas (como as das Ruínas, 1–8 telas cada) | — | **~96** (as Ruínas já têm 10 + 2 secretas planejadas) |
| Chefes grandes | 5–7 | **9** (7 no núcleo + 2 opcionais) |
| Mini-chefes | 15–20 | **~12** (7 já marcados no mapa) |
| Habilidades de movimento | 5 | **7** + 3 itens-chave |
| Duração | 8–12 h | **12–16 h** (núcleo sozinho: ~9–11 h) |

Hollow Knight é bem maior que isso; a ideia aqui é **chegar perto da sensação** (mundo conectado, segredos, voltar com
habilidade nova) num tamanho que dá para fazer. Para ter ideia do trabalho: as Ruínas têm 10 salas; o resto do mapa são
~85 salas, ou seja, umas **8 Ruínas** a mais, cada área com 1–3 inimigos novos e um chefe. Por isso a ordem de construção
(seção 9) começa pelo núcleo.

---

## 3. Geografia (de cima para baixo)

```
  SUPERFÍCIE      Vale dos Colossos ──(ponte partida)── Vila Cerrada ── Santuário ── Fortaleza da Lótus ── Trilha
                         │                                    │   │                         │
  MEIO               Pântano ─────────────────────────────────┘   └── Cavernas de Cristal ── Arquivo Silente
                     │      ╲                        Ruínas                │
                 Ninhal      ╲                                             │
                     │        └──────────── Cidade Afundada ───────────────┘
  PROFUNDEZAS     Fendas do Abismo ─────── Abismo Ígneo
                                                  │
                                           Núcleo do Vazio
```

O jogador **nasce no fundo** (Leito de Cinzas, à beira do Abismo) e **sobe** pelas Ruínas até o Santuário. O fim do jogo é
**voltar para baixo**, mais fundo do que começou. O Abismo é o começo e o fim.

---

## 4. As áreas

### Núcleo (já no GDD)

| Área | Era / quem | O que conta | Salas | Inimigos (novos) | Chefe → recompensa | Entra por | Segredos e "volta depois" |
|---|---|---|---|---|---|---|---|
| **Ruínas Cinzentas** (pronta) | Colossos | O tutorial; os Colossos caídos *são* o chão | 10 + 2 | Oco, Mariposa | Guardião das Sombras → **Dash** | início | Cripta do Limiar (Pulo Duplo), Alcova do Colosso (Investida), Poço Selado (Queda), fogo do Leito (Véu) — seção 7 |
| **Santuário das Almas** (hub) | todas | Onde os Vagantes descansam; NPCs aparecem conforme o jogo avança | 6 | — | — | Ruínas (sobe da sala 9) | Elevador parado (chave da Vila); atalho de volta da Fortaleza |
| **Pântano da Podridão** | Oráculos (academia) | Oráculos jovens que testaram memórias em si mesmos e viraram fungo | 9 | fungo que cospe, sapo saltador, aluno enlouquecido | **Rei dos Esporos** → **Pulo Duplo** + Fragmento I | Santuário (oeste) | Torre dos Alunos com parede rachada escura (Ninhal); subida lisa para o Vale (Garra) |
| **Cavernas de Cristal** | Oráculos (laboratórios) | Onde memórias eram cristalizadas; os cristais ainda repetem vozes | 8 | golem de cristal, fantasma, cristal que reflete magia | **Cristal Vivo** → **Garra** (parede) + Fragmento II | Santuário (leste, precisa de Dash) | Poço Cristalino para o Arquivo (Garra); Descida Fria para a Cidade (quebra de sequência) |
| **Fortaleza da Lótus** | Conclave | A fé que queima livros; a Chama Branca nasceu aqui | 7 | cavaleiro de lótus, clérigo, golem de luz | **Senhor da Lótus** → **Cálice** + Fragmento III | Santuário (torre; precisa de Pulo Duplo) | Biblioteca Queimada (atalho de volta ao Santuário); topo das torres para a Trilha (Dash Aéreo) |
| **Cidade Afundada** | Oráculos + Abismo | A capital dos Oráculos, afogada quando o Abismo subiu | 10 | escriba afogado, enguia de eco, sentinela de bronze | **Arquivista Afogada** (nova) → **Queda do Colosso** + Fragmento IV | Pântano (Pulo Duplo), Cavernas, elevador (chave) | Biblioteca Inundada visível da ponte (Garra); Comportas com a barreira de luz (Cálice) |
| **Abismo Ígneo** | Estilhaçamento | Onde a Chama se partiu; ruínas de todas as eras misturadas | 9 | elite híbrido, elemental de fogo, eco de cavaleiro | **Titã das Chamas** → **Dash Aéreo** + Fragmento V | Cidade (Cálice), Fendas (Véu de Cinza) | Rio de Lava com tesouro; Cicatriz do Fragmento (visão) |
| **Núcleo do Vazio** | síntese | O ciclo inteiro; ecos das outras versões do jogador | 4 | sombras das facções | **Eco Primordial** (final) | Abismo (4 fragmentos + Dash Aéreo) | — |

### Expansão (proposta nova)

| Área | Era / quem | O que conta | Salas | Inimigos (novos) | Chefe → recompensa | Entra por | Por que vale a pena |
|---|---|---|---|---|---|---|---|
| **Vila Cerrada** | presente (vivos) | A vila da intro que "fecha as portas quando os Vagantes passam" (quadro 8). Gente que vive sob o Conclave e tem medo de você | 5 | (quase nenhum) | mini-chefe no porão → **chave do elevador** | Santuário (torre) | Mostra o mundo dos vivos; Irmã Liriel; a **Ponte Partida** para o Vale aparece logo, inalcançável (Investida) |
| **Vale dos Colossos Caídos** | Colossos | Os corpos gigantes da visão ("caímos de olhos abertos"), deitados ao ar livre. Anda-se por ombros, braços, rostos | 7 | carniceiro de pedra, eco de Colosso | **Eco do Colosso Veloz** (novo) → **Investida** + Fragmento VI | Pântano (Garra) | O Titã Remanescente (NPC do GDD); a Investida volta pela Ponte Partida até a Vila (laço) |
| **Arquivo Silente** | Oráculos | A biblioteca onde as memórias tiradas das pessoas foram guardadas em jarros. Silêncio total: inimigos que ouvem | 7 | vigia cego, jarro com memória viva | — (mini-chefe opcional) → **Lamparina** | Cavernas (Garra) | Sábia Elowen; a Calha dos Pergaminhos desce até a Cidade (atalho) |
| **Ninhal de Cinza** | Abismo | O ninho das Mariposas de Cinza (o inimigo das Ruínas tem casa). Escuro: sem Lamparina só se vê perto do Vagante | 6 | larva, casulo que estoura, enxame | **Mãe-Mariposa** (nova) → **Véu de Cinza** | Pântano (parede rachada + escuro) | Abre o caminho "proibido" para o Abismo antes do Cálice |
| **Fendas do Abismo** | Abismo | De onde sobem os Eco-Vagantes (intro, quadro 8). Túneis entre as áreas, embaixo de tudo | 4 | Vagantes que não acordaram direito | — | Ruínas (Poço Selado: Queda; Leito: Véu), Ninhal | Dois trechos: embaixo das Ruínas (cai na Cidade, só desce) e a Garganta embaixo do Ninhal (para o Abismo). Eco-Sussurrante (NPC da Voz do Vazio) |
| **Trilha dos Penitentes** | Conclave | O caminho dos fiéis que subiam até a Chama descalços. Desafio de plataforma puro, sem Âncora | 3 | — | — → item do **final secreto** | Fortaleza (topo; Dash Aéreo) | O desafio mais difícil do jogo; o Altar do Primeiro Vagante liga ao final "Eco Silencioso" |

**Os 6 Fragmentos da Chama** (GDD 2.2: "seis feridas acesas na carne da terra"): Pântano, Cavernas, Fortaleza, Cidade,
Abismo e Vale. O **Núcleo pede 4**. Todos os 6 + o item da Trilha levam ao **final secreto**. O fragmento do Vale é o que
a intro mostra "queimando no horizonte" (quadro 7), visto das Ruínas.

---

## 5. Habilidades e travas

| # | Habilidade / item | Onde ganha | O que faz | O que abre (exemplos) |
|---|---|---|---|---|
| 1 | **Dash** (pronto) | Ruínas, sala 9 | avanço rápido no chão e no ar | Fenda Leste (Cavernas); vãos de 5–6 tiles em todo o mundo |
| 2 | **Pulo Duplo** | Pântano (Rei dos Esporos) | segundo pulo no ar | Fortaleza; Canal Velho → Cidade; **Cripta do Limiar** nas Ruínas |
| 3 | **Garra** (parede) | Cavernas (Cristal Vivo) | agarrar e escorregar na parede, pular dela | Vale (subida do Pântano); Arquivo; Biblioteca Inundada; poços verticais |
| 4 | **Investida do Colosso** | Vale (opcional) | segura, carrega e dispara reto, longe; quebra cristal | Ponte Partida (Vale ↔ Vila); **Alcova do Colosso** nas Ruínas; barreiras de cristal |
| 5 | **Véu de Cinza** | Ninhal (opcional) | atravessar o fogo do Abismo sem se queimar | Fendas → Abismo (antes do Cálice); **fogo do Leito de Cinzas**, na sala 0 |
| 6 | **Queda do Colosso** (Ground Pound, S + K) | Cidade (Arquivista) | despenca e quebra piso selado | **Poço Selado** da sala 7 das Ruínas; pisos selados de várias áreas |
| 7 | **Dash Aéreo** | Abismo (Titã) | dash em qualquer direção no ar | Núcleo; Trilha dos Penitentes |
| — | **Chave do elevador** | Vila Cerrada | liga o elevador do Santuário | atalho Santuário ↔ Cidade |
| — | **Lamparina** | Arquivo (Elowen) | ilumina lugares escuros | Ninhal; cantos escuros das Cavernas e da Cidade |
| — | **Cálice** | Fortaleza (Senhor da Lótus) | quebra barreiras de luz | Portão da Chama (Cidade → Abismo); selos do Conclave pelo mundo |

**Mudanças em relação ao GDD** (para aprovar): a **Queda do Colosso** sai do Abismo Ígneo e vai para a Cidade Afundada (o
Abismo fica só com o Dash Aéreo), para que ela abra coisas antes do fim do jogo. A **Investida** é nova (é o "super dash"
que você citou); combina com o Dash, que vem da estátua do mesmo Colosso Veloz.

---

## 6. Rotas

### Rota principal (a que a maioria faz)
1. **Ruínas** → Guardião → Dash → sobe ao **Santuário**.
2. (Opcional, mas natural) **Vila Cerrada**: conhece Liriel, pega a chave do elevador, **vê a Ponte Partida** que não dá para atravessar.
3. **Pântano** (rota segura) → Rei dos Esporos → **Pulo Duplo**. Na volta, a **Cripta do Limiar** das Ruínas já dá para alcançar (prêmio a definir: o Coração de Âmbar foi para as Cavernas em 23/12).
4. **Cavernas de Cristal** → Cristal Vivo → **Garra**. *(Os passos 3 e 4 podem trocar de ordem.)*
5. **Fortaleza da Lótus** (o Pulo Duplo abre a torre) → Senhor da Lótus → **Cálice**.
6. **Cidade Afundada** → Arquivista → **Queda do Colosso**. *(Os passos 5 e 6 podem trocar de ordem.)*
7. **Abismo Ígneo** pelo Portão da Chama (Cálice) → Titã das Chamas → **Dash Aéreo**.
8. Com 4 fragmentos: **Núcleo do Vazio** → Eco Primordial → final.

Só usa áreas do núcleo: dá 5 fragmentos (Pântano, Cavernas, Fortaleza, Cidade, Abismo), um a mais que os 4 pedidos.

### Caminhos opcionais e quebras de sequência
- **Vale dos Colossos** (com a Garra, pelo Pântano): Investida + o 6º fragmento + o Titã Remanescente. Volta pela Ponte Partida até a Vila.
- **Arquivo Silente** (com a Garra, pelas Cavernas): Lamparina + Elowen + atalho para a Cidade.
- **Ninhal de Cinza** (Lamparina + parede rachada no Pântano): Véu de Cinza → **entra no Abismo pelas Fendas antes do Cálice**.
- **Cidade cedo**: a Descida Fria das Cavernas chega à Cidade logo no começo. É difícil (inimigos fortes, sem Âncora no caminho), mas dá magias boas cedo, como o GDD pede.
- **Trilha dos Penitentes** (Dash Aéreo, no topo da Fortaleza): o desafio final de plataforma; item do final secreto.

---

## 7. Voltar às Ruínas (o que você pediu)

As Ruínas ganham 4 lugares que **já aparecem agora** e só se alcançam muito depois:

| Onde | O que o jogador vê agora | Abre com | O que tem |
|---|---|---|---|
| **Sala 3** (sacada atrás da porta trancada) | a sacada e uma passagem escura acima dela | Pulo Duplo | **Cripta do Limiar**: prêmio a definir (era o Coração de Âmbar, que foi para as Cavernas em 23/12); a Galeria da Cripta segue até um atalho de mão única para o Poço da Galeria (sala 6) |
| **Sala 4** (Salão dos Colossos) | um nicho alto do outro lado de um vão enorme, com um brilho dourado | Investida | **Alcova do Colosso**: Fragmento de Memória |
| **Sala 7** (o poço antigo) | um piso de pedra selado com runas, que o golpe para baixo não quebra | Queda do Colosso | **Poço Selado** → Fendas do Abismo → queda até a Cidade Afundada |
| **Sala 0** (Leito de Cinzas) | o fogo do Abismo na fenda à esquerda, de onde o Vagante veio | Véu de Cinza | desce às Fendas: o Eco-Sussurrante espera ali |

**Pode ser feito já:** pôr na sala 4 o nicho visível e inalcançável, e na sala 7 o piso selado. É barato e já ensina ao jogador
que o mundo guarda coisas para depois.

---

## 8. Mapa dentro do jogo (precisa de decisão)

Um mapa desse tamanho precisa de uma tela de mapa (o Select já está reservado para isso). Proposta:
- As **salas visitadas** aparecem sozinhas; ao **comprar ou achar o mapa da área**, aparece o contorno das salas que ainda faltam.
- Âncoras, portas trancadas e travas aparecem com o ícone delas (as mesmas letras do desenho).
- Os dados vêm do mesmo `mapa_mundo.json`: o desenho de planejamento vira o mapa do jogo.
- Quem vende os mapas: um cartógrafo (nome e facção a decidir), que se muda de área em área.

---

## 9. Ordem de construção sugerida

1. **Aprovar este mapa** (seção 10) e passar o resumo para o GDD.
2. **Teasers nas Ruínas** (nicho da sala 4 e piso selado da sala 7): pequeno, já serve o backtracking.
3. **Tela de mapa** (sistema), lendo o `mapa_mundo.json`.
4. **Santuário** (6 salas; no começo só o Cartógrafo, ver `mapa_no_jogo.md`) + **Vila Cerrada** (pequena, pouca luta).
5. **Pântano**: documento de layout sala a sala (como o `layout_ruinas_cinzentas.md`) → inimigos novos → salas → Rei dos Esporos → Pulo Duplo.
6. Depois, uma área por vez na ordem da rota principal, encaixando as expansões quando a área vizinha ficar pronta.

---

## 10. Decisões para o desenvolvedor

1. **Escopo**: 14 áreas, 12–16 h (núcleo + expansão), ou fica no núcleo (8 áreas, 9–11 h) e as expansões entram depois?
2. **Áreas novas**: quais das 6 entram (Vila Cerrada, Vale dos Colossos Caídos, Arquivo Silente, Ninhal de Cinza, Fendas do Abismo, Trilha dos Penitentes)? Algum nome a mudar?
3. **Habilidades**: aprovar a Investida (super dash), o Véu de Cinza e a Queda do Colosso na Cidade (em vez do Abismo)?
4. **Fragmentos**: o Núcleo pede 4 dos 6? Todos os 6 + o item da Trilha = final secreto?
5. **Chefes novos**: Arquivista Afogada (Cidade), Eco do Colosso Veloz (Vale), Mãe-Mariposa (Ninhal)?
6. ~~**Mapa no jogo**~~ ✅ **decidido (16/12):** rascunho automático das salas visitadas + mapa limpo do Cartógrafo (grátis no Santuário, comprado com Eco nas outras áreas) + a visão de cada área marca o próximo destino. Detalhes em `mapa_no_jogo.md`.
7. **Posição das áreas** no desenho: alguma área deveria ficar em outro lugar (mais fundo, mais alto, ao lado de outra)?

---

## Como mexer no mapa
- Abra `tools/map/mapa_mundo.json`. Cada sala é `[id, nome, x, y, largura, altura, marcas]` em telas (x para a direita, y para baixo).
- Cada sala ocupa um retângulo da grade; duas salas ligadas precisam encostar uma na outra.
- Portas: `[sala A, sala B, tipo, trava, texto]` (tipos e letras no começo do arquivo). Atalho vai só de A para B.
- Rode `python3 tools/map/build_map_page.py` (refaz o `mapa_mundo.html`) e depois `node tools/map/export_map_png.js` (refaz o PNG).
- O desenho das salas (contorno irregular, corredores nas portas) está em `tools/map/room_map.py`; o formato de cada sala sai sempre igual para a mesma sala.
