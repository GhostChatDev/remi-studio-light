extends TestKit
## What must stay true however the numbers in GameData change: a shot flies as written, eight ways, the button held gathers a big one, everything that
## comes at him can be dodged, and the big one waits, wakes, changes and falls. Pictures, blows, the place and the menu: test_base.gd. A whole game: test_play.gd.

## True: speed, jump and gun come from the sliders of Remi Studio, not from here. Then what a plain player can no longer dodge is told, not red.
const OWN_FEEL: bool = false
const EIGHT: Array[Vector2i] = [Vector2i(1, 0), Vector2i(1, -1), Vector2i(0, -1), Vector2i(-1, -1), Vector2i(-1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1)]

var game: GameMain
var room: GameRoof
var hero: GameGunner
var held: int = 0


func run() -> void:
	GameMain.settings_file = "user://test_rules.cfg"
	DirAccess.remove_absolute(GameMain.settings_file)
	_data()
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await _again()
	_drawn()
	await _picture()
	await _shots()
	await _ways()
	await _big()
	await _sky()
	await _near()
	await _hints()
	await _sparks()
	await _drops()
	await _stove()
	await _boss()
	DirAccess.remove_absolute(GameMain.settings_file)


## A new roof, the buttons in `held`. alone: nobody else is there.
func _again(alone: bool = true) -> void:
	held = 0
	GameRoof.again = []
	game.start()
	room = game.room
	hero = room.hero
	hero.control = func() -> int: return held
	if alone:
		for f in room.foes:
			f.process_mode = Node.PROCESS_MODE_DISABLED
			f.hurt.on = false
	await frames(5)


## A foe of this letter alone with him, so many px before him on his ground. up: px over it.
func _guest(letter: String, far: float, up: float = 0.0) -> GameKettle:
	var f := GameKettle.make_sort(letter, hero.position + Vector2(far, -up))
	room.add_child(f)
	f.place(f.position)
	f.rest_left = 10
	room.foes.append(f)
	return f


## A free piece of flat roof: wide enough for a shot, a jump and a run.
func _flat(tiles: int = 14) -> Vector2:
	var m := room.map
	for y in range(3, m.rows):
		for x in range(1, m.cols - tiles):
			if range(tiles).all(func(i: int) -> bool: return m.kind(x + i, y) == ActMap.SOLID and range(1, 4).all(func(up: int) -> bool: return m.kind(x + i, y - up) in [ActMap.AIR])):
				return Vector2((x + 1) * m.tile, y * m.tile)
	return m.spawn("P")


func _data() -> void:
	var numbers := ActMap.problems(GameData.ROOM)
	check(numbers.is_empty(), "the roof can be read %s" % [numbers])
	check(GameData.feel().problems().is_empty(), "every blow is whole and every name in the chains exists %s" % [GameData.feel().problems()])
	GameKettle.new().free()                # it knows the pattern "spit"
	check(ActPattern.problems(GameData.FOE.pattern).is_empty(), "one can see the kettle's sparks coming %s" % [ActPattern.problems(GameData.FOE.pattern)])
	for letter: String in GameKitchen.FOES:
		check(ActPattern.problems(GameKitchen.FOES[letter].pattern).is_empty(), "and what %s does %s" % [letter, ActPattern.problems(GameKitchen.FOES[letter].pattern)])
	check(ActBoss.problems(GameKitchen.BOSS).is_empty() and GameKitchen.BOSS.phases.size() >= 2, "the big one has phases, each of them whole %s" % [ActBoss.problems(GameKitchen.BOSS)])
	var map := ActMap.make(GameData.ROOM)
	check(map.spawns.has("P") and map.spawns.has("G") and map.spawns.get("B", []).size() <= 1, "the roof has a hero P, a goal G and not more than one big one B")
	map.free()


