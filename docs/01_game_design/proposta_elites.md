# Elites por área: proposta (22/12)

> **Estado: aprovadas pelo dev em 22/12**, com arte e sons próprios. **A Última Vigília está no jogo (22/12)** e o **Golem Espelhado também (23/12), com arte e sons próprios**. Nomes e números são ponto de partida.
> Base: `diretrizes_hollow_knight.md` 1.9 (uma elite por área, guardando um prêmio), 4.3 (dano) e 11.2 (checklist).

## 1. O que é uma elite aqui
Um inimigo único, fora do caminho obrigatório, que **junta duas lições da área** numa luta só. Não é um inimigo comum
com mais vida: tem pelo menos um golpe que só ele tem.

| | Comum | **Elite** | Chefe |
|---|---|---|---|
| Vida (F2) | 130–320 | **450–600** | 850–1800 |
| Golpes para matar o jogador (F2) | 6 | **5** (92 de dano) | 5 |
| Volta ao descansar | sim | **não: vencida uma vez, não volta** | não |
| Sala trancada, barra grande, música própria | não | **não: dá para fugir** | sim |
| Prêmio | Eco | **uma Memória, ou o caminho até ela** | habilidade, arma, chave |

- Fica à vista antes da luta: o jogador escolhe a hora.
- Conta uma história curta pelo lugar e pela pose, e ganha página própria nos Vestígios.
- O Santuário não tem elite (área sem perigos).

## 2. Vila Cerrada: a Última Vigília
**Quem é:** o último Vagante da guarda da ponte. Os outros foram embora ou viraram cinza. Tem a espada dos Partidos numa
mão e a lanterna dos Lanterneiros na outra, e está de costas, olhando a ponte quebrada.

**Onde:** V5 (Ponte Partida), no último trecho antes da quebra (col. 24–63, 40 tiles planos). Entra **no lugar do 2º
Lanterneiro** (col. 27). Ficou na col. 34, para ser visto antes da luta. Antes, esse fim de caminho tem só a estela e o Veio de Âmbar.

**O que ensina:** o golpe segurado e o fogo ao mesmo tempo, os dois que a Vila mostrou separados.

| Golpe | Aviso | Resposta | Dano |
|---|---|---|---|
| **Corte segurado** | espada erguida, treme por 0,4–1,2 s (teal) | parry no tempo certo | 92 |
| **Lanterna no chão** | ergue a lanterna, 0,7 s (laranja) | dash para o outro lado dela: o fogo corre 6 tiles à frente e dura 3 s | 74 |
| **Lâmina acesa** (abaixo de 50% de vida) | passa a espada na lanterna, 1 s parada: a melhor hora de bater | depois disso cada corte deixa 2 tiles de fogo; pogo por cima ou esquiva | 92 |

Vida 450, postura 70, Eco 180. Ao morrer, a lanterna apaga por último.

**Prêmio:** a Memória **Olhar Faminto** (1 espaço, inimigos deixam 25% mais Eco). Já está pronta e hoje só existe na
sala de teste; em 15/12 ficou decidido que iria para uma área depois das Ruínas.

**Volta depois de morrer:** da Âncora escondida da Capela, uns 40–50 s de ponte, por estimativa. A meta é 20–40 s. Medir ao
implementar; se passar, a guarita ganha um atalho.
**Medido (23/12):** ~69 s; o alçapão da ronda, aberto por dentro perto dela, baixou para ~26 s.

## 3. Cavernas de Cristal: o Golem Espelhado
**Quem é:** um Golem que os Lapidários cobriram com placas do teto do Salão dos Espelhos. Reflete quem olha para ele.

**Onde:** K6 (Salão dos Espelhos), no beco da esquerda. Entra **no lugar do Golem comum** (col. 10), na frente da parede
rachada que esconde o **Coração de Âmbar** (era a Sede da Lâmina; o dev a levou para depois em 23/12: Vale dos Colossos).

**O que ensina:** magia pela frente volta (como no Prisma, na mesma sala). Só a lâmina, ou a magia pelas costas, resolve.

| Golpe | Aviso | Resposta | Dano |
|---|---|---|---|
| **Maça** | o do Golem, com aviso maior: 0,35 s (teal) | distância; a maça fica presa 1,2 s | 92 |
| **Fileira de cristais** | bate a maça e o chão brilha em 3 pontos, um depois do outro (laranja) | pular ou dash no ritmo; cada um sobe 0,4 s depois do brilho | 74 |
| **Placas quebradas** (abaixo de 50% de vida) | as placas caem | não reflete mais, mas vira o corpo em 0,45 s (era 0,8 s) | — |

Vida 600, postura 110, Eco 250. Sacode os cristais contra o pogo, como o Golem comum (55).

**Prêmio:** o caminho até o **Coração de Âmbar** (cada Lasca de Âmbar cura 40% mais; 2 espaços). Se a maça dele acertar a parede rachada, **ela
quebra**: quem não tinha percebido o segredo o descobre lutando. Quem preferir pode abri-la com a própria arma.

## 4. Ruínas Cinzentas: depois
A elite das Ruínas (F1) fica para uma terceira etapa, com o que aprendermos nestas duas.

## 5. Ordem de trabalho
1. **Última Vigília** com a arte do Partido provisória (maior e com outra cor), para testar a luta antes de gerar imagem.
2. O dev joga e ajusta; só então os prompts de arte e som.
3. **Golem Espelhado**, do mesmo jeito.

Cada uma entra com teste próprio, `difficulty_check.gd`, a página dos Vestígios e sons com o prefixo dela.

## 6. O que o dev decide
1. As duas elites e os nomes.
2. Se elas **não voltam** depois de vencidas (proposto) ou voltam ao descansar.
3. O Olhar Faminto como prêmio da Vila.
