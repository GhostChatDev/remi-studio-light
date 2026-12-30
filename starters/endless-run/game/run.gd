class_name GameRun
extends GameRoom
## A way without an end in place of a room (room.gd): the next part is laid before he sees it, the first one goes when it is far behind.
## Every hundred metres stands a post: its lamp lights up when he passes, and he gets a little faster. A flag stands where he came at his best.

const POST: int = 84                   # px that a post is high
const LAMPS: float = 9.0

static var best: int = -1              # metres; read from the disk once
static var number: int = 0             # of the way: the same number is the same way. 0: a new one each time
static var knows: Dictionary = {}      # letters of HINTS that he has done, also in the run before

var track := GameTrack.new(number if number > 0 else randi())
var parts: Array[ActMap] = []
var far: int = 0                       # metres of this run
var _before: float = -1.0              # where he was a step ago
var _flag: int                         # where it stands in this run
var dark: float = GameRoad.DARK.far        # px from him to the dark behind him
var _given: int = 0                    # hearts that his coins gave back


func _init() -> void:
	if best < 0:
		var file := ConfigFile.new()
		file.load(_file())
		best = int(file.get_value("run", "best", 0))
	_flag = best
	_learned = knows
	GameData.ROOM = track.next()
	super()
	coins.endless = true
	parts.append(map)
	_deepen(map)
	hero.died.connect(func() -> void:
		if hero.position.y > map.area().end.y:             # fallen: the picture stays where he was
			camera.target = null
		if far > best:
			best = far
			var file := ConfigFile.new()
			file.set_value("run", "best", best)
			file.save(_file()))


static func _file() -> String:
	return GameMain.settings_file.get_basename() + "_best.cfg"


func _physics_process(delta: float) -> void:
	var here := hero.position - map.position               # jump hangs over his head until he has done it once, cut where he first needs it
	map.spawns["a"] = [here]
	_before = hero.position.x if _before < 0.0 else _before
	map.spawns["b"] = map.spawns.get("b", []).filter(func(at: Vector2) -> bool: return at.x > here.x - GameData.TILE * 2)
	super(delta)
	(hero as GameRunner).runs = teaches
	if teaches:
		_further((hero as GameRunner).metres())
		_dark_comes()
	if parts[-1].area().position.x < hero.position.x + GameData.PICTURE.x:
		_lay()
	if parts.size() > 3:
		_forget()


## Whoever stumbles or stands before a step sees the dark come into the picture. It takes a heart and falls back.
func _dark_comes() -> void:
	var gone := hero.position.x - _before
	_before = hero.position.x
	if GameRoad.DARK.far <= 0 or hero.st in ["dead", "hurt"] or not ActStep.running():
		return
	var was := dark
	var pace := GameTrack.pace((hero as GameRunner).metres())
	dark = minf(dark + maxf(gone - pace, -pace) + GameRoad.DARK.back, GameRoad.DARK.far)
	if was > 120.0 and dark <= 120.0:
		SndBox.play("warn", hero.position)
	if dark <= 14.0:
		dark = GameRoad.DARK.far
		hero.take({"name": "dark", "damage": 2, "dir": 1, "knock": 0.0})


## Metres, posts, and the hearts for his coins.
func _further(metres: int) -> void:
	if metres / int(GameRoad.RUN.every) > far / int(GameRoad.RUN.every):
		var lamp := Vector2(hero.position.x, (GameRoad.HIGH - 2) * GameData.TILE - POST)
		SndBox.play("select", lamp)
		ActJuice.burst(lamp, 14, GameData.COLOURS.goal)
		place.answer(lamp, 1.0)
	if _flag > 0 and far <= _flag and metres > _flag:
		SndBand.sting("won")
		ActJuice.burst(hero.position - Vector2(0, 50), 40, GameData.COLOURS.goal)
	far = maxi(far, metres)
	if coins.has() / int(GameRoad.RUN.heart) > _given:
		_given += 1
		if hero.hp < hero.feel.max_hp:
			hero.heal(2)
			SndBox.play("level_up", hero.position)
			ActJuice.burst(hero.position - Vector2(0, 50), 20, GameData.COLOURS.health)


func _lay() -> void:
	var part := ActMap.make(track.next(), GameData.TILE)
	part.position.x = parts[-1].area().end.x
	part.colours = map.colours
	part.painter = _tile
	_deepen(part)
	add_child(part)
	move_child(part, front.get_index())
	parts.append(part)
	var new: Array[Node2D] = []
	for at: Vector2 in part.spawns.get("f", []):
		foes.append(GameFoe.make_at(at + part.position))
		add_child(foes[-1])
		foes[-1].place(foes[-1].position)
		new.append(foes[-1])
	for at: Vector2 in part.spawns.get("o", []):
		coins.lie.append(at + part.position - Vector2(0, 12))
		coins.all += 1
	for who: Node2D in new + part.get_children().filter(func(n: Node) -> bool: return not n is StaticBody2D and n.name != &"Depth"):
		place.light_on(who)


