class_name WldEmbers
extends Node2D
## The sparks of a companion (CmbSparks of kit combo), painted: a flying one is a dab of light with a tail of two hairs, one that sticks to a foe is a small
## ember in the paint of its body. They are light, so they are the one sign that shines by night. A mark that will soon go gets smaller; it does not blink.
## WldSigns hides the drawn ones and gives their node here:  embers.of = sparks

const SEEDS: int = 5
const SOON: int = 60                   # steps before its end in which a mark gets smaller

var of: Node2D = null                  # hidden while this one paints
var tall: float = 1.0
var _ink: WldInk = WldInk.new()


func _init() -> void:
	z_as_relative = false
	z_index = 45
	material = WldInk.material()


func take(sparks: Node2D) -> void:
	of = sparks
	sparks.visible = false


func give_back() -> void:
	if is_instance_valid(of):
		of.visible = true
	of = null


## How large a mark is, 1 whole, from the steps that it has left.
static func size_of(left: int) -> float:
	return lerpf(0.45, 1.0, clampf(float(left) / SOON, 0.0, 1.0))


func step() -> void:
	queue_redraw()


func _draw() -> void:
	if not is_instance_valid(of):
		return
	var kinds: Dictionary = of.get("kinds")
	for s: Dictionary in of.get("list"):
		_one(s.at, (13.0 if s.storm else 17.0) * tall, Color(kinds[s.kind].colour), s.at - s.was, int(s.get("turn", 0.0) * 7.0))
	for f in ActWorld.actors:
		if not "marks" in f or f.get("st") == "dead":
			continue
		var marks: Array = f.get("marks")
		for i in marks.size():
			var m: Dictionary = marks[i]
			var k: Dictionary = kinds.get(m.kind, {})
			var a: float = TAU * i / 5.0 + f.steps * 0.03
			var grown := 1.0 + float(k.get("grows", 0.0)) * 0.35 * minf(float(m.age) / float(k.get("grows_in", 240)), 1.0)
			_one(f.drawn_at() - Vector2(0, f.size.y * 0.52) + Vector2(cos(a) * f.size.x * 0.42, sin(a) * f.size.y * 0.3), 9.5 * tall * grown * size_of(m.left), Color(k.get("colour", "ffc46a")), Vector2.ZERO, i)
	_ink.flush(self)


func _one(at: Vector2, r: float, colour: Color, way: Vector2, own: int) -> void:
	_ink.thing(WldInk.GLOW, at, Vector2(r * 3.0, 0), Vector2(0, r * 3.0), Color(colour, 0.34), 1)
	if way.length() > 0.5:
		var along := way.normalized()
		var far := minf(way.length() * 2.6, r * 6.0)
		for side: float in [-1.0, 1.0]:
			_ink.thing(WldInk.SPARK, at - along * far * 0.5 + along.orthogonal() * side * r * 0.3, along * far * (0.62 if side < 0.0 else 0.45), along.orthogonal() * r * 0.24, Color(colour, 0.75), posmod(own, SEEDS) + 2)
		_ink.thing(WldInk.LEAF, at, along * r * 1.25, along.orthogonal() * r * 0.80, colour.lightened(0.55), posmod(own, SEEDS))
	else:
		var turned := Vector2.from_angle(-1.2 + 0.35 * posmod(own, SEEDS))
		_ink.thing(WldInk.LEAF, at, turned * r * 1.35, turned.orthogonal() * r * 0.95, colour, posmod(own, SEEDS))
		_ink.thing(WldInk.LEAF, at, turned * r * 0.8, turned.orthogonal() * r * 0.5, colour.lightened(0.65), posmod(own, SEEDS) + 3)
