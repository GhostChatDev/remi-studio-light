extends TestKit
## What must stay true however the numbers in GameData change: the castle falls into rooms, each skill opens what was shut, nobody can be stuck, a seat
## heals and keeps, the foes are fair, the light wins. Pictures, blows, the place and the menu: test_base.gd. A whole game: test_play.gd.

## True: speed, jump and skills come from the sliders of Remi Studio, not from here. Then a gate of this castle that is no gate any more is told, not red.
const OWN_FEEL: bool = false

var game: GameMain
var room: GameCastle
var hero: GameClimber
var held: int = 0
var _told: bool = false                # this castle has things that reach.gd does not know


func run() -> void:
	GameMain.settings_file = "user://test_rules.cfg"
	DirAccess.remove_absolute(GameMain.settings_file)
	_data()
	_drawn()
	_rooms()
	_gates()
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await _picture()
	await _doors()
	await _skills()
	await _seat()
	await _wakes()
	await _hints()
	await _foes()
	await _there()
	DirAccess.remove_absolute(GameMain.settings_file)


## A new castle, the buttons in `held`. alone: nobody else is there.
func _again(alone: bool = true, keep: bool = false) -> void:
	held = 0
	if not keep:
		GameCastle.again = {}
	game.start()
	room = game.room
	hero = room.hero
	hero.control = func() -> int: return held
	if alone:
		for f in room.foes:
			f.process_mode = Node.PROCESS_MODE_DISABLED
			f.hurt.on = false
	await frames(5)


func _data() -> void:
	var numbers := ActMap.problems(GameData.ROOM)
	check(numbers.is_empty(), "the castle can be read %s" % [numbers])
	check(GameData.feel().problems().is_empty(), "every blow is whole and every name in the chains exists %s" % [GameData.feel().problems()])
	check(ActPattern.problems(GameData.FOE.pattern).is_empty(), "one can see the walker's blow coming %s" % [ActPattern.problems(GameData.FOE.pattern)])
	for letter: String in GameHalls.FOES:
		check(ActPattern.problems(GameHalls.FOES[letter].pattern).is_empty(), "and what %s does %s" % [letter, ActPattern.problems(GameHalls.FOES[letter].pattern)])
	for letter: String in GameHalls.SKILLS:
		var what: Dictionary = GameHalls.SKILLS[letter]
		check(what.press.all(func(b: String) -> bool: return b == "side" or ActInput.ACTIONS.has(b)) and what.sign.all(func(row: String) -> bool: return row.length() == what.sign[0].length()), "%s: its buttons exist, and its picture is whole" % what.name)
		check(what.until in ["floor_jump", "dash_jump", "air_jump", "wall_jump"] + ActFeel.TABLE.keys() + GameData.feel().attacks.keys(), "%s: 'until' is something that he does: %s" % [what.name, what.until])
		check(GameData.ROOM.reduce(func(n: int, line: String) -> int: return n + line.count(letter), 0) <= 1, "%s lies only once in ROOM: %s" % [what.name, letter])


## Every sheet of ours is baked from its body as it is now, and has a picture for all that is asked of it.
func _drawn() -> void:
	for letter: String in GameHalls.FOES:
		var who: String = GameHalls.FOES[letter].look
		var body := DrwBody.open("res://game/%s_body.gd" % who)
		var art := SprSheet.open(GameGuard.art(who))
		check(body.problems().is_empty() and art.problems.is_empty() and art.made_from == body.mark(), "art/%s shows %s_body.gd as it is now (if not: bake it again) %s %s" % [who, who, body.problems(), art.problems])
		check(art.has(ActPattern.clip(GameHalls.FOES[letter].pattern)), "%s has a picture for what it does" % who)


