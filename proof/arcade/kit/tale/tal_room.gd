class_name TalRoom
extends Node2D
## The things of one room of the tale at their letters: people by time of day, chests, finds, doors, stones, and where foes wait. Up uses what is near.
##   var map := TalRoom.map_of(tale, 64)                         an ActMap from the lines in world.json; null: the game builds its own
##   var room := TalRoom.make(tale, screens, map, 240.0); map.add_sibling(room)
##   room.hero = func() -> Vector2: return hero.position         room.may = func() -> bool: return not hero_is_busy
##   room.goes.connect(func(to: String, letter: String) -> void: ..., CONNECT_DEFERRED)     tale.enter(to, letter), then build that room (deferred: this one goes away)
##   room.meets.connect(func(letter: String, group: Dictionary, at: Vector2) -> void: ...)     foes; when all are beaten: room.beaten(letter)

signal goes(to: String, letter: String)
signal meets(letter: String, group: Dictionary, at: Vector2)

const SEES: float = 3.2                  # times the hero's height: so near she comes before a group of foes begins

var tale: TalGame
var screens: TalScreens
var map: ActMap
var tall: float = 240.0
var hero: Callable = Callable()
var may: Callable = Callable()
var painter: Callable = Callable()
var things: Array[TalThing] = []
var fights: Dictionary = {}              # letter -> "waits", "on" or "over"
var _old: bool = true


static func map_of(of: TalGame, tile: int, room: String = "") -> ActMap:
	var lines: Array = of.book.rooms[room if room != "" else of.now.room].map
	return ActMap.make(lines, tile) if not lines.is_empty() else null


static func make(of: TalGame, on: TalScreens, on_map: ActMap, hero_tall: float) -> TalRoom:
	var r := TalRoom.new()
	r.tale = of
	r.screens = on
	r.map = on_map
	r.tall = hero_tall
	return r


func _ready() -> void:
	tale.changed.connect(func() -> void: _old = true)
	var foes: Dictionary = _row().foes
	for letter: String in foes:
		var g: Dictionary = foes[letter]
		fights[letter] = "waits" if TalAsk.yes(g.when, tale) and not (g.once and tale.now.opened.has(_id(letter))) else "over"
	_refresh()


func _row() -> Dictionary:
	return tale.book.rooms[tale.now.room]


func _id(letter: String) -> String:
	return "%s.%s" % [tale.now.room, letter]


func hero_x() -> float:
	return hero.call().x if hero.is_valid() else 0.0


func is_near(x: float) -> bool:
	return absf(x - hero_x()) < tall * 6.0


# --- what is there now -----------------------------------------------------------------------------------------------------------------------------

func _refresh() -> void:
	_old = false
	var r := _row()
	var wanted := {}
	var here := tale.people.here(tale.now.room)
	for letter: String in here:
		wanted["person " + here[letter]] = [letter, here[letter], tale.book.people[here[letter]]]
	for letter: String in r.chests:
		if TalAsk.yes(r.chests[letter].when, tale) or tale.now.opened.has(_id(letter)):
			wanted["chest " + letter] = [letter, "", r.chests[letter]]
	for letter: String in r.finds:
		if tale.map.is_there(_id(letter)):
			wanted["find " + letter] = [letter, r.finds[letter].item, r.finds[letter]]
	for letter: String in r.doors:
		wanted["door " + letter] = [letter, "", r.doors[letter]]
	for letter: String in r.stones:
		wanted["stone " + letter] = [letter, "", {}]
	for t: TalThing in things.duplicate():
		if not wanted.has(t.name.replace("_", " ")) or wanted[t.name.replace("_", " ")][0] != TalBook.spot(t.id).letter:
			things.erase(t)
			t.free()
	for key: String in wanted:
		var node := key.replace(" ", "_")
		var t: TalThing = get_node_or_null(node)
		if t == null:
			t = _add(node, key.get_slice(" ", 0), wanted[key])
		_state(t)


func _add(node: String, kind: String, spec: Array) -> TalThing:
	var t := TalThing.new()
	t.name = node
	t.kind = kind
	t.id = _id(spec[0])
	t.what = spec[1]
	t.row = spec[2]
	t.tall = tall
	t.room = self
	t.position = map.spawn(spec[0])
	add_child(t)
	things.append(t)
	return t


func _state(t: TalThing) -> void:
	var letter: String = TalBook.spot(t.id).letter
	match t.kind:
		"person": t.sign = tale.people.sign(t.what)
		"chest": t.is_open = tale.now.opened.has(t.id)
		"door": t.is_open = not tale.map.is_shut(tale.now.room, letter)
		"stone": t.is_open = t.id in tale.now.stones
	t.queue_redraw()


