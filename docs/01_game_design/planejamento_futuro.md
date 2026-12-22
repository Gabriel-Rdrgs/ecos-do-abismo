# Planejamento futuro — Ecos do Abismo

> **Criado em 16/12/2026.** Junta num lugar só **tudo o que já foi pensado e ainda não foi feito**, mais as ideias novas
> do desenvolvedor de 16/12 (amuleto de mana, ritmo dos inimigos, magias que não são só tiro, as duas armas novas).
> **Aprovado pelo dev em 16/12** (tudo, menos os itens com ❓). Cada item diz o **estado**: ✅ aprovado (falta fazer) ·
> ❓ decisão em aberto. Nomes e números continuam ajustáveis no playtest.
> Quando um item for feito, ele sai daqui e vai para o `CHANGELOG.md`. Detalhe de cada assunto fica no documento dele
> (link em cada seção); aqui fica o resumo e o que ainda falta decidir.

---

## 0. Decisões de 16/12

- ✅ **As 14 áreas entram** (8 do núcleo + Vila Cerrada, Vale dos Colossos Caídos, Arquivo Silente, Ninhal de Cinza,
  Fendas do Abismo, Trilha dos Penitentes). Escopo: 12–16 h, ~98 salas (`mapa_mundo.md`).
- ✅ **Próxima área: Santuário das Almas** (depois a Vila Cerrada).
- ✅ Mapa de salas aprovado; Cripta do Limiar → Poço da Galeria; Fendas em dois trechos.
- ✅ Combate precisa ser **variado**: o parry é uma ferramenta, não o único jeito de jogar. Toda área tem inimigos em que o
  parry é útil **e** inimigos em que outras mecânicas são melhores (seção 2).
- ✅ **Todo o resto deste planejamento aprovado** (ritmos, armas, magias, relíquias, identidade, ordem); ficam abertos só os ❓.
- ✅ Magias e milagres **não podem ser só "disparar coisas"** (seção 4).
- ✅ As **duas armas novas** (Machado do Carrasco e Lâminas Gêmeas) precisam de planejamento cuidadoso: tudo novo,
  animação e assets (seção 3).
- ✅ Ideia: **amuleto que recupera mana com ataques físicos** (seção 5).
- ✅ **Armas (16/12):** arte pelo **caminho B** (movimento editado, ataques novos) e **golpe de misericórdia por arma**:
  um para inimigos **de chão**, um para inimigos **voadores** e um **diferente para cada chefe** (seção 3.4).

---

## 1. Mundo e áreas (detalhe em `mapa_mundo.md`)

| Item | Estado |
|---|---|
| Santuário das Almas (6 salas) — layout sala a sala, depois salas | ✅ próximo |
| Vila Cerrada (5 salas, mini-chefe no porão, chave do elevador, Liriel, Machado — seção 3) | ✅ depois do Santuário |
| Pântano → Cavernas → Fortaleza → Cidade → Abismo → Núcleo (ordem da seção 9 do mapa) | ✅ |
| Expansões (Vale, Arquivo, Ninhal, Fendas, Trilha) | ✅ entram; ordem a definir |
| Teasers nas Ruínas: nicho visível e inalcançável na sala 4 (Investida) e piso selado na sala 7 (Queda) | ✅ barato, pode ser feito já |
| Backtracking nas Ruínas: Cripta do Limiar (sala 3, Pulo Duplo), Alcova (sala 4), Poço Selado (sala 7), fogo do Leito (sala 0) | ✅ com as habilidades |
| Tela de mapa no jogo (Select), lendo o `mapa_mundo.json` | ✅ como mostrar decidido em 16/12: `mapa_no_jogo.md` |
| Habilidades: Investida, Véu de Cinza, Queda do Colosso na Cidade | ❓ item 3 da seção 10 do mapa |
| Fragmentos (4 dos 6 para o Núcleo? final secreto?) | ❓ item 4 |
| Chefes novos: Arquivista Afogada, Eco do Colosso Veloz, Mãe-Mariposa | ❓ item 5 |
| Cartógrafo que vende mapas | ✅ papel decidido (16/12, `mapa_no_jogo.md`); ❓ nome e facção |
| Passar o mapa aprovado para o GDD (3.x, 8.x, 9) | ✅ |

---

## 2. Combate variado: inimigos e chefes com ritmo próprio