## Small castles of a few signs: which cells are one room. And ours.
func _rooms() -> void:
	var made := func(opening: int, floor_: int) -> Array:
		var c := GameHalls.CELL
		var lines: Array[String] = []
		for y in c.y * 2:
			var line := ""
			for x in c.x * 2:
				var wall: bool = (x in [c.x - 1, c.x] and y % c.y >= opening) or (y in [c.y - 1, c.y] and x % c.x >= floor_)
				line += "#" if wall else "."
			lines.append(line)
		var m := ActMap.make(lines)
		var out := GameCastle.rooms_of(m)
		m.free()
		return out
	var c := GameHalls.CELL
	var px := c * GameData.TILE
	check(px.x >= GameData.PICTURE.x and px.y >= GameData.PICTURE.y, "one room fills the picture: CELL in halls.gd is %s px, PICTURE %s (a larger picture wants larger cells, and a ROOM drawn for them)" % [px, GameData.PICTURE])
	check(GameData.ROOM.size() % c.y == 0 and GameData.ROOM[0].length() % c.x == 0, "ROOM is %d x %d signs: whole cells of %s" % [GameData.ROOM[0].length(), GameData.ROOM.size(), c])
	check(made.call(3, 3).size() == 4, "small openings are doors: four rooms")
	check(made.call(c.y, 3) == [Rect2i(0, 0, c.x * 2, c.y), Rect2i(0, c.y, c.x * 2, c.y)], "no wall between two cells: one wide room")
	check(made.call(3, c.x) == [Rect2i(0, 0, c.x, c.y * 2), Rect2i(c.x, 0, c.x, c.y * 2)], "no floor between two cells: one high room")
	check(made.call(c.y, c.x) == [Rect2i(0, 0, c.x * 2, c.y * 2)], "neither: one large room")
	var map := ActMap.make(GameData.ROOM, GameData.TILE)
	var all := GameCastle.rooms_of(map)
	var whole := all.reduce(func(sum: int, r: Rect2i) -> int: return sum + r.get_area(), 0) as int
	check(whole == map.cols * map.rows and all.all(func(a: Rect2i) -> bool: return all.all(func(b: Rect2i) -> bool: return a == b or not a.intersects(b))), "every sign of the castle belongs to one room: %d rooms" % all.size())
	map.free()


## With the curves of the real hero (reach.gd): without a skill the light can not be reached, each skill opens the way to the next, and nobody is ever stuck.
func _gates() -> void:
	var map := ActMap.make(GameData.ROOM, GameData.TILE)
	check(map.spawns.has("P") and map.spawns.has("G"), "the castle has a hero P and a light G")
	_told = GameData.ROOM.any(func(line: String) -> bool: return "=" in line)
	if _told:
		print("NOT CHECKED: what one reaches over moving platforms (=). The search does not know them, so what it says against the castle is only told")
	var reach := CastleReach.new(map)
	var top := func(move: String) -> float: return -Array(reach.arcs[move + "/0"]).reduce(func(y: float, at: Vector2) -> float: return minf(y, at.y), 0.0)
	var feel := GameData.feel()
	near(top.call("jump"), feel.jump_height, 1.5 * maxf(1.0, feel.jump_height / 138.0), "the jump is as high as the number")
	check(top.call("twice") > feel.jump_height * 0.95 + feel.air_jump_height * GameHalls.TIMES.wings * 0.9, "with wings he comes as high as both numbers together: %.0f px instead of %.0f" % [top.call("twice"), top.call("jump")])
	var start := reach.cell_of("P")
	var there: Array = GameHalls.SKILLS.keys().filter(func(l: String) -> bool: return map.spawns.has(l))
	var open: Array = [[]]                     # every set of skills that he can have at once, in whatever order he takes them
	var known := {"": true}
	while not open.is_empty():
		var has: Array = open.pop_back()
		var free := reach.from(start, has)
		var lit := free.has(reach.cell_of("G"))
		var next := there.filter(func(l: String) -> bool: return not l in has and free.has(reach.cell_of(l)))
		var on := {}                           # from where he comes to something new, or to the light
		for goal: String in next + (["G"] if lit else []):
			on.merge(reach.toward(reach.cell_of(goal), has))
		var stuck := free.keys().filter(func(cell: Vector2i) -> bool: return not on.has(cell))
		_opens(stuck.is_empty(), "with %s nobody is stuck: wherever he goes, there is a way on%s" % [has, _where(stuck, map)])
		if has.size() == there.size():
			_opens(lit, "with %s the light can be reached" % [has])
			var never := reach.ways.keys().filter(func(cell: Vector2i) -> bool: return not free.has(cell) and map.kind(cell.x, cell.y) != ActMap.WEAK)      # inside a weak wall nobody has to stand
			_opens(never.is_empty(), "and every place where one can stand: %d of %d%s" % [free.size(), reach.ways.size(), _where(never, map)])
			for n in map.spawns.get("s", []).size():
				check(free.has(reach.cell_of("s", n)) and reach.cell_of("s", n).y == int(map.spawns.s[n].y) / map.tile - 1, "seat %d stands on the ground, and he comes to it" % (n + 1))
		else:
			_opens(not lit, "with %s the light is still shut" % [has])
		for letter: String in next:
			var more: Array = has + [letter]
			more.sort()
			_opens(reach.from(start, more).size() > free.size(), "with %s, %s opens something" % [has, GameHalls.SKILLS[letter].name])
			if not known.has("".join(more)):
				known["".join(more)] = true
				open.append(more)
	there.sort()
	var lost := there.filter(func(l: String) -> bool: return not known.keys().any(func(k: String) -> bool: return l in k))
	_opens(known.has("".join(there)), "he can find all %d skills%s" % [there.size(), "".join(lost.map(func(l: String) -> String: return ". Never: %s%s" % [GameHalls.SKILLS[l].name, _where([reach.cell_of(l)], map)]))])
	var low := _narrow_doors(map)
	check(low.is_empty(), "he fits through every door and every shaft %s" % [low])
	map.free()


