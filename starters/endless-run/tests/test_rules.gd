extends TestKit
## What must stay true however the numbers in GameData change: he runs by himself, as fast as written, and nothing on the way is unfair.
## Whoever draws a piece of the way sees here whether it can be run, slowly at the beginning and as fast as it ever gets.
## Pictures, blows, the place and the menu: test_base.gd. From the title to the end of a run: test_play.gd.

## True: speed and jump come from the sliders of Remi Studio, not from here. Then a plain bot that gets hurt is told, not red. A piece where he gets stuck is red all the same.
const OWN_FEEL: bool = false

var game: GameMain
var room: GameRun
var hero: GameRunner
var held: int = 0


## A way of one piece only, as fast as it is after so many metres.
class Practice extends GameRun:
	static var which: int = 0
	static var after: int = 0

	class Track extends GameTrack:
		func _pick(_level: int) -> int:
			_done += 1
			return Practice.which

	class Runner extends GameRunner:
		func metres() -> int:
			return super() + Practice.after

	func _init() -> void:
		track = Track.new(1)
		track.long = after
		super()

	func _who() -> GameHero:
		return Runner.new()


func run() -> void:
	GameMain.settings_file = "user://test_rules.cfg"
	GameRun.number = 1
	_clean()
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	_data()
	_track()
	await _runs()
	await _hints()
	await _hearts()
	await _best()
	game.free()
	await _pieces()
	await _stumbles()
	await _falls()
	await _dark()
	_clean()


func _clean() -> void:
	GameRun.best = -1
	GameRun.knows = {}
	for file: String in [GameMain.settings_file, GameRun._file()]:
		DirAccess.remove_absolute(file)


## A new run, the buttons in `held`.
func _again() -> void:
	held = 0
	game.start()
	room = game.room
	hero = room.hero
	hero.control = func() -> int: return held
	await frames(5)


func _data() -> void:
	check(GameTrack.problems().is_empty(), "every piece of the way is whole %s" % [GameTrack.problems()])
	check(GameData.feel().problems().is_empty(), "every blow is whole and every name in the chains exists %s" % [GameData.feel().problems()])
	check(GameData.HERO.specials.keys().all(func(key: String) -> bool: return key in ActHands.SPECIAL), "specials: only %s are buttons" % [ActHands.SPECIAL.keys()])
	check(GameRoad.HIGH * GameData.TILE >= GameData.PICTURE.y and GameRoad.LONG * GameData.TILE > GameData.PICTURE.x * 2, "the way is higher than the picture, and a part of it more than twice as long")
	for letter: String in GameData.HINTS:
		check(GameData.HINTS[letter].press.all(func(b: String) -> bool: return ActInput.ACTIONS.has(b)), "hint %s: its buttons exist" % letter)
	check(GameTrack.pace(0) == GameData.HERO.run_speed * GameRoad.RUN.from and GameTrack.pace(99999) == GameData.HERO.run_speed * GameRoad.RUN.most, "he begins and ends as fast as RUN says")
	check(is_equal_approx(GameTrack.pace(GameRoad.RUN.every) - GameTrack.pace(0), GameData.HERO.run_speed * GameRoad.RUN.more), "and gets faster at the first post, not before: %.2f, %.2f" % [GameTrack.pace(GameRoad.RUN.every - 1), GameTrack.pace(GameRoad.RUN.every)])