## What lies behind him is gone, also the coins and foes that he left there.
func _forget() -> void:
	parts.pop_front().free()
	map = parts[0]
	for f: Variant in foes:
		if is_instance_valid(f) and f.position.x < map.position.x:
			f.queue_free()
	foes = foes.filter(func(f: Variant) -> bool: return is_instance_valid(f) and not f.is_queued_for_deletion())
	var before := coins.lie.size()
	coins.lie = coins.lie.filter(func(at: Vector2) -> bool: return at.x > map.position.x)
	coins.all -= before - coins.lie.size()


func _who() -> GameHero:
	return GameRunner.new()


func tells() -> String:
	if hero.st != "dead":
		return "%d M" % far
	return "%d M    %s" % [far, GameData.WORDS.new if far > _flag else "%s %d M" % [GameData.WORDS.best, _flag]]


func reached() -> bool:
	return false                       # there is no end, only further


# --- how it looks -----------------------------------------------------------------------------------------------------------------

## Out of a hole comes light, so one sees from far where the ground ends.
func _deepen(part: ActMap) -> void:
	var depth := Node2D.new()
	depth.name = "Depth"
	depth.show_behind_parent = true
	depth.draw.connect(func() -> void:
		var t := part.tile
		for x in part.cols:
			if part.kind(x, part.rows - 1) != ActMap.SOLID:
				for i in 6:
					depth.draw_rect(Rect2(x * t, (part.rows - 2) * t + i * 8, t, 8), place.colour([4, 5, 5, 6, 7, 8][i])))
	part.add_child(depth)


## Ground with grass on it, crates, planks on two feet. Spikes are drawn by the map itself.
func _tile(c: Node2D, m: ActMap, cell: Vector2i, kind: int, at: Vector2) -> bool:
	var t := float(m.tile)
	var is_ := func(dx: int, dy: int, what: int) -> bool: return cell.y + dy in range(m.rows) and cell.x + dx in range(m.cols) and m.kind(cell.x + dx, cell.y + dy) == what
	var dice := (cell.x * 7 + cell.y * 13) % 5
	match kind:
		ActMap.SOLID:
			var free: bool = cell.y > 0 and not is_.call(0, -1, ActMap.SOLID)
			c.draw_rect(Rect2(at, Vector2(t, t)), place.colour(1))
			if free or not is_.call(0, -2, ActMap.SOLID):      # lighter earth on top, and it ends in teeth
				for i in 4:
					c.draw_rect(Rect2(at + Vector2(i * 6, 0), Vector2(6, t if free else 4.0 + (i * 5 + dice * 3) % 11)), place.colour(2))
			if dice < 3:
				c.draw_rect(Rect2(at + Vector2(3 + dice * 7, 15 - dice * 2), Vector2(6, 3)), place.colour(3 if free else 2))
			for side: int in [-1, 1]:
				if not is_.call(side, 0, ActMap.SOLID) and cell.x + side in range(m.cols):
					c.draw_rect(Rect2(at + Vector2(0.0 if side < 0 else t - 5.0, 0), Vector2(5, t)), place.colour(3))
					c.draw_rect(Rect2(at + Vector2(0.0 if side < 0 else t - 2.0, 0), Vector2(2, t)), place.colour(7))
			if free:
				c.draw_rect(Rect2(at, Vector2(t, 8)), place.colour(3))
				c.draw_rect(Rect2(at, Vector2(t, 4)), place.colour(5))
				c.draw_rect(Rect2(at, Vector2(t, 1)), place.colour(8))
				for i in 4:                                    # blades of grass, and their roots
					var x := float((i * 6 + cell.x * 5) % 24)
					c.draw_rect(Rect2(at + Vector2(x, -2 - (i + dice) % 4), Vector2(1, 3 + (i + dice) % 4)), place.colour(5 + i % 2 * 2))
					c.draw_rect(Rect2(at + Vector2(x, 8), Vector2(2, 2 + (i * 3 + dice) % 5)), place.colour(3))
		ActMap.WEAK:
			for part: Array in [[0.0, 0], [1.0, 2], [4.0, 1]]:
				c.draw_rect(Rect2(at, Vector2(t, t)).grow(-part[0]), place.colour(part[1], 1) if part[0] > 0.0 else place.colour(0))
			c.draw_line(at + Vector2(5, 5), at + Vector2(t - 5, t - 5), place.colour(2, 1), 3.0)
			c.draw_rect(Rect2(at + Vector2(1, 1), Vector2(t - 2, 1)), place.colour(3, 1))
		ActMap.ONE_WAY:
			c.draw_rect(Rect2(at, Vector2(t, 6)), place.colour(1))
			c.draw_rect(Rect2(at, Vector2(t, 4)), place.colour(2, 1))
			c.draw_rect(Rect2(at, Vector2(t, 1)), place.colour(4, 1))
			for side: int in [-1, 1]:
				if not is_.call(side, 0, ActMap.ONE_WAY):
					c.draw_rect(Rect2(at + Vector2(3.0 if side < 0 else t - 6.0, 6), Vector2(3, 7)), place.colour(1))
		_:
			return false
	return true


