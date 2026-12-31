extends TestKit
## Down + X: each weapon has a blow of its own. It hits whoever stands near, what it sends off hits whoever stands far, and it ends.

var game: GameMain


func run() -> void:
	GameCast.alone = true
	TestYard.enter()
	GameMain.settings_file = "user://signs.cfg"
	var first := GameData.WEAPON
	for id: String in GameArmory.STYLES:
		check(GameArmory.SIGNS.has(id), "%s has a blow of its own" % id)
		GameData.WEAPON = id
		await _try(id)
	GameData.WEAPON = first
	var heard := {}
	for id: String in GameArmory.STYLES:
		var words := ""
		for w in 4:
			for event: String in ["swing", "hit"]:
				words += SndLayers.line(event, {"weight": w + 1, "material": "wood"}, GameArmory.SOUNDS[id]) + "/"
		for layer: String in words.replace("/", "|").split("|", false):
			var part := layer.strip_edges().get_slice(" ", 0)
			check(part == "" or not SndLayers._streams(part).is_empty(), "%s: the kit has the part %s" % [id, part]) if SndLayers._streams(part).is_empty() else null
		heard[words] = id
	check(heard.size() == GameArmory.STYLES.size(), "no two weapons sound alike (%d of %d)" % [heard.size(), GameArmory.STYLES.size()])


func _try(id: String) -> void:
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await frames(20)
	game.start()
	var hero := game.room.hero
	var far: bool = GameArmory.SIGNS[id].has("wave")
	var foes: Array = preload("foes.gd").at_least(game.room, 2)
	for i in 2:
		var foe: GameFoe = foes[i]
		foe.data = foe.data.merged({"hp": 500, "sight": -1, "weight": 9.0}, true)
		foe.hp = 500
		foe.place(hero.position + Vector2(64 if i == 0 else 205, 0))
	hero.facing = 1
	var began := [""]
	hero.attacked.connect(func(what: String) -> void: began[0] = what)
	var n := [0]
	hero.control = func() -> int:
		n[0] += 1
		return ActInput.DOWN | (ActInput.ATTACK if n[0] in [8, 9] else 0) if n[0] < 12 else 0
	for i in 200:
		await physics_frame
	check(began[0] == "sign", "%s: down + X is %s (%s)" % [id, GameArmory.SIGNS[id].call, began[0]])
	check(foes[0].hp < 500, "%s: near it takes %d" % [id, 500 - foes[0].hp])
	check(not far or foes[1].hp < 500, "%s: far away it takes %d" % [id, 500 - foes[1].hp])
	check(hero.st == "stand" and game.room.find_children("*", "GameWave", true, false).is_empty(), "%s: then he stands, and nothing is left of it (%s)" % [id, hero.st])
	game.queue_free()
	await frames(2)
