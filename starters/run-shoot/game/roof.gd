class_name GameRoof
extends GameRoom
## A long roof in the rain in place of a room (room.gd): kettles, a gunner, and at the end the big one. The light at the goal is cold until it lies
## there; without a B in ROOM it burns from the beginning. Who falls before the big one begins again before its door.

static var again: Array = []           # [ROOM, where, coins that still lie there, steps so far] of the last try, if it ended at the big one

var boss: GameBoiler
var arena: Rect2i                      # while the big one is awake
var steam: GameSteam
var lit: int = 0                       # steps since the light burns
var _took: int = 0                     # steps of the try before, when it goes on at the door
var quiet: bool = false                # somebody only looks for the way: the big one sleeps on, and the light burns all the same


func _init() -> void:
	super()
	for f in foes:                     # those of the first game stay at home: here come ours
		remove_child(f)
		f.free()
	foes.clear()
	for letter: String in ["f", "y", "r"]:
		for at: Vector2 in map.spawns.get(letter, []):
			foes.append(GameKettle.make_sort(letter, at))
			foes[-1].rest_left = GameKitchen.CALM
			add_child(foes[-1])
	for at: Vector2 in map.spawns.get("B", []).slice(0, 1):
		boss = GameBoiler.make_at(at)
		add_child(boss)
	for who: Node2D in foes + ([boss] if boss != null else []):
		move_child(who, coins.get_index() + 1)             # behind the hero
		who.died.connect(_fell)
	steam = GameSteam.new(self)
	add_child(steam)


func _ready() -> void:
	super()
	hero.fall_damage = GameKitchen.FALL
	ActShots.current.painter = steam.paint_shot
	(hero as GameGunner).gathered.connect(func() -> void: _sound("gun_full", (hero as GameGunner).tip()))
	hero.shot.connect(func(charged: bool) -> void:
		steam.flash((hero as GameGunner).tip(), hero.aim, charged)
		_sound("gun_big" if charged else "gun", hero.position)
		place.answer(hero.position, 1.2 if charged else 0.4)
		if charged:
			ActJuice.shake(0.35)
			ActJuice.push(-hero.aim * 5.0))
	if boss != null:
		boss.place(boss.position)
		place.light_on(boss)
		boss.rang.connect(func(at: Vector2) -> void:
			ActJuice.burst(at, 3, Color("#aebac8"))
			_sound("clang", at))
		boss.phase_changed.connect(func(_i: int) -> void:
			_sound("steam", boss.position)
			steam.puffs(boss.middle(), 26, 3.0)
			place.answer(boss.position, 2.0)
			_warm(GameKitchen.BOSS.warmth))
	if again.size() == 4 and again[0] == GameData.ROOM:        # his coins and his time go on: what he has done is done
		hero.place(again[1])
		camera.follow(hero)
		coins.lie.assign(again[2])
		_took = again[3]
	again = []
	hero.died.connect(func() -> void:
		if boss != null and is_instance_valid(boss) and boss.awake():
			again = [GameData.ROOM, Vector2(arena.position.x + GameData.TILE * 2, boss.home.y), coins.lie.duplicate(), _main().clock if _main() != null else 0])


func _who() -> GameHero:
	return GameGunner.new()


func burns() -> bool:
	return quiet or boss == null or not is_instance_valid(boss) or boss.st == "dead"


func reached() -> bool:
	return burns() and lit > 0 and super()


## The game round this roof: it counts the time.
func _main() -> GameMain:
	var n := get_parent()
	while n != null and not n is GameMain:
		n = n.get_parent()
	return n


func _physics_process(delta: float) -> void:
	if _took > 0 and teaches and _main() != null:
		_main().clock += _took
		_took = 0
	(hero as GameGunner).shoots = teaches
	if not teaches:                    # behind the title, and on the stage of the films: they only stand there
		for f: Variant in foes:
			if is_instance_valid(f):
				f.rest_left = GameKitchen.CALM
	for letter: String in GameData.HINTS:
		_learned[letter] = _learned.get(letter, false) or (hero as GameGunner).did.has(GameData.HINTS[letter].until) or (GameData.HINTS[letter].until == "shoot" and (hero as GameGunner).did.has("big"))
	super(delta)
	if burns():
		lit += int(quiet or boss == null or not is_instance_valid(boss) or boss.t > 70)
		if lit == 1 and boss != null and not quiet:
			SndBox.play("level_up", goal)
			ActJuice.burst(goal - Vector2(0, 30), 40, GameData.COLOURS.goal)
			place.answer(goal, 2.0)
	elif teaches and not boss.awake() and absf(hero.position.x - boss.position.x) < int(GameKitchen.BOSS.wakes) * GameData.TILE and absf(hero.position.y - boss.position.y) < GameData.PICTURE.y * 0.5:
		_wake()
	if arena.has_area():
		_hold()
	_wet()


