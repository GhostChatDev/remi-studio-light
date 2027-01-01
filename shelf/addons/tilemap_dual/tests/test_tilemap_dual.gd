extends TestKit
## The add-on TileMapDual with our start file: every tile shown is the one that its four neighbours ask for,
## a body stands on the painted cells, and a cell dug out or put in changes the picture and the wall.

const Rock = preload("res://game/tilemap_dual/rock.gd")
const CAVE: Array[String] = [
	"##############################",
	"#######........######......###",
	"####.............##.........##",
	"###.........................##",
	"##.....###................####",
	"##....#####......##.......####",
	"##...............###.......###",
	"###........................###",
	"##############################",
	"##############################"]

var ground: TileMapDual
var hero: CharacterBody2D


func run() -> void:
	ground = TileMapDual.new()
	ground.tile_set = Rock.tile_set()
	for y in CAVE.size():
		for x in CAVE[y].length():
			if CAVE[y][x] == "#":
				ground.set_cell(Vector2i(x, y), 0, Rock.FULL)
	root.add_child(ground)
	hero = Faller.new()
	hero.position = ground.map_to_local(Vector2i(8, 2))
	root.add_child(hero)
	await frames(60)
	_same("the cave")
	near(hero.position.y, 4 * 16 - 7, 0.3, "the body stands on the painted cells of row 4")
	var at := ground.local_to_map(hero.position)
	var y := hero.position.y
	for x in [-1, 0, 1]:
		ground.erase_cell(at + Vector2i(x, 1))
	await frames(40)
	check(hero.position.y > y + 15.0, "the ground is dug away: the body falls (%.1f px)" % (hero.position.y - y))
	_same("around the hole")
	ground.draw_cell(at + Vector2i(3, 0), 1)
	await frames(4)
	check(ground.get_cell_atlas_coords(at + Vector2i(3, 0)) == Rock.FULL, "draw_cell(cell, 1) fills")
	_same("with the new cell")
	seed(7)
	for i in 500:
		var cell := Vector2i(randi() % 30, randi() % 10)
		if randi() % 2 == 0:
			ground.set_cell(cell, 0, Rock.FULL)
		else:
			ground.erase_cell(cell)
	await frames(4)
	check(_same("500 random cells") == 16, "all 16 kinds of corners came up")
	hero.free()
	ground.free()
	await frames(2)


## Compares each tile that is shown with the one worked out here from the painted cells.
func _same(where: String) -> int:
	var shown: TileMapLayer = ground.get_child(0).get_child(0)
	var kinds := {}
	var wrong := 0
	for y in range(-1, 12):
		for x in range(-1, 32):
			var mask := 0
			for i in 4:
				mask += int(ground.get_cell_source_id(Vector2i(x - 1 + i % 2, y - 1 + i / 2)) >= 0) << i
			var got := shown.get_cell_atlas_coords(Vector2i(x, y))
			wrong += int(got != Rock.ORDER[mask] and not (mask == 0 and got == Vector2i(-1, -1)))
			kinds[mask] = true
	check(wrong == 0, "%s: %d tiles are shown, %d of them wrong" % [where, shown.get_used_cells().size(), wrong])
	return kinds.size()


class Faller extends CharacterBody2D:
	func _init() -> void:
		var shape := CollisionShape2D.new()
		shape.shape = RectangleShape2D.new()
		(shape.shape as RectangleShape2D).size = Vector2(10, 14)
		add_child(shape)

	func _physics_process(delta: float) -> void:
		velocity.y += 700.0 * delta
		move_and_slide()
