# Vale dos Colossos Caídos: proposta da área (23/12/2026)

> **Estado: a base do layout (o dev mandou seguir em 23/12). Nada foi construído.** Mapa: `proposta_vale.png`. Sala a sala: `layout_vale.md`;
> inimigos: `inimigos_vale.md`. Onde discordarem, valem os dois novos.
> **Já estava decidido:** 7 salas, os Colossos deitados ao ar livre, o Eco do Colosso Veloz, a Investida, o Fragmento VI, o Titã Remanescente, o
> Gorm e o Impacto, a saída pela Ponte Partida, a Sede da Lâmina aqui, faixa F3. **Todo o resto é proposta.**

## 1. A área em uma frase
**Você anda sobre um corpo deitado, e alguém ainda corre em volta dele.**

- **O corpo.** As salas são partes de um único Colosso, deitado de lado e encolhido: pé, braço, peito, rosto, ombro. Por estar
  encolhido, o ombro encosta no pé, e a área fecha em círculo.
- **A corrida.** Na visão das Ruínas, o Veloz correu do grito até se ajoelhar e virar pedra. **A pedra parou; o eco não.** Ele
  ainda refaz a mesma corrida, aqui, onde ela começou.
- **A virada.** O Colosso deitado é o **Titã Remanescente**, e está **vivo**. O jogador atravessa a área inteira sem saber. Quando o
  Veloz enfim para de correr, faz-se silêncio, e o rosto de pedra abre os olhos.
- **Emoção:** espaço e cansaço. É a primeira área clara do jogo: céu aberto, vento, capim pálido sobre pedra cinza-esverdeada.
  No horizonte, desde a primeira sala, queima o Fragmento VI.

**As pistas de que ele vive**, todas discretas: a mão que se abre (C2), a batida lenta no peito e as medidas do Cálamo (C3), o Gorm reclamando que o rosto
"muda de lugar" (C5). Quem reparar descobre antes.

## 2. A regra da área: a Passada
Pelo Vale há **pegadas** enormes, com um fio de luz teal. Pisar numa delas **chama a corrida**:

1. **Tremor (1 s).** Poeira, capim deitando, as gralhas levantam voo. É o aviso.
2. **Ele passa.** Um gigante de luz cruza o fundo em três passos. Pedras soltas **rolam** na direção dele.
3. **A esteira (3 s).** O vento que ele deixa empurra: o dash vai de ~8 para ~11 tiles, só para o lado da corrida.

- **Quem decide a hora é o jogador.** No Pântano se espera o ritmo da área; aqui **se chama**. As duas regras não se repetem.
- **Risco e carona na mesma coisa:** a passada que derruba pedras é a que faz alcançar o outro lado.
- **Primeira vez** (C1): chão largo, sem pedra e sem inimigo.
- **Com o Veloz vencido**, as pegadas se apagam. Quem precisa delas passa a usar a Investida: nenhum caminho se fecha.

**Perigos:** a **pedra que rola** (120, volta ao chão seguro, aceita pogo, quebra com golpe pesado) e o vale lá embaixo (120, volta ao
chão, como na Ponte Partida).

## 3. As 7 salas
Renumeradas na ordem em que se joga. Assim a entrada do Pântano cai na `vale_01`, como manda o contrato das portas; no mapa atual
ela era a C6, e os dois documentos se contradiziam.

| Sala | Era | Papel | O que tem |
|---|---|---|---|
| **C1 Pé do Colosso** | C6 | chegada, aula | sobe do Pântano para o céu aberto; a primeira pegada; no alto, o ombro, sem caminho (o atalho) |
| **C2 Braço Estendido** | C4 | cruzamento | a **Âncora** na dobra do cotovelo; a **mão fechada**, de onde alguém bate três vezes; cristal grosso |
| **C3 Peito Aberto** | C5 | luta, travessia | entra-se entre as costelas; a batida lenta; uma costela que cai vira ponte (o atalho do chefe); o **Cálamo**, numa costela alta, fora do caminho |
| **C4 Leito do Veloz** | C7 | chefe | uma pista reta entre dois joelhos de pedra; pegadas umas sobre as outras, cada vez mais fundas |
| **C5 Rosto de Pedra** | C3 | vertical, NPCs | o **Gorm** trabalhando no rosto; a barba, o nariz e a testa são a subida (Garra) |
| **C6 Ombro** | C2 | luta, elite | capim alto e vento; o **Sedento**; a laje que se empurra e abre a descida para a C1 |
| **C7 Mirante** | C1 | respiro, saída | o mundo inteiro à vista: Vila, Torre do Sino, Pântano; a Ponte Partida |

