# As Releituras da Elowen: enfrentar os chefes de novo (23/12)

> **Estado: guardada para o fim do jogo (dev, 23/12).** Vale a regra 1.26: só entra com o jogo principal completo, sem a
> exceção do Guardião (seção 7). Nada disto está no jogo; golpes, números e falas ainda precisam da aprovação do dev.
> Base: `diretrizes_hollow_knight.md` 1.8 e 1.26 ("Ecos dos Chefes", ideia já aprovada), 4.3 (dano de conteúdo opcional).

## 1. A ideia
A Elowen lê ecos. Quando você já ouviu tudo o que um chefe tinha a dizer, a página dele nos Vestígios fica completa, e ela
pode **ler em voz alta**. Você entra na leitura e o enfrenta como ele se lembra de si: inteiro, antes do Abismo.

- **O que o Hollow Knight faz:** estátuas numa arena dos deuses, e sonhos abertos onde o chefe caiu. Não usamos nenhum dos dois.
- **O que é nosso:** a porta é uma **página que você completou escutando**. Já temos a leitora, o livro e as lembranças.
- O chefe não volta à vida. A estátua do Guardião e os restos do Carrasco continuam onde estão.
- O Santuário continua sem perigos: a luta acontece dentro da leitura, numa cópia da arena.

## 2. Como funciona
1. O chefe foi vencido e a **segunda lembrança** dele foi aberta (o objetivo que já existe nos Vestígios).
2. Na conversa com a Elowen aparece **"Ouvir uma página"**, com a lista das páginas completas.
3. A tela escurece, ela lê a segunda lembrança, e você já está diante dele. Sem corredor nem porta.
4. **Perdeu:** volta para a Elowen, com a opção de tentar de novo na hora. Não perde Eco e não deixa Sombra.
5. **Venceu:** ele diz a **terceira lembrança**, que fica nos Vestígios.
6. Dá para sair pelo menu de pausa. Vida, mana, âmbar e consumíveis voltam ao que eram antes da leitura.

## 3. A dificuldade
| | Luta normal | Releitura |
|---|---|---|
| Golpes para morrer | 5 a 6 | **3,5** |
| Dano de referência | 57–68 (Ruínas), 92 (Vila e Cavernas) | **131** (460 de vida ÷ 3,5) |
| Vida do chefe | 100% | **igual, corrigida só pela arma que você já tem** (medir na hora) |
| Fase 2 | na metade | **desde o começo** |
| Golpe novo | — | **um por chefe**, com aviso próprio |

As diretrizes pedem 211–247 nas revanches, mas isso é para o jogador do fim do jogo (740 de vida). Hoje seriam 2 golpes. Por
isso o dano fica preso à meta de **3,5 golpes** e sobe quando as áreas novas entrarem.

## 4. Os quatro
O golpe novo conta quem ele era. Todos usam peças que o jogo já tem.

| Chefe | O que muda | Resposta | Peça que já existe |
|---|---|---|---|
| **Guardião** | *A porta nas costas:* há uma porta atrás dele. A onda do golpe carregado bate na parede e **volta** | pular duas vezes, no ritmo | `GuardiaoWave` |
| **Carrasco** | *A ronda:* com o machado preso no chão, ele pode **puxá-lo pela corrente** rente ao chão. A corrente estica 0,5 s antes (laranja) | bater e sair; pular a volta | machado e corrente da fase 2 |
| **Lapidário** | *A aprendiz:* um eco dela **repete o último corte dele** no mesmo lugar, 0,6 s depois | aparar e sair do lugar | corte repetido do Eco Retido |
| **Cristal Vivo** | *O coro:* a sala fica escura e só o núcleo ilumina. **Três reflexos** atacam um de cada vez, na mesma cadência | aparar o último de cada um | reflexos e a escuridão da despedida |

## 5. As terceiras lembranças (rascunho)
| Chefe | Já no jogo (2ª) | Terceira |
|---|---|---|
| Guardião | "Do outro lado pediram para abrir. Eu tinha prometido que não abriria." | "Desta vez encostei a mão na porta. Nunca esteve trancada por fora." |
| Carrasco | "Disseram que era só por uma noite. Nunca me pediram as chaves de volta." | "Deixei as chaves na mesa da praça. Cada casa sabe qual é a sua." |
| Lapidário | "Deixei as lâminas com ela. Às vezes ainda estendo a mão para corrigir o corte." | "Vi o corte dela até o fim. Não corrigi." |
| Cristal Vivo | "Falta uma voz no coro. Deixamos o lugar dela vazio." | "Alguém cantou do lado de fora. Baixamos a voz para escutar." |

Elowen, na primeira vez: "Esta página está inteira. Posso ler em voz alta. Ele vai ouvir também."
Elowen, depois das quatro: "Quatro páginas, e nenhuma termina onde eu achava. Vou precisar de um livro maior."

## 6. O prêmio
A terceira lembrança e um **selo dourado** na página do chefe; o selo ganha um segundo traço se você vencer sem levar dano.
Sem Eco e sem atributo: a luta pode ser repetida, e Eco viraria farm.

A **Sede Voraz** está pronta e sem lugar, e poderia ser o prêmio das quatro. Não recomendo agora: ela foi pensada para as áreas
seguintes (faixa F3) e é forte demais para o que existe hoje.

## 7. Quando fazer
A regra 1.26 diz que nada disso entra **antes de o jogo principal estar completo**. Fazer agora é abrir uma exceção.

**Recomendo abrir só para o Guardião.** Ele testa a ideia inteira (a Elowen, a entrada, a derrota sem perda, o selo) e dá à demo
um desafio para quem terminou. Os outros três esperam o dev jogar essa.

1. **Guardião:** a estrutura da leitura, a onda que volta, o selo e a 3ª lembrança.
2. O dev joga e ajusta.
3. Carrasco, Lapidário e Cristal Vivo, um por sessão, agora ou depois das áreas novas.

**Arte e som:** nada é obrigatório para o Guardião. Se o dev quiser, depois: o selo e uma gravação da Elowen lendo.

**Cuidado técnico:** a luta não pode tocar no save. Nada de marca de "vencido", porta aberta, Sombra, contador de mortes ou item
gasto. Isso ganha teste próprio (`releitura_check`), além do teste do chefe e do `difficulty_check`.

## 8. O que o dev decide
1. A ideia e o nome **Releituras**.
2. Abrir a exceção para o Guardião agora, ou guardar tudo para o fim do jogo.
3. Os quatro golpes novos.
4. As quatro lembranças e as duas falas da Elowen.
5. O prêmio: só lembrança e selo (proposto), ou também a Sede Voraz.
