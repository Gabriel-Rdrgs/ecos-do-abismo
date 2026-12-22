# Lojas do Santuário — aprovado pelo dev em 17/12 (ver seções 9 e 10; as anteriores são o histórico)

> 17/12/2026. Base: GDD 2.3 (Liriel vende ritos; Elowen vende arcana e recebe pergaminhos), GDD 6 (escolas e
> números das magias), `mapa_no_jogo.md` 3.5 (preços dos mapas). Nada aqui está implementado.

## 1. Economia de hoje (para os preços fazerem sentido)
- Inimigos: Oco 40 Eco, Mariposa 30, Guardião 400. Limpar as Ruínas inteiras rende uns **900–1.100 Eco**.
- Subir de nível custa 80 (nível 2) → 106 (nível 5) → 171 (nível 10).
- Então uma magia de **350–600 Eco** = 3 a 5 níveis: uma escolha de verdade ("fico mais forte ou compro a magia?").

## 2. A tela de loja (igual para todos)
- Abre com **E / Y** ao falar com o NPC: primeiro a fala curta, depois as opções **Conversar / Comprar / Sair**.
- Esquerda: a lista (ícone, nome, preço em Eco). Direita: descrição, lore, requisito (ex.: "FÉ 12") e espaços de
  Memória. Em cima: o seu Eco.
- Sem Eco suficiente: o preço fica vermelho e "Comprar" não responde. Comprar pede confirmação.
- O que você compra vira uma **Memória** (como as que você acha no mapa): equipa na Âncora. Comprado = sai da lista.
- Teclas na tela pelo `ActionPrompt`, como o resto.

## 3. Irmã Liriel — Ritos (Fé)
| Memória | Preço | Efeito | Mana | Req. | Espaços |
|---|---|---|---|---|---|
| **Luz Reconfortante** | 350 | Cura 60 de vida em 6 s (a cura lenta; o Âmbar é a cura na hora). | 20 | FÉ 12 | 1 |
| **Lâmina Sagrada** | 500 | A espada brilha em branco-dourado: +20% de dano por 20 s. | 25 | FÉ 12 | 1 |

Fala dela ao vender: "A Chama não se vende. Mas o óleo que a mantém acesa, sim."

## 4. Sábia Elowen — Arcana (Inteligência) e pergaminhos
| Memória | Preço | Efeito | Mana | Req. | Espaços |
|---|---|---|---|---|---|
| **Leque de Eco** | 450 | Três dardos menores em leque (curto alcance, bom contra grupos e mariposas). | 30 | INT 12 | 1 |
| **Dardo Errante** *(só com o pergaminho)* | 600 | Um dardo lento que persegue o inimigo mais próximo. | 32 | INT 16 | 2 |

- **Pergaminhos**: itens raros escondidos no mundo. Entregar um à Elowen põe uma magia nova na loja dela.
- **O primeiro pergaminho fica na Torre do Sino**, no lance D, logo depois do vão do Dash (dev, 17/12; antes ficava no fundo da Fenda Leste): um escriba do Conclave que subia para a Fortaleza o largou com pressa.
  Ele libera o Dardo Errante.

## 5. Cálamo — mapas
- **Mapa da Vila** 170 (120 com ele na Vila), **Mapa das Cavernas** 215 (150 nas Cavernas) e **Promessa do Parry** 400:
  só aparecem no Santuário depois que ele volta da área (dev, 22/12; `mapa_no_jogo.md`, 3.2).
- Até lá, se você pedir para comprar: "Ainda não comecei nenhum outro. Volte quando eu tiver criado coragem." *(feito em 17/12: menu Conversar / Comprar / Sair)*

## 6. O que vai precisar de arte (prompts em inglês depois da aprovação)
- 4 ícones de Memória (64 × 64): Luz Reconfortante, Lâmina Sagrada, Leque de Eco, Dardo Errante.
  (Se a proposta 2 passar: 3 Memórias + 4 ícones de consumível; ver seção 8.)
- 1 pergaminho (item no chão + ícone).
- Brilho da cura e da espada abençoada: começo desenhando em código; arte depois, se precisar.

## 7. Ordem de trabalho
1. Tela de loja + compra de Memória (com a Liriel e as duas magias dela).
2. Elowen: Leque de Eco; o pergaminho na Fenda; Dardo Errante.
3. Cálamo: a fala de "nada à venda" (a loja de verdade entra com a Vila).

## Perguntas para o dev
1. Os itens e os preços estão bons?
2. O primeiro pergaminho na Fenda Leste está bom?
3. Comprar abre por um menu (Conversar / Comprar / Sair) ou prefere outra forma?

