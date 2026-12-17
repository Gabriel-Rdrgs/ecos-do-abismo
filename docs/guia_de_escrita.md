# Guia de escrita — Ecos do Abismo

Status: **rascunho para o dev aprovar (17/12)**. Vale para todo texto que o jogador lê dentro do jogo.
Depois de aprovado, os textos atuais são reescritos em lotes pequenos (seção 10), cada lote revisado pelo dev.

## 1. Para que serve

O jogo fala pouco e pede atenção. Quem lê com calma encontra mais do que a história de um mundo em ruínas:
encontra o subtexto (o coração do jogo, detalhado no roteiro do subtexto, etapa 4.1). Quem só quer jogar
precisa entender sem esforço **o que fazer**. Por isso há dois registros, e eles não se misturam:

| Registro | Onde | Como |
|---|---|---|
| **Poético** | falas de NPC, cutscenes, lore de itens e memórias, estelas, anotações do Cálamo, saudações | imagem, frase curta, lacuna |
| **Funcional** | descrição de efeito dos itens, dicas de tutorial, linhas de sistema (`> ...`), menus, preços, avisos de requisito | claro, direto, com números |

Um item tem os dois: a `description` é funcional, a `lore` é poética. Uma conversa pode terminar numa linha
de sistema (`> A Irmã Liriel ensina ritos...`): ela é funcional e fica clara.

## 2. As duas camadas

Todo texto poético deve funcionar de dois jeitos:

1. **A fábula:** lido ao pé da letra, fala do Abismo, de ecos, de colossos, de uma chama que queima memórias.
2. **O reconhecimento:** quem já carregou um vazio por dentro reconhece o que está ali, sem que ninguém diga o nome.

Se só a camada 2 aparece, o texto virou sermão. Se só a camada 1 aparece, tudo bem: nem toda linha precisa
carregar o subtexto. O subtexto é mais forte quando aparece pouco e no lugar certo.

O mundo já tem o eixo do tema:
- **Guardar tudo** — os Colossos quiseram lembrar por todos e foram esmagados pelo peso.
- **Apagar** — o Conclave e a Grande Chama Branca queimam os ecos "impuros"; esquecer é oferecido como cura.
- **Caminhar com o que ficou** — o Eco-Vagante, que reúne ecos e precisa de quem responda do outro lado.

Use esse eixo; não o explique.

## 3. Tom

- **Contido.** A dor não grita. O que pesa aparece num detalhe: uma vela acesa para alguém que não volta, um
  degrau contado a mais.
- **Frases curtas.** Uma ideia por frase. Ponto final é o padrão.
- **Uma imagem por frase.** Uma metáfora por vez, e concreta: "a névoa ficou", não "a melancolia me envolveu".
- **Lacunas deliberadas.** Diga dois terços. O jogador completa o resto. Nunca explique a metáfora na frase
  seguinte.
- **O concreto antes do abstrato.** Objetos, gestos, lugares e números ("Contei 212 degraus. Na volta, 211.")
  dizem mais do que palavras como "tristeza" ou "vazio".
- **Humor é permitido** (Cálamo, Elowen). Humor também esconde: um personagem que faz piada sobre o próprio
  medo é um retrato fiel. Só não use o humor para desmentir a dor.
- **Esperança sem milagre.** Quando um arco termina, termina em algo pequeno e real: alguém que espera, uma
  conversa, um próximo passo. Nunca em cura mágica.

### Medidas
| Texto | Tamanho |
|---|---|
| Fala de NPC (uma linha da caixa) | 1 ou 2 frases, até ~120 caracteres |
| Saudação (antes do menu) | 1 frase, até ~70 caracteres |
| Lore de item/memória | 1 ou 2 frases, até ~160 caracteres |
| Estela | 3 a 6 linhas curtas + assinatura |
| Legenda de cutscene | 1 frase por quadro (às vezes 2) |
| Anotação do Cálamo | 1 ou 2 linhas, letra de quem anota com pressa |

### Forma
- O jogador é **"você"**. Evite marcar o gênero do jogador ("ninguém", "quem", "alguém" no lugar de
  "sozinho"/"cansado" dirigidos a ele).
- Sem ponto de exclamação, a não ser num susto (o "Ah!" do Cálamo).
- Reticências raras: são para quem hesita (Cálamo), não para dar mistério.
- Dois-pontos para virar a frase: "O fogo lá embaixo não queima a carne: queima o que você foi."
- Sem rima e sem palavras arcaicas de fantasia ("vós", "outrora" só se for nome de época).
- Maiúscula nos nomes do mundo: Abismo, Âncora de Eco, Chama Branca, Conclave, Colosso, Eco-Vagante, Santuário.
  "eco" minúsculo quando é a coisa ("um eco caiu"); "Eco" maiúsculo quando é o recurso da HUD.

