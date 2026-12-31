extends TestKit
## What must stay true however the numbers in GameData change: the hero does what the numbers say, the buttons are shown, the foe is fair, the light wins.
## Pictures, blows, the place and the menu: test_base.gd.

var game: GameMain
var room: GameRoom
var hero: GameHero
var held: int = 0


func run() -> void:
	GameCast.alone = true
	GameMain.settings_file = "user://test_settings.cfg"
	DirAccess.remove_absolute(GameMain.settings_file)
	_data()
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await _again()
	await _picture()
	_places()
	TestYard.enter()                       # what follows is asked of the hero and the foe, not of the room
	await _again()
	await _legs()
	await _again()
	await _short_pictures()
	await _hints()
	await _foe()
	await _last_moment()
	await _answers()
	await _room_between()
	await _there()
	DirAccess.remove_absolute(GameMain.settings_file)


## A new room without foes near, the buttons in `held`.
func _again() -> void:
	held = 0
	game.start()
	room = game.room
	hero = room.hero
	hero.control = func() -> int: return held
	await frames(5)


func _data() -> void:
	check(ActMap.problems(GameData.ROOM).is_empty(), "the room can be read %s" % [ActMap.problems(GameData.ROOM)])
	check(GameData.feel().problems().is_empty(), "every blow is whole and every name in the chains exists %s" % [GameData.feel().problems()])
	check(GameData.HERO.specials.keys().all(func(key: String) -> bool: return key in ActHands.SPECIAL), "specials: only %s are buttons" % [ActHands.SPECIAL.keys()])
	check(ActPattern.problems(GameData.FOE.pattern).is_empty(), "the foe's attack is one a player can see coming %s" % [ActPattern.problems(GameData.FOE.pattern)])
	var tiles := Vector2i(GameData.ROOM[0].length(), GameData.ROOM.size()) * GameData.TILE
	check(tiles.x >= GameData.PICTURE.x and tiles.y >= GameData.PICTURE.y, "the room fills the picture: ROOM is %s px, PICTURE %s" % [tiles, GameData.PICTURE])
	var map := ActMap.make(GameData.ROOM)
	check(map.spawns.has("G") and map.spawns.has("f") and map.spawns.has("1"), "the room has a goal G, a foe f and marks for the bot")
	map.free()


## Everything fills the picture, whatever its size: here the one of the game and a larger one.
func _picture() -> void:
	var seen := Rect2(Vector2(room.camera.corner), room.get_viewport_rect().size)
	check(seen.grow(-8.0).has_point(room.goal) == GameData.GOAL_SEEN, "the goal is on the first picture (or not, as GOAL_SEEN in game/data.gd says)")
	check(game.view.small.size == GameData.PICTURE and room.camera.view().size == GameData.PICTURE, "the picture has the size that GameData says")
	check(room.place.view == Rect2i(room.camera.corner, GameData.PICTURE), "the place behind fills it, wherever the camera is (if not: bake it again, see place.gd): %s" % room.place.view)
	check(game.view.fills, "the picture fills every window, not only those of a whole multiple of its size")
	for size: Vector2i in [GameData.PICTURE, Vector2i(640, 360)]:
		game.view.small.size = size
		check(Rect2(Vector2.ZERO, size).encloses(game.hud.menu_box()) and game.hud.menu_box().get_center().is_equal_approx(Vector2(size) * 0.5), "the menu stands in its middle")
	await _again()


func _legs() -> void:
	var from := hero.position
	held = ActInput.RIGHT
	await frames(2)
	check(hero.vel.x > 0.0 and hero.state().clip == "start", "two steps after the press the hero sets off")
	await frames(20)
	near(hero.vel.x, hero.feel.run_speed, 0.01, "full speed")
	check(hero.state().clip == "run", "and runs")
	held = 0
	await frames(20)
	from = hero.position
	held = ActInput.JUMP
	var top := from.y
	for i in 90:
		await physics_frame
		top = minf(top, hero.position.y)
	near(from.y - top, hero.feel.jump_height, 1.5 * maxf(1.0, hero.feel.jump_height / 138.0), "the jump is as high as the number")      # he stands on whole px: 1.5 of 138, in proportion for who jumps higher
	check(hero.on_floor and SndBox.count("land") > 0, "and comes down with a sound")
	held = 0
	await frames(5)
	from = hero.position
	held = ActInput.DASH
	await frames(hero.feel.dash_steps)
	check(hero.position.x - from.x > hero.feel.dash_speed * hero.feel.dash_steps * 0.8, "the dash carries as far as its numbers")
	check(_feel().ghosts.list.size() > 1, "and leaves pictures behind")
	held = 0
	await frames(40)


