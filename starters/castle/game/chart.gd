class_name GameChart
extends Node2D
## The map in the corner of the picture: the rooms he has seen, the one he is in, a seat, the light. What he has not seen is not there. Beside it the skills he has.

const CELL: Vector2 = Vector2(11, 7)   # px of one cell of GameHalls.CELL
const EDGE: Vector2 = Vector2(8, 28)   # px from the upper right corner of the picture

var castle: GameCastle


func _init(of: GameCastle) -> void:
	castle = of
	z_index = 80
	process_physics_priority = 210     # after the camera


func _physics_process(_delta: float) -> void:
	visible = castle.teaches
	position = castle.camera.position
	queue_redraw()


## Where a place of the castle lies on the map, in px from its corner.
func spot(at: Vector2) -> Vector2:
	return at / (Vector2(GameHalls.CELL) * castle.map.tile) * CELL


func _draw() -> void:
	var all := castle.map.area().size
	var size := spot(Vector2(all))
	if castle.camera.rooms.size() < 2:                      # one room needs no map
		return
	var corner := (Vector2(castle.camera.size.x - size.x - EDGE.x, EDGE.y)).round()
	var col := GameData.COLOURS
	draw_rect(Rect2(corner - Vector2(3, 3), size + Vector2(6, 6)), Color(col.line, 0.55))
	for i: int in castle.seen:
		var room := castle.camera.rooms[i]
		var r := Rect2(corner + spot(Vector2(room.position)), spot(Vector2(room.size)) - Vector2(1, 1))
		draw_rect(r, Color.WHITE if i == castle.camera.room and castle.clock / 24 % 2 == 0 else GameHalls.BANNERS[i % GameHalls.BANNERS.size()].colour)
		draw_rect(r.grow(-1.0), Color(col.line, 0.8))
	for thing: Array in castle.seats.map(func(at: Vector2) -> Array: return [at, Color("#e8697a")]) + [[castle.goal, col.goal]]:
		var in_ := castle.camera.rooms.find_custom(func(r: Rect2i) -> bool: return r.has_point(Vector2i(thing[0]) - Vector2i(0, 4)))
		if castle.seen.has(in_):
			draw_rect(Rect2((corner + spot(thing[0] - Vector2(0, 30))).round() - Vector2(1, 1), Vector2(3, 3)), thing[1])
	var him := (corner + spot(castle.hero.middle())).round()
	draw_rect(Rect2(him - Vector2(1, 1), Vector2(2, 2)), Color.WHITE)
	var x := corner.x - 14.0
	for letter: String in (castle.hero as GameClimber).skills:
		GameCastle.sign_of(self, GameHalls.SKILLS[letter].sign, Vector2(x, corner.y + 6), GameHalls.SKILLS[letter].colour, 1.0)
		x -= 14.0
