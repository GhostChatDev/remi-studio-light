class_name CmbShow
extends Node2D
## What is seen of the spin, the quake and the glint. Rules don't know it. Blade light, sparks of a blow and dust come from FxFeel.
##   world.add_child(CmbShow.new(hero))          ActJuice.calm: half the lines, no flicker
## A painted game may leave it out and paint its own: it only reads hero.spin.t and hero.st, CmbQuake.last and the signal hero.glint.

const RINGS: int = 5
const QUAKE_STEPS: int = 22
const GLINT_STEPS: int = 12

var hero: CmbHero
var colour: Color = Color("#ffe6b0")
var steps: int = 0
var _power: float = 0.0
var _quakes: Array[Dictionary] = []
var _seen: int = -1
var _glint: int = 0


func _init(who: CmbHero = null) -> void:
	z_index = 18
	process_physics_priority = 86
	hero = who
	if who != null:
		who.glint.connect(func() -> void: _glint = GLINT_STEPS)


func _physics_process(_delta: float) -> void:
	if not is_instance_valid(hero):
		return
	var last := CmbQuake.last
	if not last.is_empty() and int(last.step) != _seen and Engine.get_physics_frames() - int(last.step) < 4:
		_seen = last.step
		_quakes.append({"at": last.at, "far": last.far, "left": QUAKE_STEPS})
	if ActStep.running():
		steps += 1
		_power = move_toward(_power, 1.0 if hero.st == "spin" else 0.0, 0.12)
		_glint = maxi(_glint - 1, 0)
		for q in _quakes:
			q.left -= 1
		_quakes = _quakes.filter(func(q: Dictionary) -> bool: return q.left > 0)
	queue_redraw()


func _draw() -> void:
	if not is_instance_valid(hero):
		return
	var h := float(hero.feel.size.y)
	if _power > 0.0 and not _paints_itself():
		_whirl(h)
	for q in _quakes:
		_quake(q, h)
	if _glint > 0:
		_star(h)


## A skin that draws the way of the blade in a spin itself says so with  paints_spin = true.  Then there are no second rings over it.
func _paints_itself() -> bool:
	return is_instance_valid(hero.skin) and hero.skin.get("paints_spin") == true


## Bands of wind round her, lying ellipses, wider the longer it goes. The bright one is the way of the blade.
func _whirl(h: float) -> void:
	var far := h * float(hero.spin.numbers.far) * minf(0.7 + hero.spin.t * 0.012, 1.0)
	var feet := hero.drawn_at()
	var way := CmbDoll.turned(hero)
	_band(feet - Vector2(0, h * 0.62), h * 0.98, way - 2.4 * signf(way), 2.4 * signf(way), h * 0.2, Color(colour, 0.9 * _power))
	for i in (RINGS if not ActJuice.calm else 1):
		var up := feet - Vector2(0, h * (0.05 + 0.24 * i))
		var from := way * (0.5 + 0.07 * i) + i * 1.9
		for part in 2:
			_band(up, far * (0.55 + 0.11 * i + 0.05 * sin(steps * 0.2 + i)), from + part * PI, 1.7, h * (0.05 - 0.006 * i), Color(colour, 0.5 * _power))


func _band(at: Vector2, r: float, from: float, long: float, wide: float, c: Color) -> void:
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in 15:
		var k := i / 14.0          # thin where it was, wide where it is
		var way := Vector2(cos(from + long * k), sin(from + long * k) * 0.245)
		outer.append(at + way * r)
		inner.append(at + way * (r - wide * k * 1.3))
	inner.reverse()
	draw_colored_polygon(outer + inner.slice(0, 14), c)


func _quake(q: Dictionary, h: float) -> void:
	var t := 1.0 - float(q.left) / QUAKE_STEPS
	var far: float = q.far * sqrt(t)
	for side: float in [-1.0, 1.0]:
		for i in 5:
			var k := i / 4.0
			var at: Vector2 = q.at + Vector2(side * far * (0.4 + 0.6 * k), 0)
			var high := h * 0.2 * (1.0 - t) * (1.0 - 0.55 * absf(k - 0.6))
			draw_colored_polygon([at + Vector2(-h * 0.035, 0), at + Vector2(side * h * 0.05, -high), at + Vector2(h * 0.035, 0)], Color("#d8c39a", 0.9 * (1.0 - t)))
	draw_line(q.at - Vector2(far, 0), q.at + Vector2(far, 0), Color("#fff2d0", 1.0 - t), h * 0.02 * (1.0 - t) + 1.0)


## Now a pause would bring another blow.
func _star(h: float) -> void:
	var at: Vector2 = hero.look_points().get("tip", hero.look_points().get("hand", hero.middle()))
	var t := float(_glint) / GLINT_STEPS
	var r := h * 0.16 * sin(t * PI)
	for i in 2:
		var way := Vector2.from_angle(PI * 0.5 * i) * r
		var side := way.orthogonal() * 0.12
		draw_colored_polygon([at + way, at + side, at - way, at - side], Color("#fffbe8"))