## The roofs mirror what stands on them, but only where there is a roof at that height: not over a gap, and not through a higher wall.
func _wet() -> void:
	for l in place.layers:
		if not l.has("water") or not l.has("node"):
			continue
		var view := ActWorld.view()
		var points := PackedVector2Array()
		var parts: Array = []
		var x := maxi(view.position.x / map.tile, 0)
		var end := mini(view.end.x / map.tile + 1, map.cols)
		while x < end:
			var from := x
			while x < end and steam.top_at(x * map.tile) == int(l.water[0]):
				x += 1
			if x > from:
				var a := float(maxi(from * map.tile - view.position.x, 0))
				var b := float(mini(x * map.tile - view.position.x, view.size.x))
				var first := points.size()
				points.append_array([Vector2(a, 0), Vector2(b, 0), Vector2(b, l.water[1]), Vector2(a, l.water[1])])
				parts.append(PackedInt32Array([first, first + 1, first + 2, first + 3]))
			x += 1
		(l.node as Polygon2D).visible = not parts.is_empty()
		(l.node as Polygon2D).polygon = points
		(l.node as Polygon2D).polygons = parts


## Steam shuts the way back, the picture stays, and it opens its eyes.
func _wake() -> void:
	var t := GameData.TILE
	var flat := _flat_round(boss)
	var from := mini(int(boss.position.x) - int(GameKitchen.BOSS.arena[0]) * t, int(hero.position.x) - t * 2)
	var to := int(boss.position.x) + int(GameKitchen.BOSS.arena[1]) * t
	if flat.x > from and flat.x < hero.position.x - t:         # it begins behind the chimney, not on it
		from = int(flat.x)
	if flat.y - from >= GameData.PICTURE.x:
		to = mini(to, int(flat.y))
	to = mini(maxi(to, from + GameData.PICTURE.x), int(map.area().end.x))
	from = maxi(mini(from, to - GameData.PICTURE.x), 0)
	var half := boss.size.x * 0.5 + 4.0
	if mini(to, int(flat.y)) - maxi(from, int(flat.x)) < int(boss.size.x) * 4:      # little room for it: then the picture is all there is, and it is always in it
		from = clampi(int(clampf(from, hero.position.x + t * 2 - GameData.PICTURE.x, hero.position.x - t * 2)), maxi(int(boss.position.x + half) - GameData.PICTURE.x, 0), int(boss.position.x - half))
		to = from + GameData.PICTURE.x
	arena = Rect2i(from, int(map.area().position.y), to - from, int(map.area().size.y))
	boss.yard = Vector2(maxf(from, flat.x) + half, minf(to, flat.y) - half)
	if boss.yard.x > boss.yard.y:                               # hardly wider than itself
		boss.yard = Vector2(boss.position.x, boss.position.x)
	boss.ground = boss.position.y
	camera.lock = arena
	boss.start()
	_sound("boil", boss.position)
	_sound("steam", hero.position)
	ActJuice.shake(0.6)
	place.answer(boss.position, 2.0)


## From where to where the ground is flat and free round somebody as tall as this one: x and x, in px.
func _flat_round(who: ActBody) -> Vector2:
	var t := map.tile
	var row := roundi(who.position.y / t)
	var free := func(x: int) -> bool:
		if x < 0 or x >= map.cols or row >= map.rows or not map.kind(x, row) in [ActMap.SOLID, ActMap.ONE_WAY]:
			return false
		return range(maxi(row - ceili(float(who.size.y) / t), 0), row).all(func(y: int) -> bool: return map.kind(x, y) != ActMap.SOLID)
	var a := int(who.position.x) / t
	var b := a
	while free.call(a - 1):
		a -= 1
	while free.call(b + 1):
		b += 1
	return Vector2(a * t, (b + 1) * t)


## He can not go out until it is over. The big one keeps to its yard by itself.
func _hold() -> void:
	if burns():
		arena = Rect2i()
		camera.lock = Rect2i()
		return
	var half := hero.size.x * 0.5 + 6.0
	if hero.position.x < arena.position.x + half:
		hero.position.x = arena.position.x + half
		hero.vel.x = maxf(hero.vel.x, 0.0)
	elif hero.position.x > arena.end.x - half:
		hero.position.x = arena.end.x - half
		hero.vel.x = minf(hero.vel.x, 0.0)


