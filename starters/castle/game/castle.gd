class_name GameCastle
extends GameRoom
## Many rooms in place of one (room.gd). ROOM holds all of them, and the castle finds them by itself: see rooms_of(). The picture stays in one room and
## slides into the next. Skills lie in it, and ways that need them; a seat heals him, and there he wakes when he has fallen, with all that he has found.

signal found(letter: String)           # of GameHalls.SKILLS
signal rested                          # on a seat where he did not sit before

static var again: Dictionary = {}      # what he keeps after a fall: room, and if they are there: skills, did, seat (its place), had (places of coins), seen (rooms), clock

var seats: Array = []                  # where he can rest
var seat: int = -1                     # the last one he sat on; -1: none yet
var lies: Dictionary = {}              # letter of a skill -> where it still lies
var seen: Dictionary = {}              # numbers of the rooms he has been in
var chart: GameChart
var banners := Node2D.new()
var says: Array = []                   # [name, words, colour, steps left] of what he has just found
var _took: int = 0
var _on_seat: bool = false
var _hint: ActHint                     # for the skill found last
var _press: Array = []
var _shown_for: Dictionary = {}        # letters of skills whose buttons have been shown


func _init() -> void:
	super()
	for f in foes:                     # those of the first game stay at home: here come ours
		remove_child(f)
		f.free()
	foes.clear()
	for letter: String in ["f"] + GameHalls.FOES.keys():
		for at: Vector2 in map.spawns.get(letter, []):
			foes.append(GameGuard.make_sort(letter, at))
			add_child(foes[-1])
			move_child(foes[-1], coins.get_index() + 1)      # behind the hero
	seats = map.spawns.get("s", [])
	for letter: String in GameHalls.SKILLS:
		if map.spawns.has(letter):
			lies[letter] = map.spawn(letter)
	for r in rooms_of(map):
		camera.rooms.append(Rect2i(r.position * map.tile, r.size * map.tile))
	banners.z_index = -50                # before the place, behind walls and everybody
	banners.draw.connect(_draw_banners)
	add_child(banners)
	chart = GameChart.new(self)
	add_child(chart)


func _ready() -> void:
	super()
	var him := hero as GameClimber
	if again.get("room") == GameData.ROOM:
		seat = seats.find(again.get("seat"))
		for letter: String in again.get("skills", []):
			him.learn(letter)
			lies.erase(letter)
		him.did = again.get("did", {})
		coins.lie.assign(coins.lie.filter(func(at: Vector2) -> bool: return not at in again.get("had", [])))
		for i in camera.rooms.size():
			if camera.rooms[i] in again.get("seen", []):
				seen[i] = true
		_took = again.get("clock", 0)
		if seat >= 0:
			him.place(seats[seat])
	him.place(_free(him.position))
	camera.follow(him)
	again = {}
	him.died.connect(func() -> void:
		again = keeps().merged({"clock": _main().clock if _main() != null else 0}, true))
	seen[camera.room] = true
	camera.room_changed.connect(func(i: int) -> void: seen[i] = true)


## What he has found and where he has been, for the next one that is built.
func keeps() -> Dictionary:
	var him := hero as GameClimber
	return {"room": GameData.ROOM, "seat": seats[seat] if seat >= 0 else null, "skills": him.skills.duplicate(), "did": him.did, "clock": _took,
		"had": map.spawns.get("o", []).map(func(at: Vector2) -> Vector2: return at - Vector2(0, 12)).filter(func(at: Vector2) -> bool: return not at in coins.lie), "seen": seen.keys().map(func(i: int) -> Rect2i: return camera.rooms[i])}


func _who() -> GameHero:
	return GameClimber.new()


## A seat or a start right beside a wall: his body is wider than a sign, so he stands as many px aside as he needs.
func _free(at: Vector2) -> Vector2:
	for off in map.tile + 1:
		for side: int in [1, -1]:
			var to := at + Vector2(off * side, 0)
			if not ActWorld.solid(Rect2i(int(to.x) - hero.size.x / 2, int(to.y) - hero.size.y, hero.size.x, hero.size.y)):
				return to
	return at


