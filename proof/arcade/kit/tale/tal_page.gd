class_name TalPage
extends Control
## Base of a page in the big frame. Most are a list at the left and the chosen thing at the right:
##   override fill() with heading() and line(), detail(id) for the right side, act(id) for "yes"; modes() for two or three buttons above the list.

var frame: TalFrame
var g: TalGame: get = _game
var look: TalLook: get = _look
var mode: String = ""
var picked: String = ""
var _list: VBoxContainer
var _scroll: ScrollContainer
var _detail: VBoxContainer
var _acts: VBoxContainer
var _lines: Array[Button] = []


func _game() -> TalGame:
	return frame.g


func _look() -> TalLook:
	return frame.look


func t(word: String, how: Dictionary = {}) -> String:
	return frame.g.book.t(word, how)


## What stays when the page is made anew.
func keep(old: TalPage) -> void:
	if old != null and old.get_script() == get_script():
		mode = old.mode
		picked = old.picked


func modes() -> Array[String]:
	return []


func fill() -> void:
	pass


func detail(_id: String) -> void:
	pass


func act(_id: String) -> void:
	pass


func back() -> bool:
	return false


## Turns the right side, if it is longer than the screen (large letters).
func more() -> void:
	if _detail != null:
		var s := _detail.get_parent() as ScrollContainer
		var before := s.scroll_vertical
		s.scroll_vertical += roundi(s.size.y * 0.6)
		if s.scroll_vertical == before:
			s.scroll_vertical = 0


## true: the page did something with it.
func move(_side: Side) -> bool:
	return false


func first() -> String:
	return "line_" + picked if picked != "" else ("line_" + _lines[0].get_meta("line") if not _lines.is_empty() else "")


func build() -> void:
	if mode == "" and not modes().is_empty():
		mode = modes()[0]
	var halves := HBoxContainer.new()
	halves.set_anchors_preset(PRESET_FULL_RECT)
	halves.add_theme_constant_override("separation", look.px(0.7))
	add_child(halves)
	var left := VBoxContainer.new()
	halves.add_child(TalLook.fill(left, 0.92))
	if not modes().is_empty():
		var row := HBoxContainer.new()
		for m in modes():
			var b := look.button(t("ui." + m), _to_mode.bind(m), "mode_" + m)
			b.toggle_mode = true
			b.button_pressed = m == mode
			b.size_flags_horizontal = SIZE_EXPAND_FILL
			row.add_child(b)
		left.add_child(row)
	_list = VBoxContainer.new()
	_scroll = look.scroll(_list)
	left.add_child(_scroll)
	var right := look.card(0.7)
	halves.add_child(TalLook.fill(right, 1.08))
	_detail = VBoxContainer.new()
	var both := VBoxContainer.new()
	right.add_child(both)
	both.add_child(look.scroll(_detail))
	_acts = VBoxContainer.new()                          # always in sight, however long the rest is
	both.add_child(_acts)
	fill()
	if _lines.is_empty():
		_list.add_child(look.label(t("ui.empty"), 1.0, look.soft, true))
	if not _lines.any(func(b: Button) -> bool: return b.get_meta("line") == picked):
		picked = _lines[0].get_meta("line") if not _lines.is_empty() else ""
	_show_detail()


func _to_mode(m: String) -> void:
	mode = m
	picked = ""
	frame.rebuild()


func heading(text: String) -> void:
	_list.add_child(look.label(text, 0.85, look.gold))


