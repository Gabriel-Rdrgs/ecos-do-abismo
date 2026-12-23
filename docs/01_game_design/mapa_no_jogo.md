# Mapa no jogo — Ecos do Abismo

> **Aprovado pelo dev em 16/12/2026** (responde ao item 6 da seção 10 de `mapa_mundo.md`).
> Ainda **não implementado**: este documento é a referência para quando a tela de mapa for feita.
> ❓ = ainda aberto (decidir ao jogar).

## 1. A ideia em uma frase
O mapa junta três fontes: o **rascunho** que o jogador desenha andando, o **mapa limpo** do Cartógrafo e a **visão**
do fim de cada área, que marca o próximo destino.

## 2. As três fontes

| Fonte | Quando | O que mostra |
|---|---|---|
| **Rascunho automático** | toda sala por onde o jogador passa | só o contorno da sala, apagado, sem portas, travas nem segredos |
| **Mapa do Cartógrafo** | grátis no 1º encontro (Santuário + Ruínas); comprado com Eco (cada área nova) | a área **quase** inteira (✅ dev, 16/12: como no Hollow Knight, o mapa dele **não tem todas as salas**; as que ele não alcançou, como segredos, salas atrás de habilidades e cantos perigosos, só entram no mapa quando o jogador passa por elas): salas não visitadas (mais apagadas), portas, travas (bolinha da cor da habilidade), Âncoras, lápides |
| **Visão do fim de área** | ao ver a visão (ex.: sala 9 das Ruínas) | um **marco de destino** na sala onde a história continua (a visão das Ruínas marca a Praça do Santuário). Não revela salas |

Regras:
- O que já foi visitado **nunca some** do mapa.
- Segredos (paredes falsas, nichos) só aparecem depois de achados, mesmo com o mapa comprado.
- ✅ **Marcas do mapa do Cálamo** (23/12), só na área cujo mapa o jogador tem: a **porta** nas passagens (de salas já visitadas)
  por onde ele ainda não foi; o **cadeado** nas portas e portões fechados; o **alçapão** nos selos; o **elevador** (com cadeado
  enquanto preso); a **Âncora apagada**. Passou ou abriu: a marca some. Parede falsa e Âncora escondida não aparecem.
- O jogador aparece no mapa (marca teal); as Âncoras acesas também.
- ✅ **Zoom** (dev, 16/12): perto, a área inteira e o mundo (tudo o que está no mapa do jogador).
- ✅ **Passar a limpo ao descansar** (dev, 16/12): a sala por onde você passou entra no mapa na hora, mas **fraca**
  (rascunho). Quando você descansa numa Âncora, todas as salas visitadas ficam **firmes** (e, com a arte do Gemini,
  pintadas). Arte e prompts: `docs/05_ai_handoffs/prompts_arte_mapa.md`.

## 3. O Cartógrafo
**Decidido (dev, 16/12):** não tem facção. É **um homem tentando ganhar a vida**: passa os dias explorando o que tem
coragem de explorar e vende **mapas inacabados** a quem tem mais coragem que ele para terminá-los. Uma figura no
espírito do Cornifer do Hollow Knight, com profundidade própria. **Nome e história aprovados (dev, 16/12).**

### 3.1 Quem é (aprovado)
- **Nome:** ✅ **Cálamo** (dev, 16/12; o cálamo é a pena de junco usada para escrever e desenhar).
- **Vivo**, não é um Vagante. Filho de um lamparineiro da Vila Cerrada, endividado. Os vivos não descem às Ruínas;
  os Vagantes sim: são os únicos clientes que ele tem. Por isso é o único vivo que **não** fecha a porta para eles.
- **Por que aceita Eco:** vela comum apaga lá embaixo; **Eco queima** na lanterna dele. Ele precisa de luz para não
  morrer de medo. (Dá sentido ao preço em Eco.)
- **Jeito:** falador quando está nervoso, medroso assumido, humor seco ("Eu desenho. Você anda. É uma boa sociedade."),
  honesto nos negócios. Assobia uma melodia própria quando desenha.

