extends SceneTree
## A town from a sentence. In the game:
##   godot --headless --fixed-fps 60 -s tools/place.gd -- "a snowy harbour village on a steep hill, with a lighthouse"      (or: tools/studio.gd -- place "...")
##   ... pick=2        the second of the three it shows          dice=40   throws forty times (24)          name="Otterwick"
## It throws many plans, measures them (tools/plan.gd: judge), keeps three that differ, builds each in gray boxes and sends the test walker round with all letters.
## Only one that was walked gets into game/town.json. The map of all three, with the way of the walker: shots/places.png. It can be looked at without a screen.

const SHOWN: int = 3
const APART: float = 0.45                # so many of the streets must differ
const PX: int = 14                       # of the map, for a square


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	var wish := ""
	var pick := 1
	var throws := 24
	var name_ := ""
	for word in OS.get_cmdline_user_args():
		if word.begins_with("pick="):
			pick = clampi(word.trim_prefix("pick=").to_int(), 1, SHOWN)
		elif word.begins_with("dice="):
			throws = clampi(word.trim_prefix("dice=").to_int(), SHOWN, 200)
		elif word.begins_with("name="):
			name_ = word.trim_prefix("name=")
		else:
			wish += (" " if wish != "" else "") + word
	if wish.strip_edges() == "":
		return _no("say what it is, for example: a small village by a river")
	var heard: Dictionary = load("res://tools/wish.gd").read(wish)
	print("I hear: %s%s" % [", ".join(heard.heard) if not heard.heard.is_empty() else "a town", ". I do not know: %s" % ", ".join(heard.strange) if not heard.strange.is_empty() else ""])
	var plan: Script = load("res://tools/plan.gd")
	var all: Array[Array] = []
	var lost := 0
	for dice in throws:
		var town: Dictionary = plan.new().make(heard, dice)
		var says: Dictionary = plan.judge(GameTown.new(town), GameData.CAMERA.high, GameData.CAMERA.far, GameData.CAMERA.wide) if not town.is_empty() else {"why": "no room"}
		if says.why == "":
			all.append([says, town])
		else:
			lost += 1
	all.sort_custom(func(a: Array, b: Array) -> bool: return a[0].all > b[0].all)
	print("%d plans, %d of them no good" % [throws, lost])
	var walked: Array[Array] = []
	for one: Array in all:
		if walked.all(func(o: Array) -> bool: return plan.apart(o[1], one[1]) > APART):
			var way := await _walk(one[1])
			if way.why != "":
				print("  thrown away after the walk: %s" % way.why)
				continue
			one[1].tour = snappedf(way.seconds, 0.1)
			walked.append(one + [way])
			print("  %d  %s  %s, walked in %.0f s, %d %% of it behind a house" % [walked.size(), one[1].name, ", ".join(["new ways", "in the picture", "landmark seen", "ups, downs, bridges"].map(func(w: String) -> String: return "%s %d %%" % [w, one[0][w] * 100])), way.seconds, way.hidden * 100])
		if walked.size() == SHOWN:
			break
	if walked.is_empty():
		return _no("nobody gets through any of them. Say it with other words, or dice=80")
	DirAccess.make_dir_absolute("res://shots")
	FileAccess.open("res://shots/.gdignore", FileAccess.WRITE)
	_map(walked).save_png("res://shots/places.png")
	var town: Dictionary = walked[mini(pick, walked.size()) - 1][1]
	if name_ != "":
		town.name = name_
	var file := FileAccess.open("res://game/town.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(town, "\t", false) + "\n")
	file.close()
	var got := {"houses": town.houses.size(), "letters": town.houses.filter(func(h: Dictionary) -> bool: return h.has("letter")).size()}
	for what: String in got:
		if heard[what] > 0 and heard[what] != got[what]:
			print("  you asked for %d %s, here are %d%s" % [heard[what], what, got[what], ": more do not fit" if heard[what] > got[what] else ": a town needs that many"])
	print("PLACE: number %d, %s, is in game/town.json. The three as a map: shots/places.png. Another one: the same words and pick=2" % [mini(pick, walked.size()), town.name])
	quit(0)


func _no(why: String) -> void:
	print("PLACE: " + why)
	quit(1)


## In gray boxes, with the body, the walls and the camera of the game.
func _walk(town: Dictionary) -> Dictionary:
	GameData.GRAY = true
	GameData.PLACE = "user://walk.json"
	town.tour = 200.0
	FileAccess.open(GameData.PLACE, FileAccess.WRITE).store_string(JSON.stringify(town))
	var game: GameMain = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	for i in 10:
		await physics_frame
	game.start()
	var bot: RefCounted = load("res://tests/bot.gd").new(game)
	GameMain.hero.control = bot.think
	var n := 0
	while n < 60 * 240 and game.mode == "play" and bot.stuck == "":
		await physics_frame
		n += 1
	var out := {"why": "" if game.mode == "won" and not GameMain.hero.did.has("wet") else bot.stuck if bot.stuck != "" else "it did not come back", "seconds": n / 60.0, "hidden": bot.hidden * 10.0 / maxi(n, 1), "track": bot.track}
	game.queue_free()
	await physics_frame
	await physics_frame
	return out


## Seen from above, beside each other: light is high, a red dot a letter, the dark line where the walker went.
func _map(towns: Array[Array]) -> Image:
	var gap := 12
	var wide := gap
	var high := 0
	for t in towns:
		wide += t[1].land[0].length() * PX + gap
		high = maxi(high, t[1].land.size() * PX + gap * 2)
	var out := Image.create(wide, high, false, Image.FORMAT_RGB8)
	out.fill(Color("#26162c"))
	var left := gap
	for t in towns:
		var place := GameTown.new(t[1])
		var season: Dictionary = GameData.SEASONS[t[1].season]
		for z in place.size.y:
			for x in place.size.x:
				var p := Vector2i(x, z)
				var s := place.sign_at(p)
				var c: Color = Color("#4f8fc0") if s == "~" else GameData.COLOURS.wood if s == "=" else (season.grass if place.floor_[z][x] == "." else season.way).darkened(0.26 - 0.08 * place.level(p))
				out.fill_rect(Rect2i(left + x * PX, gap + z * PX, PX, PX), c)
				if GameTown.UP.has(s):
					for i in range(1, PX, 4):
						out.fill_rect(Rect2i(left + x * PX + (i if s in "<>" else 0), gap + z * PX + (0 if s in "<>" else i), 2 if s in "<>" else PX, PX if s in "<>" else 2), Color("#8a8f9b"))
				var what: String = place.things[z][x]
				if what == "T":
					out.fill_rect(Rect2i(left + x * PX + 3, gap + z * PX + 3, PX - 6, PX - 6), season.leaf)
				elif what == "M":
					out.fill_rect(Rect2i(left + x * PX + 2, gap + z * PX + 2, PX * 2 - 4, PX * 2 - 4), Color("#ffe27a"))
				elif what in "WS":
					out.fill_rect(Rect2i(left + x * PX + 3, gap + z * PX + 3, PX - 6, PX - 6), GameData.COLOURS.stone)
		for h: Dictionary in place.houses:
			var r := Rect2i(left + h.x * PX + 1, gap + h.z * PX + 1, h.w * PX - 2, h.d * PX - 2)
			out.fill_rect(r, GameData.COLOURS.ink)
			out.fill_rect(r.grow(-2), GameData.ROOFS[h.roof])
			if h.get("letter", false) or h == place.post():
				out.fill_rect(Rect2i(r.get_center() - Vector2i(4, 4), Vector2i(8, 8)), GameData.COLOURS.letter if h == place.post() else GameData.COLOURS.hurt)
		var was := Vector2.INF
		for at: Vector2 in t[2].track:
			for i in 6:
				var q := was.lerp(at, i / 6.0) if was != Vector2.INF else at
				out.fill_rect(Rect2i(Vector2i(q * PX) + Vector2i(left - 1, gap - 1), Vector2i(2, 2)), GameData.COLOURS.ink)
			was = at
		left += place.size.x * PX + gap
	return out