## What falls leaves warmth: half a heart back.
func _fell(who: ActFoe) -> void:
	steam.puffs(who.middle(), 30 if who == boss else 10, 3.4 if who == boss else 2.0)
	_sound("steam", who.position)
	_warm(1)


func _warm(halves: int) -> void:
	if hero.st != "dead" and hero.hp < hero.feel.max_hp:
		hero.heal(halves)
		ActJuice.burst(hero.position - Vector2(0, 40), 8, GameData.COLOURS.health)


func _sound(event: String, at: Vector2) -> void:
	SndLayers.play(event, {"weight": 2}, at, GameKitchen.SOUND)


# --- how it looks -----------------------------------------------------------------------------------------------------------------

## Slates that shine in the rain, and bricks below them.
func _tile(c: Node2D, m: ActMap, cell: Vector2i, kind: int, at: Vector2) -> bool:
	if kind != ActMap.SOLID:
		return false
	var t := float(m.tile)
	var is_ := func(dx: int, dy: int) -> bool: return cell.x + dx < 0 or cell.x + dx >= m.cols or cell.y + dy < 0 or cell.y + dy >= m.rows or m.kind(cell.x + dx, cell.y + dy) == ActMap.SOLID
	var free: bool = not is_.call(0, -1)
	var dice := (cell.x * 7 + cell.y * 13) % 11
	c.draw_rect(Rect2(at, Vector2(t, t)), place.colour(1))
	for row in 3:                          # bricks
		for i in 2:
			var x := i * 12 + (6 if (row + cell.y) % 2 == 0 else 0)
			if (dice + row * 3 + i * 5) % 4 < 2:
				c.draw_rect(Rect2(at + Vector2(minf(x, t - 6.0) + 1, row * 8 + 1), Vector2(minf(10.0, t - x), 6)), place.colour(2))
	for side: int in [-1, 1]:
		if not is_.call(side, 0):
			c.draw_rect(Rect2(at + Vector2(0.0 if side < 0 else t - 4.0, 0), Vector2(4, t)), place.colour(3))
			c.draw_rect(Rect2(at + Vector2(0.0 if side < 0 else t - 1.0, 0), Vector2(1, t)), place.colour(5))
	if not free:
		if not is_.call(0, -2):            # the shadow under the slates
			c.draw_rect(Rect2(at, Vector2(t, 3)), place.colour(0))
		return true
	c.draw_rect(Rect2(at, Vector2(t, 20)), place.colour(2))
	for row in 2:                          # slates, one row over the other
		for i in 3:
			var x := i * 8 + row * 4
			var y := 4 + row * 8
			c.draw_rect(Rect2(at + Vector2(x, y), Vector2(minf(7.0, t - x), 7)), place.colour(3 if (dice + i * 3 + row) % 4 != 0 else 2))
			c.draw_rect(Rect2(at + Vector2(x, y + 6), Vector2(minf(7.0, t - x), 1)), place.colour(1))
			if (dice + i + row * 2) % 5 == 0:
				c.draw_rect(Rect2(at + Vector2(x + 1, y), Vector2(3, 1)), place.colour(6))
	c.draw_rect(Rect2(at + Vector2(0, 19), Vector2(t, 1)), place.colour(0))
	c.draw_rect(Rect2(at, Vector2(t, 4)), place.colour(4))          # the ridge, wet
	c.draw_rect(Rect2(at, Vector2(t, 1)), place.colour(7))
	c.draw_rect(Rect2(at + Vector2(3 + dice, 1), Vector2(6 + dice % 5, 1)), place.colour(9))
	return true


func _draw_front(c: Node2D) -> void:
	if burns() and lit > 0:
		super(c)
		return
	c.draw_rect(Rect2(goal + Vector2(-14, -8), Vector2(28, 8)), place.colour(2))      # a cold bowl, and a thread of smoke
	c.draw_rect(Rect2(goal + Vector2(-14, -8), Vector2(28, 2)), place.colour(5))
	for i in 9:
		c.draw_rect(Rect2((goal + Vector2(sin(clock * 0.05 + i * 0.7) * (1.0 + i * 0.5), -12.0 - i * 5)).round(), Vector2(2, 4)), Color(place.colour(6), 0.5 - i * 0.05))
