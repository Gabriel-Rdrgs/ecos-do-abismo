# Combate v2 e desafios de plataforma — PROPOSTA

> Status: **decidido pelo desenvolvedor em 14/12** (respostas na seção 6). Implementado até agora:
> golpe para cima/baixo e pogo. Resumo das decisões também no `gdd.md` (seções 5 e 8).

---

## 1. Golpes em quatro direções (já implementado)

| Entrada | Onde | O que faz |
|---|---|---|
| ataque | chão/ar | golpe para o lado em que olha |
| W/↑ + ataque | chão/ar | golpe para cima (acerta mariposas, alavancas no teto) |
| S/↓ + ataque | **só no ar** | golpe para baixo; acertou algo → **pogo** (quica, recupera o dash) |

S + ataque no chão é golpe normal de lado (evita golpe "no próprio pé").

### O pogo combina com o Abismo?
**Recomendação: sim, com uma justificativa no mundo.** O pogo de Hollow Knight é "elástico",
quase cômico; aqui ele pode ser **ressonância**: a lâmina teal é feita de eco, e quando ela bate em
algo sólido o eco "devolve" o golpe e empurra o Vagante para cima. Isso pede:
- um anel teal curto no ponto do impacto (VFX) e um som grave de sino rachado, não um "boing";
- o quique **um pouco mais baixo** que o pulo (hoje: pogo −400, pulo −460), para ser um recurso
  de controle e não de altura gratuita;
- ensinar cedo e sem risco (estacas baixas numa sala segura da Área 2), porque a Mariposa de
  Cinza e vários desafios dependem dele.