## The rooms of a map, in cells of GameHalls.CELL: cells side by side with a wall between them that is more open than closed are one room, and rooms of the
## same width above each other with a floor between them that is more open than closed. Whoever draws an opening in a wall has made a door.
static func rooms_of(m: ActMap) -> Array[Rect2i]:
	var c := GameHalls.CELL
	var open := func(a: Vector2i, b: Vector2i) -> bool: return m.kind(a.x, a.y) != ActMap.SOLID and m.kind(b.x, b.y) != ActMap.SOLID
	var out: Array[Rect2i] = []
	for y in ceili(float(m.rows) / c.y):
		for x in ceili(float(m.cols) / c.x):
			var cell := Rect2i(Vector2i(x, y) * c, c).intersection(Rect2i(0, 0, m.cols, m.rows))
			var free := range(cell.position.y, cell.end.y).filter(func(row: int) -> bool: return open.call(Vector2i(cell.position.x - 1, row), Vector2i(cell.position.x, row))).size()
			if x > 0 and free * 2 > cell.size.y:
				out[-1] = out[-1].merge(cell)
			else:
				out.append(cell)
	for i in range(out.size() - 1, -1, -1):              # from below: each looks for the one above it
		var r := out[i]
		for up in out.size():
			var u := out[up]
			if u.end.y == r.position.y and u.position.x == r.position.x and u.size.x == r.size.x:
				var free := range(r.position.x, r.end.x).filter(func(col: int) -> bool: return open.call(Vector2i(col, r.position.y - 1), Vector2i(col, r.position.y))).size()
				if free * 2 > r.size.x:
					out[up] = u.merge(r)
					out.remove_at(i)
				break
	return out


## The game round this castle: it counts the time.
func _main() -> GameMain:
	var n := get_parent()
	while n != null and not n is GameMain:
		n = n.get_parent()
	return n


func _physics_process(delta: float) -> void:
	if _took > 0 and teaches and _main() != null:
		_main().clock += _took
		_took = 0
	if not teaches:                    # behind the title they only stand there
		for f: Variant in foes:
			if is_instance_valid(f):
				f.rest_left = maxi(f.rest_left, GameHalls.CALM)
	super(delta)
	if not says.is_empty():
		says[3] -= 1
		if says[3] <= 0:
			says = []
	if hero.st == "dead" or hero.there:
		says = []
		return
	_find()
	_sit()
	_show_buttons()


## Whoever touches a skill has it, and the world holds its breath.
func _find() -> void:
	for letter: String in lies.keys():
		if not Rect2i(hero.box()).intersects(Rect2i(Vector2i(lies[letter]) - Vector2i(14, 40), Vector2i(28, 40))):
			continue
		var what: Dictionary = GameHalls.SKILLS[letter]
		var him := hero as GameClimber
		him.learn(letter)
		him.did.erase(what.until)
		ActStep.freeze(16)
		ActJuice.burst(lies[letter] - Vector2(0, 24), 50, what.colour)
		place.answer(lies[letter], 2.0)
		SndBox.play("level_up", lies[letter])
		lies.erase(letter)
		found.emit(letter)
		says = [what.name, what.says, what.colour, GameHalls.SAYS]


## The buttons of a skill that he has and has never used, also when he fell before he could try it.
func _show_buttons() -> void:
	var him := hero as GameClimber
	for letter in him.skills if teaches else ([] as Array[String]):
		var what: Dictionary = GameHalls.SKILLS[letter]
		if not him.did.has(what.until) and not _shown_for.has(letter):
			_shown_for[letter] = true
			_hint = ActHint.over(him, what.press, func() -> bool: return him.did.has(what.until) or not teaches, 40)
			_press = what.press
	if is_instance_valid(_hint) and "side" in _press:       # towards the wall: left or right, as he looks
		_hint.actions = _press.map(func(b: String) -> String: return ("act_right" if him.facing > 0 else "act_left") if b == "side" else b)


func _sit() -> void:
	var now := -1
	for i in seats.size():
		if hero.on_floor and absf(hero.position.x - seats[i].x) < 22.0 and absf(hero.position.y - seats[i].y) < 4.0:
			now = i
	if now >= 0 and not _on_seat:
		if now != seat or hero.hp < hero.feel.max_hp:
			SndBox.play("heal", seats[now])
			ActJuice.burst(seats[now] - Vector2(0, 40), 16, GameData.COLOURS.goal)
		if now != seat:
			rested.emit()
		seat = now
		hero.heal(hero.feel.max_hp)
	_on_seat = now >= 0


# --- how it looks -----------------------------------------------------------------------------------------------------------------

func _draw_front(c: Node2D) -> void:
	super(c)
	for i in seats.size():
		_seat(c, seats[i], i == seat)
	for letter: String in lies:
		_skill(c, letter, lies[letter])
	if not says.is_empty():
		var shown := clampf(mini(says[3], GameHalls.SAYS - says[3]) / 14.0, 0.0, 1.0)
		var small := 2.0 if ActText.width(says[1]) * 2.0 < camera.size.x - 16.0 else 1.0      # an upright phone
		var wide := maxf(ActText.width(says[1]) * small, 200.0) + 28.0
		var at := Vector2(camera.corner) + Vector2(camera.size.x * 0.5, 14)
		c.draw_rect(Rect2(at - Vector2(wide * 0.5, 8), Vector2(wide, 54)), Color(GameData.COLOURS.line, 0.8 * shown))
		for line: Array in [[says[0], 0, 3.0, says[2]], [says[1], 25, small, GameData.COLOURS.ink]]:      # large enough for a phone
			c.draw_set_transform(at + Vector2(0, line[1]), 0.0, Vector2(line[2], line[2]))
			ActText.write(c, Vector2.ZERO, line[0], Color(line[3], shown), true)
		c.draw_set_transform(Vector2.ZERO)


