class_name TalHud
extends Control
## What is seen while one plays: health, level, money, food; the job one follows; what the button does here; three buttons for thumbs.
##   screens.hud.shows = {"job": false}            away with a part: health, level, coins, food, job
##   screens.hud.prompt("Talk: Dorrit", func() -> void: ...)      each step, by TalRoom; the words name the button, on a phone they are the button.
##   A third word, func() -> bool, says whether she can do it now

var host: TalScreens
var shows: Dictionary = {}
var _offer: Button
var _offer_does: Callable
var _offer_may: Callable
var _offer_t: int = 0
var _row: HBoxContainer
var _seen: Array = []
var _old: bool = true                     # something changed; jobs and bag are only gone through then, not in every step
var _quick: Array = []


func _ready() -> void:
	host.tale.changed.connect(func() -> void: _old = true)


func relook() -> void:
	for c in get_children():
		c.queue_free()
	_offer = host.look.button("", _use, "offer")
	_offer.focus_mode = FOCUS_NONE
	_offer.visible = false
	_offer.clip_text = true
	_offer.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	add_child(_offer)
	_row = HBoxContainer.new()
	_row.mouse_filter = MOUSE_FILTER_IGNORE
	for spec: Array in [["bag", func() -> void: host.open("bag")], ["map", func() -> void: host.open("map")], ["eat", host.quick_eat]]:
		var b := host.look.button(host.tale.book.t("act." + spec[0]), spec[1], spec[0])
		b.focus_mode = FOCUS_NONE
		b.modulate.a = 0.86
		_row.add_child(b)
	add_child(_row)
	queue_redraw()


## A thumb or the mouse on the words: the same as the button, so not in the middle of a jump.
func _use() -> void:
	if _offer_does.is_valid() and (not _offer_may.is_valid() or _offer_may.call()):
		_offer_does.call()


func is_shown() -> bool:
	return host.top == null and host.tale.now.room != "" and host.may_open


func prompt(words: String, does: Callable, may: Callable = Callable()) -> void:
	_offer_does = does
	_offer_may = may
	_offer_t = 2
	var key := "" if TchPad.on() else host.button_name("act_up")
	var text := words if key == "" else "%s   %s" % [key, words]
	if _offer.text != text:
		_offer.text = text
		var look := host.look                         # long names end in three dots; on a phone the thumbs need both sides
		var wide := look.theme.default_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, look.px(1.0)).x + look.size * 1.6
		_offer.custom_minimum_size.x = minf(wide, look.view.x * (0.42 if TchPad.on() else 0.8))
		_offer.reset_size()


func _physics_process(_delta: float) -> void:
	_old = _old or not visible
	visible = is_shown()
	_offer_t -= int(_offer_t > 0)
	_offer.visible = _offer_t > 0
	_offer.position = Vector2((host.look.view.x - _offer.size.x) * 0.5, host.look.view.y - _offer.size.y - host.look.size * 0.9 - host.remark.high())
	_row.visible = TchPad.on()
	_row.position = Vector2((host.look.view.x - _row.size.x) * 0.5, host.look.size * 0.6)
	var quick := [host.tale.now.health, shows.duplicate()]
	if visible and (_old or quick != _quick):
		_old = false
		_quick = quick
		var now := _all()
		if now != _seen:
			_seen = now
			queue_redraw()


func _all() -> Array:
	var g := host.tale
	return [g.now.health, g.most_health(), g.now.level, g.now.free, g.now.coins, g.bag.best_food(), _job(), shows.duplicate()]


## The job she follows, or the first that is open: [title, lines]
func _job() -> Array:
	var best: Dictionary = {}
	for q in host.tale.quests.log():
		if not q.done and (best.is_empty() or q.id == host.tale.now.follows):
			best = q
	if best.is_empty():
		return []
	return [best.title, best.aims.map(func(a: Dictionary) -> String: return a.text + ("  %d/%d" % [a.n, a.of] if a.of > 1 else ""))]


func _draw() -> void:
	var look := host.look
	var g := host.tale
	var u := look.size
	var at := Vector2(u * 0.8, u * 0.8)
	if shows.get("health", true):
		var most := g.most_health()
		var wide := u * clampf(7.0 + most * 0.02, 7.0, 13.0)
		var part := clampf(float(g.now.health) / most, 0.0, 1.0)
		draw_style_box(look.box("card", Color(look.dark, 0.85)), Rect2(at, Vector2(wide, u * 1.3)))
		draw_rect(Rect2(at + Vector2(u, u) * 0.18, Vector2((wide - u * 0.36) * part, u * 0.94)), look.bad if part < 0.3 else Color("#c9584f"))
		_write(at + Vector2(0, u * 0.98), "%d / %d" % [g.now.health, most], 0.9, look.ink, wide, HORIZONTAL_ALIGNMENT_CENTER)
		at.y += u * 2.5
	var words: Array[String] = []
	if shows.get("level", true):
		words.append("%s %d%s" % [g.book.t("ui.level"), g.now.level, "  +%d" % g.now.free if g.now.free > 0 else ""])
	if shows.get("coins", true):
		words.append(g.book.t("ui.coins", {"n": g.now.coins}))
	_write(at, "    ".join(words), 0.9, look.gold)
	var food := g.bag.best_food()
	if shows.get("food", true) and food != "" and g.now.health < g.most_health():
		var key := "" if TchPad.on() else host.button_name("tal_eat") + "   "
		_write(at + Vector2(0, u * 1.35), "%s%s x%d" % [key, g.book.t("item." + food), g.bag.count(food)], 0.9, look.ink)
	_draw_job()


func _draw_job() -> void:
	var job := _job()
	if job.is_empty() or not shows.get("job", true):
		return
	var u := host.look.size
	var room := TchPad.point_of(host.look.view, Vector2(get_window().size), DisplayServer.screen_get_scale()) * 56.0 if TchPad.on() else 0.0
	var wide := host.look.view.x * 0.32
	var left := host.look.view.x - wide - u * 0.8 - room
	_write(Vector2(left, u * 1.6), job[0], 1.0, host.look.gold, wide, HORIZONTAL_ALIGNMENT_RIGHT)
	for i: int in job[1].size():
		_write(Vector2(left, u * (2.95 + i * 1.3)), job[1][i], 0.9, host.look.ink, wide, HORIZONTAL_ALIGNMENT_RIGHT)


func _write(at: Vector2, words: String, times: float, c: Color, wide: float = -1.0, side: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var font := host.look.theme.default_font
	var s := host.look.px(times)
	if wide > 0.0:                                    # smaller rather than cut off
		s = maxi(mini(s, floori(s * wide / maxf(font.get_string_size(words, side, -1, s).x, 1.0))), roundi(s * 0.6))
	draw_string_outline(font, at, words, side, wide, s, maxi(roundi(s * 0.28), 3), host.look.dark)
	draw_string(font, at, words, side, wide, s, c)