## Every sheet of ours is baked from its body as it is now, and has a picture for all that is asked of it.
func _drawn() -> void:
	for who: Array in [["flyer", "y"], ["stove", "r"], ["boiler", "B"]]:
		var body := DrwBody.open("res://game/%s_body.gd" % who[0])
		var art := SprSheet.open(GameKettle.art(who[0]))
		check(body.problems().is_empty() and art.problems.is_empty() and art.made_from == body.mark(), "art/%s shows %s_body.gd as it is now (if not: bake it again) %s %s" % [who[0], who[0], body.problems(), art.problems])
	var sheet := SprSheet.open("res://art/hero")
	check(GameAims.ALL.keys().all(func(clip: String) -> bool: return sheet.has(clip)), "the hero has his pictures for shooting")
	var boiler := SprSheet.open(GameKettle.art("boiler"))
	for name_: String in GameKitchen.BOSS.patterns:
		check(boiler.has(ActPattern.clip(GameKitchen.BOSS.patterns[name_])), "the big one has a picture for '%s'" % name_)


func _picture() -> void:
	check(game.view.small.size == GameData.PICTURE and room.camera.view().size == GameData.PICTURE, "the picture has the size that GameData says")
	check(room.place.view == Rect2i(room.camera.corner, GameData.PICTURE), "the place behind fills it, wherever the camera is (if not: bake it again, see place.gd): %s" % room.place.view)
	check(game.view.fills, "the picture fills every window, not only those of a whole multiple of its size")
	for size: Vector2i in [GameData.PICTURE, Vector2i(640, 360)]:
		game.view.small.size = size
		check(Rect2(Vector2.ZERO, size).encloses(game.hud.menu_box()) and game.hud.menu_box().get_center().is_equal_approx(Vector2(size) * 0.5), "the menu stands in its middle")
	await _again()


func _shots() -> void:
	await _again()
	hero.place(_flat())
	await frames(5)
	var gun: Dictionary = hero.feel.gun
	var x := hero.position.x
	SndBox.forget_counts()
	held = ActInput.ATTACK
	await frames(2)
	held = 0
	var list := ActShots.current.list
	check(list.size() == 1 and list[0].team == ActBox.HERO and list[0].damage == gun.damage, "a press is a shot: at once, and one")
	check(SndBox.count("gun") == 1 and not room.steam.flashes.is_empty(), "heard, and a light at the muzzle")
	check(hero.state().clip == "aim_f", "he points: %s" % hero.state().clip)
	var from: float = list[0].at.x if not list.is_empty() else 0.0
	await frames(10)
	near(ActShots.current.list[0].at.x - from if not ActShots.current.list.is_empty() else 0.0, float(gun.speed) * 10.0, 1.0, "it flies as fast as the number")
	_fair(hero.position.x < x, "it pushes him back a little: %.1f px" % (x - hero.position.x))
	await _again()
	hero.place(_flat())
	var most := 0
	var many := [0]                        # a list: a lambda keeps only a copy of a number
	hero.shot.connect(func(_big: bool) -> void: many[0] += 1)
	for i in 60:
		held = ActInput.ATTACK if i % 4 < 2 else 0
		await physics_frame
		most = maxi(most, ActShots.current.count_of(hero))
	check(most <= int(gun.max) and many[0] <= 60 / int(gun.every) + 1, "however fast one taps: %d shots in a second, never more than %d in the air" % [many[0], most])
	for i in 200:
		ActShots.current.fire(ActBox.FOE, hero.position - Vector2(0, 100), Vector2(0, -0.1), {"damage": 0})
	check(ActShots.current.list.size() <= ActShots.current.cap, "never more than %d shots at once" % ActShots.current.cap)
	ActShots.current.clear()


