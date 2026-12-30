class_name CmbLabBoxes
extends Node2D
## Draws where bodies can be hit (green, white while nothing can touch them) and where blows hit (red), over the world of a CmbScene.
##   var boxes := CmbLabBoxes.new(); boxes.s = scene; world.add_child(boxes)

var s: CmbScene = null


func _init() -> void:
	z_index = 60
	process_physics_priority = 95


func _physics_process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if s == null or not is_instance_valid(s.hero):
		return
	for b: ActBox in ActBox.all:
		if b.on:
			_box(b.rect(), Color.WHITE if b.safe > 0 else Color("#7dff9a"))
	var h := s.hero
	if h.st == "attack" and h.attack != null:
		_box(h.attack.box_at(h.t, h.position, h.facing), Color("#ff5b4d") if h.attack.is_active(h.t) else Color("#ff5b4d", 0.25))
	elif h.st == "spin":
		_box(h.spin._round(h, float(h.spin.numbers.far) * h.feel.size.y), Color("#ff5b4d"))
	for f in CmbFoe.all:
		if f.st in ["warn", "attack"] and f.pattern.has("box"):
			_box(ActAttack.turned(f.pattern.box, f.position, f.facing), Color("#ffb347") if f.st == "attack" else Color("#ffb347", 0.35))


func _box(r: Rect2i, c: Color) -> void:
	draw_rect(Rect2(r), Color(c, c.a * 0.14))
	draw_rect(Rect2(r), c, false, 2.0)