## Some cells in words that lead there: ": sign 44, row 7 (room 2)", counted from 0 as in ROOM, rooms as in the map in the corner from the left and from above.
func _where(cells: Array, map: ActMap) -> String:
	var rooms := GameCastle.rooms_of(map)
	var out := cells.slice(0, 5).map(func(c: Vector2i) -> String: return "sign %d, row %d (room %d)" % [c.x, c.y, rooms.find_custom(func(r: Rect2i) -> bool: return r.has_point(c)) + 1])
	return "" if out.is_empty() else ": " + ", ".join(out) + (" and %d more" % (cells.size() - 5) if cells.size() > 5 else "")


func _opens(right: bool, what: String) -> void:
	if (OWN_FEEL or _told) and not right:
		print("NOT CHECKED: %s. Not so with these numbers, or in this castle" % what)
	else:
		check(right, what)


## Openings between rooms that he does not fit through, in walls and in floors: [cell, how many signs].
func _narrow_doors(map: ActMap) -> Array:
	var out: Array = []
	var size := GameData.feel().size
	for r in GameCastle.rooms_of(map):
		for down: bool in [false, true]:
			if (r.end.y if down else r.end.x) >= (map.rows if down else map.cols):
				continue
			var run := 0
			var end := r.end.x if down else r.end.y
			for i in range(r.position.x if down else r.position.y, end + 1):
				var a := Vector2i(i, r.end.y - 1) if down else Vector2i(r.end.x - 1, i)
				var b := a + (Vector2i(0, 1) if down else Vector2i(1, 0))
				var free := i < end and not map.kind(a.x, a.y) in [ActMap.SOLID, ActMap.WEAK] and not map.kind(b.x, b.y) in [ActMap.SOLID, ActMap.WEAK]
				if not free and run > 0 and run * map.tile < (size.x if down else size.y):
					out.append([b, run])
				run = run + 1 if free else 0
	return out


func _picture() -> void:
	await _again()
	check(game.view.small.size == GameData.PICTURE and room.camera.view().size == GameData.PICTURE, "the picture has the size that GameData says")
	check(room.place.view == Rect2i(room.camera.corner, GameData.PICTURE), "the place behind fills it, wherever the camera is (if not: bake it again, see place.gd): %s" % room.place.view)
	check(game.view.fills, "the picture fills every window, not only those of a whole multiple of its size")
	for size: Vector2i in [GameData.PICTURE, Vector2i(640, 360)]:
		game.view.small.size = size
		check(Rect2(Vector2.ZERO, size).encloses(game.hud.menu_box()) and game.hud.menu_box().get_center().is_equal_approx(Vector2(size) * 0.5), "the menu stands in its middle")
	await _again()