**O problema:** hoje os três inimigos (Oco, Mariposa, Guardião) avisam e batem num tempo fixo. Quem aprende o tempo do
parry resolve tudo com parry. O pedido: **inimigos com atraso, chefes com atraso, inimigos que parecem lentos mas batem
rápido**, para que esquiva, distância, golpe pesado, pogo e magia também sejam respostas.

### 2.1 A regra
Regra do dev (16/12): **toda área tem os dois tipos de inimigo**:
- pelo menos **um inimigo em que o parry é útil** (a melhor resposta, ou a mais recompensadora): o duelista da área;
- pelo menos **um inimigo em que outra mecânica é melhor** (esquiva/dash, distância, golpe pesado, pogo, magia), em que o
  parry é ruim ou perigoso.

Cada inimigo novo tem **uma pergunta** e **uma resposta principal**, escrita no documento de layout da área (tabela
"inimigo → ritmo → resposta"). Cada chefe mistura pelo menos três ritmos, com golpes aparáveis e não aparáveis.
As Ruínas já cumprem: Oco (parry), Mariposa (pogo/golpe para cima; parry só tira postura).

### 2.2 O cardápio de ritmos

| Ritmo | Como é | O que pune | Resposta principal | Exemplo (área) |
|---|---|---|---|---|
| **Golpe segurado** (delay) | levanta a arma e **segura** 0,4–1,2 s (sorteado), depois desce | parry/esquiva por pânico, no tempo "de sempre" | esperar e ler o golpe; parry no tempo **certo** | cavaleiro de lótus (Fortaleza) |
| **Lento que bate rápido** | anda e se vira devagar, aviso **curtíssimo** (0,12 s), golpe instantâneo, recuperação longa | quem fica colado achando que é seguro | distância; entrar **depois** do golpe | golem de cristal (Cavernas), aluno enlouquecido (Pântano) |
| **Finta** | começa o aviso, **cancela** e recomeça (ou passa para outro golpe) | quem aperta no primeiro sinal | paciência; a finta tem um "tique" visual | clérigo (Fortaleza) |
| **Sequência quebrada** | 3–4 golpes com **intervalos diferentes** (rápido, rápido, pausa, golpe) | apertar no ritmo | contar; o último é o perigoso | Titã das Chamas |
| **Agarrão** | não aparável (brilho laranja), curto alcance, dano alto | ficar colado e tentar parry | dash para trás / por cima | sapo saltador (Pântano) |
| **Armadura no aviso** | não se assusta com golpe leve durante o aviso | trocar golpe leve com ele | golpe **pesado** (postura) ou sair | cavaleiro de lótus, golem de luz |
| **Escudo** | defende de frente | bater de frente | golpe para baixo/pogo por cima, golpe pesado quebra a guarda, contornar | soldado de escudo (Cidade) |
| **De longe** | atira/cospe de longe e foge | ficar parado | dash para fechar a distância; magia | fungo que cospe (Pântano), cristal que reflete magia (Cavernas) |
| **Zona** | deixa o chão perigoso (esporos, fogo, gelo) por um tempo | ficar no mesmo lugar | mover-se; lutar no alto (pogo) | Rei dos Esporos |
| **Enxame** | vários fracos juntos | golpe a golpe | golpe largo (Machado), magia de área | mariposas do Ninhal |
| **Ouvido** | não enxerga, ouve passos e golpes | correr e bater à toa | andar devagar, golpe certeiro | vigia cego (Arquivo) |

### 2.3 Chefes
- Todo chefe novo tem **pelo menos um golpe segurado** e **um golpe "lento que bate rápido"**, além dos aparáveis e dos
  não aparáveis (laranja).
- O Guardião das Sombras ganha na revisão de números (item aberto do backlog) **um golpe segurado** (o golpe largo
  às vezes segura 0,5 s antes de descer), para ensinar o atraso já no primeiro chefe. Fazer na revisão de números com o dev.

### 2.4 Código
- `EnemyBase` ganha um **aviso com duração sorteada** (`windup_min`/`windup_max`) e o estado **HOLD** (segura a pose,
  com um tremor leve de "vai sair"), e a opção de **finta** (cancela o aviso). Tudo exportado, para ajustar no Inspector.