## Eight ways, the picture points where the shot goes, and a foe there is hit.
func _ways() -> void:
	for way in EIGHT:
		await _again()
		hero.place(_flat() + Vector2(room.map.tile * 6, 0))
		await frames(2)
		var bits: int = (ActInput.RIGHT if way.x > 0 else 0) | (ActInput.LEFT if way.x < 0 else 0) | (ActInput.UP if way.y < 0 else 0) | (ActInput.DOWN if way.y > 0 else 0)
		if way.y > 0:                          # down only in the air: on the ground it is a duck
			held = ActInput.JUMP
			await frames(14)
		held = bits | (ActInput.JUMP if way.y > 0 else 0)
		await frames(1)
		held |= ActInput.ATTACK
		await frames(2)
		var mine := ActShots.current.list.filter(func(s: Dictionary) -> bool: return s.team == ActBox.HERO)
		var went: Vector2 = mine[0].v.normalized() if not mine.is_empty() else Vector2.ZERO
		check(went.distance_to(Vector2(way).normalized()) < 0.01, "a shot goes %s" % way)
		var points := hero.look_points()
		check(Vector2(points.tip - points.hand).normalized().dot(Vector2(way).normalized()) > 0.85, "and that is where he points: %s" % hero.state().clip)
		held = 0


## However hard a gun kicks: thrown up by his own shot he stays in the picture, and can not land on an outer wall.
func _sky() -> void:
	await _again()
	hero.place(_flat() + Vector2(room.map.tile * 4, 0))
	held = ActInput.JUMP
	await frames(12)
	held = ActInput.JUMP | ActInput.DOWN
	await frames(1)
	hero.aim = Vector2.DOWN
	hero._kick(true)
	hero.vel.y = -40.0
	var top := INF
	for k in 60:
		await physics_frame
		top = minf(top, hero.position.y)
	held = 0
	await _again()                             # up the outer wall behind the start, from kick to kick
	hero.god = true
	var left := INF
	hero.place(Vector2(80, hero.position.y))
	for k in 700:
		held = ActInput.LEFT | (ActInput.JUMP if k % 26 < 18 else 0)
		await physics_frame
		left = minf(left, hero.position.x)
	held = 0
	check(left > 0.0 and hero.position.y > 0.0, "off the outer wall again and again he does not get out: %.0f, %.0f" % [left, hero.position.y])
	for high: int in [1, 2, 3]:                # somebody drew blocks right under the sky: his own shot throws him up from there, and he comes down on them again
		await _again()
		hero.god = true
		var x := int(hero.position.x / room.map.tile) + 6
		for k in 14:                               # whatever this room has up there gives way
			for row in 9:
				room.map.cells[row * room.map.cols + x - 6 + k] = ActMap.AIR
		for k: int in range(-5, 6):                # wide enough for the strongest kick, which pushes him back over them
			for deep in 2:
				room.map.cells[(high + deep) * room.map.cols + x + k] = ActMap.SOLID
		hero.place(Vector2((x + 3) * room.map.tile, high * room.map.tile))
		await frames(4)
		held = ActInput.ATTACK
		await frames(70)
		held |= ActInput.JUMP
		await frames(8)
		held |= ActInput.DOWN
		await frames(3)
		held = ActInput.DOWN
		await frames(80)
		held = 0
		await frames(20)
		check(hero.on_floor and absf(hero.position.y - high * room.map.tile) < 1.0, "blocks in row %d: thrown up from there he lands on them again, not in them: %.0f" % [high, hero.position.y])
	check(top >= GameGunner.SKY - 2.0 and top < GameGunner.SKY + 40.0, "thrown up by his own shot he stays in the picture: highest at %.0f px" % top)


func _big() -> void:
	await _again()
	hero.place(_flat() + Vector2(room.map.tile * 3, 0))
	await frames(3)
	var gun: Dictionary = hero.feel.gun
	var x := hero.position.x
	SndBox.forget_counts()
	held = ActInput.ATTACK
	await frames(int(gun.charge) + 6)
	check(hero.gathers() == 1.0 and SndBox.count("gun_full") == 1, "held it gathers, and one hears that it is full")
	ActShots.current.clear()
	held = 0
	await frames(2)
	var list := ActShots.current.list
	check(hero.did.get("big", 0) == 1 and not list.is_empty() and list[0].damage == int(gun.charged.damage) and list[0].pierce, "let go it leaves: heavier, and through whoever stands there")
	await frames(20)
	_fair(x - hero.position.x > 6.0, "it throws him back: %.0f px" % (x - hero.position.x))
	held = ActInput.ATTACK
	await frames(int(gun.charge) + 6)
	held = ActInput.ATTACK | ActInput.JUMP
	await frames(int(hero.feel.rise_steps * 1.6))
	held = ActInput.DOWN
	await frames(2)
	_fair(hero.vel.y < 0.0, "downwards in the air it lifts him: %.1f px a step" % hero.vel.y)
	held = 0


