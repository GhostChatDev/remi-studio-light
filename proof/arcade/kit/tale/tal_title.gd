class_name TalTitle
extends TalScreen
## The first screen: go on, a new game, load, settings, leave; three slots with what is in them. Behind it the game may show what it likes.
##   screens.open("title"); screens.chosen.connect(func(what: String, slot: int) -> void: ...)     new, load or leave; the tale is ready then

var mode: String = ""                    # "", new, load


func build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(look.dark, 0.35)
	dim.set_anchors_preset(PRESET_FULL_RECT)
	dim.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(dim)
	var middle := CenterContainer.new()
	middle.mouse_filter = MOUSE_FILTER_IGNORE
	middle.custom_minimum_size.y = look.view.y
	var list := look.scroll(middle)              # only moves when large letters and long words need more than the screen
	list.set_anchors_preset(PRESET_FULL_RECT)
	list.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(list)
	var all := VBoxContainer.new()
	all.custom_minimum_size.x = minf(look.size * (18.0 if mode == "" else 30.0), look.view.x * 0.92)
	middle.add_child(all)
	var times := 2.6 if mode == "" else 1.4
	var wide := look.theme.default_font.get_string_size(t("title"), HORIZONTAL_ALIGNMENT_LEFT, -1, look.px(times)).x
	var title := look.label(t("title"), clampf(times * look.view.x * 0.9 / wide, 1.0, times), look.gold, wide > look.view.x * 2.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_constant_override("outline_size", look.px(0.4))
	all.add_child(title)
	if mode == "":
		_first_list(all)
	else:
		_slots(all)


func _first_list(all: VBoxContainer) -> void:
	var last: int = TalSettings.now.slot
	if last > 0 and _is_good(last):
		all.add_child(look.row_button("%s:  %s" % [t("title.go_on"), _short(last)], func() -> void: host.start("load", last), "go_on"))
	all.add_child(look.row_button(t("title.new"), _to.bind("new"), "new"))
	if range(1, TalSlots.COUNT + 1).any(func(n: int) -> bool: return g.slots.look(n).is != "empty"):
		all.add_child(look.row_button(t("title.load"), _to.bind("load"), "load"))
	all.add_child(look.row_button(t("ui.settings"), func() -> void: host.open("settings"), "settings"))
	all.add_child(look.row_button(t("title.leave"), func() -> void: host.start("leave", 0), "leave"))


func _is_good(n: int) -> bool:
	var s := g.slots.look(n)
	return s.is in ["good", "second"] and not s.newer


func _short(n: int) -> String:
	var s := g.slots.look(n)
	return "%s, %s %d" % [t("room." + s.room), t("ui.level"), s.level]


func _to(m: String) -> void:
	mode = m
	_chosen_id = "slot_1"
	SndBox.play("select")
	rebuild()


func _slots(all: VBoxContainer) -> void:
	all.add_child(look.label(t("title.pick_" + mode), 1.0, look.ink))
	for n in range(1, TalSlots.COUNT + 1):
		var s := g.slots.look(n)
		var b := look.button("", _pick.bind(n), "slot_%d" % n)
		b.custom_minimum_size.y = look.px(3.4)
		var words := VBoxContainer.new()
		words.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, look.px(0.35))
		words.offset_left = look.px(0.7)
		words.offset_right = -look.px(0.7)
		words.alignment = BoxContainer.ALIGNMENT_CENTER
		words.mouse_filter = MOUSE_FILTER_IGNORE
		words.add_theme_constant_override("separation", 0)
		words.add_child(look.short("%s:  %s" % [t("title.slot", {"n": n}), _short(n) if _is_good(n) else t("title.empty") if s.is == "empty" else ""], 1.1))
		words.add_child(look.short(_more_of(s), 0.8, look.soft if _is_good(n) or s.is == "empty" else look.bad))
		b.add_child(words)
		all.add_child(b)
	all.add_child(look.button(t("ui.back"), _to.bind(""), "back"))


func _more_of(s: Dictionary) -> String:
	if s.is == "empty":
		return " "
	if s.is == "broken":
		return t("save.broken")
	if s.newer:
		return t("save.newer")
	@warning_ignore("integer_division")
	var minutes: int = s.steps / 3600
	@warning_ignore("integer_division")
	return "%s,  %s" % [t("ui.played", {"h": minutes / 60, "m": "%02d" % (minutes % 60)}), t("ui.percent", {"n": s.found})] + ("   " + t("save.second") if s.is == "second" else "")


func _pick(n: int) -> void:
	SndBox.play("select")
	var s := g.slots.look(n)
	if mode == "load":
		if _is_good(n):
			host.start("load", n)
		else:
			host.toasts.say(t("save.empty") if s.is == "empty" else _more_of(s))
		return
	if s.is == "empty":
		host.start("new", n)
		return
	host.ask(t("title.over", {"n": n}), [[t("title.new"), func() -> void: host.start("new", n)], [t("ui.back"), Callable()]])


func first() -> String:
	return "go_on" if mode == "" else "slot_1"


func back() -> bool:
	if mode != "":
		_to("")
	return true