## 4. Vocabulário recorrente

Palavras que voltam, sempre com o mesmo peso. Use-as pelo sentido, não para enfeitar.

| Palavra | Na fábula | No que ressoa | Use assim |
|---|---|---|---|
| **eco** | o que sobra de uma vida; memória que ainda soa | o que a gente foi e ainda carrega | "Toda memória quer ser ouvida." Eco precisa de uma parede, de alguém do outro lado. |
| **névoa** | a névoa das Ruínas e da arena | o que embaça os dias sem avisar quando entrou | "Não sei quando a névoa entrou. Só sei que ela ficou." Névoa não tem culpado. |
| **abismo** | o lugar onde os ecos caem | o vazio de dentro; o que não se atravessa calado | Quase nunca dito por inteiro. "Há abismos que não se atravessam em silêncio." |
| **peso** | o fardo dos Colossos, o âmbar, as correntes | o que não foi dito; o cansaço de seguir | Peso se divide. Ninguém carrega tudo. "O que não é dito vira peso." |
| **silêncio** | as salas vazias, o que as estelas calam | guardar tudo; o isolamento | Silêncio não é paz. É o que precisa ser quebrado. |
| **água parada** | poças, cisternas, o reflexo no chão | o tempo que não anda; o reflexo distorcido | "A água parada devolve o rosto. Nunca o mesmo." |
| **luz** | Âncoras, velas, a Chama Branca, a lanterna da Lira | a ajuda; o primeiro passo | Duas luzes: a que **acompanha** (vela, lanterna, Âncora) e a que **apaga** (a Chama Branca, que queima o que foi). "Pedir ajuda é a primeira luz." |

Palavras de apoio: **cinza** (o que restou), **âmbar** (o que foi guardado e pode curar), **raiz** (o passado
que sustenta), **chão** (o que cede quando o peso cresce), **margem** (onde se escreve o que não coube),
**resposta / voz** (o outro lado do eco), **lanterna** (quem ficou), **degrau** (o passo pequeno).

## 5. Vozes

O Eco-Vagante **não fala**. Os outros falam com ele, e ele ouve. É isso que o jogador faz também.

- **Narrador (cutscenes):** antigo, calmo, quase litúrgico. Frases que caem como sentença. Nada de adjetivo
  sobrando. Ex.: "Desde então, nada morre por inteiro."
- **Estelas:** vozes anônimas de outras épocas, talhadas às pressas ou com cuidado. Cada uma tem quem escreveu
  (assinatura) e o que não conseguiu dizer.
- **Irmã Liriel:** mansa, acolhedora, de quem cuida. Oferece fechar feridas e **não precisar lembrar**. É doce, e
  é aí que mora o perigo: a fala dela deve soar boa à primeira leitura. (É a leitura
  das falas atuais dela, "Aqui ninguém vai te pedir que lembre"; o papel dela no tema se confirma no roteiro do
  subtexto, 4.1.)
- **Sábia Elowen:** seca, curiosa, irônica. Fala de livros, páginas e marcas. Pergunta mais do que responde.
- **Cálamo:** nervoso, gentil, piada sobre o próprio medo. Hesita (reticências). Desenha "a primeira metade"
  dos mapas. Carrega a irmã, Lira, em cada margem.
- **Personagens novos** (etapa 4): cada um com uma faceta diferente e uma marca de fala própria (um gesto, uma
  palavra que repete, um jeito de mudar de assunto). Nunca duas vozes iguais para o mesmo sentimento.

## 6. Texto funcional

Claro primeiro, bonito se der.
- **Descrição de item** (✅ dev, 17/12: **só funcional**; a imagem fica toda na `lore`, sem repetir):
  `Tipo. Efeito com números. Condição.` Ex.: "Consumível. Arremessa uma agulha reta e
  rápida: 18 de dano físico. Não gasta mana."
- **Dica de tutorial:** verbo + condição, a tecla vem do `ActionPrompt` (nunca a letra escrita à mão). Ex.:
  "Aparar: no instante do golpe".
- **Linha de sistema** (`> ...` nos diálogos): diz o que aconteceu e onde ver. Ex.: "> Você recebeu o Mapa do
  Santuário. Veja no inventário, aba Mapa."
- **Avisos e menus:** sem metáfora. "Precisa de FÉ 12."
- Onde ir e o que ativar **sempre** é compreensível, mesmo que dito por um NPC: a imagem pode vir junto, a
  informação não pode faltar. ("Onde a linha para, foi onde eu voltei" diz, de fato, onde o mapa acaba.)

## 7. O que evitar

