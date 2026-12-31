extends TestKit
## Whoever was added with `foe` or `hero` (game/cast.gd) can be played: every picture there on the same feet, only colours of its list, in the room, a foe warns
## before it strikes and can be beaten, a hero can move, strike and be chosen on the title.


func run() -> void:
	GameMain.settings_file = "user://test_cast.cfg"
	var foes: Dictionary = GameCast.of("foes")
	var heroes: Dictionary = GameCast.of("heroes")
	if foes.is_empty() and heroes.is_empty():
		check(true, "nobody was added yet")
		return
	for who: String in foes.keys() + heroes.keys():
		var like := "foe" if foes.has(who) else "hero"
		var art := SprSheet.open("res://art/" + who)
		if heroes.get(who, {}).get("holds", false):
			_drawn_elsewhere(who, art)
			continue
		check(art.problems.is_empty() and FileAccess.get_file_as_string("res://art/%s.json" % who) == FileAccess.get_file_as_string("res://art/%s.json" % like),
			"%s has every picture of the %s, on the same feet (the same art/%s.json) %s" % [who, like, like, art.problems])
		var palette: Array = (foes if like == "foe" else heroes)[who].get("palette", [])
		var picture := Image.load_from_file(ProjectSettings.globalize_path("res://art/%s.png" % who))
		picture.convert(Image.FORMAT_RGBA8)
		var strange := {}
		var seen := {}
		for y in range(0, picture.get_height(), 3):
			for x in range(0, picture.get_width(), 3):
				var c := picture.get_pixel(x, y)
				if c.a > 0.0 and not seen.has(c):
					seen[c] = true
					if not "#" + c.to_html(false) in palette:
						strange[c.to_html(false)] = true
		check(not palette.is_empty() and strange.is_empty(), "%s: every colour is on its list in game/cast.json %s" % [who, strange.keys()])
	var game: GameMain = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	for who: String in foes:
		game.start()
		await frames(5)
		var found: Array = game.room.foes.filter(func(f: GameFoe) -> bool: return f.get_meta("who") == who)
		check(found.size() == 1, "%s stands in the room" % who)
		if found.is_empty():
			continue
		var foe: GameFoe = found[0]
		var warn: int = foe.data.pattern.get("warn", 0)
		check(warn >= 15, "%s warns before it strikes: %d steps, at least 15" % [who, warn])
		check(not ActWorld.solid(Rect2i(Vector2i(foe.position) - Vector2i(2, 4), Vector2i(4, 2))), "%s does not stand in a wall" % who)
		foe.take({"damage": 999, "dir": foe.facing, "weight": 3})
		await frames(90)
		check(not is_instance_valid(foe) or foe.st == "dead", "%s can be beaten" % who)
	for who: String in heroes:
		GameCast.playing = who
		game.build()
		game.start()
		await frames(5)
		var hero := game.room.hero
		var held: Array[int] = [ActInput.RIGHT]
		hero.control = func() -> int: return held[0]
		var from := hero.position.x
		await frames(30)
		held[0] = ActInput.ATTACK
		var struck := false
		for i in 30:
			await frames(1)
			struck = struck or hero.st == "attack"
		check(hero.position.x > from and struck and hero.arm.id == heroes[who].weapon, "%s runs, strikes and holds the %s" % [who, heroes[who].weapon])
	GameCast.playing = ""


## He was not made from the pictures of the first hero (tools/comet.gd): so each clip and phase of that one is looked for, on the ground, of his height.
func _drawn_elsewhere(who: String, art: SprSheet) -> void:
	var like := SprSheet.open("res://art/hero")
	var gone: Array[String] = []
	var floats: Array[String] = []
	for clip: String in like.clips:
		for phase: String in like.clips[clip]:
			if not art.has(clip, phase):
				gone.append(clip + " " + phase)
				continue
			for n: Array in art.clips[clip][phase]:
				if absf(n[5] - n[3]) > (10.0 if clip == "run" else 3.0) * art.grain:      # in a run both feet leave the ground
					floats.append(clip + " " + phase)
	check(art.problems.is_empty() and gone.is_empty(), "%s has a picture for every clip %s %s" % [who, gone, art.problems])
	check(floats.is_empty(), "%s stands on the ground in all of them %s" % [who, floats])
	var tall := float(art.clips.idle.loop[0][3]) / art.grain
	check(absf(art.height_px - GameData.feel().size.y) < GameData.feel().size.y * 0.35 and tall < art.height_px * 1.45, "%s is about as tall as the rules want: %d px for %d" % [who, art.height_px, GameData.feel().size.y])
	var reach := func(phase: String) -> float: return art.points("sword_1", phase, 0.99 if phase == "startup" else 0.0).tip.x
	check(reach.call("active") > reach.call("startup") + art.height_px * 0.25, "%s: at the contact the blade is far ahead of the wind-up: %.0f and %.0f px" % [who, reach.call("active"), reach.call("startup")])