func _track() -> void:
	var rows := func(number: int, many: Dictionary) -> String:
		var track := GameTrack.new(number)
		track.many = many
		return "\n".join(range(12).map(func(_i: int) -> String: return "\n".join(track.next())))
	var same: String = rows.call(5, GameRoad.MANY)
	check(same == rows.call(5, GameRoad.MANY) and same != rows.call(6, GameRoad.MANY), "the same number is the same way, another number another one")
	var first := GameTrack.new(7).next()
	for i in GameTrack.SCHOOL:
		if GameTrack.new(7).share_of(i) <= 0.0:                    # MANY has none of what it is made of
			continue
		var there := [0, 1].any(func(posts: int) -> bool:           # its holes as narrow as the way makes them for whoever is slow
			var most := maxi(int(GameTrack.jump_steps() * GameTrack.pace(posts * int(GameRoad.RUN.every)) / GameData.TILE * 0.7), 2)
			return GameTrack.narrow(GameTrack.whole(GameRoad.PIECES[i].rows), most)[-1] in first[-1])
		check(there, "piece %d, one of the first %d, comes in every run" % [i, GameTrack.SCHOOL])
	var ones := {"foes": 1.0, "boxes": 1.0, "spikes": 1.0, "holes": 1.0, "coins": 1.0}
	for thing: String in ones:
		var without: String = rows.call(3, ones.merged({thing: 0.0}, true))
		var there := without.split("\n").has("") or (thing == "holes" and _holes(without))
		if thing != "holes":
			there = {"foes": "f", "boxes": "%", "spikes": "^", "coins": "o"}[thing] in without
		check(not there, "MANY: with 0 %s there are none" % thing)
	var more: String = rows.call(3, ones.merged({"coins": 2.0}, true))
	check(more.count("o") > rows.call(3, ones).count("o") * 1.3, "with 2 there are many more coins: %d, before %d" % [more.count("o"), rows.call(3, ones).count("o")])
	check(GameTrack.narrow(["....", "#..#", "#..#"], 2) == ["....", "#..#", "#..#"] and GameTrack.narrow(["........", "#......#", "#......#"], 2) == ["........", "###..###", "###..###"], "a hole wider than he can jump gets narrower")
	check(GameTrack.narrow(["..----..", "#......#", "#......#"], 2)[-1] == "#......#", "one under planks stays")


func _holes(rows: String) -> bool:
	var lines := rows.split("\n")
	return range(GameRoad.HIGH - 1, lines.size(), GameRoad.HIGH).any(func(i: int) -> bool: return "." in lines[i])


## Nobody holds a direction: he runs, and jump always works, also in the middle of a blow.
func _runs() -> void:
	check(hero_waits(), "behind the title he stands")
	await _again()
	await frames(30)
	var from := hero.position.x
	await frames(60)
	near(hero.position.x - from, GameTrack.pace(0) * 60.0, 3.0, "he runs by himself, as fast as written")
	held = ActInput.LEFT
	await frames(20)
	check(hero.facing == 1 and hero.vel.x > 0.0, "and never turns back")
	held = ActInput.ATTACK
	await frames(2)
	held = 0
	await frames(1)
	check(hero.st == "attack" and hero.on_floor, "he cuts")
	from = hero.position.x
	held = ActInput.JUMP
	await frames(4)
	check(not hero.on_floor and hero.vel.y < 0.0, "jump cuts off every blow: a hole does not wait")
	check(hero.position.x - from > GameTrack.pace(0) * 3.0, "and a blow does not stop him")
	await frames(int(hero.feel.rise_steps) - 6)
	held = 0
	await frames(2)
	held = ActInput.JUMP
	var lowest := 9999
	for i in 60:
		await physics_frame
		lowest = mini(lowest, hero.box().position.y - ActWorld.view().position.y)
	check(lowest >= 0, "also with the second jump in the air his head stays in the picture: %d px under its edge" % lowest)
	var seen := ActWorld.view().end.x - hero.position.x
	check(seen > GameTrack.pace(99999) * 30.0, "as fast as it gets one still sees %.2f s of the way before him (half a second is the least that a player needs)" % (seen / GameTrack.pace(99999) / 60.0))


func hero_waits() -> bool:
	return game.mode == GameMain.Mode.TITLE and game.room.hero.position.distance_to(game.room.map.spawn("P")) < 2.0