## Right before him the button is the blade.
func _near() -> void:
	await _again()
	hero.place(_flat() + Vector2(room.map.tile * 3, 0))
	var foe := _guest("f", hero.size.x * 0.5 + 24.0)
	foe.data.sight = 0
	hero.facing = 1
	await frames(3)
	held = ActInput.ATTACK
	await frames(3)
	check(hero.st == "attack" and hero.did.is_empty(), "somebody right before him gets the blade, not the gun")
	held = 0
	await frames(30)
	check(foe.hp < foe.data.hp, "and it cuts")


## Buttons as pictures: for whoever stands there and does not know, gone once he did it.
func _hints() -> void:
	var over := func() -> Array: return room.get_children().filter(func(n: Node) -> bool: return n is ActHint and not n.is_queued_for_deletion() and n.visible).map(func(n: ActHint) -> Array: return n.actions)
	for letter: String in GameData.HINTS:
		check(room.map.spawns.has(letter) and GameData.HINTS[letter].press.all(func(b: String) -> bool: return ActInput.ACTIONS.has(b)), "hint %s has its place in ROOM, and its buttons exist" % letter)
		await _again()
		var hint: Dictionary = GameData.HINTS[letter]
		hero.place(room.map.spawn(letter))
		await frames(int(hint.get("wait", 0)) + 10)
		check(hint.press in over.call(), "who only stands at %s sees what to press: %s" % [letter, over.call()])
		held = hint.press.reduce(func(bits: int, b: String) -> int: return bits | int(ActInput.ACTIONS[b][0]), 0)
		await frames(20)
		held = 0
		check(not hint.press in over.call(), "he does it: it is gone")


## The flat sparks of a kettle: who ducks is not hit, who jumps in time is not hit, who stands there is.
func _sparks() -> void:
	for how: String in ["stands", "ducks", "jumps"]:
		await _again()
		hero.place(_flat())
		await frames(3)
		var foe := _guest("f", 270.0)
		var warned := 0
		SndBox.forget_counts()
		var shots := [0]
		foe.fired.connect(func(_t: String) -> void: shots[0] += 1)
		for i in 60 * 6:
			var near_: bool = ActShots.current.list.any(func(s: Dictionary) -> bool: return s.team == ActBox.FOE and absf(s.at.x - hero.position.x) < 100.0)
			held = ActInput.DOWN if how == "ducks" else 0
			if how == "jumps" and (near_ or not hero.on_floor):      # forward: then the row is soon over
				held = ActInput.RIGHT | (ActInput.JUMP if hero.on_floor or hero.vel.y < 0.0 else 0)
			await physics_frame
			if how == "jumps" and shots[0] >= 3 and hero.on_floor and foe.st == "move":
				break
			warned += int(foe.st == "warn")
		var hurt := hero.feel.max_hp - hero.hp
		if how == "stands":
			check(warned >= 15 and SndBox.count("warn") > 0 and shots[0] >= 3, "the kettle warns, one can hear it, then it spits: %d sparks" % shots[0])
			check(hurt > 0, "it hurts who only stands there")
		else:
			_fair(shots[0] >= 3 and hurt == 0, "who %s in time is not hit by %d sparks: %d" % [how, shots[0], hurt])
		foe.free()
	held = 0
	var sheet := SprSheet.open("res://art/hero")
	var low: float = float(GameData.FOE.pattern.high) - GameKitchen.spark(GameData.FOE.pattern.shot)
	for clip: String in ["crouch", "crouch_aim"]:
		check(tallest(sheet, clip) <= low, "one sees that ducking helps: the sparks fly %.0f px over the ground, his head in '%s' ends at %.0f" % [low, clip, tallest(sheet, clip)])


