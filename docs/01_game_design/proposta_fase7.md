# Fase 7 — propostas para o dev decidir (22/12/2026)

Status (dev, 22/12): **A, B e C aprovadas.** B está no jogo. A espera as 12 frases. C espera o Pântano e a arte da Ilma.
**D, a quest de resgate: aprovada**, com os 4 primeiros no jogo. Decisões do dev (22/12): os 4 lugares abaixo, prêmios
variados e o **filho da Dália (casa 17) como o 12º**.
Régua usada (dev, 22/12): se a ideia só existe porque o Hollow Knight tem, ela sai ou ganha outra forma.

| | Proposta | Tamanho | Quando |
|---|---|---|---|
| A | **Quem Eles Foram** (era Registro de Ecos): a misericórdia revela a lembrança do inimigo | médio | agora |
| B | **As Velas da Liriel** (era Ecos Presos): cada Último Eco acende uma vela no Santuário | pequeno | agora, antes da A |
| C | **O Chamado do Sino** (era viagem rápida): a Ilma toca e o som traz você de volta | médio | aprovar o desenho agora, fazer depois do Pântano, com a arte da Ilma |

## A. Quem Eles Foram
**O problema da ideia original:** "vença N de um tipo e libere a lore" é o diário de caçador do HK, e pede para repetir luta.

**A nossa:** os inimigos são restos de alguém. Quem dá o **golpe de misericórdia** (já existe) escuta a última lembrança.
- **1ª vitória:** o inimigo entra no registro, com figura, nome e área.
- **1ª misericórdia:** aparece a frase dele, embaixo na tela, como a dos Últimos Ecos, e fica no registro. Uma vez basta:
  não há contador nem repetição.
- **Dica de luta:** cada entrada ganha uma linha clara do que funciona ("Aparar abre a guarda"), também na misericórdia.
- **Onde se lê:** aba nova no inventário. A Elowen, que lê os ecos dos outros, comenta quando uma área fica completa.
- **Sem prêmio de atributo:** o prêmio é entender. Quem não liga não perde poder.
- **Conteúdo de hoje:** 8 inimigos comuns e 4 chefes, uma frase cada, para o dev aprovar em lote.
- Exemplo (Vagante Partido): "Bati na porta de casa. Disseram que eu não morava mais ali."
- **Cuidado:** a frase é de quem a pessoa foi, nunca da morte como alívio (`guia_de_escrita.md`).
- **Código:** marca por inimigo no save, sinal da misericórdia (`mercy_struck`), dados em `data/`, aba no `inventory_panel.gd`.

### As 12 frases (**aprovadas** 22/12, feitas)
Cada uma diz quem a pessoa era, por um gesto ou um ofício. Nenhuma fala da morte como alívio.

| Inimigo | Frase |
|---|---|
| Oco Cinzento | "Disseram para esperar aqui. Varri o chão todo dia, para quando voltassem." |
| Mariposa de Cinza | "Eu levava recados de uma torre a outra. Ainda sei o caminho de todos." |
| Vagante Partido | "Bati na porta de casa. Disseram que eu não morava mais ali." |
| Lanterneiro Oco | "Esta lanterna ficava na nossa janela. Saí com ela para procurar quem faltava." |
| Golem de Cristal | "Carreguei pedra a vida inteira. Um dia não soube onde eu acabava e ela começava." |
| Eco Retido | "Eu repetia o golpe até alguém dizer que estava bom. Ninguém disse." |
| Prisma Vigia | "Meu trabalho era olhar. Anotei cada pessoa que entrou. Não anotei nenhuma saída." |
| Reflexo | "Eu segurava a espada como você. Por um instante, achei que o nome também fosse meu." |
| Guardião (chefe) | "Atrás da porta havia alguém que prometi proteger. Com o tempo, protegi a porta." |
| Carrasco (chefe) | "Eu trancava a Vila à noite. Conhecia cada família pelo som da chave." |
| Lapidário (chefe) | "Ela já cortava melhor do que eu. Eu devia ter dito antes de cortar." |
| Cristal Vivo (chefe) | "Somos muitos aqui. Cada um lembra um pedaço da mesma canção." |