## Jump is shown at once, until he has done it. In the next run he knows it.
func _hints() -> void:
	GameRun.knows = {}
	await _again()
	var over := func() -> Array: return hero.get_parent().get_children().filter(func(n: Node) -> bool: return n is ActHint and not n.is_queued_for_deletion() and n.visible).map(func(n: ActHint) -> Array: return n.actions)
	await frames(int(GameData.HINTS.a.get("wait", 0)) + 10)
	check(over.call() == [GameData.HINTS.a.press], "whoever does not jump sees the button, and it runs along: %s" % [over.call()])
	held = ActInput.JUMP
	await frames(12)
	held = 0
	check(over.call().is_empty(), "he jumps: it is gone")
	await _again()
	await frames(int(GameData.HINTS.a.get("wait", 0)) + 10)
	check(over.call().is_empty(), "and does not come back in the next run")


## Coins are worth something: so many of them give a heart back.
func _hearts() -> void:
	await _again()
	var n := int(GameRoad.RUN.heart)
	hero.hp -= 2
	var hp := hero.hp
	for i in n - 1 - room.coins.has():
		room.coins.all += 1
	await frames(3)
	check(hero.hp == hp and room.coins.has() == n - 1, "%d coins are not enough" % room.coins.has())
	room.coins.all += 1
	await frames(3)
	check(hero.hp == hp + 2, "%d coins give one heart back" % n)
	for i in n:
		room.coins.all += 1
	await frames(3)
	check(hero.hp == hero.feel.max_hp, "and never more than he can have")


## The farthest run is kept, and a flag stands there in the next one.
func _best() -> void:
	await _again()
	var metres := 40
	hero.place(Vector2((metres + 4.5) * GameData.TILE, hero.position.y))
	await frames(3)
	check(room.far >= metres and room.tells() == "%d M" % room.far, "what he has run stands above: %s" % room.tells())
	hero.take({"damage": 999, "dir": -1})
	await frames(5)
	check(game.mode == GameMain.Mode.LOST and GameData.WORDS.new in room.tells(), "the first run is the farthest so far: %s" % room.tells())
	var best := room.far
	GameRun.best = -1
	await _again()
	check(GameRun.best == best and room._flag == best, "it is kept on the disk: %d m" % GameRun.best)
	hero.take({"damage": 999, "dir": -1})
	await frames(5)
	check(("%s %d M" % [GameData.WORDS.best, best]) in room.tells(), "who comes less far reads both: %s" % room.tells())
	check(room.coins.tells() == str(room.coins.has()), "a way without an end does not say how many coins there are")


## The bot of test_play.gd runs every piece three times, slowly and as fast as it ever gets. It is no master: one heart lost in the
## three means that it can be done, two mean that it is luck.
func _pieces() -> void:
	var fastest := int(GameRoad.RUN.every) * ceili((GameRoad.RUN.most - GameRoad.RUN.from) / maxf(GameRoad.RUN.more, 0.001))
	for i in GameRoad.PIECES.size():
		var hurt: Array[String] = []
		for after: int in [0, fastest]:
			var way := await _practice(i, after)
			var bot := RunBot.new(way)
			way.hero.control = bot.think
			var hp: int = way.hero.hp
			var goal: float = (GameTrack.START + 3 * (String(GameRoad.PIECES[i].rows[0]).length() + 2)) * GameData.TILE
			var steps := 0
			while way.hero.position.x < goal and way.hero.hp >= hp - 2 and steps < 1200:
				await physics_frame
				steps += 1
			if way.hero.position.x < goal:
				var where := int(way.hero.position.x) / GameData.TILE - GameTrack.START
				hurt.append("%.1f px a step: %s near its column %d" % [(way.hero as GameRunner).pace(), ("fell or ran into spikes" if way.hero.position.y > (GameRoad.HIGH - 2) * GameData.TILE + 8 else "lost a heart, state %s, %d px over the ground" % [way.hero.st, (GameRoad.HIGH - 2) * GameData.TILE - way.hero.position.y]) if way.hero.hp < hp - 2 else "came no further", where])
			way.free()
			await physics_frame
		if OWN_FEEL and not hurt.is_empty() and not hurt.any(func(why: String) -> bool: return "came no further" in why):
			print("NOT CHECKED: a plain bot gets hurt on piece %d (level %d) with this speed and jump. Is it too hard? Try it yourself. %s" % [i, GameRoad.PIECES[i].level, hurt])
			continue
		check(hurt.is_empty(), "piece %d (level %d) can be run, slowly and as fast as it gets %s" % [i, GameRoad.PIECES[i].level, hurt])


