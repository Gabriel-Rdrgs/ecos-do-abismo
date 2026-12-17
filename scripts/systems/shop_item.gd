extends Resource
class_name ShopItem

## Um item à venda numa loja (ShopData). Por enquanto só Memórias (magias, ritos);
## os consumíveis entram com o cinto (lojas_santuario.md, seção 10).

## id da Memória (data/memories/<id>.tres).
@export var memory_id: String = ""
## Preço em Eco.
@export var price: int = 0
## Só aparece com esta marca na história (ex.: o pergaminho do Dardo Errante). Vazio = sempre.
@export var required_flag: String = ""