# --- every step ------------------------------------------------------------------------------------------------------------------------------------

func _physics_process(_delta: float) -> void:
	if not hero.is_valid():
		return
	if _old:
		_refresh()
	var at: Vector2 = hero.call()
	var part := Vector2(at.x / (map.cols * map.tile), at.y / (map.rows * map.tile))
	screens.stands = part.clamp(Vector2.ZERO, Vector2.ONE)
	tale.map.walk(part.x, clampf(part.y - 0.01, 0.0, 0.99))
	_foes(at)
	var best := nearest(at)
	screens.at_stone = best != null and best.kind == "stone"
	for t in things:
		t.near = t == best
	if best == null or screens.is_open() or is_fighting():
		return
	screens.hud.prompt(words_for(best), use.bind(best), may)
	if (not may.is_valid() or may.call()) and Input.is_action_just_pressed("act_up"):
		use(best)


func nearest(at: Vector2) -> TalThing:
	var best: TalThing = null
	var least := INF
	for t in things:
		var far := absf(t.position.x - at.x) - (tall * 0.12 if t.sign != "" else 0.0)
		if absf(t.position.y - at.y) < tall * 0.5 and far < t.reach() and far < least and not (t.kind == "chest" and t.is_open):
			best = t
			least = far
	return best


func words_for(t: TalThing) -> String:
	match t.kind:
		"person": return "%s: %s" % [tale.book.t("act.talk"), tale.book.t("person." + t.what)]
		"chest": return tale.book.t("act.open")
		"find": return tale.book.t("act.take")
		"door": return "%s: %s" % [tale.book.t("act.door"), tale.book.t("room." + t.row.to)] if t.is_open else tale.book.t("act.shut")
	return tale.book.t("act.stone")


func _foes(at: Vector2) -> void:
	for letter: String in fights:
		var place := map.spawn(letter)
		if fights[letter] == "waits" and not is_fighting() and absf(place.x - at.x) < tall * SEES and not screens.is_open():
			fights[letter] = "on"
			meets.emit(letter, _row().foes[letter], place)


func is_fighting() -> bool:
	return "on" in fights.values()


## The game says so when the last foe of a group is down. Each of them went to tale.beat(name) before.
func beaten(letter: String) -> void:
	fights[letter] = "over"
	if _row().foes[letter].once:
		tale.now.opened[_id(letter)] = tale.now.day
	if not fights.values().any(func(how: String) -> bool: return how != "over"):
		tale.clear_room(tale.now.room)


# --- using it --------------------------------------------------------------------------------------------------------------------------------------

func use(t: TalThing) -> void:
	var letter: String = TalBook.spot(t.id).letter
	match t.kind:
		"person": screens.talk(tale.talk_to(t.what))
		"find": tale.open(t.id)
		"chest": _open_chest(t)
		"stone": _rest_at(letter)
		"door":
			var d := tale.map.door(tale.now.room, letter)
			if d.has("no"):
				SndBox.play("menu")
				return screens.toasts.say(why_not(d.no, "no.door"))
			SndBox.play("door")
			goes.emit(d.to, d.letter)


func _open_chest(t: TalThing) -> void:
	if t.row.key != "" and tale.bag.count(t.row.key) == 0:
		SndBox.play("menu")
		return screens.toasts.say(tale.book.t("no.chest", {"what": tale.book.t("item." + t.row.key)}))
	screens.pick_lock(t.row.lock, func() -> void:
		SndBox.play("coin")
		tale.open(t.id))


## Healed and saved at once; then she may rest until another time of day or travel.
func _rest_at(letter: String) -> void:
	tale.map.touch_stone(letter)
	var b := tale.book
	var until := "morning" if tale.time() in ["evening", "night"] else "evening"
	var answers: Array = [[b.t("ui.go_on"), Callable()], [b.t("ui.rest_until", {"time": b.t("time." + until)}), func() -> void:
		tale.rest(until)
		tale.slots.save()]]
	if tale.now.stones.size() > 1:
		answers.append([b.t("ui.travel"), func() -> void: screens.open("map")])
	screens.ask(b.t("ui.stone"), answers)


## What a shut door asks for, in words: the name of the skill or the thing; else only that something is missing.
func why_not(ask: String, words: String) -> String:
	for p: Dictionary in TalAsk.parts(ask):
		var group: String = {"knows": "skill", "has": "item", "wears": "item", "seen": "room", "cleared": "room"}.get(p.word, "")
		if group != "" and not p.not and not TalAsk.yes("%s %s" % [p.word, " ".join(p.args)], tale):
			return tale.book.t(words, {"what": tale.book.t("%s.%s" % [group, p.args[0]])})
	return tale.book.t("no.way")