## What listens to the hero and shows light, sparks, dust and after-images.
func _feel() -> FxFeel:
	return hero.find_children("*", "FxFeel", false, false)[0]


## Every hint of the game has its place in the room of the game.
func _places() -> void:
	for letter: String in GameData.HINTS:
		check((GameData.HINTS[letter].has("when") or room.map.spawns.has(letter)) and GameData.HINTS[letter].press.all(func(b: String) -> bool: return ActInput.ACTIONS.has(b)), "hint %s has its place in ROOM, and its buttons exist" % letter)


## Buttons as pictures, one at a time: for whoever stands there and does not know, gone once he did it.
func _hints() -> void:
	var over := func() -> Array: return hero.get_parent().get_children().filter(func(n: Node) -> bool: return n is ActHint and not n.is_queued_for_deletion() and n.visible).map(func(n: ActHint) -> Array: return n.actions)
	await _again()
	var known: Array = ["a", "b", "c", "d", "h"].filter(func(l: String) -> bool: return GameData.HINTS.has(l))      # e wants a wall: nobody presses that where he stands
	if known.is_empty():
		check(room.teaches and over.call().is_empty(), "no hint in HINTS: nothing hangs over his head")
		return
	var first: Dictionary = GameData.HINTS[known[0]]
	hero.place(room.map.spawn(known[0]))
	await frames(int(first.get("wait", 0)) + 10)
	check(over.call() == [first.press], "who only stands there sees what to press: %s" % [over.call()])
	held = first.press.reduce(func(bits: int, b: String) -> int: return bits | int(ActInput.ACTIONS[b][0]), 0)
	await frames(25)
	held = 0
	check(not first.press in over.call(), "he does it: it is gone")
	await frames(60)
	hero.place(room.map.spawn(known[0]))
	await frames(int(first.get("wait", 0)) + 10)
	check(not first.press in over.call(), "and does not come back")


## Turn, skid, the top of a jump and a deep landing have pictures of their own, and every foot that comes down is heard.
func _short_pictures() -> void:
	var seen: Dictionary = {}
	var see := func(n: int, buttons: int) -> void:
		held = buttons
		for i in n:
			await frames(1)
			seen[hero.state().clip] = true
	SndBox.forget_counts()
	var x := hero.position.x
	await see.call(40, ActInput.RIGHT)
	near(SndBox.count("step"), (hero.position.x - x) / hero.stride() * 2.0, 1.0, "two steps are heard in %.0f px" % hero.stride())
	await see.call(8, ActInput.LEFT)
	await see.call(20, ActInput.LEFT)
	await see.call(12, 0)
	await see.call(60, ActInput.JUMP)
	for i in 120:                          # a high or floaty jump takes longer
		if hero.on_floor:
			break
		await see.call(1, ActInput.JUMP)
	await see.call(8, 0)
	await see.call(2, ActInput.JUMP)       # a tap is a small hop: whoever jumps higher than two bodies always lands hard
	await see.call(60, 0)
	hero.place(hero.position - Vector2(0, hero.height() * 3.0))
	hero.go("air")
	await see.call(60, 0)
	check(["turn", "skid", "apex", "land", "land_hard"].all(func(clip: String) -> bool: return seen.has(clip)), "turn, skid, top, landing and deep landing are seen: %s" % [seen.keys()])
	check(seen.keys().all(func(clip: String) -> bool: return hero.has_clip.call(clip)), "and the sheet has a picture for each")


func _foe() -> void:
	await _again()
	var foe := room.foes[0]
	foe.place(hero.position + Vector2(hero.size.y, 0))
	foe.rest_left = 0
	var warned := 0
	var hp := hero.hp
	SndBox.forget_counts()
	for i in 150:
		await physics_frame
		warned += int(foe.st == "warn")
		if hero.hp < hp:
			break
	check(warned >= 15 and SndBox.count("warn") == 1 and hero.hp < hp, "the foe warns for %d steps, one can hear it, then it hurts who stands there" % warned)
	foe.take({"damage": 999, "dir": 1})
	await frames(int(foe.data.dead_steps) + 20)
	check(not is_instance_valid(foe) and room.foes_left() == room.foes.size() - 1, "a beaten foe is gone")