### 3.2 Como aparece no jogo
- **1º encontro:** na banca do Mercado (S2). Entrega de graça o mapa do Santuário e o das Ruínas e ensina a tela de mapa.
- **Nas áreas (dev, 22/12):** quando o jogador entra numa área nova, ele deixa a banca (fica um bilhete) e vai para um
  lugar **de dentro** da área, nunca a 1ª sala, perto de um lugar aonde ele não teve coragem de ir. **Folhas de papel no
  chão** levam até ele. Ali vende o mapa ~30% mais barato. Hoje: Vila = Capela (V3), ao pé da torre do sino, com folhas
  na V2 e na porta da V3; Cavernas = alto da Descida Fria (K8), com folhas na K4 e na K6.
- **Ele vai embora** quando o jogador descansa numa Âncora e (a) já comprou o mapa da área, ou (b) já avançou muito: chefe
  da área vencido, 4 salas da Vila ou 6 das Cavernas. Entrar em outra área também o tira da anterior. No lugar dele fica
  um **bilhete** ("Ler"); ele volta para a banca, conversa, e vende o mapa que ficou para trás (e a Promessa do Parry).
- **Área nova:** pôr uma linha em `CalamoRoute.AREAS`, o Cálamo com `area`, as folhas (`calamo_paper`), o bilhete
  `bilhete_<área>` e o `bilhete_banca_<área>`, e o mapa nas lojas.
- **Os mapas são inacabados de verdade:** onde ele teve medo, o desenho para e há uma **anotação na margem**
  ("aqui ouvi alguma coisa respirar. voltei."). Essas notas são **dicas de segredos** nos lugares onde ele não foi.
  ✅ **Feito (dev, 16/12):** 10 anotações nos mapas das Ruínas e do Santuário (textos em `scripts/systems/cartographer_maps.gd`):
  avisos (degraus podres, correntes, Guardião), a Lira, os colossos, Liriel e Elowen, a Fenda e o elevador.
- **Ele cria coragem:** em cada área seguinte ele está um pouco mais fundo ("fui um pouco mais longe dessa vez").

### 3.3 Profundidade: a história dele (✅ aprovada pelo dev, 16/12; missão que acompanha o backtracking)
- Ele não era o explorador da dupla: era quem desenhava. Quem ia na frente era a **irmã mais velha, Lira** (✅ dev, 16/12), que
  desceu rumo ao Abismo e não voltou. Ele vende mapas aos Vagantes esperando que alguém chegue aonde ele não chegou.
- Ela deixava uma **marca de trilha** riscada nas paredes. O jogador acha essas marcas em várias áreas, muitas em
  lugares que só se alcançam **voltando com habilidades novas**; cada marca achada aparece no mapa e abre uma conversa.
- A última marca leva ao que restou dela: ✅ **só a lanterna dela** (dev, 16/12). O que o
  jogador conta a ele decide o fim dele: ele **desce sozinho e termina o último mapa** (o do Núcleo), ou **desiste**
  e fica no Santuário, só vendendo.

### 3.4 Salas fora do mapa dele (✅ aprovado pelo dev, 16/12; falas também)
Ruínas: a arena do Guardião e a sala da visão (ele não passou do Guardião). Santuário: a Fenda Leste ("aqui ouvi alguma coisa respirar. voltei."). Lista em `scripts/systems/cartographer_maps.gd`.

### 3.5 Preços (ponto de partida)
150–300 Eco no Santuário, mais caro nas áreas mais fundas; ~30% mais barato quando comprado com ele dentro da área.
Hoje: Vila 120 na área / 170 no Santuário; Cavernas 150 / 215.

## 4. Tela (feita em 16/12: o rascunho)
- Select / Tab abre o inventário; o mapa é a **aba "Mapa"** (troca com F, ← / → ou LB / RB).
- Desenho: o terreno de verdade de cada sala visitada, 1 ponto por tile (parede na cor da área, vão escuro).
- A posição das salas no mundo é **montada sozinha pelas portas** (`tools/map/build_world_map.gd` → `data/world_map.tres`);
  o `mapa_mundo.json` continua sendo o planejamento das áreas futuras.
- Save: salas visitadas (`visited_rooms`). Depois: áreas compradas e marcos de destino.

## 5. Ordem de trabalho
1. ~~Posição das salas no mundo~~ ✅ (montada pelas portas).
2. ~~Rascunho automático + aba de mapa~~ ✅ (16/12).
3. Marco de destino da visão (sala 9).
4. Cartógrafo (aprovar a proposta da seção 3 → arte → diálogo e loja) e o mapa limpo comprado.
