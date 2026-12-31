extends RefCounted
class_name ItemCatalog

## Acha qualquer item do inventário (ItemData ou ConsumableData) pelo id e lista por aba, na ordem da tela.
## Classe estática, como o MemoryCatalog. Item novo: crie o .tres e ponha o id em ORDER.

## Ordem na tela. A Lasca de Âmbar fica sempre em primeiro nos Consumíveis (dev, 17/12).
const ORDER: Array[String] = [
	# Consumíveis
	"lasca_de_ambar", "agulhas_de_cristal", "sebo_consagrado", "sebo_de_lampadario",
	# Objetos: chaves e materiais
	"mapa_ruinas", "mapa_santuario", "pergaminho_selado", "frasco_de_cristal", "frasco_com_agua", "cinza_do_incensario",
	"ambar_de_colosso",
	# Habilidades
	"dash",
	# Recursos (fora da grade)
	"eco", "fragmento_de_memoria", "ultimo_eco",
	"chave_elevador", # Vila Cerrada (feat/vila): cai do Carrasco
	"machado_de_asper", # Vila Cerrada (feat/vila): a pedra atrás do Carrasco
	"cavalinho_de_madeira", # Vila Cerrada (feat/vila-dalia): arco da Dália, caixa 17 do porão
	"garra", "fragmento_chama_2", # Cavernas de Cristal (feat/cavernas): habilidade e item-chave
	"investida", "fragmento_chama_6", # Vale dos Colossos: habilidade e item-chave
	"pulo_duplo", "fragmento_chama_1", "caderno_do_ivo", # Pântano: habilidade, Fragmento I e o caderno do Ivo
	"laminas_gemeas", # Cavernas de Cristal (feat/cavernas): arma (data/weapons/laminas_gemeas.tres)
	"mapa_vila", # Vila Cerrada: vendido pelo Cálamo
	"mapa_cavernas", # Cavernas de Cristal: vendido pelo Cálamo
	"mapa_pantano", # Pântano da Podridão: vendido pelo Cálamo na Lagoa (M7)
	"lasca_de_eco", "lasca_pura", "diapasao_de_cristal", # Marta, a Afinadora (WeaponTuning)
	"cristal_da_nara", # Cavernas de Cristal: arco da Nara (K3 → K4)
	"preceitos_de_bras", # Brás, o Invicto: aparições cômicas (npcs_interativos.md §1.3)
]

static func find(item_id: String) -> ItemData:
	var consumable := ConsumableData.find(item_id)
	if consumable != null:
		return consumable
	return ItemData.find(item_id)

## Todos os itens das categorias pedidas, na ordem de ORDER (tenha o jogador ou não).
static func all(categories: Array[ItemData.Category]) -> Array[ItemData]:
	var list: Array[ItemData] = []
	for id in ORDER:
		var item := find(id)
		if item != null and categories.has(item.category):
			list.append(item)
	return list