**Rotas:** da C2 se escolhe o **peito** (chefe) ou o **rosto** (Gorm, elite, Mirante). Tudo se alcança com Dash e Garra; a ponte, só com a Investida.
**Até o Veloz:** Âncora na C2, uma sala inteira antes, ~35 s (conta pelas colunas previstas; medir na sala pronta).
**Quem travar nele pode:** aprender o Impacto, vencer o Sedento, achar a Âncora escondida, voltar ao Pântano ou às Cavernas.

## 4. Inimigos (F3: comum 120, fraco 86, forte e chefe 133)
| Inimigo | Classe | Vida | Dano | O que pergunta | Resposta |
|---|---|---|---|---|---|
| **Gralha de Cal** | fraco, bando de 3 | 30 | mergulho 86 | "percebeu o céu?" Levanta voo antes da Passada: também é o aviso | golpe para cima, pogo |
| **Carniceiro de Pedra** | comum | 200 | mordida 84, 84 e 120 | morde, morde, **pausa**, morde: quem aperta no ritmo erra | **parry** na terceira |
| **Seguidor** | comum | 160 | corrida 120 (laranja) | corre reto e só para na parede | pular; ele bate e fica tonto. **Anuncia o chefe** |
| **Eco de Colosso** | forte | 380 | braço 133 (laranja), tremor 80 | repete um gesto antigo, sem ver você, até ser tocado | **golpe pesado** na postura, ou passar no tempo certo |
| **O Sedento** (elite) | forte | 780 | 133 / 106 | cada golpe que ele acerta **cura a ele** | não trocar golpes: esquivar e punir |

- **Carniceiros** roem os Colossos atrás do âmbar. O **Sedento** é um que roeu demais: o âmbar escorre dele. **Prêmio: a Sede da Lâmina.** Você
  leva a fome dele, a de tirar força de quem golpeia. Vencido, não volta.
- **Seguidores** são os aprendizes que "tentavam alcançar este canto antes que o eco dele apagasse" (inscrição das Ruínas, já no jogo).
  Nunca aprenderam a parar.

## 5. O chefe: Eco do Colosso Veloz
**A ideia:** ele não luta com você. Ele corre, e você está no caminho. **A cada volta, fica menor**, até ter o seu tamanho.
Vida 1600, postura 170, 900 de Eco. Testa o **Dash**, que veio dele.

**Fase 1, o gigante** (só pés e mãos entram na arena):
| Golpe | Aviso | Resposta | Dano |
|---|---|---|---|
| **Três passos** | três sombras no chão, na ordem | dash entre elas | 160 (laranja) |
| **Mão que varre** | a mão pousa e recua, 0,7 s | pular | 106 (laranja) |
| **Palma** | mão erguida que segura 0,4 a 1,0 s, teal | **parry**: a mão fica presa 3 s | 133 |
| **Pedras** | poeira atrás dele | pogo ou pesado | 86 |

**Fase 2, do seu tamanho** (50% de vida; ele toma a iniciativa):
| Golpe | Aviso | Resposta | Dano |
|---|---|---|---|
| **Arrancada** | agacha, pegadas acendem à frente, 0,5 s | pular; ele bate no joelho de pedra e para | 133 (laranja) |
| **Ida e volta** | as pegadas acendem nos **dois** sentidos | pular duas vezes | 133 (laranja) |
| **Punho** | fecha a mão, teal, 0,35 s | parry | 120 |
| **Freada** | derrapa, a poeira sobe, 0,3 s | distância; depois, 1,2 s parado | 106 |

**O fim, sem golpe de misericórdia.** Com a vida no zero, ele tenta correr mais uma vez, tropeça e se ajoelha: a mesma pose da estátua. Estende a
mão fechada. O jogador aperta [E] e **segura a mão dele**. Ela se abre: a **Investida**. As pegadas se apagam pelo Vale, uma a uma.
É o único chefe que termina sem lâmina (e poupa três animações de misericórdia, uma por arma).
Atrás dele, o **Fragmento da Chama VI**.

## 6. As habilidades
**Investida do Colosso**
- **Comando:** no chão ou agarrado na parede, **S + segurar Shift** por 0,6 s; soltar dispara. No controle, analógico para baixo + LT. O dash
  comum não muda em nada, e não há tecla nova.
- **Efeito:** ~18 tiles em linha reta. Cada passo deixa uma pegada teal no ar. Atravessa inimigos (um golpe pesado em cada) e quebra cristal grosso.
- **Para** na parede, no pulo ou no dash. Custa 30 de stamina.
- **Abre:** a Ponte Partida (14 tiles), a Alcova do Colosso (Ruínas, sala 4), o cristal da K4 e o da C2.