## On the back wall in the middle of every picture of a room, in the colour and with the sign of that room.
func _draw_banners() -> void:
	for i in camera.rooms.size():
		var r := camera.rooms[i]
		var look: Dictionary = GameHalls.BANNERS[i % GameHalls.BANNERS.size()]
		var cell := GameHalls.CELL * map.tile
		for y in range(r.position.y, r.end.y, cell.y):
			for x in range(r.position.x, r.end.x, cell.x):
				var at := Vector2(x + cell.x / 2, y + map.tile + 14)
				for part: Array in [[Rect2(-26, -4, 52, 3), 0.75], [Rect2(-22, 0, 44, 74), 0.5], [Rect2(-22, 0, 3, 74), 0.35], [Rect2(19, 0, 3, 74), 0.6], [Rect2(-19, 4, 38, 2), 0.2]]:
					banners.draw_rect(Rect2(at + part[0].position, part[0].size), (look.colour as Color).darkened(part[1]))
				for step in 11:                      # its two points
					banners.draw_rect(Rect2(at + Vector2(-22, 74 + step), Vector2(maxf(20.0 - step * 2, 1.0), 1)), (look.colour as Color).darkened(0.5))
					banners.draw_rect(Rect2(at + Vector2(2 + step * 2, 74 + step), Vector2(maxf(20.0 - step * 2, 1.0), 1)), (look.colour as Color).darkened(0.5))
				sign_of(banners, look.sign, at + Vector2(0, 38), (look.colour as Color).darkened(0.12), 5.0)


## A stool with a red cushion and a lamp beside it, which burns at the last one he sat on.
func _seat(c: Node2D, at: Vector2, his: bool) -> void:
	for part: Array in [[Rect2(-15, -15, 4, 15), 3], [Rect2(11, -15, 4, 15), 3], [Rect2(-17, -19, 34, 5), 4], [Rect2(-17, -19, 34, 1), 7], [Rect2(20, -46, 2, 46), 3], [Rect2(16, -48, 10, 3), 5]]:
		c.draw_rect(Rect2(at + part[0].position, part[0].size), place.colour(part[1]))
	c.draw_rect(Rect2(at + Vector2(-14, -24), Vector2(28, 5)), Color("#a8324a"))
	c.draw_rect(Rect2(at + Vector2(-14, -24), Vector2(28, 1)), Color("#e8697a"))
	if his:
		var high := roundf(5.0 + sin(clock * 0.21) * 1.6)
		_disc(c, at + Vector2(21, -54), 24.0, Color(GameData.COLOURS.light, 0.12))
		c.draw_rect(Rect2(at + Vector2(18, -48 - high), Vector2(6, high)), GameData.COLOURS.goal)
		c.draw_rect(Rect2(at + Vector2(20, -50 - high), Vector2(2, high)), Color.WHITE)


func _skill(c: Node2D, letter: String, at: Vector2) -> void:
	var what: Dictionary = GameHalls.SKILLS[letter]
	var middle := (at + Vector2(0, -24 + sin(clock * 0.05) * 4.0)).round()
	_disc(c, middle, 30.0 + sin(clock * 0.08) * 3.0, Color(what.colour, 0.14))
	_disc(c, middle, 18.0, Color(what.colour, 0.16))
	sign_of(c, what.sign, middle, what.colour, 2.0)
	for i in 6:
		var life := fmod(clock * 0.006 + i * 0.37, 1.0)
		c.draw_rect(Rect2((middle + Vector2(sin(i * 5.1 + life * 3.0) * 22.0, 14.0 - life * 44.0)).round(), Vector2(2, 2)), Color(what.colour, 1.0 - life))


## A skill as a small sign of whole px, k px each: also beside the map in the corner.
static func sign_of(c: CanvasItem, rows: Array, middle: Vector2, colour: Color, k: float) -> void:
	var middle_of := Vector2(rows[0].length(), rows.size()) * 0.5
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x] == "#":
				c.draw_rect(Rect2((middle + (Vector2(x, y) - middle_of) * k).round(), Vector2(k, k)), colour.lerp(Color.WHITE, 0.55 if y < 2 else 0.0))
