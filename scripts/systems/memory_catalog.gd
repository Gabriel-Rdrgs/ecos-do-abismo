extends RefCounted
class_name MemoryCatalog

## Acha uma MemoryData pelo id (o nome do arquivo em data/memories). Classe estática.

const FOLDER: String = "res://data/memories/"

static func find(id: String) -> MemoryData:
	var path := FOLDER + id + ".tres"
	if not ResourceLoader.exists(path):
		push_warning("[MemoryCatalog] memória desconhecida: %s" % id)
		return null
	return load(path) as MemoryData
