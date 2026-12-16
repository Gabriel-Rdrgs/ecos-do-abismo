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
| **Mapa do Cartógrafo** | grátis no 1º encontro (Santuário + Ruínas); comprado com Eco (cada área nova) | a área inteira, limpa: salas não visitadas também (mais apagadas), portas, travas (bolinha da cor da habilidade), Âncoras, lápides |
| **Visão do fim de área** | ao ver a visão (ex.: sala 9 das Ruínas) | um **marco de destino** na sala onde a história continua (a visão das Ruínas marca a Praça do Santuário). Não revela salas |

Regras:
- O que já foi visitado **nunca some** do mapa.
- Segredos (paredes falsas, nichos) só aparecem depois de achados, mesmo com o mapa comprado.
- O jogador aparece no mapa (marca teal); as Âncoras acesas também.
- ❓ **Opcional, decidir ao jogar:** o rascunho só registra as salas novas quando o jogador **descansa numa Âncora**
  (como no Hollow Knight). Liga/desliga por uma opção no código, para testar das duas formas.

## 3. O Cartógrafo
- Mora na **banca do Mercado** da Praça (S2), o lugar `LugarCartografo` que já existe. É o **único NPC presente desde
  a chegada** ao Santuário (muda a regra antiga "Santuário sem NPCs no começo": os outros continuam chegando depois).
- 1º encontro: conversa curta, entrega de graça o mapa do **Santuário** e o das **Ruínas passado a limpo**, e ensina a
  tela de mapa (Select). É o momento calmo certo para o tutorial.
- Depois: **vende o mapa de cada área** por Eco. Preço sugerido: **150–300 Eco** (um Oco dá 40), mais caro nas áreas
  mais fundas. Dá ao Eco um uso além de subir de nível, e perder Eco na morte passa a pesar mais.
- ❓ Nome, facção e aparência. ❓ Ele também aparece dentro das áreas (vendendo o mapa no caminho, como o Cornifer do
  Hollow Knight) ou só no Santuário?

## 4. Tela
- Select abre o inventário; o mapa entra como **aba** dessa tela (decisão de controles de 16/12).
- Desenho das salas: o mesmo estilo da página `mapa_mundo.html` (contorno irregular na cor da área, corredores nas portas).
- Os dados saem de `tools/map/mapa_mundo.json`, que precisa ser **acertado com as salas reais** (Ruínas 0–9 e
  Santuário S1–S5) antes de virar fonte do jogo.
- Save: lista de salas visitadas, áreas compradas e marcos de destino (pelo `GameManager`, como as Âncoras).

## 5. Ordem de trabalho sugerida
1. Acertar o `mapa_mundo.json` com as salas reais.
2. Rascunho automático + aba de mapa (sem Cartógrafo): já dá para jogar e testar.
3. Marco de destino da visão (sala 9).
4. Cartógrafo (precisa de arte do NPC e do diálogo) e a compra por Eco.