## One line of the list: picture, words, something at the right. fresh: a dot for what one has not looked at yet.
func line(id: String, icon: Control, text: String, right: String = "", fresh: bool = false, dim: bool = false) -> void:
	var b := look.button("", _pressed.bind(id), "line_" + id)
	b.set_meta("line", id)
	b.toggle_mode = true
	b.button_pressed = id == picked
	b.focus_entered.connect(_pick.bind(id))
	b.custom_minimum_size.y = maxf(look.px(2.0), look.finger)
	var row := HBoxContainer.new()
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, look.px(0.3))
	if icon != null:
		row.add_child(icon)
	var words := look.short(text, 1.0, look.soft if dim else look.ink)
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(words)
	if fresh:
		var dot := look.label(t("ui.new"), 0.75, look.gold)
		dot.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(dot)
	if right != "":
		var r := look.label(right, 0.9, look.soft)
		r.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(r)
	b.add_child(row)
	_list.add_child(b)
	_lines.append(b)


func _pick(id: String) -> void:
	if picked == id and _detail.get_child_count() > 0:
		return
	picked = id
	for b in _lines:
		b.set_pressed_no_signal(b.get_meta("line") == id)
	_show_detail()


## A finger or the mouse only chooses; the button at the right does it. Keys and controller do it at once.
func _pressed(id: String) -> void:
	_pick(id)
	for b in _lines:
		b.set_pressed_no_signal(b.get_meta("line") == id)
	if not frame.host.by_touch:
		act(id)


func _show_detail() -> void:
	for c in _detail.get_children() + _acts.get_children():
		c.get_parent().remove_child(c)
		c.queue_free()
	if picked != "":
		detail(picked)


# --- parts of the right side -----------------------------------------------------------------------------------------------------------------------

func item_head(id: String, under: String = "") -> void:
	var row := HBoxContainer.new()
	row.add_child(TalIcon.of(g.book.items[id], look.px(3.0)))
	var words := VBoxContainer.new()
	words.size_flags_horizontal = SIZE_EXPAND_FILL
	words.size_flags_vertical = SIZE_SHRINK_CENTER
	words.add_theme_constant_override("separation", 0)
	words.add_child(look.label(t("item." + id), 1.2, look.gold, true))
	if under != "":
		words.add_child(look.label(under, 0.85, look.soft, true))
	row.add_child(words)
	_detail.add_child(row)
	var says := g.book.words.maybe("item.%s.says" % id)
	if says != "":
		_detail.add_child(look.label(says, 0.95, look.ink, true))


## Every number that would change: name, now, arrow, then. Better and worse are told by arrow, sign and word, not only by colour.
func comparison(id: String) -> void:
	var it: Dictionary = g.book.items[id]
	var on := g.bag.worn(it.slot)
	_detail.add_child(look.label("%s: %s" % [t("slot." + it.slot), t("item." + on) if on != "" else t("ui.nothing_worn")], 0.85, look.soft, true))
	var rows := GridContainer.new()
	rows.columns = 5
	rows.add_theme_constant_override("h_separation", look.px(0.6))
	for c in g.bag.compare(id):
		var colour: Color = look.good if c.way > 0 else look.bad if c.way < 0 else look.soft
		rows.add_child(look.fitting(t("stat." + c.stat), look.view.x * 0.15))
		rows.add_child(look.label(str(c.from), 1.0, look.soft))
		rows.add_child(TalIcon.arrow(c.way, look, look.px(0.9)))
		rows.add_child(look.label(str(c.to), 1.0, colour))
		rows.add_child(look.label("%+d  %s" % [c.to - c.from, t("ui." + ("better" if c.way > 0 else "worse"))] if c.way != 0 else t("ui.same"), 0.85, colour))
	_detail.add_child(rows)


func action(text: String, does: Callable, id: String, on: bool = true) -> void:
	var b := look.row_button(text, does, id)
	b.disabled = not on
	b.focus_mode = FOCUS_ALL if on else FOCUS_NONE
	_acts.add_child(b)


## What was done: a sound, the page anew, or a word why not.
func did(why_not: String, sound: String = "select") -> void:
	if why_not != "":
		frame.host.toasts.say(t(why_not))
		SndBox.play("menu")
		return
	SndBox.play(sound)
	frame.rebuild()


func seen(id: String) -> bool:
	var fresh: bool = id in g.now.fresh
	g.now.fresh.erase(id)
	return fresh
