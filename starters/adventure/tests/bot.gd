extends RefCounted
## A plain player: walks the marks 1 2 3 ... of GameData.THINGS to the light, jumps where the ground is higher or water lies ahead, and fights whoever comes near.

var main: GameMain
var goals: Array[Vector3] = []
var steps: int = 0
var _still: int = 0
var _was: Vector3


func _init(m: GameMain) -> void:
	main = m
	for n in range(1, 10):
		for at: Vector3 in m.land.spots.get(str(n), []):
			goals.append(at)
	goals.append(m.light)


func think() -> Dictionary:
	steps += 1
	var hero := GameMain.hero
	var out := {"way": Vector2.ZERO, "jump": false, "cut": false, "dash": false}
	var foe: GameFoe = null
	for f: GameFoe in main.get_tree().get_nodes_in_group("foes"):
		if f.global_position.distance_to(hero.global_position) < 5.0 and (foe == null or f.global_position.distance_to(hero.global_position) < foe.global_position.distance_to(hero.global_position)):
			foe = f
	var to: Vector3 = goals[0]
	if foe != null and absf(foe.global_position.y - hero.global_position.y) < 0.8:
		var state: String = foe.state
		var far := foe.global_position.distance_to(hero.global_position)
		to = foe.global_position
		if state in ["lift", "strike"] and far < 3.0:
			to = hero.global_position * 2.0 - foe.global_position          # away from it
			out.dash = steps % 20 == 0
		elif far < 1.9:
			out.cut = steps % 12 < 3
			return out
	elif ((goals[0] - hero.global_position) * Vector3(1, 0, 1)).length() < 0.7:
		if goals.size() > 1:
			goals.pop_front()
		return out
	var way := ((to - hero.global_position) * Vector3(1, 0, 1)).normalized()
	var seen := Basis(Vector3.UP, GameCamera.yaw).inverse() * way
	out.way = Vector2(seen.x, seen.z)
	var next := hero.global_position + way * 1.0
	var h := GameLand.height(floori(next.x / GameData.TILE), floori(next.z / GameData.TILE))
	_still = _still + 1 if hero.global_position.distance_to(_was) < 0.02 else 0
	_was = hero.global_position
	out.jump = (h > hero.global_position.y + 0.3 or h < -1.0 or _still > 20) if hero.is_on_floor() else hero.velocity.y > 0.0
	if hero.is_on_floor() and steps % 9 == 0:
		out.jump = false                                          # it lets go in between, or no new jump begins
	return out
