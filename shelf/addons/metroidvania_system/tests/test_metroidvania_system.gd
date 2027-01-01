extends TestKit
## The add-on Metroidvania System with our start file: a body walks through two rooms made by code and falls into one that is a scene;
## the map learns what he saw, what he took stays taken after save and load. It brings its own rooms and its own map, so yours may change.
## A -s test is read before autoloads exist: the add-on and house.gd only by path, never by a name.

const FILE: String = "user://test_house.sav"
const ROOMS: Dictionary = {
	"try/hall": {"walls": [Rect2(0, 150, 320, 30), Rect2(0, 0, 10, 150)], "once": [Vector2(200, 140)]},
	"try/gallery": {"walls": [Rect2(0, 150, 400, 30), Rect2(480, 150, 160, 30)], "once": [Vector2(120, 140), Vector2(560, 140)]},
}

var met: Node
var house: Node
var hero: Walker
var told: Array[Vector3i] = []


func run() -> void:
	met = root.get_node("MetSys")
	met.settings.in_game_cell_size = Vector2(320, 180)
	met.load_map_data("res://tests/metroidvania_system/map.txt")
	met.cell_changed.connect(func(cell: Vector3i) -> void: told.append(cell))
	DirAccess.remove_absolute(FILE)
	await _begin()
	check(met.get_current_room_id() == "try/hall" and _seen() == "200/..0", "he begins in the hall, only its screen is on the map: " + _seen())
	await _walk(1, "try/gallery", 200)
	check(met.get_current_room_id() == "try/gallery" and _seen() == "220/..0", "through the right door: " + _seen())
	near(hero.position.y, 140.0, 0.5, "he still stands on the floor (y)")
	check(met.is_object_id_stored("hall/./Once0") and met.is_object_id_stored("gallery/./Once0") and not met.is_object_id_stored("gallery/./Once1"), "two things taken, the one behind the hole not")
	await _walk(1, "uid://ccellaroneab", 0)
	await frames(60)
	check(_seen() == "222/..2" and hero.is_on_floor(), "down the hole into the cellar, which is a scene: " + _seen())
	check(told == ([Vector3i(0, 0, 0), Vector3i(1, 0, 0), Vector3i(2, 0, 0), Vector3i(2, 1, 0)] as Array[Vector3i]), "each new screen is told once: %s" % [told])
	house.save(FILE)
	var at := hero.position
	await _end()
	met.reset_state()
	met.set_save_data()
	check(not met.is_object_id_stored("hall/./Once0"), "a new game knows nothing")
	await _begin(FILE)
	check(met.get_current_room_id() == "uid://ccellaroneab" and hero.position.distance_to(at) < 3.0 and _seen() == "222/..2", "loaded: same room, place and map")
	check(met.is_object_id_stored("gallery/./Once0") and house.map.get_node_or_null("Coin") != null, "taken things stay taken, the others are there")
	await _walk(1, "uid://ccellaroneab", 255)
	check(met.is_object_id_stored("cellar/./Coin"), "a thing in a scene is taken the same way")
	await _map()
	await _end()
	DirAccess.remove_absolute(FILE)


func _map() -> void:
	var map: Control = load("res://addons/MetroidvaniaSystem/Template/Nodes/Minimap.tscn").instantiate()
	map.area = Vector2i(5, 3)
	map.display_player_location = true
	root.add_child(map)
	await frames(3)
	check(map.size.x > 0.0 and map.get_node("Drawer").get_child_count() == 1, "the little map stands in the tree with his sign, without an error")
	map.queue_free()


func _begin(file: String = "") -> void:
	house = load("res://game/metroidvania_system/house.gd").new()
	house.rooms = ROOMS
	root.add_child(house)
	hero = Walker.new()
	house.add_child(hero)
	await house.begin(hero, "try/hall", Vector2(40, 130), file)
	await frames(30)


func _end() -> void:
	house.queue_free()
	await frames(3)


## Walks until he is in this room at this x.
func _walk(way: int, room: String, x: float) -> void:
	hero.way = way
	for i in 900:
		await physics_frame
		if met.get_current_room_id() == room and hero.position.x >= x:
			break
	hero.way = 0


## The screens of the map: 0 not seen, 2 seen, a point where there is none.
func _seen() -> String:
	var out := ""
	for i in 6:
		var cell := Vector3i(i % 3, i / 3, 0)
		out += ("/" if i == 3 else "") + ("." if met.map_data.get_cell_at(cell) == null else str(met.save_data.is_cell_discovered(cell)))
	return out


class Walker extends CharacterBody2D:
	var way: int = 0

	func _init() -> void:
		var shape := CollisionShape2D.new()
		shape.shape = RectangleShape2D.new()
		(shape.shape as RectangleShape2D).size = Vector2(12, 20)
		add_child(shape)

	func _physics_process(delta: float) -> void:
		velocity.x = way * 120.0
		velocity.y += 700.0 * delta
		move_and_slide()