**Exceção:** o Prisma Vigia e o Reflexo não têm postura, então não recebem misericórdia. A frase deles aparece na 1ª vitória.
Os **chefes** também falam ao cair, e não no meio da luta: eles não voltam, e a frase se perderia para quem não desse a misericórdia.

### Vestígios: nome novo e objetivos (dev, 22/12)
A aba passou a se chamar **Vestígios**. Cada inimigo tem um **objetivo**; cumprido, abre uma segunda lembrança e uma
segunda dica. Isto substitui a regra antiga "não há contador". Chefes não voltam, então o objetivo deles não é de luta.
Objetivos e segundas lembranças **aprovados pelo dev** (22/12). Dicas: `tip` e `tip2` em `scripts/systems/fallen_memories.gd`.

| Inimigo | Objetivo | Segunda lembrança |
|---|---|---|
| Oco Cinzento | Derrote 30 Ocos Cinzentos. | "Os recados pararam de chegar. Ninguém quis ser o primeiro a sair." |
| Mariposa de Cinza | Derrote 25 Mariposas de Cinza. | "O último recado ainda está comigo. Dizia para ninguém esperar." |
| Guardião das Sombras | Ouça a lembrança do Oco Cinzento e a da Mariposa de Cinza. | "Do outro lado pediram para abrir. Eu tinha prometido que não abriria." |
| Vagante Partido | Apare 15 golpes de Vagantes Partidos. | "Levei anos juntando o que perdi. Quando voltei, a mesa estava posta para um a menos." |
| Lanterneiro Oco | Derrote 15 Lanterneiros Ocos. | "O Conclave mandou apagar as janelas. Naquela noite, a nossa foi a única acesa." |
| Carrasco | Ouça a lembrança do Vagante Partido e a do Lanterneiro Oco. | "Disseram que era só por uma noite. Nunca me pediram as chaves de volta." |
| Golem de Cristal | Derrote 12 Golens de Cristal. | "Os Oráculos diziam que a pedra guarda. Dei a ela os nomes dos meus filhos." |
| Eco Retido | Apare 15 golpes de Ecos Retidos. | "O mestre saiu da sala antes do fim. Se eu parar, ele não vai saber que acertei." |
| Prisma Vigia | Derrote 15 Prismas Vigias. | "Pediram que eu não piscasse. Guardo o rosto de todos. O meu, não sei onde deixei." |
| Reflexo | Ouça a lembrança do Eco Retido e a do Prisma Vigia. | "Quando você virou de costas, eu ainda estava no vidro." |
| Lapidário | Encontre as lâminas de quem aprendeu com ele. | "Deixei as lâminas com ela. Às vezes ainda estendo a mão para corrigir o corte." |
| Cristal Vivo | Ouça as outras lembranças das Cavernas. | "Falta uma voz no coro. Deixamos o lugar dela vazio." |

## B. As Velas da Liriel
**O problema da ideia original:** almas presas para soltar, com prêmio de um NPC, são as larvas do HK. E agora repetem os
**Últimos Ecos**. Duas coleções de almas confundem. O dev quis manter uma quest de resgate, com outra
história: seção D.

**A nossa:** os Últimos Ecos ganham um lugar para onde voltar.
- Cada eco absorvido vira **uma vela acesa** na Praça do Santuário. O canto da Liriel começa escuro e vai se enchendo de luz.
- Chegar perto de uma vela mostra a frase daquele Vagante.
- A Liriel, que acende uma vela para um nome que não lembra, comenta em 4, 8, 12 e 16 velas.
- **Sem prêmio novo:** a vida (+10) já veio ao pegar. Aqui o que cresce é o lugar.
- **Código e arte:** as velas acesas já existem no Santuário (`deco_velas`, `CandleFlames`). Só falas novas.