**Impacto (Técnica do Gorm)**
- **Segurar L.** Um toque continua sendo o pesado de hoje, no mesmo tempo. Se L ainda estiver apertado no fim do preparo, a pose segura e carrega (1 s).
- **Efeito:** onda de 3 tiles, o dobro da postura do pesado, 1,3× o dano, +10 de stamina. Quebra **piso rachado**.
- **Teste:** quebrar 3 pisos e atordoar um Eco de Colosso, na C5. Sem custo de Eco.

## 7. Quem se encontra
- **Gorm, o Quebra-Pedra** (C5). Há anos limpa o rosto do Colosso a cinzel, certo de que é uma estátua. Leva nas costas **um rosto de
  pedra inacabado**, menor. Diz que é um Colosso; é a Isolda, mas ele nunca fala, e só quem a conhecer na Fortaleza vai perceber.
  Pede que se leve um recado a ela, "se por acaso passar por lá".
- **O Titã Remanescente** (C5, depois do chefe). O rosto abre os olhos. Fala pouco e devagar. Dá **+2 de Força** e uma visão da Era dos Colossos
  (proposta própria, depois). O Gorm larga o cinzel.
- **Cálamo** (C3; dev, 23/12: no Mirante ficava longe demais da entrada). Sentado numa costela alta, fora do caminho; as folhas dele começam na
  C2. É a terceira sala, uma depois da Âncora: longe da porta, como manda a regra dele, e cedo o bastante para o mapa servir nos dois braços.
  Ele está confuso (rascunho): *"Medi este lugar três vezes. Deu três tamanhos."* É mais uma pista de que o corpo respira.
- **6º Vagante perdido** (C2): bate **de dentro da mão fechada**. Quando se responde, os dedos do Colosso se abrem.

## 8. Recompensas
| O quê | Onde | Pede |
|---|---|---|
| Investida, Fragmento da Chama VI | C4 | o Veloz |
| **Sede da Lâmina** | C6 | o Sedento |
| Técnica Impacto | C5 | o teste do Gorm |
| +2 de Força | C5 | o Titã acordado |
| **Último Eco 1** | C3, no alto das costelas | Pulo Duplo |
| **Último Eco 2** | C2, atrás do cristal | Investida |
| **Lasca de Eco** (a única da área) | C6, sob piso rachado | Impacto |
| Fragmento de Memória | C7, embaixo do mirante | uma Passada bem usada |
| Veio de Âmbar | C3, na ferida do peito | explorar |
| **Âncora escondida** | C5, **dentro do ouvido** do Colosso | achar |

**O Eco Transbordante** fica para a Fortaleza: duas Memórias de mana na mesma área seria demais. A **Sede Voraz** também espera, porque só vem depois da Sede da Lâmina.

**Escuta (rascunhos):**
- C2, palma da outra mão: "E se ele fechar a mão?" / "Ele só fecha quando a gente cai."
- C3, costela: "Parou?" / "Não. Está contando devagar." (ele vive; conversa com o "Continue contando" das Ruínas)
- C6, ombro: "Onde você dorme?" / "No ouvido dele. É o único lugar sem vento." (pista da Âncora)

## 9. O que preciso de você
| # | Decisão | Minha recomendação |
|---|---|---|
| 1 | A área é **um corpo só**, e ele é o Titã Remanescente, vivo | **sim** |
| 2 | A **Passada** como regra da área, chamada pelo jogador | **sim** |
| 3 | O Veloz **encolhe** durante a luta e termina com a mão dada, sem execução | **sim** |
| 4 | Investida em **S + segurar Shift**, com ~18 tiles | **sim**; segurar só o Shift atrasaria o dash |
| 5 | Os 4 inimigos e o **Sedento** guardando a Sede da Lâmina | **sim** |
| 6 | O rosto inacabado do Gorm é a **Isolda** | **sim** |

## 10. Depois do ok
1. `layout_vale.md` com os mapas das 7 salas, alcance conferido por script, e os checklists. **Você vê antes de eu construir.**
2. Prompts de arte e som. A música da área já existe (M6); a do chefe é nova.
3. C1 e C2 com a Passada, em arte provisória, para você jogar.
4. O resto das salas, os inimigos um por vez, o chefe, a Investida, o Gorm e o Titã.

**Com o chat do Pântano:** a única ligação é a chaminé da M4 (entrada `do_pantano` na C1, `do_vale` lá). Os dois mexem em `player.gd` só acrescentando linhas.