## The picture stays in his room, slides into the next one, and the map in the corner knows where he has been.
func _doors() -> void:
	await _again()
	var rooms := room.camera.rooms
	check(room.seen.size() == 1 and room.seen.has(room.camera.room), "at the beginning he knows one room")
	if rooms.size() < 2:
		print("NOT CHECKED: doors. This castle is one room")
		return
	var from := room.camera.room
	var to := rooms.find_custom(func(r: Rect2i) -> bool: return r != rooms[from])
	hero.place(Vector2(rooms[to].get_center().x, rooms[to].end.y - GameData.TILE * 2))
	await frames(2)
	var there := Vector2(room.camera.corner)
	await frames(50)
	check(room.camera.room == to and room.seen.size() == 2, "in another room the map has one room more")
	check(Vector2(room.camera.corner) != there, "the picture slides there, it does not jump")
	var seen := room.camera.view().intersection(rooms[to])
	check(seen.size.x == mini(GameData.PICTURE.x, rooms[to].size.x) and seen.size.y == mini(GameData.PICTURE.y, rooms[to].size.y), "and shows only this room: %s of %s" % [room.camera.view(), rooms[to]])


## What he has not found he can not do; what he has found he can, at once, and the buttons are shown until he did it.
func _skills() -> void:
	for letter: String in GameHalls.SKILLS:
		await _again()
		if not room.lies.has(letter):
			print("NOT CHECKED: %s. It does not lie in this castle" % GameHalls.SKILLS[letter].name)
			continue
		var what: Dictionary = GameHalls.SKILLS[letter]
		check(not hero.feel.has(what.skill), "%s: he begins without" % what.name)
		hero.set_feel(GameData.feel())
		check(not hero.feel.has(what.skill), "%s: and other numbers give him none" % what.name)
		SndBox.forget_counts()
		for hint: String in GameData.HINTS:                 # only the buttons of the skill count here
			room._learned[hint] = true
		hero.place(room.lies[letter])
		await frames(4)
		check(hero.feel.has(what.skill) and letter in hero.skills and not room.lies.has(letter) and SndBox.count("level_up") == 1, "%s: touched, his, gone, heard" % what.name)
		check(room.says.slice(0, 2) == [what.name, what.says], "%s: its words stand in the picture" % what.name)
		await frames(70)
		var hints := room.get_children().filter(func(n: Node) -> bool: return n is ActHint and not n.is_queued_for_deletion() and n.visible and _same(n.actions, what.press))
		check(hints.size() == 1, "%s: the buttons are shown" % what.name)
		hero.set_feel(GameData.feel())
		check(hero.feel.has(what.skill), "%s: other numbers do not take it away" % what.name)
		hero.did[what.until] = true
		await frames(3)
		check(room.get_children().all(func(n: Node) -> bool: return not n is ActHint or n.is_queued_for_deletion() or not _same(n.actions, what.press)), "%s: done once, the buttons are gone" % what.name)


## "side" is shown as left or right.
func _same(shown: Array, press: Array) -> bool:
	return shown.size() == press.size() and range(press.size()).all(func(i: int) -> bool: return shown[i] == press[i] or (press[i] == "side" and shown[i] in ["act_left", "act_right"]))


## A seat gives back all health. Who falls wakes there, with his skills, his coins and his time; who begins again from the menu has nothing.
func _seat() -> void:
	await _again()
	if room.seats.is_empty():
		print("NOT CHECKED: a seat. There is none in this castle")
		return
	hero.hp = 1
	for letter: String in room.lies.keys().slice(0, 1):
		hero.learn(letter)
		room.lies.erase(letter)
	var skills := hero.skills.duplicate()
	hero.place(room.seats[0])
	await frames(3)
	check(hero.hp == hero.feel.max_hp and room.seat == 0, "a seat gives back all health")
	if not room.coins.lie.is_empty():
		room.coins.lie.pop_back()
	var coins := room.coins.lie.size()
	var clock := game.clock
	hero.place(room.map.spawn("P"))
	hero.take({"damage": 999, "dir": 1})
	for i in 120:
		await physics_frame
		if game.mode == GameMain.Mode.LOST:
			break
	check(game.mode == GameMain.Mode.LOST, "no health left: lost")
	await _again(true, true)
	check(hero.position.distance_to(room.seats[0]) < 4.0 and hero.hp == hero.feel.max_hp, "he wakes on the seat")
	check(hero.skills == skills and not skills.any(func(l: String) -> bool: return room.lies.has(l)) and room.coins.lie.size() == coins and game.clock >= clock, "with his skill, his coins and his time")
	await frames(60)
	check(skills.is_empty() or room.get_children().any(func(n: Node) -> bool: return n is ActHint and n.visible and _same(n.actions, GameHalls.SKILLS[skills[0]].press)), "the buttons of what he has never used are shown again")
	await _again(true, true)
	check(hero.position.distance_to(room.map.spawn("P")) <= GameData.TILE and hero.skills.is_empty(), "begun again from the menu he starts at the door, without skills")


