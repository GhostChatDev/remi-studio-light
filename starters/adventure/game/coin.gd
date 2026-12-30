class_name GameCoin
extends Node3D
## A coin: it turns, and comes to him when he is near.

var flies: Vector3 = Vector3.ZERO       # it was thrown out of something
var _t: float = randf() * TAU
var _ground: float = -INF


func _ready() -> void:
	var disc := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.24
	mesh.bottom_radius = 0.24
	mesh.height = 0.07
	mesh.radial_segments = 20
	disc.mesh = mesh
	disc.rotation_degrees.x = 90.0
	disc.material_override = GameToon.of(GameData.COLOURS.coin)
	add_child(disc)
	add_to_group("coins")


func _physics_process(delta: float) -> void:
	_t += delta * 4.0
	rotation.y = _t
	if flies != Vector3.ZERO:
		if _ground == -INF:
			_ground = position.y - 0.2
		flies.y -= 16.0 * delta
		position += flies * delta
		if position.y < _ground and flies.y < 0.0:
			position.y = _ground
			flies = Vector3.ZERO
		return
	var hero := GameMain.hero
	if hero == null or hero.hp <= 0:
		return
	var way := hero.global_position + Vector3(0, 0.8, 0) - global_position
	if way.length() < 0.7:
		hero.coins += 1
		SndBox.play("coin", global_position)
		GameBits.burst(self, global_position, GameData.COLOURS.coin, 6)
		queue_free()
	elif way.length() < 2.2:
		global_position += way.normalized() * delta * 9.0
