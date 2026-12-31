class_name GameFolk
extends StaticBody3D
## Somebody of the town: one who waits for a letter, or one who knows the way. The two bodies of art/ in other clothes, without what they carried.

var home: Dictionary = {}                # the house he belongs to, {} for who only knows the way
var got: bool = false
var letter: Node3D = null                # hangs over whoever waits for one
var _look: int = 0
var _model: Node3D
var _moves: AnimationPlayer
var _t: float = 0.0
var _glad: float = 0.0


func _init(h: Dictionary, at: Vector3, look: int) -> void:
	home = h
	position = at
	_look = look


func _ready() -> void:
	add_to_group("folk")
	var shape := CollisionShape3D.new()
	var round_ := CylinderShape3D.new()
	round_.radius = 0.28
	round_.height = 1.6
	shape.shape = round_
	shape.position.y = 0.8
	add_child(shape)
	var who: Dictionary = GameData.FOLK[_look % GameData.FOLK.size()]
	_model = body(who.body, who)
	_model.scale = Vector3.ONE * (0.90 + (_look * 5 % 7) * 0.03)      # nobody is as tall as the next
	add_child(_model)
	_moves = _model.find_children("*", "AnimationPlayer", true, false)[0]
	_moves.get_animation("idle").loop_mode = Animation.LOOP_LINEAR
	_moves.play("idle")
	_moves.seek(fmod(_look * 0.37, 1.0))
	_model.rotation.y = -PI * 0.5
	if not home.is_empty():
		letter = envelope()
		letter.position.y = 2.25
		add_child(letter)


## A body of art/ in these colours. What it holds in its hand (the parts called arm_*) stays at home.
static func body(who: String, clothes: Dictionary) -> Node3D:
	var out := (load("res://art/%s.glb" % who) as PackedScene).instantiate() as Node3D
	for m: MeshInstance3D in out.find_children("arm_*", "MeshInstance3D", true, false):
		m.get_parent().remove_child(m)
		m.free()
	var paint := {}
	for what: String in clothes:
		if clothes[what] is Color:
			paint[what] = GameLand.gray(clothes[what])
	out = GameGuest.fit(out, 1.6)
	GameToon.dress(out, true, paint)
	return out


static func envelope() -> Node3D:
	var out := Node3D.new()
	for part: Array in [[Vector3(0.56, 0.36, 0.05), Vector3.ZERO, 0.0, "letter"], [Vector3(0.31, 0.035, 0.07), Vector3(-0.13, 0.07, 0), -0.6, "hurt"], [Vector3(0.31, 0.035, 0.07), Vector3(0.13, 0.07, 0), 0.6, "hurt"]]:
		var one := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = part[0]
		one.mesh = box
		one.position = part[1]
		one.rotation.z = part[2]
		one.material_override = GameToon.of(GameData.COLOURS[part[3]], "glow")
		out.add_child(one)
	return out


## He gets his letter.
func take() -> void:
	got = true
	_glad = 1.4
	letter.queue_free()
	letter = null
	if _moves.has_animation("lift_light"):
		_moves.play("lift_light", 0.1)


func _process(delta: float) -> void:
	_t += delta
	if letter != null:
		letter.position.y = 2.2 + sin(_t * 2.4) * 0.08
		letter.rotation.y = sin(_t * 1.3) * 0.5
	if _glad > 0.0:
		_glad -= delta
		_model.position.y = absf(sin(_glad * 8.0)) * 0.14 * minf(_glad, 1.0)
		if _glad <= 0.0:
			_model.position.y = 0.0
			_moves.play("idle", 0.3)
	var hero := GameMain.hero
	if hero != null and hero.global_position.distance_to(global_position) < 4.0:      # he looks at whoever comes
		var way := hero.global_position - global_position
		_model.rotation.y = lerp_angle(_model.rotation.y, atan2(-way.z, way.x), minf(delta * 6.0, 1.0))
