class_name TalThing
extends Node2D
## One thing in a room: a person with a sign over the head, a chest, something to pick up, a door, a save stone. Made by TalRoom; drawn gray until painted.
## room.painter = func(thing: TalThing) -> bool: thing.draw_texture(...); return true         paints it instead (kind, id, row, what, is_open)

var kind: String = ""                    # person, chest, find, door, stone
var id: String = ""                      # "street.D"
var what: String = ""                    # the person or the item
var row: Dictionary = {}
var tall: float = 240.0                  # height of the hero
var room: Node2D
var near: bool = false                   # she stands at it
var is_open: bool = false                # a chest that is empty, a door that is not shut, a stone that is awake
var sign: String = ""
var _t: int = 0


func _physics_process(_delta: float) -> void:
	_t += 1
	if kind == "person" and room.is_near(position.x) or _t % 20 == 1 or near:
		queue_redraw()


func reach() -> float:
	return tall * (0.62 if kind == "person" else 0.42)


func _draw() -> void:
	draw_set_transform(Vector2.ZERO)
	var u := tall / 100.0
	if not (room.painter.is_valid() and room.painter.call(self)):
		match kind:
			"person": _person(u)
			"chest": _chest(u)
			"find": _find(u)
			"door": _door(u)
			"stone": _stone(u)
	if sign != "":
		var up := 0.0 if ActJuice.calm else sin(_t * 0.06) * u * 2.0
		TalIcon.sign(self, Vector2(0, -tall * (float(row.look.tall) if kind == "person" else 0.5) - u * 17.0 + up), sign, u * 8.5)


func _person(u: float) -> void:
	var look: Dictionary = row.look
	if look.kind == "moth":
		draw_circle(Vector2(0, -u * 60.0), u * 9.0, Color.from_string(look.coat, Color.WHITE))
		return
	var high := roundi(tall * look.tall)
	var facing: float = 1.0 if room.hero_x() >= position.x else -1.0
	var hair := Color.from_string(look.hair, Color.BLACK)
	var skin := Color.from_string(look.skin, Color.GRAY)
	var coat := Color.from_string(look.coat, Color.GRAY)
	ActDoll.draw(self, {"clip": "idle", "phase": "", "t": fmod(_t / (150.0 + id.length() * 7.0), 1.0), "facing": facing}, Vector2i(roundi(high * 0.4), high),
		{"skin": skin, "hair": hair if look.style != "bald" else skin.darkened(0.1), "coat": coat, "dark": coat.darkened(0.4), "leg": coat.darkened(0.55), "blade": Color.TRANSPARENT, "gun": Color.TRANSPARENT})


func _chest(u: float) -> void:
	var wood := Color("#8a6242")
	var edge := Color("#2b2024")
	draw_rect(Rect2(-21 * u, -20 * u, 42 * u, 20 * u), edge)
	draw_rect(Rect2(-19 * u, -18 * u, 38 * u, 17 * u), wood)
	var lid := -30.0 if not is_open else -42.0
	draw_colored_polygon([Vector2(-21, lid + 12) * u, Vector2(-17, lid) * u, Vector2(17, lid) * u, Vector2(21, lid + 12) * u], edge)
	draw_colored_polygon([Vector2(-18, lid + 10) * u, Vector2(-15, lid + 2) * u, Vector2(15, lid + 2) * u, Vector2(18, lid + 10) * u], wood.lightened(0.15))
	if not is_open:
		draw_rect(Rect2(-4 * u, -21 * u, 8 * u, 9 * u), Color("#e0b354"))
		if row.key != "" or row.lock > 0:
			draw_circle(Vector2(0, -17) * u, 1.8 * u, edge)


func _find(u: float) -> void:
	var up := 0.0 if ActJuice.calm else sin(_t * 0.05) * 2.0
	draw_circle(Vector2(0, -16.0 + up) * u, 15.0 * u, Color(1.0, 0.9, 0.6, 0.12))
	draw_set_transform(Vector2(-10.0, -26.0 + up) * u, 0.0, Vector2.ONE * 20.0 * u)
	var it: Dictionary = room.tale.book.items.get(what, {})
	TalIcon.shape(self, it.get("shape", ""), it.get("kind", ""), Color.from_string(it.get("colour", ""), Color("#e0b354")))
	draw_set_transform(Vector2.ZERO)


func _door(u: float) -> void:
	var c := Color("#6d5a4e")
	draw_rect(Rect2(-24 * u, -118 * u, 48 * u, 118 * u), Color("#2b2024"))
	draw_rect(Rect2(-19 * u, -112 * u, 38 * u, 112 * u), Color("#d9b77c") if is_open else c)
	if is_open:
		draw_colored_polygon([Vector2(-9, -52) * u, Vector2(3, -52) * u, Vector2(3, -60) * u, Vector2(13, -46) * u, Vector2(3, -32) * u, Vector2(3, -40) * u, Vector2(-9, -40) * u], Color("#4a3b34"))
	else:
		for y: float in [-92.0, -62.0, -32.0]:
			draw_rect(Rect2(-19 * u, y * u, 38 * u, 6 * u), c.darkened(0.35))


func _stone(u: float) -> void:
	var lit := Color("#8fe0d0") if is_open else Color("#8b8f99")
	if is_open:
		for i in 3:
			draw_circle(Vector2(0, -34) * u, (34.0 - i * 9.0) * u, Color(lit, 0.08))
	draw_colored_polygon([Vector2(-17, 0) * u, Vector2(-13, -50) * u, Vector2(-3, -62) * u, Vector2(10, -56) * u, Vector2(17, 0) * u], Color("#2b2a33"))
	draw_colored_polygon([Vector2(-14, -1) * u, Vector2(-10, -48) * u, Vector2(-2, -58) * u, Vector2(8, -53) * u, Vector2(14, -1) * u], Color("#5d6270"))
	draw_arc(Vector2(0, -34) * u, 7 * u, 0.6, TAU - 0.4, 20, lit, 2.6 * u)
	draw_circle(Vector2(0, -34) * u, 2.4 * u, lit)