## The last moment pays: a blow turned away or dashed through hurts nobody and gives him the edge, once. Too early is too early.
func _last_moment() -> void:
	for how: Array in [["guard", ActInput.SPECIAL, 4, true], ["guard far too early", ActInput.SPECIAL, 24, false], ["dash", ActInput.DASH | ActInput.RIGHT, 2, true]]:
		await _again()
		hero.edge = 0
		var foe := room.foes[0]
		foe.place(hero.position + Vector2(hero.size.y, 0))
		foe.rest_left = 0
		var hp := hero.hp
		var got := 0
		var marked := false
		for i in 160:
			var left := int(foe.pattern.warn) - foe.t if foe.st == "warn" else 99
			held = how[1] if left <= how[2] and left > how[2] - 3 else 0
			await physics_frame
			got = maxi(got, hero.edge)
			marked = marked or foe.st == "dizzy"
			if got > 0 or hero.hp < hp:
				break
		held = 0
		check((got > 0) == how[3] and (hero.hp == hp) == how[3], "%s: %s, health %d of %d" % [how[0], "it hurts nobody and gives him the edge" if how[3] else "too early, it hurts", hero.hp, hp])
		if how[0] == "guard":
			check(marked, "and the foe reels")
	await _again()
	var plain: int = hero.feel.attacks[hero.feel.chain[0]].damage
	hero.edge = 30
	held = ActInput.ATTACK
	await frames(3)
	held = 0
	check(hero.st == "attack" and hero.attack.damage == ceili(plain * GameData.EDGE.damage) and hero.edge == 0, "with the edge his blow does %d instead of %d" % [hero.attack.damage, plain])
	await frames(50)
	held = ActInput.ATTACK
	await frames(3)
	held = 0
	check(hero.attack.damage == plain and hero.feel.attacks[hero.attack.name].damage == plain, "and the next one is as always")
	for blow: ActAttack in hero.feel.attacks.values():
		check(blow.slam > 0.0 or blow.cancel_hit.parry <= blow.startup + 3 and blow.cancel.parry < blow.length(), "%s: out of it into guard, soon after a hit" % blow.name)


## Two who stand never stand in each other, and whoever is struck is where the hammer lands.
func _room_between() -> void:
	await _again()
	var foe := room.foes[0]
	foe.place(hero.position + Vector2(4, 0))
	foe.rest_left = 600
	await frames(40)
	var need := (hero.size.x + foe.size.x) * 0.5
	check(absf(foe.position.x - hero.position.x) >= need, "nobody stands in anybody: %.0f px apart, %.0f are needed" % [absf(foe.position.x - hero.position.x), need])
	await _again()
	foe = room.foes[0]
	foe.place(hero.position + Vector2(hero.size.x + 14, 0))
	foe.rest_left = 0
	var hp := hero.hp
	for i in 150:
		await physics_frame
		if hero.hp < hp:
			break
	for i in 8:                                      # he is pushed there in some steps
		await physics_frame
	check(hero.hp < hp and absf(hero.position.x - foe.position.x) > hero.size.y * 0.7, "struck, he is where the head of the hammer is: %.0f px from the one who swings it" % absf(hero.position.x - foe.position.x))


## It shows where and how hard it was struck: three pictures for three weights.
func _answers() -> void:
	await _again()
	var foe := room.foes[0]
	foe.hp = 999
	var shown: Dictionary = {}
	for weight: String in ["light", "mid", "heavy"]:
		foe.place(hero.position + Vector2(300, 0))
		await frames(30)
		foe.take({"damage": 1, "dir": 1, "weight": weight, "stun": 14})
		await frames(3)
		shown[foe.state().clip] = true
		await frames(30)
	check(shown.size() == 3, "the foe answers a light, a middle and a heavy blow in three ways %s" % [shown.keys()])


## Whoever touches the flame is there, also in the middle of a jump, and nothing takes it away again.
func _there() -> void:
	await _again()
	var hero := game.room.hero
	hero.place(game.room.goal - Vector2(0, 130))
	hero.go("air")
	hero.vel = Vector2.ZERO
	await frames(2)
	check(game.mode == GameMain.Mode.PLAY and not hero.on_floor, "above the flame nothing is won yet")
	for i in 60:
		await physics_frame
		if game.mode != GameMain.Mode.PLAY:
			break
	check(game.mode == GameMain.Mode.WON and not hero.on_floor, "touching the flame wins, before he stands")
	check(hero.take({"damage": 99, "dir": 1}) == "miss" and hero.hp > 0 and game.mode == GameMain.Mode.WON, "and who has won is not hurt any more")
	var held := 0
	for i in 90:
		await physics_frame
		held += int(hero.on_floor and hero.state().clip == "in_light")
	check(hero.on_floor and held > 10, "he comes down and holds his blade into the light: %d steps, then %s" % [held, hero.state().clip])