---

## 8. Consumíveis — proposta 2 (o dev pediu em 17/12; aguardando aprovação)
O dev aprovou a ideia geral da loja e pediu consumíveis (adagas, fôlego de stamina...). Ficou a dúvida da
**Lâmina Sagrada**: na proposta 1 ela é uma *magia* (Memória): comprada uma vez, é sua para sempre, gasta mana e
ocupa espaço. Não é consumível. Proposta: ela **vira consumível** (Cera Consagrada) e a Liriel fica com um só rito.

### Como os consumíveis funcionam
- Ficam no **cinto** (até 4 tipos). **F** (controle: ←/→) troca o item do cinto; **Q** (controle: X) usa.
  A **Lasca de Âmbar** passa a ser o primeiro item do cinto (como o Estus): a tecla continua a mesma.
- Gastou, acabou: só a Lasca de Âmbar volta ao descansar. Os comprados se repõem comprando de novo.
- Limite por tipo (para não comprar 99 e passar o boss na força): o número na tabela.
- Não ocupam espaço de Memória. Usar trava o jogador por um instante (como a Lasca), para ter risco.

| Vendedor | Consumível | Preço | Efeito | Limite |
|---|---|---|---|---|
| Liriel | **Cera Consagrada** (era a Lâmina Sagrada) | 120 | Passa na espada: +20% de dano por 30 s, brilho branco-dourado. | 3 |
| Liriel | **Incenso de Vigília** | 90 | Por 20 s a stamina volta 50% mais rápido. | 3 |
| Elowen | **Agulhas de Cristal** (arremessáveis) | 15 cada | Arremessa reto, 18 de dano, sem mana. Atravessa nada. | 10 |
| Elowen | **Brasa de Vela** (arremessável) | 80 | Arco curto; explode em fogo: 40 de dano em área. | 3 |

- A Liriel fica com **Luz Reconfortante** (350) como rito, e as duas primeiras linhas acima.
- Mais tarde (Vila): um mercador de sucata pode vender adagas de ferro, óleo e outros; os preços desta tabela servem
  de régua.

### Perguntas (proposta 2)
1. Lâmina Sagrada vira consumível (Cera Consagrada)? Ou volta a ser magia e a Cera é um item à parte?
2. Cinto com **Q usando o item escolhido** (Âmbar dentro do cinto) ou uma tecla nova só para consumíveis?
3. Itens, preços e limites estão bons?

---

## 9. Decisões do dev (17/12) e proposta 3 — tipos de dano
**Decidido:**
- **Lâmina Sagrada continua rito da Liriel** (magia, 500 Eco, ocupa espaço). Item banalizaria.
- **Elowen vende os consumíveis:** Agulhas de Cristal (18 de dano) e um **sebo** que encanta a lâmina com dano mágico.
- Incenso de Vigília e Brasa de Vela saem do Santuário (ficam guardados para o mercador da Vila, se fizer sentido).
- Inimigos novos nascem com **fraqueza / resistência / imunidade** por tipo de dano. Os atuais ficam neutros
  (com o campo preenchido em "normal", como boa prática).

**Proposta 3 (aguardando aprovação):**

### Três tipos de dano
| Tipo | De onde vem | Cor do acerto |
|---|---|---|
| **Físico** | espada, golpe forte, pogo, Agulhas de Cristal | branco (o de hoje) |
| **Mágico** | magias de INT (Dardo de Eco, Lança Cristalina, Leque, Dardo Errante) e o Sebo | teal |
| **Sagrado** | ritos de FÉ (Lâmina Sagrada; futuros ritos de ataque) | branco-dourado |

### Afinidade de cada inimigo (um multiplicador por tipo)
| Afinidade | Multiplicador | O que o jogador vê/ouve |
|---|---|---|
| Fraco | × 1,5 | faísca maior, som mais forte |
| Normal | × 1,0 | igual hoje |
| Resistente | × 0,5 | faísca menor, som abafado |
| Imune | × 0 | "tinido" seco, faísca cinza, sem número/sem recuo |

- Mora no inimigo (um campo exportado por tipo) e a conta passa pelo `CombatCalculator`.
- Exemplos para os novos: espectro do Conclave imune a físico e fraco a sagrado; constructo de cristal resistente
  a mágico; criatura do Abismo fraca a mágico e resistente a sagrado.
- Golpe com dois tipos (espada com Sebo ou Lâmina Sagrada): cada parte usa a sua afinidade e soma.
  Assim a espada encantada ainda acerta um inimigo imune a físico, só que mais fraca.

