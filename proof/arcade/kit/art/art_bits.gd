class_name ArtBits
extends Node2D
## Sparks, dust and the star of a hit in the craft of an art. It takes the place of ActJuice.painter while the art is on and gives it back.
## Nothing is counted in the shader for the game: a bit is a place, a speed and an age. ActJuice.calm: half as many.
## Are there painted signs (WldSigns), they keep the dust, the guards and all other small things, and the craft paints those (art_sign); the star of a hit is always the art's own.

enum { SPARK, DUST, STAR }

const MOST: int = 90
const LIVES: Array[int] = [18, 26, 9]         # steps
const BODY: float = 240.0

var look: ArtLook
var bits: Array[Dictionary] = []              # {kind, at, v, r, turn, age, seed}
var _had: Callable = Callable()
var _juice: ActJuice = null
var _dice := RandomNumberGenerator.new()


func _init() -> void:
	_dice.seed = 5
	z_as_relative = false
	z_index = 24
	process_physics_priority = 104


func _ready() -> void:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = (load("res://kit/art/art_bit.gdshader") as Shader).code.replace("res://kit/art/crafts/ink.gdshaderinc", look._craft)
	var to := {}
	look._words_into(to)
	for one: String in to:
		m.set_shader_parameter(one, to[one])
	material = m


func _exit_tree() -> void:
	_give_back()


func _give_back() -> void:
	if is_instance_valid(_juice) and _juice.painter == _draws:
		_juice.painter = _had
	_juice = null


func _physics_process(_delta: float) -> void:
	var j := ActJuice.current
	if j != _juice:
		_give_back()
		_juice = j
		_had = j.painter if j != null else Callable()
	if j != null and j.painter != _draws:                    # signs put their own ear between in every step, and this comes after them
		j.painter = _draws
	if ActStep.running():
		step()
	queue_redraw()


func step() -> void:
	for b in bits:
		b.age += 1
		b.at += b.v
		b.v *= 0.90 if b.kind == DUST else 0.95
		b.v.y += 0.22 if b.kind == SPARK else -0.02
	bits = bits.filter(func(b: Dictionary) -> bool: return b.age < LIVES[b.kind])


func _draws(what: String, at: Vector2, weight: int, dir: Vector2) -> void:
	var signs := ArtLook.signs_in(look._world)
	if signs != null and (what != "hit" or signs.get("_guarded") == Engine.get_physics_frames()):
		signs.call("_juice_says", what, at, weight, dir)
	elif what == "hit":
		hit(at, weight, dir)
	else:
		dust(at, dir.x)


func hit(at: Vector2, weight: int, dir: Vector2) -> void:
	_add(STAR, at, Vector2.ZERO, BODY * (0.13 + 0.05 * weight), _dice.randf() * TAU)
	var many := 4 + 3 * weight
	for i in (many / 2 if ActJuice.calm else many):
		var way := (dir.angle() if dir != Vector2.ZERO else _dice.randf() * TAU) + _dice.randfn(0.0, 0.65)
		var v := Vector2.from_angle(way) * BODY * _dice.randf_range(0.022, 0.060) * (0.8 + 0.12 * weight)
		_add(SPARK, at + v * 1.5, v, BODY * _dice.randf_range(0.035, 0.085), way)


func dust(at: Vector2, to: float) -> void:
	for i in (2 if ActJuice.calm else 5):
		var v := Vector2(to * _dice.randf_range(0.6, 3.0) + _dice.randf_range(-1.1, 1.1), -_dice.randf_range(0.3, 1.5))
		_add(DUST, at + Vector2(v.x * 5.0, -_dice.randf_range(2.0, 14.0)), v, BODY * _dice.randf_range(0.055, 0.12), _dice.randf_range(-0.4, 0.4))


func _add(kind: int, at: Vector2, v: Vector2, r: float, turn: float) -> void:
	bits.append({"kind": kind, "at": at, "v": v, "r": r, "turn": turn, "age": 0, "seed": _dice.randf()})
	while bits.size() > MOST:
		bits.pop_front()


func _draw() -> void:
	if bits.is_empty():
		return
	var points := PackedVector2Array()
	var uv := PackedVector2Array()
	var c := PackedColorArray()
	var index := PackedInt32Array()
	for i in bits.size():
		var b := bits[i]
		var x := Vector2.from_angle(b.turn if b.kind != SPARK else (b.v as Vector2).angle()) * float(b.r)
		var y := x.orthogonal() * (0.42 if b.kind == SPARK else 1.0)
		for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			points.append(b.at + x * q.x + y * q.y)
			uv.append(q)
			c.append(Color(b.kind / 4.0, float(b.age) / LIVES[b.kind], b.seed, 1.0))
		for k: int in [0, 1, 2, 0, 2, 3]:
			index.append(i * 4 + k)
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), index, points, c, uv)
