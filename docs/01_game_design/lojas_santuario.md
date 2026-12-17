# Lojas do Santuário — proposta (aguardando aprovação do dev)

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
- **O primeiro pergaminho fica na Fenda Leste** (a sala onde o Cálamo não teve coragem de entrar): premia quem explora.
  Ele libera o Dardo Errante.

## 5. Cálamo — mapas
- Hoje ele não tem nada para vender (já deu o Santuário e as Ruínas). Quando a Vila existir: **Mapa da Vila, 200 Eco**
  no Santuário (140 Eco se comprado com ele dentro da Vila).
- Até lá, se você pedir para comprar: "Ainda não comecei nenhum outro. Volte quando eu tiver criado coragem."

## 6. O que vai precisar de arte (prompts em inglês depois da aprovação)
- 4 ícones de Memória (64 × 64): Luz Reconfortante, Lâmina Sagrada, Leque de Eco, Dardo Errante.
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