## How high the highest picture of a clip stands over his feet.
static func tallest(sheet: SprSheet, clip: String) -> float:
	var most := 0.0
	for phase: String in sheet.clips[clip]:
		for i in sheet.count(clip, phase):
			most = maxf(most, sheet.pivot(clip, phase, (i + 0.5) / sheet.count(clip, phase)).y - 1.0)
	return most / sheet.grain


## What a plain player must be able to do. With numbers from the sliders it is only told.
func _fair(good: bool, words: String) -> void:
	if OWN_FEEL and not good:
		print("NOT CHECKED: with these numbers it is no longer true: %s" % words)
	else:
		check(good, words)


## The one that flies aims at where he is: who walks on is not hit. A shot up reaches it.
func _drops() -> void:
	await _again()
	hero.place(_flat() + Vector2(room.map.tile * 6, 0))
	var foe := _guest("y", 120.0, 116.0)
	var shots := [0]
	foe.fired.connect(func(_t: String) -> void: shots[0] += 1)
	for i in 60 * 5:
		var mine := ActShots.current.list.filter(func(s: Dictionary) -> bool: return s.team == ActBox.FOE and s.at.distance_to(hero.middle()) < 110.0)
		held = 0 if mine.is_empty() else (ActInput.RIGHT if mine[0].at.x < hero.position.x else ActInput.LEFT)
		await physics_frame
	_fair(shots[0] >= 1 and hero.hp == hero.feel.max_hp, "who walks on is not hit by what falls from above: %d drops" % shots[0])
	held = 0
	ActShots.current.clear()
	foe.process_mode = Node.PROCESS_MODE_DISABLED
	foe.position = hero.position - Vector2(0, 130)
	hero.hurt.on = false
	held = ActInput.UP
	await frames(1)
	held |= ActInput.ATTACK
	await frames(20)
	check(foe.hp < foe.data.hp, "a shot straight up reaches it")
	held = 0
	foe.free()


## The stove runs at him: who jumps in time comes down behind it.
func _stove() -> void:
	await _again()
	hero.place(_flat())
	await frames(3)
	var foe := _guest("r", 260.0)
	var ran := false
	for i in 60 * 5:
		var comes: bool = foe.st == "attack" and absf(foe.position.x - hero.position.x) < float(foe.data.pattern.speed) * 16.0 and foe.position.x > hero.position.x
		held = (ActInput.JUMP | ActInput.RIGHT) if comes or (not hero.on_floor and hero.vel.y < 0.0) else (ActInput.RIGHT if not hero.on_floor else 0)
		await physics_frame
		ran = ran or foe.st == "attack"
		if ran and foe.position.x < hero.position.x - 40.0:
			break
	_fair(ran and hero.hp == hero.feel.max_hp and foe.position.x < hero.position.x, "who jumps in time comes down behind the stove")
	held = 0
	foe.free()