- `strike(area, dano, parryable)` já existe; o agarrão é um golpe não aparável com animação própria do player preso.
- Teste novo (ex.: `tests/enemy_rhythm_check.gd`): o golpe segurado respeita o mínimo/máximo; a finta não causa dano.

---

## 3. As duas armas novas (cuidado especial)

Aprovadas em 14/12 (`combate_v2.md`, seção 3 e decisão 3): **Machado do Carrasco** (lento, quebra postura) e
**Lâminas Gêmeas** (rápidas, combo longo). Troca **só na Âncora** (como as memórias). A espada continua a referência.

### 3.1 Números (de `combate_v2.md`, ajustáveis)

| | Espada Longa Cinzenta | Machado do Carrasco | Lâminas Gêmeas |
|---|---|---|---|
| Papel | equilibrada | lenta, quebra postura, empurra | rápida, pressão, combo longo |
| Combo leve | 3 | 2 | 5 |
| Dano por golpe | 1,0× | 1,8× | 0,55× |
| Postura | 1,0× | 2,5× | 0,35× |
| Preparo / recuperação | 0,05 / 0,30 s | 0,22 / 0,55 s | 0,03 / 0,15 s |
| Stamina por golpe | 12 | 20 | 7 |
| Alcance | médio | longo, arco largo | curto |
| Escala | FOR C / DES C | FOR B | DES B |
| Extra | — | quebra parede rachada em 1 golpe; empurra inimigos leves; aguenta golpe leve durante o preparo (armadura) | cancela o fim do combo com dash; Eco Residual em mais golpes; pogo mais rápido |

### 3.2 O que muda em cada ação
As entradas são sempre as mesmas; o **resultado** muda com a arma.

| Ação | Machado | Lâminas Gêmeas |
|---|---|---|
| Leve (J) | 2 golpes largos, o 2º gira o corpo | 5 cortes curtos alternando as mãos |
| Pesado (L) | golpe por cima da cabeça que **afunda no chão** (pequena onda) | estocada dupla rápida que **avança** ~2 tiles |
| Para cima (W+J) | arco alto e lento (pega voadores) | dois cortes cruzados para cima |
| Para baixo no ar (S+J) / pogo | machado para baixo, quique **alto e lento** | as duas lâminas, quique **baixo e rápido** (pode repetir) |
| Leve carregado (Técnica) | giro de 360° | rajada de 6 cortes no lugar |
| Pesado carregado (Técnica) | impacto que atordoa em volta | avanço que atravessa o inimigo |
| Parry (U) | **mais lento e mais forte**: janela 0,10 s, mas quebra mais postura | **mais rápido**: janela 0,14 s, quebra menos |
| Golpe de misericórdia | execução do carrasco | sequência de cortes |

### 3.3 Onde se ganha ✅
- **Machado do Carrasco → Vila Cerrada, Porão do Coletor (sala V4)**, com o mini-chefe da vila (o **Carrasco**, que o
  Conclave deixou guardando o porão). Chega cedo, logo depois do Santuário: o jogador testa a arma pesada já no Pântano.
- **Lâminas Gêmeas → Cavernas de Cristal, Mina dos Lapidários (sala K2)**, com o mini-chefe de lá (um **Lapidário**
  dos Oráculos, que cortava memórias com duas lâminas). É a arma dos Oráculos (combina com a "Lâmina Profanada" do GDD).
- Lore: a espada do Vagante é **espectral** (teal). Ao pegar outra arma, o eco **aprende a forma** dela: as três armas
  têm o mesmo brilho teal, cada uma com o formato da original. Isso justifica trocar na Âncora (lá o eco "lembra" a
  forma que quer usar).

### 3.4 Arte: o tamanho do trabalho ✅ (decidido em 16/12: caminho B)
Hoje o Vagante segura a espada em **todos os quadros** da folha (`ecovagante_sheet.png`: 19 linhas, ~90 quadros).
Uma arma nova pede uma folha quase inteira. Três caminhos:

| | Como | Trabalho por arma | Qualidade |
|---|---|---|---|
| **A. Folha inteira nova** | gerar de novo todas as linhas com a arma nova | ~90 quadros | a melhor, mas é difícil a IA manter o mesmo personagem |
| **B. Arma por cima (recomendado)** | linhas de **movimento** (parado, correr, pular, dash, magia, dano, cura, descanso): **editar** os quadros que já temos, trocando só a espada pela arma (a IA faz bem esse tipo de edição). Linhas de **ataque** (leve, cima, baixo, pogo, pesado, parry, misericórdia): **geradas do zero**, porque o corpo se move diferente | ~37 editados + ~30 novos | boa; o corpo fica idêntico nas três armas |
| **C. Arma separada** | corpo sem arma + sprite da arma preso na mão, com posição e giro por quadro | 1 folha sem arma + posição por quadro | a mais flexível no código, a pior para o estilo pintado |

**Golpe de misericórdia (decisão de 16/12) ✅:** não é mais um por inimigo (com ~30 inimigos e 3 armas não caberia).
Cada **arma** tem:
- **um para inimigos de chão** (todos os que andam: Oco, sapo, cavaleiro...);
- **um para inimigos voadores** (Mariposa e os outros que voam);
- **um diferente para cada chefe**.

Cada inimigo comum só tem a sua animação de "queda/levanta" (como já é). A espada **já segue a regra**: `mercy_oco` vira
o de chão, `mercy_mariposa` o de voadores e `mercy_guardiao` o do Guardião (só renomear quando chegar o `WeaponData`).
Custo a lembrar: cada chefe novo pede **3 misericórdias do player** (uma por arma), além da reação do próprio chefe.
São 9 chefes grandes no mapa: até ~27 tiras de 6 quadros só para isso, feitas junto com cada chefe.

### 3.5 Lista de assets por arma

| Asset | Quantos |
|---|---|
| Linhas de movimento editadas (idle 4, run 6, jump 4, dash 3, cast 4, hurt_death 6, heal 4, rest 6) | 37 quadros |
| Combo leve (Machado 2 golpes ≈ 6 quadros; Lâminas 5 golpes ≈ 10) | 6–10 |
| Golpe para cima, para baixo, pogo | 4 + 3 + 3 |
| Golpe pesado | 6 |
| Parry (guarda, aparou ×2, errou ×2) | 5 |
| Misericórdia: chão + voadores (por arma) | 2 × 6 |
| Misericórdia de cada chefe (por arma, feita junto com o chefe) | 6 por chefe |
| Técnicas (leve e pesado carregados) — quando existirem | 2 × ~6 |
| Rastro/corte do golpe (VFX) com o formato da arma | 1 folha |
| Ícone (inventário/Âncora), arte da tela "nova arma", arma no chão (coletável) | 3 |
| Sons: corte, acerto, pesado (Machado grave e seco; Lâminas finas e rápidas) | ~6 |
| Mini-chefe que dá a arma (folha própria, como a Mariposa) | 1 inimigo |

### 3.6 Código
- `WeaponData` (Resource, em `data/weapons/*.tres`): números da tabela 3.1, formas das hitboxes, tempos, nome das
  animações. `PlayerCombat` lê a arma equipada em vez de números fixos. A espada vira o primeiro `WeaponData`
  (sem mudar nada no jogo — conferir com os testes de combate).
- `PlayerVisuals` escolhe a folha pela arma.
- Menu da Âncora > Memórias ganha "Arma" (ou uma tela "Armas"). A arma vai no save.
- `CombatCalculator` já recebe dano/escala: só passa a receber o `WeaponData`.
- Testes: `tests/weapon_check.gd` (cada arma: dano, postura, stamina, combo, quebra de parede do Machado, cancelamento
  das Lâminas).

### 3.7 Ordem de trabalho
1. Refatorar a espada para `WeaponData` (sem mudar nada no jogo) — pode ser feito já.
2. ~~Decidir A/B/C e a misericórdia~~ (16/12: caminho B; chão / voadores / um por chefe).
3. Prompts de arte do Machado (`prompts_arte_machado.md`) → o dev gera → integrar.
4. Machado jogável na Vila (com o Carrasco).
5. O mesmo para as Lâminas, nas Cavernas.

---

## 4. Magias e milagres que não são só tiro

**O problema:** hoje as duas magias são projéteis (Dardo de Eco, Lança Cristalina). O GDD planeja Ritos (cura, buff) e
Chamas do Abismo, mas ainda pouco variados. A proposta é que cada escola tenha um **jeito próprio** de mudar a luta
**e a exploração**. (nomes e números provisórios; tudo ocupa espaço de Memória, como hoje)

