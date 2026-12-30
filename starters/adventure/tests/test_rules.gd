extends TestKit
## What must stay true however the numbers of GameData change.

var game: GameMain
var hold := {"way": Vector2.ZERO, "jump": false, "cut": false, "dash": false}


func run() -> void:
	for isle: String in GameData.ISLES:
		var one: Dictionary = GameData.ISLES[isle]
		check(one.land.size() == one.things.size(), "%s: land and things have the same rows" % isle)
		for z in one.land.size():
			check(one.land[z].length() == one.land[0].length() and one.things[z].length() == one.land[0].length(), "%s: row %d is as long as the others" % [isle, z])
			for x in one.things[z].length():
				check(one.things[z][x] == "." or one.land[z][x] != "~", "%s: %s stands on ground, not in the water (%d, %d)" % [isle, one.things[z][x], x, z]) if one.things[z][x] != "." and one.land[z][x] == "~" else null
	game = load("res://game/main.tscn").instantiate()
	game.no_stop = true
	root.add_child(game)
	await frames(30)
	for sign: String in game.land.spots:
		check(game.land.spots[sign].all(func(p: Vector3) -> bool: return p.y > -1.0), "%s stands on ground, not in the water" % sign)
	check(game.land.spots.P.size() == 1 and game.land.spots.G.size() == 1, "one hero, one light")
	check(not GameData.AIR and game.land.find_children("*", "GameAir", true, false).is_empty(), "no shafts of light and no mirror as long as AIR is false")
	var eye := Transform3D(Basis.from_euler(Vector3(-0.4, 0.7, 0)), Vector3(2, 5, 3))
	var under := GameAir.turned(eye, 1.0)
	var spot := Vector3(-4, 3.5, -9)
	var above := eye.affine_inverse() * spot
	var below := under.affine_inverse() * Vector3(spot.x, 2.0 - spot.y, spot.z)
	check(below.is_equal_approx(Vector3(-above.x, above.y, above.z)), "the camera under the sea sees what is mirrored at the same place, left for right")
	game.start()
	var hero := GameMain.hero
	hero.control = func() -> Dictionary: return hold
	for f: Node in get_nodes_in_group("foes"):
		f.queue_free()
	await frames(20)
	var ground := hero.position.y
	hold = hold.merged({"jump": true}, true)
	var top := 0.0
	for i in 60:
		await physics_frame
		top = maxf(top, hero.position.y - ground)
	check(absf(top - GameData.HERO.jump) < 0.15, "he jumps %.2f m, as written %.2f" % [top, GameData.HERO.jump])
	check(GameData.HERO.jump > GameData.STEP * 1.3, "a step of the land is less than a jump")
	hold = hold.merged({"jump": false}, true)
	await frames(40)
	hold = hold.merged({"way": Vector2(1, 0)}, true)
	var from := hero.position
	await frames(60)
	check(hero.position.distance_to(from) > GameData.HERO.speed * 0.75, "in a second he runs %.1f m" % hero.position.distance_to(from))
	hold = hold.merged({"way": Vector2.ZERO}, true)
	await frames(30)
	check(hero.velocity.length() < 0.2, "and stands when the stick is let go")
	for clip: String in ["idle", "run", "jump", "fall", "land", "dash", "hurt", "flung_down"] + GameData.BLOWS.map(func(b: Dictionary) -> String: return b.clip):
		check(hero.moves.has_animation(clip), "the hero has the move %s" % clip)
	hero.hp = 1
	hero._safe = 0.0
	hero.hurt(1, hero.position + Vector3.RIGHT, 3.0)
	await frames(100)
	check(game.mode == "lost", "without hearts the game is over")
	game.queue_free()
