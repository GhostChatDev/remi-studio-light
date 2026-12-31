extends TestKit
## The weapons with magic: X in a dash is a blow of its own, down + V the greatest one, once in a while. The others have neither.

var game: GameMain
var hero: GameHero
var foes: Array = []
var began: Array[String] = []


func run() -> void:
	GameCast.alone = true
	TestYard.enter()
	GameMain.settings_file = "user://magic.cfg"
	var first := GameData.WEAPON
	GameCast.playing = ""                                  # an added hero has a weapon of his own; this is about GameData.WEAPON
	for id: String in ["storm", "star"]:
		await _open(id)
		check((hero.find_children("*", "GameMagic", true, false) as Array).size() == 1, "%s: one magic hangs on him" % id)
		await _press([[2, 8, ActInput.DASH | ActInput.RIGHT], [10, 13, ActInput.ATTACK | ActInput.RIGHT]], 90)
		check(began.has("rush"), "%s: X in a dash is his arrow of light (%s)" % [id, began])
		check(foes[1].hp < 500, "%s: it goes through who stands in the way, %d" % [id, 500 - foes[1].hp])
		check(hero.st == "stand", "%s: then he stands (%s)" % [id, hero.st])
		_place()
		await _press([[6, 9, ActInput.DOWN | ActInput.SHOOT], [2, 12, ActInput.DOWN]], 130)
		check(began == ["fury"], "%s: down + V is %s (%s)" % [id, GameArmory.FURIES[id], began])
		check(foes[0].hp < 500 and foes[1].hp < 500, "%s: it hits before and behind him, %d and %d" % [id, 500 - foes[0].hp, 500 - foes[1].hp])
		check(500 - foes[1].hp >= 12, "%s: and more than once (%d)" % [id, 500 - foes[1].hp])
		check(hero.st == "stand" and hero.fury_wait > 0, "%s: then he stands and has to rest (%s, %d)" % [id, hero.st, hero.fury_wait])
		_place()
		await _press([[6, 9, ActInput.DOWN | ActInput.SHOOT], [2, 12, ActInput.DOWN]], 60)
		check(not began.has("fury"), "%s: not again while he rests (%s)" % [id, began])
		hero.fury_wait = 0
		_place()
		await _press([[6, 9, ActInput.DOWN | ActInput.SHOOT], [2, 12, ActInput.DOWN]], 130)
		check(began.has("fury"), "%s: after his rest again" % id)
		await _close()
	await _open("saber")
	await _press([[2, 8, ActInput.DASH | ActInput.RIGHT], [10, 13, ActInput.ATTACK | ActInput.RIGHT]], 90)
	_place()
	await _press([[6, 9, ActInput.DOWN | ActInput.SHOOT], [2, 12, ActInput.DOWN]], 90)
	check(not began.has("rush") and not began.has("fury"), "steel has neither (%s)" % [began])
	await _close()
	for id: String in GameArmory.STYLES:
		check(GameArmory.FURIES.has(id) == GameArmory.STYLES[id].has("magic"), "%s: a name for the greatest blow, only with magic" % id)
	var painted: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://art/hero.json"))
	for clip: String in GameArmory.FURY:
		check(painted.clips.has(clip), "%s is painted" % clip)
	GameData.WEAPON = first


func _open(id: String) -> void:
	GameData.WEAPON = id
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await frames(20)
	game.start()
	hero = game.room.hero
	foes = (preload("foes.gd").at_least(game.room, 2) as Array).slice(0, 2)
	hero.attacked.connect(func(what: String) -> void: began.append(what))
	_place()


## One foe behind him, one before him, both alive and well, and what he did before is forgotten.
func _place() -> void:
	hero.place(preload("test_arts.gd").flat(game.room.map.spawn("P"), 230))
	hero.facing = 1
	hero.vel = Vector2.ZERO
	for i in 2:
		var foe: GameFoe = foes[i]
		foe.data = foe.data.merged({"hp": 500, "sight": -1, "weight": 9.0}, true)
		foe.hp = 500
		foe.place(hero.position + Vector2(-62 if i == 0 else 66, 0))
		foe.vel = Vector2.ZERO                                 # and not still flying from the blow before
		foe.st = "move"
	began.clear()


func _press(keys: Array, steps: int) -> void:
	var n := [0]
	hero.control = func() -> int:
		n[0] += 1
		for k: Array in keys:
			if n[0] >= k[0] and n[0] < k[1]:
				return k[2]
		return 0
	await frames(steps)


func _close() -> void:
	game.queue_free()
	await frames(2)