func _practice(which: int, after: int) -> GameRun:
	Practice.which = which
	Practice.after = after
	var way := Practice.new()
	root.add_child(way)
	way.teaches = true
	way.hide()                             # only the rules are asked: no picture, no lamps, no dust. That is a third of the work
	way.place.process_mode = Node.PROCESS_MODE_DISABLED
	FxFeel.of(way.hero).free()
	await frames(2)
	return way


func _first(what: String) -> int:
	return range(GameRoad.PIECES.size()).filter(func(i: int) -> bool: return "".join(GameRoad.PIECES[i].rows).count(what) > 0)[0]


## Who runs through a box stumbles: slower for a while, no heart lost.
func _stumbles() -> void:
	if not "%" in "".join(GameRoad.PIECES.map(func(p: Dictionary) -> String: return "".join(p.rows))):
		return
	var way := await _practice(_first("%"), 0)
	var runner := way.hero as GameRunner
	runner.control = func() -> int: return 0
	for i in 600:
		await physics_frame
		if runner.stumbles > 0:
			break
	check(runner.stumbles > 0 and runner.pace() < GameTrack.pace(0) * 0.7 and runner.hp == runner.feel.max_hp, "a box costs him speed, not a heart: %.1f px a step" % runner.pace())
	way.free()
	await physics_frame


## Who falls into a hole goes on behind it, on plain ground, one heart less.
func _falls() -> void:
	var holes := range(GameRoad.PIECES.size()).filter(func(i: int) -> bool: return "." in GameRoad.PIECES[i].rows[-1])
	for i: int in holes:
		var way := await _practice(i, 0)
		var runner := way.hero as GameRunner
		runner.control = func() -> int: return 0
		for f in way.foes:                       # only the hole is asked here
			f.queue_free()
		way.foes.clear()
		var hp := runner.hp
		for step in 900:
			await physics_frame
			if runner.position.y > (GameRoad.HIGH - 1) * GameData.TILE or runner.hp < hp:
				break
		if OWN_FEEL and runner.hp == hp and runner.on_floor:      # so fast that he runs right over it
			way.free()
			await physics_frame
			continue
		var fell := runner.position.x
		for step in 120:
			await physics_frame
			if runner.on_floor and runner.hp < hp:
				break
		var ground := Rect2i(runner.box().position.x, runner.box().end.y, int(runner.pace() * 20.0), 2)
		check(runner.hp == hp - 2 and runner.position.x > fell and range(ground.position.x, ground.end.x, GameData.TILE / 2).all(func(x: int) -> bool: return ActWorld.solid(Rect2i(x, ground.position.y, 4, 2))),
			"piece %d: who falls goes on behind the hole, a third of a second of plain ground before him" % i)
		way.free()
		await physics_frame


## Whoever stands still is caught by the dark, and whoever runs is not.
func _dark() -> void:
	if GameRoad.DARK.far <= 0:
		return
	var way := await _practice(0, 0)               # an arc of coins: nothing to fall over
	way.hero.control = func() -> int: return 0
	await frames(400)
	check(way.dark == GameRoad.DARK.far and way.hero.hp == way.hero.feel.max_hp, "the dark stays behind whoever runs")
	var stands := way.hero.position
	var steps := 0
	while way.hero.hp == way.hero.feel.max_hp and steps < 300:
		way.hero.place(stands)
		await physics_frame
		steps += 1
	check(steps > 25 and steps < 200, "whoever stands still loses a heart to it, after %.1f s" % (steps / 60.0))
	way.free()