## Wherever a seat or the start stands, also right beside a wall: nobody wakes inside it, and he can walk away.
func _wakes() -> void:
	await _again()
	var bad := []
	for i in range(-1, room.seats.size()):
		GameCastle.again = {"room": GameData.ROOM, "seat": room.seats[i] if i >= 0 else null}
		await _again(true, true)
		var from := hero.position
		var inside := ActWorld.solid(Rect2i(hero.box()))
		var far := 0.0
		for side: int in [ActInput.RIGHT, ActInput.LEFT]:
			held = side
			await frames(14)
			far = maxf(far, absf(hero.position.x - from.x))
			held = 0
			await frames(10)
		if inside or far < 12.0:
			bad.append("%s: %s" % ["the start" if i < 0 else "seat %d" % (i + 1), "inside a wall" if inside else "he can not walk away"])
	check(bad.is_empty(), "he wakes on his feet at the start and on all %d seats, and walks away %s" % [room.seats.size(), bad])


func _hints() -> void:
	await _again()
	for letter: String in GameData.HINTS:
		check(room.map.spawns.has(letter) and GameData.HINTS[letter].press.all(func(b: String) -> bool: return ActInput.ACTIONS.has(b)), "hint %s has its place in ROOM, and its buttons exist" % letter)


## Every foe warns, can be heard, hurts who stands there, and falls.
func _foes() -> void:
	for letter: String in ["f"] + GameHalls.FOES.keys():
		await _again()
		var foe := GameGuard.make_sort(letter, hero.position)
		room.add_child(foe)
		var beside := _open_beside(foe)
		if beside == Vector2.INF:
			print("NOT CHECKED: %s: at the start of this castle is no room for a fight" % letter)
			foe.queue_free()
			continue
		foe.place(beside)
		foe.rest_left = 0
		var warned := 0
		var hp := hero.hp
		SndBox.forget_counts()
		for i in 400:
			await physics_frame
			warned += int(foe.st == "warn")
			if hero.hp < hp:
				break
		check(warned >= 15 and SndBox.count("warn") >= 1 and hero.hp < hp and hero.hp > 0, "%s warns for %d steps, one can hear it, then it hurts who stands there: %d" % [letter, warned, hp - hero.hp])
		foe.take({"damage": 999, "dir": 1})
		await frames(int(foe.data.dead_steps) + 40)
		check(not is_instance_valid(foe), "%s: beaten, it is gone" % letter)


## A place near the hero with nothing between the two, whatever walls stand at the start: far first, then nearer, on both sides. INF: there is none.
func _open_beside(foe: GameFoe) -> Vector2:
	for far: float in ([1.6, 1.2, 0.9] if foe.flies() else [1.0, 0.8]):
		for up: float in ([1.1, 0.7, 0.3] if foe.flies() else [0.0]):
			for side: int in [1, -1]:
				var at := (hero.position + Vector2(side * far, -up) * hero.size.y).round()
				var body := Rect2i(Vector2i(at) - Vector2i(foe.size.x / 2, foe.size.y), foe.size)
				var stands: bool = foe.flies() or ActWorld.solid(Rect2i(body.position.x, body.end.y, body.size.x, 1))
				if stands and not ActWorld.solid(body.merge(hero.box())):
					return at
	return Vector2.INF


## Whoever touches the light is there, also in the middle of a jump, and nothing takes it away again.
func _there() -> void:
	await _again()
	hero.place(room.goal - Vector2(0, 130))
	hero.go("air")
	hero.vel = Vector2.ZERO
	await frames(2)
	check(game.mode == GameMain.Mode.PLAY, "above the light nothing is won yet")
	for i in 90:
		await physics_frame
		if game.mode != GameMain.Mode.PLAY:
			break
	check(game.mode == GameMain.Mode.WON, "touching it wins")
	check(hero.take({"damage": 99, "dir": 1}) == "miss" and hero.hp > 0 and game.mode == GameMain.Mode.WON, "and who has won is not hurt any more")