### Arcana (INT) — controle do espaço e do tempo
| Magia | O que faz | Por que é diferente |
|---|---|---|
| Dardo de Eco (existe) | tiro curto | — |
| Lança Cristalina (existe) | tiro lento que atravessa | — |
| **Eco Gêmeo** | deixa um eco seu parado; **o próximo golpe que você der, o eco repete** 0,5 s depois | combo em dois lugares; dá para acertar alavancas longe |
| **Marca de Retorno** | 1ª vez marca o lugar; 2ª vez (em até 6 s) **volta para lá** | fuga e desafio de plataforma |
| **Silêncio** | por 4 s, numa área, projéteis param no ar e inimigos "de ouvido" ficam surdos | defesa e furtividade (Arquivo) |
| **Espelho Partido** | escudo curto que **devolve** projéteis | contra inimigos de longe |

### Ritos / Milagres (FTH) — o corpo, a fé, o chão
| Milagre | O que faz | Por que é diferente |
|---|---|---|
| Luz Reconfortante (GDD) | cura 60 em 6 s | cura sem âmbar, mas lenta |
| Lâmina Sagrada (GDD) | +20% de dano da arma por 20 s | buff |
| **Voto de Guarda** | por 8 s a janela do parry aumenta e o erro não deixa aberto | troca mana por segurança |
| **Lótus de Proteção** | uma pétala que **absorve um golpe** | erro perdoado uma vez |
| **Juízo** | coluna de luz **no chão onde o inimigo está** (depois de 0,6 s) | acerta atrás de escudo e no alto |
| **Prece do Peregrino** | ajoelhar 1,5 s: recupera stamina e postura do player, vulnerável | risco/recompensa |

### Chamas do Abismo (INT + FTH) — poder com preço
| Chama | O que faz | Preço |
|---|---|---|
| **Pacto de Brasa** | troca **vida por mana** (20 vida → 24 mana) | vida |
| **Rastro Ígneo** | o dash deixa fogo no chão por 2 s | mana; queima você se voltar nele |
| **Corrente do Vazio** | puxa um inimigo leve até você, **ou** puxa você até um inimigo grande/gancho do Abismo | também serve para atravessar vãos (pontos de gancho) |
| **Coração Aberto** | explosão em volta que tira 10% da sua vida | vida |

### Exploração com magia
Algumas magias **também abrem caminho**, mas **nunca são obrigatórias** (o jogador que não usa magia não pode
travar): Marca de Retorno (atalhos de plataforma), Corrente do Vazio (ganchos opcionais), Juízo (alavancas no alto),
Silêncio (passar pelo Arquivo sem acordar ninguém). Cada uma com um segredo/recompensa.

### Onde se aprende
Elowen (Arcana, Arquivo), Liriel (Ritos, Vila → Santuário), Eco-Sussurrante (Chamas, Fendas), pergaminhos pelo mundo
(GDD 6.2). Também como memórias achadas, como hoje.

---

## 5. Relíquias (amuletos) novas

As relíquias já existem (Memórias: Olhar Faminto, Fôlego do Colosso, Coração de Âmbar). Ideias novas:

| Relíquia | Espaços | Efeito | Estado |
|---|---|---|---|
| **Sede da Lâmina** (ideia do dev) | 2 | **cada golpe físico que acerta devolve mana**: leve 4, pesado 8, misericórdia 15; golpe no dummy de treino não conta. Com a espada, ~6 golpes = 1 Dardo de Eco | ✅ (números ajustáveis no playtest) |
| Promessa do Parry | 1 | parry certo devolve 10 de mana | ✅ (22/12, Cálamo da Vila) |
| Lâmina Paciente | 1 | golpe pesado em inimigo atordoado dá +30% de dano | |
| Passo de Cinza | 1 | o dash passa **por dentro** de inimigos (sem empurrar) | |
| Coração de Âmbar, Olhar Faminto | 2 / 1 | já existem; entram nas áreas novas (Cripta do Limiar, Galeria) | ✅ |

Regra da mana (GDD 4.1): mana só enche ao descansar/renascer. A Sede da Lâmina é a **única exceção** e por isso custa 2
espaços. Ela casa com as Lâminas Gêmeas (muitos golpes) e cria a build "espada-e-magia".

---

## 6. Outros itens ainda não feitos (já estavam nos docs)