## C. O Chamado do Sino
**O problema da ideia original:** escolher estações numa lista é o que o HK faz, e o mundo ainda tem 4 áreas: hoje a viagem
rápida resolveria um problema que não existe.

**A nossa:** um eco só atravessa o Abismo quando alguém responde do outro lado. **Você não viaja: é chamado de volta.**
- Quem chama é a **Ilma, a Sineira** (roteiro, 3.5), na Torre do Sino.
- **Ida ao Santuário:** em qualquer Âncora acesa, "Escutar o sino" leva à Praça.
- **Volta:** na Praça, você escolhe **uma** Âncora por área: a última em que descansou lá.
- **Quando abre:** depois do Pântano e de conhecer a Ilma. Antes disso, andar e abrir atalhos é o jogo.
- **Nos dias baixos da Ilma o sino toca do mesmo jeito** (alguém do Santuário toca por ela). A história dela nunca trava o jogador.
- **Limites:** não funciona em luta nem na arena do chefe. O Eco e a Sombra ficam como estão.
- **Falta para fazer:** a arte da Ilma e o Pântano pronto.

## D. Três Batidas (a quest de resgate)
**De onde vem:** já está na história da Vila (`layout_vila.md`, seção 8). Os Vagantes são os filhos da Vila: quem some e
volta sem memória segue o caminho de casa e bate na porta. **Ninguém abre.** A pergunta que faltava: para onde foram os
que bateram e não entraram?

**A ideia em uma frase:** eles se perderam pelo mundo e ainda batem, três vezes, em qualquer parede. Você é o primeiro a responder.

- **Achar:** você ouve **três batidas** atrás de uma parede, no fundo de um poço, dentro de um caixote. O som guia.
- **Resgatar:** não se quebra uma prisão. Você bate de volta (E): três batidas. Ele abre por dentro, aparece, e vai para o Santuário.
  Em alguns lugares é preciso antes vencer quem ronda ali ou passar por um perigo.
- **Quem são:** Vagantes vivos, assustados, com um número de casa costurado na roupa. Diferem dos **Últimos Ecos** (que
  pararam no caminho) e dos **Partidos** (que se perderam de si e atacam). O Vagante do jogador é um deles.
- **O que muda no mundo:** a cada resgatado, **a janela da casa dele acende na Vila**, e alguém deixa algo na soleira: é o
  prêmio (Eco, Lasca de Âmbar, consumível raro, uma Memória). Não há um "pai" que paga: cada casa responde pela sua.
- **O Santuário** ganha gente: eles se sentam, conversam baixo, ouvem o sino.
- **Fim:** com todos achados, a Vila, que trancava as portas, **abre o portão**. É a única porta do jogo que se abre por dentro.
- **Tema:** o eco só atravessa o abismo porque alguém respondeu do outro lado (roteiro, tema 5).
- **Quantos:** 12, um ou dois por área. No jogo:

| Lugar | Casa | Presente |
|---|---|---|
| Ruínas, sala 5: parede no fim esquerdo da galeria de cima | 4 | 300 de Eco |
| Vila, Ruas de Lótus: porão murado embaixo do terraço do meio | 9 | 2 sebos de lampadário e 1 consagrado |
| Cavernas, Criptas: parede que o Prisma guarda | 12 | 600 de Eco |
| Cavernas, Poço: prateleira alta da direita (Garra) | 21 | Fragmento de Memória |

- **Cuidado:** o reencontro nunca é cura. Alguns moradores só deixam a luz acesa; a porta demora.
- **Pede:** 2 ou 3 figuras de Vagante e o som das batidas (prompts depois da aprovação). As fachadas da Vila já existem.
- **O último** é o filho da Dália (casa 17). Nada muda no arco dela até lá.

## Ordem sugerida
1. ~~**B**~~ feita (22/12).
2. ~~**D**, 4 resgates nas áreas prontas~~ feito (22/12); os outros vêm com as áreas novas.
3. **A**, com as 12 frases aprovadas antes.
4. **C** espera o Pântano e a arte da Ilma.
