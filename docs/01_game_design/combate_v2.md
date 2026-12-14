# Combate v2 e desafios de plataforma — PROPOSTA

> Status: **proposta para o desenvolvedor decidir** (14/12). Nada daqui além do golpe para cima/baixo
> e do pogo está implementado. As perguntas abertas estão no fim (seção 6).
> Ao decidir, as respostas viram texto definitivo no `gdd.md` (seções 5 e 8) e itens no `backlog.md`.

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

Implementação prevista: `PostureComponent` (nó reutilizável no inimigo, escuta a HurtBox), dano de
postura calculado pelo `CombatCalculator` (fica separado do visual).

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
| Leve carregado | segurar J ~0,6 s | Técnica 1 (meio das Ruínas) | **estocada**: avança ~3 tiles com a lâmina; atravessa vãos curtos |
| Pesado carregado | segurar L ~1 s | Técnica 2 (fim das Ruínas / bioma 2) | **impacto**: onda no chão que atordoa quem estiver perto; quebra piso rachado |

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

## 6. Perguntas para você decidir

1. **Pogo:** fica desde o início (recomendado) ou vira habilidade ganha?
2. **Postura:** aprova o sistema da seção 2 (postura + atordoamento + golpe de misericórdia)?
3. **Armas:** espada / machado / lâminas gêmeas, trocando o martelo e a adaga do GDD? Troca só na Âncora?
4. **Pesado:** tecla L, disponível desde o início ou ganho na Área 2?
5. **Carregados:** estocada (leve) e impacto (pesado), ganhos como Técnicas? O impacto substitui o Ground Pound do GDD 8.1?
6. **Espinhos não matam** (voltam ao último chão seguro) — aprova?
7. **Ordem sugerida** depois desta etapa: Mariposa de Cinza → espinhos/ponto de retorno → Áreas 1–4 →
   pesado + postura + machado → Áreas 5–9 → lâminas e carregados.
