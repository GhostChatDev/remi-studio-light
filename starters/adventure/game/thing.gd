class_name GameThing
extends StaticBody3D
## A thing of art/ that stands in the land: it blocks, a barrel breaks, a chest opens. Made from recipes: things/ of the studio, tool `blender`, op `make`.

var what: String = ""
var wide: float = 0.0
var high: float = 1.0
var opened: bool = false
var _model: Node3D
var _player: AnimationPlayer


func _ready() -> void:
	_model = (load("res://art/%s.glb" % what) as PackedScene).instantiate()
	add_child(_model)
	GameToon.dress(_model)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(wide, high, wide)
	shape.shape = box
	shape.position.y = high * 0.5
	add_child(shape)
	var players := _model.find_children("*", "AnimationPlayer", true, false)
	_player = players[0] if not players.is_empty() else null
	if _player != null:
		for clip: String in ["wind", "swing", "live"]:
			if _player.has_animation(clip):
				_player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
				_player.play(clip)
	add_to_group("things")


## A blow of the hero reached it. True: it felt it.
func struck(from: Vector3) -> bool:
	if what == "barrel":
		SndBox.play("block", global_position)
		GameBits.burst(self, global_position + Vector3(0, 0.5, 0), Color("#b0703c"), 14)
		_coin(0)
		queue_free()
		return true
	if what == "chest" and not opened:
		opened = true
		_player.play("open")
		SndBox.play("door", global_position)
		for i in 5:
			_coin(i)
		return true
	return false


func _coin(i: int) -> void:
	var c := GameCoin.new()
	c.position = position + Vector3(0, 0.8, 0)
	c.flies = Vector3(sin(i * 1.3 + 0.4) * 1.6, 5.0, cos(i * 1.3 + 0.4) * 1.6)
	get_parent().add_child(c)
