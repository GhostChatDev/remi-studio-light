class_name TalToasts
extends Control
## Short words at the left that go away by themselves: a thing found, a new job, a level. And the name of a room in the middle when one comes in.
##   screens.toasts.say("Not enough coins.")          all that the tale tells comes by itself (words: toast.* in words.json)

const LIFE: int = 210                                # steps
const MOST: int = 5
const COLOURS: Dictionary = {"level": "gold", "quest_new": "gold", "quest_done": "good", "secret": "gold", "not_saved": "bad", "pattern": "gold", "skill": "gold", "stone": "gold"}
const SOUNDS: Dictionary = {"item": "coin", "level": "level_up", "quest_new": "select", "quest_done": "level_up", "secret": "catch", "pattern": "catch", "skill": "level_up", "not_saved": "warn", "stone": "level_up"}
const NOT: Array[String] = ["xp", "room", "time"]

var host: TalScreens
var list: Array[Dictionary] = []                     # {"words", "t", "colour", "item", "what", "n"}
var _place: Dictionary = {"words": "", "area": "", "t": 999}
var _box: VBoxContainer


func _ready() -> void:
	host.tale.told.connect(_told)
	host.tale.entered.connect(func(room: String, _letter: String) -> void: place(room))


func relook() -> void:
	if _box != null:
		_box.queue_free()
	_box = VBoxContainer.new()
	_box.mouse_filter = MOUSE_FILTER_IGNORE
	_box.add_theme_constant_override("separation", host.look.px(0.2))
	add_child(_box)
	_fill()


func say(words: String, colour: String = "ink") -> void:
	_add({"words": words, "colour": colour, "what": "", "item": "", "n": 0})


func clear() -> void:
	list.clear()
	_fill()


func place(room: String) -> void:
	_place = {"words": host.tale.book.t("room." + room), "area": host.tale.book.t("area." + host.tale.book.rooms[room].area), "t": 0}


func _told(what: String, how: Dictionary) -> void:
	if SOUNDS.has(what):
		SndBox.play(SOUNDS[what])
	if what in NOT:
		return
	var n: int = how.get("n", 0)
	var item: String = how.get("id", "") if what in ["item", "craft", "eat"] else ""
	for l in list:                                    # the same again while it is still there: one line, the sum
		if l.what == what and l.item == item and what in ["item", "coins"] and (l.n > 0) == (n > 0):
			n += l.n
			list.erase(l)
			break
	var id := "spent" if what == "coins" and n < 0 else what
	var all := how.merged({"n": n}, true)
	if what == "rest":
		all.time = host.tale.book.t("time." + how.time)
	if what == "item" and n == 1:
		id = "item_one"
	_add({"words": host.tale.book.t("toast." + id, all), "colour": COLOURS.get(what, "ink"), "what": what, "item": item, "n": n})


## In a big screen (or a talk at the top) only what happens there is told, below; the rest waits until it is shut.
func _in_frame() -> bool:
	return host.top != null and (host.top.what != "talk" or host.talk_above)


func _add(l: Dictionary) -> void:
	l.t = 0
	l.over = _in_frame()
	list.append(l)
	if l.what == "level":                             # the newest level says it all
		list = list.filter(func(o: Dictionary) -> bool: return o == l or o.what != "level")
	while list.size() > _room_for():
		list.pop_front()
	_fill()


## On a phone the cross stands below them.
func _room_for() -> int:
	return MOST if not TchPad.on() else clampi(floori((host.look.view.y * 0.58 - host.look.size * 6.2) / (host.look.size * 1.7)), 1, MOST)


func _fill() -> void:
	if _box == null:
		return
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()
	var look := host.look
	for l in list:
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", look.box("card", Color(look.colour("panel"), 0.94), look.colour("card_edge"), 1.5 if l.get("over", false) else 0.0, 0.3))
		card.size_flags_horizontal = SIZE_SHRINK_BEGIN
		var row := HBoxContainer.new()
		if host.tale.book.items.has(l.item):
			row.add_child(TalIcon.of(host.tale.book.items[l.item], look.px(1.2)))
		row.add_child(look.fitting(l.words, look.view.x * 0.42, 0.92, look.get(l.colour)))
		card.add_child(row)
		TalLook.untouched(card)
		_box.add_child(card)
		l.card = card


func _physics_process(_delta: float) -> void:
	var gone := false
	var frame := _in_frame()
	var newest: Dictionary = {}
	for l in list:
		newest = l if l.over else newest
	for l in list:
		l.t += int(l.over or not frame)
		gone = gone or l.t > LIFE
		if is_instance_valid(l.get("card")):
			l.card.visible = l == newest if frame else true
			l.card.size_flags_horizontal = SIZE_SHRINK_CENTER if frame else SIZE_SHRINK_BEGIN
			l.card.modulate.a = clampf((LIFE - l.t) / 20.0, 0.0, 1.0)
	if gone:
		list = list.filter(func(l: Dictionary) -> bool: return l.t <= LIFE)
		_fill()
	_box.reset_size()
	if frame:
		_box.position = Vector2((host.look.view.x - _box.size.x) * 0.5, host.look.view.y - _box.size.y - host.look.size * 0.5)
	else:
		_box.position = Vector2(host.look.size * 0.8, host.look.size * 6.2)
	if _place.t < 170:
		_place.t += int(host.top == null)
		queue_redraw()


func _draw() -> void:
	if _place.t >= 170 or host.top != null:
		return
	var look := host.look
	var a := clampf(minf(_place.t / 20.0, (170 - _place.t) / 30.0), 0.0, 1.0)
	var font := look.theme.default_font
	for spec: Array in [[_place.area, 0.95, look.soft, -2.0], [_place.words, 2.0, look.ink, 0.0]]:
		var s := look.px(spec[1])
		var at := Vector2(0, maxf(look.view.y * 0.29, look.size * 7.0) + spec[3] * look.size)
		draw_string_outline(font, at, spec[0], HORIZONTAL_ALIGNMENT_CENTER, look.view.x, s, look.px(0.35), Color(look.dark, a))
		draw_string(font, at, spec[0], HORIZONTAL_ALIGNMENT_CENTER, look.view.x, s, Color(spec[2], a))
