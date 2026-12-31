extends TestKit
## What must stay true however the numbers of GameData and the signs of game/town.json change.

var game: GameMain
var hold := {"way": Vector2.ZERO, "jump": false, "talk": false, "run": false}


func run() -> void:
	GameMain.comfort_file = "user://test_rules_comfort.cfg"
	DirAccess.remove_absolute(GameMain.comfort_file)
	var place := GameTown.read(GameData.PLACE)
	for rows: Array in [place.land, place.floor_, place.things]:
		check(rows.size() == place.size.y and rows.all(func(r: String) -> bool: return r.length() == place.size.x), "land, floor and things have rows of one length")
	var seen := place.reach(place.start())
	for h: Dictionary in place.houses:
		check(seen.has(GameTown.door(h)), "one gets to the door of %s on foot" % h.who)
		check(place.squares(h).all(func(p: Vector2i) -> bool: return place.level(p) == place.level(GameTown.door(h))), "the house of %s stands even" % h.who)
	for h: Dictionary in place.houses:
		if h.has("plan"):
			_fits(h)
	check(not place.letters().is_empty() and not place.post().get("letter", false), "there are letters, and none for the post itself")
	check("".join(place.things).count("M") == 1, "one landmark")
	await _goes_in(place)
	await _strokes()
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await frames(30)
	for f in game.left:
		check(GameData.ROOFS.has(f.home.roof) and f.home.who in game.hint(f.home) and f.home.roof in game.hint(f.home), game.hint(f.home))
	game.start()
	var hero := GameMain.hero
	hero.control = func() -> Dictionary: return hold
	await frames(10)
	var ground := hero.position.y
	hold.jump = true
	var top := 0.0
	for i in 60:
		await physics_frame
		top = maxf(top, hero.position.y - ground)
	hold.jump = false
	check(absf(top - GameData.HERO.jump) < 0.15, "he jumps %.2f m, as written %.2f" % [top, GameData.HERO.jump])
	check(GameData.HERO.jump > GameTown.STEP * 1.1, "with a jump he gets up a step of the land: a short cut for who looks")
	await frames(30)
	var goal := game.left[0]
	hero.position = goal.position + Vector3(0, 0.1, 1.0)
	await frames(10)
	hold.talk = true
	await frames(3)
	hold.talk = false
	check(goal.got and not goal in game.left and hero.coins == 1 and goal.home.who in game.said, "he hands a letter over: %s" % game.said)
	await frames(3)
	hold.talk = true
	await frames(3)
	hold.talk = false
	check(hero.coins == 1, "nobody gets the same letter twice")
	for f in game.land.folk:
		if f.home.is_empty():
			hero.position = f.position + Vector3(0, 0.1, 1.2)
			await frames(10)
			hold.talk = true
			await frames(3)
			hold.talk = false
			check("roof" in game.said, "who knows the way says it: %s" % game.said)
			break
	var from := Vector3(hero.position)
	for z in place.size.y:
		var x: int = (place.land[z] as String).find("~")
		if x >= 0 and z > 0:
			hero.position = Vector3((x + 0.5) * GameTown.T, 0.0, (z + 0.5) * GameTown.T)
			await frames(20)
			check(hero.did.has("wet") and hero.position.distance_to(from) < 2.0, "out of the water he stands where he stood")
			break
	GameComfort.easy = true
	var clock := game.clock
	await frames(20)
	check(game.clock == clock, "easy: the night waits")
	GameComfort.easy = false
	for clip: String in ["idle", "run", "jump", "fall", "lift_light"]:
		check(hero.moves.has_animation(clip), "the hero has the move %s" % clip)
	check(hero.model.find_children("arm_*", "MeshInstance3D", true, false).is_empty(), "nobody in this town carries a blade")
	game.queue_free()


## A house with a plan of its own is a house, and it is no larger than its squares.
func _fits(h: Dictionary) -> void:
	var plan := HomPlan.read(FileAccess.get_file_as_string(h.plan))
	check(plan.problems().is_empty(), "the plan of %s is a house %s" % [h.who, plan.problems()])
	var squares := Vector2(h.d, h.w) if h.face != "s" else Vector2(h.w, h.d)
	check(Vector2(plan.size - Vector2i.ONE) * plan.cell <= squares * GameTown.T, "it has room on its squares")
	check(plan.doors().any(func(p: Vector2i) -> bool: return p.y == plan.size.y - 1), "its front door is in its lowest wall")


## The post gets a plan here: he walks in by the door and the roof goes.
func _goes_in(place: GameTown) -> void:
	var town: Dictionary = place.data.duplicate(true)
	var file := FileAccess.open("user://hut.txt", FileAccess.WRITE)
	file.store_string("cell 0.9\n#W###\n#   #\n#   #\n##D##\n" if town.houses[0].face == "s" and int(town.houses[0].w) % 2 else "cell 0.9\n#W###\n#   #\n#   #\n#D###\n")
	file.close()
	town.houses[0].plan = "user://hut.txt"
	FileAccess.open("user://with_plan.json", FileAccess.WRITE).store_string(JSON.stringify(town))
	var was := GameData.PLACE
	GameData.PLACE = "user://with_plan.json"
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await frames(30)
	_fits(town.houses[0])
	game.start()
	var hero := GameMain.hero
	var out: Vector2i = GameTown.FACE[town.houses[0].face]
	var goal := hero.position - Vector3(out.x, 0, out.y) * 2.6
	hero.control = func() -> Dictionary: return hold.merged({"way": Vector2(goal.x - hero.position.x, goal.z - hero.position.z).limit_length(1.0)}, true)
	await frames(90)
	var home: HomHouse = game.land.find_children("*", "HomHouse", true, false)[0]
	check(home.holds(hero.global_position) and not home.top.visible, "he goes into the house with a plan, and the roof goes away")
	GameData.PLACE = was
	game.queue_free()
	await frames(3)

## The switch for brush strokes does what it says: off nothing lies over the picture, on one coat does.
func _strokes() -> void:
	for on: bool in [false, true]:
		GameData.STROKES = on
		var one: Node = load("res://game/main.tscn").instantiate()
		root.add_child(one)
		await frames(3)
		var coats := one.find_children("*", "ColorRect", true, false).filter(func(c: ColorRect) -> bool:
			return c.material is ShaderMaterial and (c.material as ShaderMaterial).shader.resource_path.ends_with("strokes.gdshader"))
		check(coats.size() == int(on), "brush strokes %s: %d coat over the picture" % ["on" if on else "off", coats.size()])
		one.queue_free()
		await frames(3)
	GameData.STROKES = false
