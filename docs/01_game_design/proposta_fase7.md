# Fase 7 — propostas para o dev decidir (22/12/2026)

Status: **esperando aprovação. Nada daqui está no jogo.** Vem das ideias da seção 1.14 das diretrizes.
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

## B. As Velas da Liriel
**O problema da ideia original:** almas presas para soltar, com prêmio de um NPC, são as larvas do HK. E agora repetem os
**Últimos Ecos**. Duas coleções de almas confundem. **Recomendação: não fazer Ecos Presos.**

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

## Ordem sugerida
1. **B**, que é pequena e fecha os Últimos Ecos.
2. **A**, com as 12 frases aprovadas antes.
3. **C** espera o Pântano e a arte da Ilma.
