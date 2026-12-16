extends RefCounted
class_name StunAnimation

## Monta em código animações de quadros da folha para inimigos com Sprite2D + AnimationPlayer:
## o atordoamento (add_to) e outras curtas, como as da cena do golpe de misericórdia (add).
## Atordoamento:
## (a linha "stun" da folha tem 4 quadros: 1–2 = o tranco, tocado uma vez; 3–4 = cambaleando, em laço).
## Uso no visual: StunAnimation.add_to(animation_player, primeiro_quadro) e depois
## play(STUN) + queue(STUN_LOOP) quando o inimigo emite "stunned".

const STUN := &"stun"
const STUN_LOOP := &"stun_loop"

static func add_to(player: AnimationPlayer, first_frame: int, jolt_time: float = 0.3, sway_time: float = 0.7) -> void:
	var library := player.get_animation_library(&"")
	if library.has_animation(STUN):
		return
	library.add_animation(STUN, _frames([first_frame, first_frame + 1], jolt_time, false))
	library.add_animation(STUN_LOOP, _frames([first_frame + 2, first_frame + 3], sway_time, true))

## Animação `anim_name` passando pelos quadros `frames` em `length` s (o último fica até o fim).
static func add(player: AnimationPlayer, anim_name: StringName, frames: Array[int], length: float, loop: bool = false) -> void:
	var library := player.get_animation_library(&"")
	if library.has_animation(anim_name):
		library.remove_animation(anim_name)
	library.add_animation(anim_name, _frames(frames, length, loop))

static func _frames(frames: Array[int], length: float, loop: bool) -> Animation:
	var a := Animation.new()
	a.length = length
	a.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
	var t := a.add_track(Animation.TYPE_VALUE)
	a.track_set_path(t, NodePath("Sprite2D:frame"))
	a.value_track_set_update_mode(t, Animation.UPDATE_DISCRETE)
	for i in frames.size():
		a.track_insert_key(t, length * i / frames.size(), frames[i])
	return a