### Combate (`combate_v2.md`)
- ✅ Técnicas: leve carregado (estocada) e pesado carregado (impacto), ganhas como o Dash, sem espaço de Memória.
- ✅ Queda do Colosso / Ground Pound (S + K no ar): despenca, atordoa, quebra piso selado, afunda placas.
- ✅ Revisar números do Guardião jogando com o dev.
- ✅ Ritos: Luz Reconfortante e Lâmina Sagrada (GDD 6.3) — agora junto da seção 4.

### Peças de plataforma (`combate_v2.md`, seção 5) para as áreas novas
Lajes que desabam (`CrumblingPlatform`), alavanca de golpe (`StrikeSwitch`), correntes de ar (`UpdraftZone`), elevador
(`MovingPlatform`, Santuário ↔ Cidade), escape (o teto persegue), Mariposas como plataforma. ✅

### Identidade (auditoria de 14/12, Etapa 2) — ✅ entram aos poucos, conforme a ordem (seção 7)
E1 Mariposas de luz (pousam nas paredes rachadas: dica de segredo) · E2 Correntes que ressoam (pogo em corrente) ·
E3 Colossos que observam · E4 Eco perdido como mariposa · E5 Cinzas que respondem · E6 Golpe com eco (fantasma + anel) ·
E7 Âncoras como faróis (luz visível de longe). Também: luz teal + estela nos buracos de passagem, acabamento de bordas,
corrente de escalar, beiral com suporte (arte), sujeira/vinheta na tela.

### Ideias "nunca vistas" (pedido do dev de 15/12) — ✅
- Os sussurros em latim **reagem**: calam perto de perigo, sobem perto de segredo.
- Suas **mortes deixam ecos** que repetem o último movimento (aviso/pista).
- Uma memória que **reconstrói a sala como era** por alguns segundos (plataformas que só existem enquanto dura).
- O **Conclave invade o Santuário** uma vez, perto do fim do jogo: o lugar seguro deixa de ser seguro (dev, 16/12; ❓ quando e como).
- Um chefe que **aprende** com o seu jeito de lutar (ex.: se você só faz parry, ele passa a segurar golpes — liga com a seção 2).

### NPCs do Santuário (dev, 16/12) ✅
- **NPCs novos chegam ao Santuário conforme a história avança**, inclusive **mercadores novos** (cada um com o seu
  estoque e o seu lugar no hub; o 4º lugar sem dono é o primeiro a ser ocupado).
- As **sidequests acompanham o backtracking**: cada NPC pede algo que fica em áreas já visitadas, em lugares que só se
  alcançam com habilidades ganhas depois. Voltar a um cenário antigo sempre tem um motivo de história.
- O primeiro é o **Cartógrafo** (`mapa_no_jogo.md`, seção 3).
- Ordem de trabalho (dev, 16/12): **terminar tudo do Santuário antes da Vila** (os inimigos da Vila esperam).

### Personagens e história (GDD 2.3, 2.4, 6.2)
Liriel (Vila → Santuário, Ritos), Elowen (Arquivo, Arcana, Lamparina), Eco-Sussurrante (Fendas, Chamas), cartógrafo.
Quatro finais (GDD 2.4) e as facções. ✅ conforme as áreas forem feitas.

### Sistemas
- Armaduras (GDD 5.2: leve/média/pesada) ❓ entram ou não?
- Classes iniciais (GDD 4.2: 6 classes) ❓ hoje o jogo começa só com o Vagante Cinzento.
- Loja/comércio no Santuário (gastar Eco) ❓.

### Arte, som e texto (do dev)
Sussurros em latim gravados · revisar texto da intro/visão e da lore · G3b (2ª metade do andar do Guardião).

---

## 7. Ordem de trabalho ✅
1. **Santuário** (layout → salas) e **Vila** (com o Carrasco, mas o Machado só quando a arte existir). Inimigos da Vila: `inimigos_vila.md` (16/12).
2. `WeaponData` (refatorar a espada) + decisão de arte das armas (3.4) → prompts do Machado.
3. Ritmo dos inimigos no `EnemyBase` (seção 2.4), já usado nos inimigos do Pântano.
4. Pântano (inimigos novos com ritmos diferentes) → Rei dos Esporos → Pulo Duplo.
5. Uma magia "não tiro" de cada escola + a Sede da Lâmina, testadas nas Ruínas e no Pântano.
