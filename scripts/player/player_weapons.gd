extends Node
class_name PlayerWeapons

## As armas que o eco já conhece e a equipada (planejamento_futuro.md, seção 3). Nó "Weapons", criado pelo
## player.gd (não está na cena). Começa só com a espada. Ganhar uma arma no mundo: learn(id). Trocar: só na
## Âncora (RestMenu > Arma chama equip). Vai no save (GameManager._player_data: "weapon", "weapons").

## A arma equipada mudou: o PlayerCombat, o PlayerParry e o PlayerVisuals leem a nova.
signal weapon_changed(weapon: WeaponData)
## Uma arma nova foi aprendida (a tela de "nova arma" escuta).
signal weapon_learned(weapon: WeaponData)

## Ids conhecidos (na ordem em que foram aprendidos; a espada é sempre a primeira).
var known: Array[StringName] = [WeaponData.DEFAULT_ID]
## A arma equipada. Nunca null.
var current: WeaponData = WeaponData.default_weapon()


func knows(weapon_id: StringName) -> bool:
	return known.has(weapon_id)


## O eco aprende a forma da arma `weapon_id` (precisa existir em data/weapons/). Não equipa.
func learn(weapon_id: StringName) -> bool:
	var weapon := WeaponData.find(weapon_id)
	if weapon == null or knows(weapon_id):
		return false
	known.append(weapon_id)
	weapon_learned.emit(weapon)
	return true


## Equipa uma arma conhecida. Só a Âncora chama (a troca é lá).
func equip(weapon_id: StringName) -> bool:
	var weapon := WeaponData.find(weapon_id)
	if weapon == null or not knows(weapon_id):
		return false
	if weapon_id == current.id:
		return true
	current = weapon
	weapon_changed.emit(current)
	return true


## Para o save.
func to_dict() -> Dictionary:
	var ids: Array[String] = []
	for weapon_id in known:
		ids.append(String(weapon_id))
	return { "equipped": String(current.id), "known": ids }


## Do save. Saves antigos (sem "weapons") ficam com a espada. Ids que não existem mais são ignorados.
func from_dict(data: Dictionary) -> void:
	known = [WeaponData.DEFAULT_ID]
	for raw: Variant in data.get("known", []):
		var weapon_id := StringName(str(raw))
		if not knows(weapon_id) and WeaponData.find(weapon_id) != null:
			known.append(weapon_id)
	var equipped := StringName(str(data.get("equipped", WeaponData.DEFAULT_ID)))
	if not equip(equipped):
		equip(WeaponData.DEFAULT_ID)
