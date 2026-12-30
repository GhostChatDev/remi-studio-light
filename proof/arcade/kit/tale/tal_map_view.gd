class_name TalMapView
extends Control
## Draws the map of a tale into its rectangle: the rooms she was in, field by field, doors, stones, jobs and aims. Used by the page of the map.

const UNIT := Vector2(1.2, 1.0)          # a field on the paper

var g: TalGame
var look: TalLook
var picked: String = "": set = _pick     # a stone, "room.letter"
var stands: Vector2 = Vector2.INF       # where she is in the room, 0 to 1; without it the last letter
var _t: int = 0


func _pick(id: String) -> void:
	picked = id
	queue_redraw()


func _process(_delta: float) -> void:
	_t += 1
	if not ActJuice.calm and _t % 2 == 0:
		queue_redraw()


## Around all rooms, seen or not, so the map does not jump when a room is found; but never smaller than a few fields.
func _bounds() -> Rect2:
	var out := Rect2()
	for id: String in g.book.rooms:
		var r := _rect(id)
		out = r if out.size == Vector2.ZERO else out.merge(r)
	return out.grow_individual(0.3, 0.9, 0.3, 0.7)


func _rect(room: String) -> Rect2:
	var r: Dictionary = g.book.rooms[room]
	return Rect2(Vector2(r.at[0], r.at[1]) * UNIT, Vector2(r.size[0], r.size[1]) * UNIT)


## Where a letter of a room's map is, in fields.
func spot(room: String, letter: String) -> Vector2:
	var r := _rect(room)
	var lines: Array = g.book.rooms[room].map
	for y in lines.size():
		var x: int = (lines[y] as String).find(letter) if letter != "" else -1
		if x >= 0:
			return r.position + r.size * Vector2((x + 0.5) / (lines[y] as String).length(), (y + 0.5) / lines.size())
	return r.get_center()


func _draw() -> void:
	var b := _bounds()
	var k := minf(size.x / b.size.x, size.y / b.size.y)
	k = minf(k, look.size * 5.0)
	draw_set_transform(size * 0.5 - b.get_center() * k)
	for id: String in g.now.seen:
		_room(id, k)
	for id: String in g.now.seen:
		_doors(id, k)
	for id: String in g.now.stones:
		var s := TalBook.spot(id)
		_stone(spot(s.room, s.letter) * k, k, id == picked)
	_marks(k)


func _room(id: String, k: float) -> void:
	var r := _rect(id)
	var c: Color = Color.from_string(str(g.book.areas[g.book.rooms[id].area].colour), look.soft)
	var box := Rect2(r.position * k, r.size * k).grow(-k * 0.04)
	draw_rect(box, Color(c.darkened(0.72), 0.95))
	var wide: int = g.book.rooms[id].size[0]
	for field: int in g.now.seen[id]:
		@warning_ignore("integer_division")
		var at := Vector2(field % wide, field / wide) * UNIT
		draw_rect(Rect2((r.position + at) * k, UNIT * k).grow(-k * 0.04).intersection(box), c.darkened(0.25))
	draw_rect(box, c.lightened(0.25), false, maxf(k * 0.05, 2.0))
	var words := g.book.t("room." + id)
	var s := look.px(0.85)
	var font := look.theme.default_font
	while s > look.px(0.55) and font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x > r.size.x * k * 1.1:
		s -= 1
	var at := Vector2(box.get_center().x - r.size.x * k * 0.7, box.end.y + s * 1.15)
	draw_string_outline(font, at, words, HORIZONTAL_ALIGNMENT_CENTER, r.size.x * k * 1.4, s, 6, look.dark)
	draw_string(font, at, words, HORIZONTAL_ALIGNMENT_CENTER, r.size.x * k * 1.4, s, look.ink)


## An open door is a gap, a shut one a bar across it. Secret ones are only shown when they were used.
func _doors(id: String, k: float) -> void:
	for letter: String in g.book.rooms[id].doors:
		if g.book.rooms[id].doors[letter].secret and not "%s.%s" % [id, letter] in g.now.unlocked:
			continue
		var at := spot(id, letter) * k
		var c := look.bad if g.map.is_shut(id, letter) else look.gold
		draw_rect(Rect2(at - Vector2(0.1, 0.22) * k, Vector2(0.2, 0.36) * k), look.dark)
		draw_rect(Rect2(at - Vector2(0.07, 0.19) * k, Vector2(0.14, 0.33) * k), c)
		if c == look.bad:
			draw_line(at + Vector2(-0.16, -0.02) * k, at + Vector2(0.16, -0.02) * k, look.ink, k * 0.06)


func _stone(at: Vector2, k: float, is_picked: bool) -> void:
	var u := k * 0.2
	draw_colored_polygon([at + Vector2(-0.8, 0.9) * u, at + Vector2(-0.5, -1.0) * u, at + Vector2(0.4, -1.2) * u, at + Vector2(0.8, 0.9) * u], look.dark)
	draw_colored_polygon([at + Vector2(-0.55, 0.7) * u, at + Vector2(-0.35, -0.8) * u, at + Vector2(0.3, -0.95) * u, at + Vector2(0.55, 0.7) * u], Color("#8fe0d0"))
	if is_picked:
		draw_arc(at, u * 1.9, 0, TAU, 32, look.gold, u * 0.3)


## Signs that fall on one place stand side by side.
func _marks(k: float) -> void:
	var taken: Array[Vector2] = []
	var r := maxf(k * 0.17, look.size * 0.42)
	var all: Array = [["you", spot(g.now.room, g.now.letter) if not stands.is_finite() else _rect(g.now.room).position + _rect(g.now.room).size * stands]]
	for m in g.quests.markers():
		if g.now.seen.has(m.room):
			all.append([m.kind, spot(m.room, m.letter)])
	for one: Array in all:
		var at: Vector2 = one[1] * k - Vector2(0, r * 1.7)
		while taken.any(func(p: Vector2) -> bool: return p.distance_to(at) < r * 1.9):
			at.y -= r * 2.1
		taken.append(at)
		var up := 0.0 if ActJuice.calm or one[0] != "you" else sin(_t * 0.08) * r * 0.15
		TalIcon.sign(self, at + Vector2(0, up), one[0], r)