func _boss() -> void:
	await _again()
	if room.boss == null:
		check(room.reached() == false and room.burns(), "no big one: the light burns from the beginning")
		return
	var boss := room.boss
	hero.god = true
	hero.place(room.goal)
	boss.data.wakes = 0
	await frames(3)
	check(game.mode == GameMain.Mode.PLAY and not room.burns(), "the light is cold while the big one is there: touching it wins nothing")
	await _again()
	boss = room.boss
	hero.god = true
	check(boss.st == "sleep" and boss.take({"damage": 5}) == "miss", "it sleeps, and nobody can harm it from afar")
	hero.place(boss.position - Vector2(int(GameKitchen.BOSS.wakes) * room.map.tile - 20, 0))
	hero.go("air")
	await frames(4)
	check(boss.awake() and room.arena.has_area() and room.camera.lock == room.arena, "he comes near: it wakes, and the way back is shut")
	held = ActInput.LEFT
	await frames(90)
	check(hero.position.x > room.arena.position.x, "nobody leaves")
	held = 0
	var phases: Array[int] = []
	var did: Dictionary = {}
	boss.phase_changed.connect(func(i: int) -> void: phases.append(i))
	boss.attacked.connect(func(type: String) -> void: did[type] = true)
	hero.hurt.on = false
	for part: Dictionary in GameKitchen.BOSS.phases:
		did.clear()
		for i in 60 * 40:
			await physics_frame
			hero.position.x = clampf(hero.position.x, room.arena.position.x + 40, room.arena.end.x - 40)
			if part.order.all(func(n: String) -> bool: return did.has(GameKitchen.BOSS.patterns[n].type)):
				break
		check(part.order.all(func(n: String) -> bool: return did.has(GameKitchen.BOSS.patterns[n].type)), "from %d%% on it does all of %s" % [roundi(part.from * 100), part.order])
		if part != GameKitchen.BOSS.phases[-1]:
			var next: float = GameKitchen.BOSS.phases[GameKitchen.BOSS.phases.find(part) + 1].from
			boss.take({"damage": boss.hp - int(boss.data.hp * next), "dir": 1})
			await frames(5)
			check(boss.st == "change" and ActShots.current.list.filter(func(s: Dictionary) -> bool: return s.team == ActBox.FOE).is_empty(), "it changes, and the air is clear")
	check(phases.size() == GameKitchen.BOSS.phases.size() - 1, "%d times it became another" % phases.size())
	boss.take({"damage": 9999, "dir": 1})
	await frames(200)
	check(room.burns() and room.lit > 0 and not room.arena.has_area(), "it falls: the light burns, the way is open")
	hero.place(room.goal)
	await frames(3)
	check(game.mode == GameMain.Mode.WON, "and touching it wins")
	await _door()


## Who falls before the big one begins again before its door, not at the beginning; but only once, and never on another roof.
func _door() -> void:
	await _again()
	hero.place(room.boss.position - Vector2(int(GameKitchen.BOSS.wakes) * room.map.tile - 20, 0))
	await frames(4)
	room.coins.lie.pop_back()
	var had := room.coins.has()
	game.clock = 1000
	hero.take({"damage": 999, "dir": -1})
	await frames(5)
	game.start()
	await frames(5)
	room = game.room
	check(room.coins.has() == had and (had > 0 or room.coins.all == 0) and game.clock > 1000 and game.clock < 1020, "with his coins and his time: %d, %d" % [room.coins.has(), game.clock])
	check(room.hero.position.x > room.map.area().size.x * 0.4 and room.boss.st == "sleep", "who falls there begins again before its door")
	game.start()
	await frames(5)
	check(game.room.hero.position.distance_to(game.room.map.spawn("P")) < 30.0 and game.room.coins.has() == 0 and game.clock < 20, "and from the beginning when he wants to, with nothing")
	await _rings()


## While it becomes another a shot rings off: one sees it, one hears it, and it takes nothing.
func _rings() -> void:
	await _again()
	var boss := room.boss
	hero.god = true
	hero.place(boss.position - Vector2(200, 0))
	await frames(4)
	boss.take({"damage": boss.hp - int(boss.data.hp * float(GameKitchen.BOSS.phases[1].from)), "dir": 1})
	SndBox.forget_counts()
	var left := boss.hp
	var rang := [0]
	boss.rang.connect(func(_at: Vector2) -> void: rang[0] += 1)
	hero.facing = 1
	held = ActInput.ATTACK
	await frames(3)
	held = 0
	await frames(24)
	check(boss.st == "change" and rang[0] == 1 and boss.hp == left and SndBox.count("clang") > 0, "while it changes a shot rings off: %d" % rang[0])