## The posts, the flag and the dark, and nothing else: there is no goal.
func _draw_front(c: Node2D) -> void:
	var view := ActWorld.view()
	if GameRoad.DARK.far > 0:
		_draw_dark(c, view)
	var ground := float((GameRoad.HIGH - 2) * GameData.TILE)
	var every := int(GameRoad.RUN.every)
	for n in range(maxi(ceili(((view.position.x - 60.0) / GameData.TILE - 4) / every), 1), int((view.end.x + 60.0) / GameData.TILE - 4) / every + 1):
		var at := Vector2((n * every + 4.5) * GameData.TILE, ground).round()
		var on := far >= n * every
		c.draw_rect(Rect2(at + Vector2(-3, -POST), Vector2(6, POST)), place.colour(1))
		c.draw_rect(Rect2(at + Vector2(-3, -POST), Vector2(2, POST)), place.colour(4))
		if on:
			for r: float in [30.0, 18.0]:
				_disc(c, at - Vector2(0, POST + 9), r + sin(clock * 0.07) * 2.0, Color(GameData.COLOURS.light, 0.16))
		c.draw_rect(Rect2(at + Vector2(-LAMPS, -POST - 18), Vector2(LAMPS * 2.0, 20)), place.colour(0))
		c.draw_rect(Rect2(at + Vector2(-LAMPS + 3, -POST - 15), Vector2(LAMPS * 2.0 - 6, 14)), GameData.COLOURS.goal if on else place.colour(3))
		_word(c, at + Vector2(0, -POST + 14), "%d" % (n * every), GameData.COLOURS.ink)
	if _flag > 0:
		var at := Vector2((_flag + 4.5) * GameData.TILE, ground).round()
		if view.grow(80).has_point(Vector2i(at)):
			c.draw_rect(Rect2(at + Vector2(-2, -110), Vector2(3, 110)), place.colour(7))
			for i in 24:
				var y := roundf(sin(clock * 0.1 + i * 0.3) * i * 0.1)
				c.draw_rect(Rect2(at + Vector2(1 + i * 2, -108 + y + i * 0.3), Vector2(2, 22 - i * 0.6)), GameData.COLOURS.health)
			_word(c, at + Vector2(22, -101), GameData.WORDS.best, GameData.COLOURS.ink)


## Three edges that breathe, one behind the other, and a few eyes in it.
func _draw_dark(c: Node2D, view: Rect2i) -> void:
	var edge := hero.position.x - dark
	for layer in 3:
		for y in range(view.position.y / 6 * 6, view.end.y, 6):
			var to := edge + 22.0 - layer * 16.0 + roundf((sin(y * 0.045 + clock * 0.07 + layer) * 3.0 + sin(y * 0.11 - clock * 0.05) * 2.0)) * 3.0
			if to > view.position.x:
				c.draw_rect(Rect2(view.position.x, y, to - view.position.x, 6), Color(place.colour(0), [0.35, 0.6, 1.0][layer]))
	for i in 3:
		var at := Vector2(edge - 34.0 - i * 9, view.end.y - 90.0 - i * 62.0 + sin(clock * 0.04 + i * 2.0) * 8.0).round()
		if (clock / 7 + i * 13) % 31 > 1 and at.x > view.position.x:
			for x: int in [0, 9]:
				c.draw_rect(Rect2(at + Vector2(x, 0), Vector2(4, 6)), GameData.COLOURS.goal)


func _word(c: Node2D, middle: Vector2, text: String, colour: Color) -> void:
	c.draw_set_transform(middle, 0.0, Vector2(2, 2))
	ActText.write(c, Vector2.ZERO, text, colour, true)
	c.draw_set_transform(Vector2.ZERO)
