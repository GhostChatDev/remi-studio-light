extends "res://addons/MetroidvaniaSystem/Template/Scripts/MetSysGame.gd"
## The start for a game of rooms with Metroidvania System: one room at a time, a map of what was seen, things that stay taken, save and load. Yours now: change it.
## map.txt says where each room lies, settings.tres how large one screen is (in_game_cell_size). Two lines in map.txt for each screen:
##   [x,y,layer]                  and     right,down,left,up|||name of the room         1 a way out, 0 a wall, -1 the same room goes on
## A room is a scene when its name is the uid:// of its .tscn, else it is made from `rooms` below. 0, 0 is its top left corner.

const SaveManager = preload("res://addons/MetroidvaniaSystem/Template/Scripts/SaveManager.gd")
const RoomInstance = preload("res://addons/MetroidvaniaSystem/Nodes/RoomInstance.tscn")
const Once = preload("res://game/metroidvania_system/once.gd")

var rooms: Dictionary = {
	"first/hall": {"walls": [Rect2(0, 150, 320, 30), Rect2(0, 0, 10, 150), Rect2(0, 0, 320, 10), Rect2(310, 10, 10, 90)], "once": [Vector2(200, 140)]},
	"first/gallery": {"walls": [Rect2(0, 150, 400, 30), Rect2(480, 150, 160, 30), Rect2(0, 0, 640, 10), Rect2(0, 10, 10, 90), Rect2(630, 10, 10, 140)], "once": [Vector2(120, 140)]},
	"first/cellar": {"walls": [Rect2(0, 150, 320, 30), Rect2(0, 0, 80, 10), Rect2(160, 0, 160, 10), Rect2(0, 10, 10, 140), Rect2(310, 10, 10, 140)], "once": [Vector2(250, 140)]},
}


## Begins in this room, or where the file left off. `hero` is any Node2D that moves; he belongs beside the rooms, not into one.
func begin(hero: Node2D, room: String, at: Vector2, file: String = "") -> void:
	MetSys.reset_state()
	MetSys.set_save_data()
	var kept := SaveManager.new()
	if file != "" and FileAccess.file_exists(file):
		kept.load_from_text(file)                      # the map and all that was taken come back here
	set_player(hero)
	await load_room(kept.get_value("room", room))
	hero.position = kept.get_value("at", at)
	add_module("RoomTransitions.gd")                   # through a way out into the next room


func save(file: String) -> void:
	var kept := SaveManager.new()
	kept.set_value("room", MetSys.get_current_room_id())
	kept.set_value("at", player.position)
	kept.save_as_text(file)


## The add-on asks for a room by its name in map.txt.
func _load_room(called: String) -> Node:
	if not rooms.has(called):
		return super(called)
	var room := Node2D.new()
	room.scene_file_path = called                      # by this the add-on knows where the room lies and what its things are called
	for wall: Rect2 in rooms[called].walls:
		room.add_child(Wall.new(wall))
	var place := RoomInstance.instantiate()
	room.add_child(place)
	place.owner = room
	for i in rooms[called].once.size():
		var thing: Area2D = Once.new()
		thing.name = "Once%d" % i
		thing.position = rooms[called].once[i]
		room.add_child(thing)
		thing.owner = room                             # without an owner the add-on can not name it
	return room


class Wall extends StaticBody2D:
	var size: Vector2

	func _init(at: Rect2) -> void:
		position = at.position
		size = at.size
		var shape := CollisionShape2D.new()
		shape.shape = RectangleShape2D.new()
		(shape.shape as RectangleShape2D).size = size
		shape.position = size / 2.0
		add_child(shape)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("3d4663"))