Alternativa, se você achar que não combina: o pogo vira uma **habilidade ganha** ("Lâmina
Ressonante") no meio das Ruínas, e até lá o golpe para baixo só causa dano. O código já permite
desligar: `pogo_velocity = 0` no nó `Combat` do player.

---

## 2. Postura (atordoamento)

Proposta de sistema único que dá identidade às armas:
- Todo inimigo tem **postura** (barra invisível ou fina, abaixo da vida, só quando danificada).
- Cada golpe tira vida **e** postura. A postura se regenera sozinha depois de ~2 s sem levar golpe.
- Postura zerada → **atordoado** por ~1,5 s: não ataca, recebe **+50% de dano** e o próximo golpe
  pesado/carregado faz um **golpe de misericórdia** (dano extra grande).
- Chefes têm muita postura e atordoamento curto; o Oco quebra em ~3 golpes de machado.

**Implementado (16/12):** `PostureComponent` + `CombatCalculator` (ver tech_design, Inimigos).
Números iniciais: golpe leve 12 de postura, pesado 30; Oco 40, Mariposa 24, Guardião 160 (atordoamento de 1 s);
atordoado leva ×1,5 e o golpe de misericórdia (pesado no atordoado) dá ×2,5 do dano do pesado.
Magias ainda não tiram postura.

**Golpe de misericórdia encaixado (decisão do dev, 16/12):** golpe pesado com o inimigo atordoado **perto** toca uma
cena (player + inimigo), uma por tipo de inimigo, como os golpes críticos do Elden Ring. Câmera aproxima e o player
fica invulnerável; os outros inimigos continuam agindo. Se o inimigo sobrevive, cai e levanta (~1 s caído).
Golpe pesado de longe num atordoado continua valendo × 2,5, sem cena.

---

## 3. Três armas

O GDD 5.1 já lista Espada Longa Cinzenta, Martelo de Eco Antigo e Adaga Arcana. Proposta: manter
a espada, trocar o **martelo por um machado** (o que você pediu) e transformar a adaga na arma rápida.

| | Espada Longa Cinzenta | Machado do Carrasco | Lâminas Gêmeas (adagas) |
|---|---|---|---|
| Papel | equilibrada (referência) | lenta, quebra postura | rápida, pressão contínua |
| Combo (golpes seguidos) | 3 | 2 | 5 |
| Dano por golpe | 1,0× | 1,8× | 0,55× |
| Dano de postura | 1,0× | 2,5× | 0,35× |
| Preparo (antes de acertar) | 0,05 s | 0,22 s | 0,03 s |
| Recuperação | 0,30 s | 0,55 s | 0,15 s |
| Stamina por golpe | 12 | 20 | 7 |
| Alcance | médio | longo, arco largo | curto |
| Escala | FOR C / DES C | FOR B | DES B |
| Extra | — | quebra parede rachada em 1 golpe; empurra inimigos leves | pode cancelar o fim do combo com dash; Eco Residual cura em mais golpes |

Troca de arma: só na Âncora de Eco (como as magias), para a escolha pesar.
Obtenção: espada desde o início; machado e lâminas achados nas Ruínas (um em caminho opcional).

---

## 4. Ataque pesado e ataques carregados

Uma tecla nova: **L = golpe pesado** (J leve, K magia, L pesado ficam lado a lado).

| Ataque | Entrada | Desbloqueio | Ideia |
|---|---|---|---|
| Leve | J | início | o combo da arma |
| Pesado | L | início (ou cedo, na Área 2) | 1 golpe lento, mais dano e postura, mais stamina |
| Leve carregado | segurar J ~0,6 s | Técnica 1 (Mestra Isolda, Fortaleza — ver `npcs_interativos.md` §1.4) | **estocada**: avança ~3 tiles com a lâmina; atravessa vãos curtos |
| Pesado carregado | segurar L ~1 s | Técnica 2 (Gorm, Vale dos Colossos — ver `npcs_interativos.md` §1.4) | **impacto**: onda no chão que atordoa quem estiver perto; quebra piso rachado |

**Dano do pesado (decisão do dev, 16/12):** proporcional ao leve — quem cai com 4 leves cai com 3 pesados
(1,35× o leve). A vantagem do pesado é a postura (2,5×) e o golpe de misericórdia, não o dano: assim não
compensa só repetir o pesado.

Cada arma muda o **resultado** das quatro entradas (o machado carregado gira, as lâminas carregadas
fazem uma sequência de cortes etc.), mas as entradas são sempre as mesmas.
As Técnicas são ganhas como o Dash: uma estátua de Colosso (`AbilityPickup`), que vai no save.

Observação: o carregado leve (estocada) e o pesado carregado (impacto no chão) também servem de
**ferramenta de exploração**, como o Dash. Isso conversa com o GDD 8.1, que lista "Ground Pound":
proposta de fundir o Ground Pound com o pesado carregado.

---

## 5. Repertório de desafios de plataforma

### Princípios (como Hollow Knight e Celeste ensinam)
1. **Apresentar sem risco** → **testar** → **combinar** com outra coisa → **virar** (uma surpresa).
2. **Espinhos não matam**: tiram 1 golpe de vida e devolvem o player ao último chão seguro
   ("ponto de retorno"). Morte só em buraco do Abismo marcado e em chefe. Assim o desafio de
   plataforma pode ser difícil sem custar 5 minutos de caminhada.
3. Desafio opcional sempre tem **recompensa visível** antes (veio de âmbar, memória, atalho).
4. Uma ideia nova por sala; a sala seguinte combina com a anterior.

### Peças (o que cada uma pede de código)
| Peça | Pede | Habilidade | Onde estrear |
|---|---|---|---|
| Vãos e alturas | já existe | pulo | Área 1 |
| Vão longo | já existe | Dash | Área 6–7 |
| Parede rachada | já existe | golpe | Área 2 |
| **Espinhos / estacas** com ponto de retorno | `Hazard` + `SafeGround` | — | Área 2 |
| **Pogo em estacas** (fileira de estacas sobre um vão) | golpe para baixo | pogo | Área 2–3 |
| **Piso rachado** (quebra com golpe para baixo) | `BreakableWall` virado para cima | golpe para baixo | Área 3 |
| **Lajes que desabam** ao pisar (~0,6 s), voltam depois | `CrumblingPlatform` | — | Área 4 |
| **Alavanca de golpe** (abre portão por tempo ou de vez); às vezes só alcançável batendo para cima | `StrikeSwitch` | golpe para cima | Área 4 |
| **Mariposas de Cinza** como "plataforma" (pogo nelas para atravessar um poço) | inimigo novo | pogo | Área 5 |
| **Lajes penduradas em correntes** que balançam | `SwingingPlatform` | — | Área 6+ |
| **Correntes de ar do Abismo** (sobe enquanto está dentro) | `UpdraftZone` | — | bioma 2 |
| **Elevador de ruína** (plataforma móvel em trilho) | `MovingPlatform` | — | Área 8 (atalho) |
| Escape (o teto/abismo persegue) | evento de sala | todas | chefe/fim de bioma |

Para as Ruínas Cinzentas (áreas 1–9) a proposta é usar só: vãos, dash, parede e piso rachado,
espinhos com retorno, pogo (estacas e mariposas), lajes que desabam e alavanca de golpe.
Lajes balançando, correntes de ar e elevadores ficam para os biomas seguintes.

---

## 6. Decisões (14/12)

1. **Pogo desde o início.** Fica com a justificativa da ressonância (seção 1).
2. **Postura aprovada** como na seção 2.
3. **Armas aprovadas:** espada / machado / lâminas gêmeas (no lugar do martelo e da adaga do GDD),
   troca só na Âncora. **Por enquanto só a espada**: machado e lâminas entram mais adiante no jogo,
   e as animações e assets delas ficam para essa hora.
4. **Golpe pesado desde o início, tecla L.**
5. **Carregados são Técnicas** ganhas no mundo e **não ocupam espaço de Memória**.
   Ficam **os dois**: o impacto (pesado carregado) **e** o Ground Pound, que é outra coisa:
   - **Impacto** (segurar L, no chão): técnica de **combate** — onda curta à frente que atordoa.
   - **Ground Pound** (no ar: **S + K**, o botão de magia/habilidade para baixo): habilidade de
     **movimento** do GDD 8.1. Proposta de como funciona:
     - para no ar por um instante (~0,12 s) e despenca reto, rápido, sem controle horizontal;
     - ao tocar o chão: dano e atordoamento em volta, e quebra **piso selado** (pedra reforçada,
       com outra cara: o piso rachado comum já quebra com o golpe para baixo);
     - também afunda **placas de pressão** pesadas (portas, elevadores);
     - custa **stamina** (não mana, porque é habilidade e não magia);
     - antes de ganhar, S + K no ar conjura a magia normalmente.
6. **Espinhos não matam, mas o dano é relevante.** Proposta inicial: **25% da vida máxima** (mínimo 30)
   e volta ao último chão seguro; ajustável no Inspector.
7. **Ordem:** primeiro a **arte do Vagante** (golpe para cima, para baixo e pogo, com a espada inicial;
   prompts em `docs/05_ai_handoffs/arquivo/prompts_arte_ataques_direcionais.md`) → Mariposa de Cinza →
   espinhos → Áreas 1–4 → pesado + postura → Áreas 5–9 → Técnicas (carregados, Ground Pound) →
   machado e lâminas com a arte deles.

---

## 6b. Parry (decisões de 16/12, implementado)

- **U / LB**, só no chão, de frente. Janela de **0,12 s**; custa **10 de stamina**, e **metade** volta se aparar.
- **Aparou:** sem dano. O **Oco** (o duelista) fica **atordoado na hora** (aparar + golpe pesado = o "riposte",
  pelo golpe de misericórdia). A **Mariposa** (mergulho fácil de ler) perde **60% da postura** e é empurrada:
  falta mais um golpe para atordoar. O **Guardião** perde **1/3 da postura** e recua um instante (3 parries quebram).
- **Errou:** **0,5 s** parado e aberto. É o que impede apertar sem parar.
- Ajuste de 16/12 (dev achou fácil, sobretudo na Mariposa): janela 0,15 → 0,12 s, erro 0,35 → 0,5 s, devolução da
  stamina inteira → metade, Mariposa não atordoa mais com um parry só.
- **Aparáveis:** corte do Oco, mergulho da Mariposa, golpe largo e revés do Guardião.
  **Não aparáveis** (o aviso brilha em **laranja**, desvie com o dash): investida, ascendente e onda do Guardião.
- **Sem bloqueio com escudo** por enquanto: a defesa é parry + dash (personagem ágil).

## 7. Pogo e stamina (implementado em 14/12)

### Regra
No ar a stamina **não recupera** (só no chão, 20/s). Cada golpe custa 12. Para os desafios de pogo
não acabarem cedo, um **pogo bem executado devolve parte do golpe**:

| Pogo | Devolve | Custo líquido |
|---|---|---|
| **Preciso** em obstáculo (espinhos, parede rachada) | 85% → **10** | **2** |
| **Preciso** em inimigo (1º quique nele neste salto) | 50% → **6** | **6** |
| Preciso no **mesmo inimigo** de novo, sem tocar o chão | 0 | 12 |
| **Fora do tempo** (qualquer alvo) | 0 | 12 |

- **Preciso** = o golpe acertou até **0,08 s** depois de apertar, ou seja, apertou perto de
  encostar (caindo a ~400 px/s, isso é apertar a menos de ~1 tile do alvo). Apertar cedo e
  "esperar cair" no alvo também quica, mas não devolve nada. O anel de ressonância sai **inteiro**
  no preciso e **pequeno e apagado** no atrasado, para o jogador aprender o tempo.
- **Garantia contra spam:** a devolução é sempre **menor** que o custo do golpe, então o pogo
  **nunca gera** stamina: ficar no ar quicando sempre gasta, e um dia acaba.
- Tudo ajustável no Inspector do nó `Combat` do player (`pogo_precise_window`,
  `pogo_obstacle_refund`, `pogo_enemy_refund`). A conta fica em
  `CombatCalculator.calculate_pogo_refund` (teste: `tests/pogo_stamina_check.gd`).

### Contas com o Vagante inicial (STA 11 → stamina 160)
Quique: −400 px/s, gravidade 980 → sobe ~82 px (2,5 tiles), volta à mesma altura em 0,82 s.
O golpe (0,15 s + 0,30 s de recuperação = 0,45 s) cabe uma vez por quique.
Começando de um pulo (160 − 10 = **150** disponíveis):

| Situação | Custo por quique | Quiques até zerar |
|---|---|---|
| Fileira de espinhos, todos precisos | 2 | **75** (praticamente sem limite) |
| Fileira de espinhos, todos atrasados | 12 | **12** |
| Pogo + dash a cada quique, precisos | 2 + 18 = 20 | **7** |
| Pogo + dash a cada quique, atrasados | 12 + 18 = 30 | **5** |
| Um inimigo só, sem tocar o chão | 6 no 1º, depois 12 | **13** golpes |
| Dois inimigos alternando, precisos | 6 | **25** |

### Como usar isso ao montar um desafio
Orçamento = 10 (pulo) + soma dos quiques + 18 por dash, contra os 150 do Vagante inicial.
- **Desafio de habilidade** (exige precisão): o caminho preciso cabe com folga; o atrasado não.
  Ex.: 20 espinhos + 3 dashes → preciso 10 + 40 + 54 = **104** (cabe); atrasado 10 + 240 + 54 =
  **304** (não cabe). Sem precisão, o jogador precisa parar numa plataforma para recuperar.
- **Desafio de leitura** (para todo mundo): até ~10 quiques, cabe até sem precisão.
- Sempre que um trecho passar de ~12 quiques, dar uma **plataforma de descanso** no meio
  (tocar o chão recupera stamina e libera de novo o "1º quique" nos inimigos).
- Inimigos que não devem virar escada de pogo ganham **ataque para cima** (ex.: espinhos nas
  costas, golpe vertical), como você sugeriu: a stamina limita o spam, o design do inimigo impede.
