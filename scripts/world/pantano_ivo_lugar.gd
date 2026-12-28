extends Node

## O Ivo fica na Torre até ler o caderno. Depois vai à grade do Canal e olha para ela.

@export var na_grade := false

func _ready() -> void:
	var leu := GameManager.has_flag("ivo_caderno_do_ivo")
	var show := leu if na_grade else not leu
	var host := get_parent() as Node2D
	if host == null:
		return
	host.visible = show
	if not show:
		host.process_mode = Node.PROCESS_MODE_DISABLED
		var notice := host.get_node_or_null("NoticeArea") as Area2D
		if notice != null:
			notice.monitoring = false