**Proibido (diretrizes do dev, obrigatórias):**
- As palavras **"depressão"** e qualquer termo clínico dentro do jogo: diagnóstico, transtorno, ansiedade,
  terapia, remédio, crise, surto, sintoma, paciente, tratamento, suicídio, automutilação.
- Morte, sumiço ou desaparecimento como **solução, alívio, descanso ou paz**. Nenhuma fala trata ir embora como
  o fim do peso. (A morte do jogo, a mecânica de renascer, é só mecânica: não vira metáfora de alívio.)
- Métodos, descrições de autolesão ou de suicídio, mesmo velados.
- **Glamourizar o vazio**: tornar o sofrimento belo, nobre ou desejável.
- **Cura mágica**: um item, um rito ou uma frase que "resolve tudo".

**Evitar (estilo):**
- Explicar a metáfora ("a névoa, que é a tristeza, ...").
- Sermão e moral da história ("você deveria pedir ajuda"). A ajuda aparece em gestos; o único texto direto é a
  mensagem final fora da ficção (etapa 5).
- Clichê de fantasia: "trevas eternas", "bravo herói", "o mal ancestral desperta".
- Adjetivos em fila ("a escuridão fria, densa e eterna"). Um basta, nenhum muitas vezes basta.
- Gerúndio em cascata e frases longas com várias vírgulas.
- Ponto de exclamação, rima, palavras em inglês.
- Repetir a mesma imagem em textos vizinhos (duas falas seguidas com "névoa" se anulam).

## 8. Exemplos

**Guardar vs. falar**
- "Estou bem. Só cansado. Faz tempo que estou só cansado."
- "Ninguém perguntou. Também não deixei."

**Altos e baixos** (cada personagem com a sua forma)
- "Tem dias em que me sinto invencível. Em outros, o vazio toma o lugar de tudo."
- "Ontem subi a Torre sem parar. Hoje o primeiro degrau é a Torre inteira."

**Névoa / reflexo**
- "Não sei quando a névoa entrou. Só sei que ela ficou."
- "A água parada devolve o rosto. Nunca o mesmo."

**Companhia**
- "Você não precisa me explicar o abismo. Eu só fico aqui."
- "Não sei o caminho. Mas sei esperar na escada."

**Antes → depois** (só demonstração; a reescrita de verdade vem nos lotes)

| Antes | Depois | Por quê |
|---|---|---|
| "Toda memória quer ser ouvida. Lançada com força, até a menor delas fere." (Dardo de Eco) | "Toda memória quer ser ouvida. Atirada, até a menor fere." | mesma ideia, menos palavras |
| "Quando o peso ficar grande demais, volte. A Chama Branca ainda aquece, mesmo fraca." (Liriel) | "Quando o peso dobrar seus ombros, volte. A Chama ainda aquece. Pouco, mas aquece." | imagem concreta; a hesitação diz que ela também está cansada |
| "O terrível Abismo, cheio de trevas eternas, ameaça destruir tudo!" (exemplo do que não fazer) | "O Abismo não ameaça. Espera." | sem clichê, sem exclamação, lacuna |

**Já está no tom** (modelos a seguir):
- Estela da Borda: "O fogo lá embaixo não queima a carne: / queima o que você foi."
- Dash: "Dizem que o Colosso Veloz não corria: ele esquecia a distância."
- Cálamo: "Contei 212 degraus. Na volta, 211."

## 9. Checklist antes de entregar um texto

1. É poético ou funcional? Se funcional, dá para entender o que fazer sem pensar?
2. Cabe nas medidas da seção 3?
3. Tem uma imagem por frase, concreta?
4. Explica a própria metáfora? Corte a explicação.
5. Passa na seção 7 (proibidos)? Leia de novo pensando em alguém num dia ruim.
6. A voz é a do personagem (seção 5)?
7. Se fecha um arco: termina em vínculo, ajuda ou um próximo passo?

## 10. Lotes de reescrita (depois da aprovação)

Um lote por vez, mostrado ao dev em tabela "antes → depois" antes do commit:

| Lote | Textos | Onde ficam |
|---|---|---|
| 3.2 | itens e consumíveis (só a `lore`; `description` só se não estiver clara) | `data/items/`, `data/consumables/` |
| 3.3 | memórias (magias e relíquias) | `data/memories/` |
| 3.4 | falas de NPC e saudações | `data/dialog/` |
| 3.5 | estelas e anotações do Cálamo | `data/lore/`, `scripts/systems/cartographer_maps.gd` |
| 3.6 | cutscenes (intro e visão) | `data/cutscenes/` |

Antes do lote 3.2 vem o **roteiro do subtexto** (etapa 4.1, na ordem aprovada): ele decide o papel de cada
personagem no tema, e os lotes seguem o roteiro.
