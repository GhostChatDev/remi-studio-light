class_name GameGuest
extends RefCounted
## Makes a body from elsewhere fit for this game: one of Comet Kit (make_hero), of another program, of your own. Ours pass through unchanged.
##   var model := GameGuest.fit(scene.instantiate(), 1.6)
## It looks to +x afterwards and is so many metres tall, and every move the game asks for is there: idle, walk and strike are enough, LACKS says what stands in.
## One who can fight (jab, cross, kick, hit: a low poly person of Comet Kit) does his three blows with those and is hurt with his own hit.
## Colours painted on the corners of a mesh instead of in materials are read by toon.gd.

## move -> what stands in for it, the first that is there. ":up" plays it backwards.
const LACKS: Dictionary = {
	"idle": ["stand", "walk"], "walk": ["run", "idle"], "run": ["walk", "idle"], "strike": ["attack", "sword_1", "idle"], "jump": ["walk", "idle"], "fall": ["jump", "idle"], "land": ["idle"],
	"dash": ["run"], "hurt": ["hit", "idle"], "flung_down": ["die", "death", "hurt"], "lift_light": ["win", "cheer", "idle"],
	"sword_1": ["jab", "strike"], "sword_2": ["cross", "strike:up", "strike"], "sword_3": ["kick", "strike"]}
const LONG: Dictionary = {"sword_1": 0.42, "sword_2": 0.42, "sword_3": 0.62, "land": 0.2, "jump": 0.4, "fall": 0.5}      # seconds
const CONTACT: Dictionary = {"sword_1": 0.30, "sword_2": 0.30, "sword_3": 0.42}      # where in the move the blow has to land: just behind `hit` of BLOWS
const LOOPS: Array[String] = ["idle", "walk", "run", "fall", "crouch"]
const NEAR: float = 0.15                 # so far from the wanted height is left as it is


static func fit(body: Node3D, high: float) -> Node3D:
	var players := body.find_children("*", "AnimationPlayer", true, false)
	var ours: bool = not players.is_empty() and ["idle", "run", "hurt", "flung_down", "sword_3"].all(func(m: String) -> bool: return (players[0] as AnimationPlayer).has_animation(m)) and not players[0].has_animation("strike")
	if ours:
		return body
	var player: AnimationPlayer = players[0] if not players.is_empty() else _still(body)
	_moves(player)
	var box := _box(body, player)
	var out := Node3D.new()                              # the game turns and stretches this one
	out.name = "guest"
	out.add_child(body)
	if box.size.y > 0.01 and absf(box.size.y / high - 1.0) > NEAR:
		body.scale *= high / box.size.y
	if box.size.x > box.size.z:                          # broader to its sides than deep: it looks along z, as most programs make them
		body.rotation.y += PI * 0.5
	body.position.y -= box.position.y * body.scale.y
	return out


## Who has no moves at all stands.
static func _still(body: Node3D) -> AnimationPlayer:
	var player := AnimationPlayer.new()
	body.add_child(player)
	var all := AnimationLibrary.new()
	var idle := Animation.new()
	idle.length = 1.0
	all.add_animation("idle", idle)
	player.add_animation_library("", all)
	return player


static func _moves(player: AnimationPlayer) -> void:
	var all: AnimationLibrary = player.get_animation_library("").duplicate()      # the scene in the memory stays as it is
	player.remove_animation_library("")
	player.add_animation_library("", all)
	for turn in 2:                                       # twice: what stands in may itself have been missing
		for move: String in LACKS:
			if all.has_animation(move):
				continue
			for other: String in LACKS[move]:
				var name := other.get_slice(":", 0)
				if all.has_animation(name):
					all.add_animation(move, _like(all.get_animation(name), move, other.ends_with(":up")))
					break
	for move: String in all.get_animation_list():
		if move in LOOPS:
			var one: Animation = all.get_animation(move).duplicate()
			one.loop_mode = Animation.LOOP_LINEAR
			all.remove_animation(move)
			all.add_animation(move, one)


## The same move under another name: as long as the game wants it, and a blow lands when the rules say so.
static func _like(from: Animation, move: String, back: bool) -> Animation:
	var out: Animation = from.duplicate(true)
	out.loop_mode = Animation.LOOP_NONE
	var long: float = LONG.get(move, from.length)
	var lands := _contact(from) if CONTACT.has(move) else 0.5
	if back:
		lands = 1.0 - lands
	var wanted: float = CONTACT.get(move, 0.5)
	var place := func(t: float) -> float:
		var u := clampf(t / maxf(from.length, 0.001), 0.0, 1.0)
		u = 1.0 - u if back else u
		return long * (u / lands * wanted if u < lands else wanted + (u - lands) / maxf(1.0 - lands, 0.001) * (1.0 - wanted))
	for track in out.get_track_count():
		var keys: Array[Array] = []
		for k in out.track_get_key_count(track):
			keys.append([place.call(out.track_get_key_time(track, k)), out.track_get_key_value(track, k)])
		for k in range(out.track_get_key_count(track) - 1, -1, -1):
			out.track_remove_key(track, k)
		for key in keys:
			out.track_insert_key(track, key[0], key[1])
	out.length = long
	return out


## Where in a strike the blow lands, 0 to 1: at the end of the stretch in which everything turns fastest.
static func _contact(move: Animation) -> float:
	const PARTS: int = 40
	var fast: Array[float] = []
	for i in PARTS:
		var sum := 0.0
		for track in move.get_track_count():
			if move.track_get_type(track) == Animation.TYPE_ROTATION_3D and move.track_get_key_count(track) > 0:
				sum += move.rotation_track_interpolate(track, move.length * i / PARTS).angle_to(move.rotation_track_interpolate(track, move.length * (i + 1) / PARTS))
		fast.append(sum)
	var most: float = fast.max()
	if most < 0.01:
		return 0.5
	var at := fast.find(most)
	while at < PARTS - 2 and fast[at + 1] > most * 0.4:
		at += 1
	return clampf(float(at + 1) / PARTS, 0.15, 0.85)


## The box round him as he stands, in metres.
static func _box(body: Node3D, player: AnimationPlayer) -> AABB:
	var out := AABB()
	for m: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		var here := m.transform
		var up := m.get_parent()
		while up is Node3D and up != body and up != null:
			here = (up as Node3D).transform * here
			up = up.get_parent()
		var box: AABB = body.transform * here * m.get_aabb() if m.skin == null else body.transform * m.get_aabb()
		out = box if out.size == Vector3.ZERO else out.merge(box)
	return out
