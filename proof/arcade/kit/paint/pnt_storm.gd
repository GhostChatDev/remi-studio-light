class_name PntStorm
extends Node2D
## The wind of a spin: three lying bands of dry paint in the colours of the blade, at the knees, the hips and over the head, always behind her, and leaves that turn at her feet.
## It grows while she spins and dries when she stops. PntSkin feeds it:   storm.step(true, tall, facing)     in every step

const GROWS: float = 30.0                  # steps until it is whole
const DRIES: float = 10.0                  # and until it is gone
## height of the middle, half its breadth, how broad the paint is (body heights), which colour, where it begins and how fast it turns (degrees a step), how high the ring stands open
const BANDS: Array[Array] = [[0.25, 0.60, 0.110, 1, 20.0, 17.0, 0.20], [0.54, 0.82, 0.075, 2, 150.0, 21.0, 0.16], [1.12, 0.66, 0.095, 0, 265.0, 25.0, 0.15]]
const LONG: float = 270.0                  # degrees of its ring a band is
const PIECES: int = 20
const LEAVES: int = 13
const LEAF: Array[Color] = [Color("#c9853a"), Color("#8f6a34"), Color("#d8b26a")]

var power: float = 0.0                     # 0 nothing, 1 whole
var turned: float = 0.0                    # steps it has turned
var tall: float = 240.0
var facing: float = 1.0
var calm: bool = false                     # less motion: thin and slow, no leaves
var _bands: Array[PntSmear.One] = []


func _init() -> void:
	visible = false
	for one: Array in BANDS:
		var n := PntSmear.One.new()
		var m := ShaderMaterial.new()
		m.shader = preload("pnt_smear.gdshader")
		m.set_shader_parameter("weight", 3.4)
		m.set_shader_parameter("dark", 0.20)
		n.material = m
		add_child(n)
		_bands.append(n)


func paints(colours: Array[Color], light: Color) -> void:
	for i in BANDS.size():
		var c := colours[int(BANDS[i][3])]
		var m := _bands[i].material as ShaderMaterial
		m.set_shader_parameter("edge", c.lightened(0.18))
		m.set_shader_parameter("blade", c)
		m.set_shader_parameter("band", c.darkened(0.25))
		m.set_shader_parameter("light", light)


func step(spins: bool, high: float, way: float) -> void:
	if not spins and power <= 0.0:
		return
	power = clampf(power + (1.0 / GROWS if spins else -1.0 / DRIES), 0.0, 1.0)
	if power < 0.001:
		power = 0.0
	turned += 1.0 if not calm else 0.4
	tall = high
	facing = way
	visible = power > 0.0
	if not visible:
		return
	for i in BANDS.size():
		_bands[i].s = band(i)
		_bands[i].visible = not (_bands[i].s.poly as Array).is_empty()
		_bands[i].queue_redraw()
		(_bands[i].material as ShaderMaterial).set_shader_parameter("old", 0.0 if spins else 1.0 - power)
	queue_redraw()


## One band now: only the half of its ring that lies behind her.
func band(i: int) -> Dictionary:
	var b := BANDS[i]
	var s := {"poly": [], "uv": [], "strong": []}
	var grown := smoothstep(0.0, 1.0, clampf(power * 1.5 - 0.22 * i, 0.0, 1.0))
	var wide := float(b[1]) * tall * (0.72 + 0.28 * grown)
	var broad := float(b[2]) * tall * grown * (0.5 if calm else 1.0)
	if broad < 1.0:
		return s
	var from := float(b[4]) + float(b[5]) * turned
	var last := PackedVector2Array()
	for k in PIECES + 1:
		var u := k / float(PIECES)
		var a := deg_to_rad(from + LONG * u)
		var deep := sin(a)                        # over 0: behind her
		var here := PackedVector2Array()
		if deep > -0.02:
			var on := Vector2(-cos(a) * wide * facing, -float(b[0]) * tall - deep * wide * float(b[6]))
			var half := broad * (0.25 + 0.75 * smoothstep(0.0, 0.6, u)) * (0.06 + 0.94 * smoothstep(0.0, 0.45, deep))
			here = PackedVector2Array([on - Vector2(0, half), on + Vector2(0, half * 0.8)])
			if not last.is_empty():
				s.poly.append(PackedVector2Array([last[0], here[0], here[1], last[1]]))
				var before := (k - 1) / float(PIECES)
				s.uv.append(PackedVector2Array([Vector2(before, 0), Vector2(u, 0), Vector2(u, 1), Vector2(before, 1)]))
				s.strong.append(0.95)
		last = here
	return s


func _draw() -> void:
	if calm:
		return
	for i in LEAVES:
		var r := fmod(i * 0.618, 1.0)
		var a := deg_to_rad(i * 137.0 + turned * (9.0 + 6.0 * r))
		var out := (0.20 + 0.34 * r) * tall * (0.6 + 0.4 * power)
		var up := (0.03 + 0.20 * fmod(i * 0.37 + turned * 0.011, 1.0)) * tall * power
		var at := Vector2(cos(a) * out * facing, -up - sin(a) * out * 0.16)
		var d := Vector2.from_angle(a * 1.7 + i) * tall * 0.022
		var o := d.orthogonal() * (0.25 + 0.45 * absf(sin(a * 2.0 + i)))
		var c := LEAF[i % 3]
		c.a = minf(power * 2.0, 1.0)
		draw_colored_polygon(PackedVector2Array([at - d, at + o, at + d, at - o]), c)