### Rito e Sebo ajustados aos tipos
| Vendedor | Item | Tipo | Preço | Efeito |
|---|---|---|---|---|
| Liriel | **Lâmina Sagrada** (rito) | Memória, 1 espaço, mana 25, FÉ 12 | 500 | 20 s: cada golpe de espada ganha **+20% como dano sagrado** |
| Elowen | **Agulhas de Cristal** | consumível, até 10 | 15 cada | arremesso reto, 18 de dano **físico**, sem mana |
| Elowen | **Sebo de Lampadário** | consumível, até 3 | 150 | 30 s: cada golpe de espada ganha **+10 + INT × 0,5 de dano mágico** |

- Sebo e Lâmina não se somam: usar um tira o outro (para não virar "buff empilhado").

### Ordem de trabalho (nova)
1. Tipos de dano + afinidade nos inimigos (atuais neutros) + feedback de fraco/resistente/imune.
2. Tela de loja + Liriel (Luz Reconfortante, Lâmina Sagrada).
3. Cinto de consumíveis + Elowen (Agulhas, Sebo); depois Leque, pergaminho e Dardo Errante.
4. Cálamo: fala de "nada à venda".

---

## 10. Aprovado pelo dev (17/12): proposta 3 + quatro encantamentos + regras contra "encurralar"
- Proposta 3 aprovada: três tipos de dano, afinidades, **Q usa o item do cinto** (Âmbar é o primeiro, F troca).
- O dev quer **quatro jeitos de encantar a lâmina**: um sebo sagrado, um sebo mágico, um rito e uma magia.

### Os quatro encantamentos (só um ativo por vez: usar outro troca)
| Vendedor | Nome | Tipo | Preço | Requisito / custo | Efeito |
|---|---|---|---|---|---|
| Liriel | **Lâmina Sagrada** (rito) | Memória, 1 espaço | 500 | FÉ 12, mana 25 | 20 s: cada golpe ganha 20% do dano da espada + FÉ × 0,5 como **sagrado** |
| Elowen | **Gume de Eco** (magia) | Memória, 1 espaço | 500 | INT 12, mana 25 | 20 s: cada golpe ganha 20% do dano da espada + INT × 0,5 como **mágico** |
| Liriel | **Sebo Consagrado** | consumível, até 3 | 150 | nenhum | 30 s: cada golpe ganha **+12 sagrado** |
| Elowen | **Sebo de Lampadário** | consumível, até 3 | 150 | nenhum | 30 s: cada golpe ganha **+12 mágico** |

- Rito e magia crescem com FÉ/INT (premiam a build); os sebos são fixos e servem para qualquer build (a "saída"
  de quem só tem força).
- Agulhas de Cristal (Elowen, 15 cada, até 10, 18 de dano físico) continuam.

### Regras de afinidade (para não encurralar o player)
A preocupação do dev: um inimigo que a espada não fere pode travar quem só subiu Força/Destreza. Regras:
1. **Nada imune a físico no caminho obrigatório** (rota principal e chefes). Imunidade a físico só em inimigo
   opcional ou que dá para evitar.
2. **Chefe: no máximo resistente** a um tipo (× 0,5), nunca imune a nada.
3. **A saída vem antes do problema:** o primeiro inimigo resistente a físico só aparece depois que os Sebos já
   estão à venda no Santuário (sem requisito de atributo).
4. **O parry sempre resolve:** o golpe de misericórdia ignora afinidade; o pogo quica até em imune.
5. **Avisar antes:** o acerto já mostra a afinidade (tinido, faísca); um inimigo especial ganha uma dica antes
   (fala de NPC, anotação do Cálamo, lore).
6. **Fraqueza a físico** é bem-vinda (prêmio para quem bate de perto), mas sem deixar o inimigo trivial: quem é
   fraco a físico costuma ser resistente a outra coisa.
7. Todo inimigo novo decide os três campos no Inspector (grupo **Afinidade** do `EnemyBase`). Os atuais
   (Oco, Mariposa, Guardião) ficam neutros.

### Ordem de trabalho (atual)
1. ✅ Tipos de dano + afinidade + feedback (`tests/damage_types_check.gd`).
2. ✅ Tela de loja + Liriel (Luz Reconfortante, Lâmina Sagrada). O Sebo Consagrado entra com o cinto (passo 3).
3. ✅ Cinto de consumíveis + Elowen (Agulhas, Sebo de Lampadário, Gume de Eco) + Sebo Consagrado na Liriel.
4. ✅ Elowen: Leque de Eco, pergaminho na Fenda, Dardo Errante.
5. Cálamo: "nada à venda" até a Vila.
