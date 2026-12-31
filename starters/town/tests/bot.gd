extends RefCounted
## The test walker: it only walks, it never jumps. It takes the way of GameTown.path to the nearest letter, hands it over, goes on, and back to the post.

var main: GameMain
var steps: int = 0
var track: PackedVector2Array = []       # where it was, for the map
var hidden: int = 0                      # steps in which a house stood before it
var stuck: String = ""
var _way: Array[Vector2i] = []
var _to: Vector2i = Vector2i(-1, -1)
var _still: int = 0
var _was: Vector3


func _init(m: GameMain) -> void:
	main = m


func think() -> Dictionary:
	steps += 1
	var hero := GameMain.hero
	var out := {"way": Vector2.ZERO, "jump": false, "talk": false, "run": false}
	var here := GameTown.square(hero.global_position)
	var place := main.place
	if steps % 10 == 0:
		track.append(Vector2(hero.global_position.x, hero.global_position.z) / GameTown.T)
		var eye := main.get_viewport().get_camera_3d() as GameCamera
		hidden += int(eye != null and eye.hidden())
	var goal := place.start()
	if not main.left.is_empty():
		var best := 99999
		for f in main.left:
			var door := GameTown.door(f.home)
			var far := place.path(here, door).size()
			if steps % 30 == 1 or door == _to:
				if far > 0 and far < best:
					best = far
					goal = door
		if best == 99999:
			goal = _to
	if hero.near() != null and hero.near() in main.left and steps % 8 < 3:
		out.talk = true
	if goal != _to:
		_to = goal
		_way = place.path(here, goal)
		if _way.is_empty():
			stuck = "no way from %s to %s" % [here, goal]
	while not _way.is_empty() and (Vector2(hero.global_position.x, hero.global_position.z) / GameTown.T - Vector2(_way[0]) - Vector2(0.5, 0.5)).length() < 0.22:
		_way.pop_front()
	if _way.is_empty():
		return out
	var way := (Vector2(_way[0]) + Vector2(0.5, 0.5)) * GameTown.T - Vector2(hero.global_position.x, hero.global_position.z)
	var seen := Basis(Vector3.UP, GameCamera.yaw).inverse() * Vector3(way.x, 0, way.y).normalized()
	out.way = Vector2(seen.x, seen.z)
	_still = _still + 1 if hero.global_position.distance_to(_was) < 0.01 else 0
	_was = hero.global_position
	if _still > 90 and stuck == "":
		stuck = "it stands at %s before %s" % [here, _way[0]]
	return out
